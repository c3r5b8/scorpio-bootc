#!/usr/bin/bash
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Run as root: curl ... | sudo bash" >&2; exit 1; }
[[ -d /sys/firmware/efi/efivars ]] || { echo "UEFI boot is required." >&2; exit 1; }

HOST="${1:-${SCORPIO_HOST:-shaula}}"

DISK="${SCORPIO_DISK:-}"
if [[ -z "$DISK" ]]; then
    lsblk -d -o NAME,SIZE,MODEL,TRAN
    echo
    read -rp "Target disk (e.g. /dev/nvme0n1, /dev/vda): " DISK </dev/tty
fi
[[ -b "$DISK" ]] || { echo "Not a block device: $DISK" >&2; exit 1; }

PASS="${SCORPIO_PASS:-}"
if [[ -z "$PASS" ]]; then
    read -rsp "Password for c3r5b8 and root: " p1 </dev/tty; echo
    read -rsp "Confirm password: " p2 </dev/tty; echo
    [[ -n "$p1" && "$p1" == "$p2" ]] || { echo "Passwords empty or do not match." >&2; exit 1; }
    PASS="$p1"
fi

IMAGE_REF="${IMAGE_REF:-ghcr.io/c3r5b8/scorpio-${HOST}:latest}"
CONFIRM="${SCORPIO_YES:-}"
if [[ "$CONFIRM" != "yes" ]]; then
    read -rp "WIPE ALL DATA on ${DISK} and install ${IMAGE_REF}? Type yes: " CONFIRM </dev/tty
fi
[[ "$CONFIRM" == "yes" ]] || { echo "Aborted."; exit 1; }

missing=()
for cmd in podman sgdisk btrfs mkfs.fat mkfs.ext4 openssl systemd-machine-id-setup systemd-sysusers chpasswd; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if (( ${#missing[@]} > 0 )); then
    echo "Installing missing tools: ${missing[*]}"
    pkgs=()
    for cmd in "${missing[@]}"; do
        case "$cmd" in
            sgdisk)    pkgs+=(gdisk) ;;
            btrfs)     pkgs+=(btrfs-progs) ;;
            mkfs.fat)  pkgs+=(dosfstools) ;;
            mkfs.ext4) pkgs+=(e2fsprogs) ;;
            *)         pkgs+=("$cmd") ;;
        esac
    done
    dnf5 install -y "${pkgs[@]}"
fi

BTRFS_TOP=/mnt/scorpio-btrfs
MNT=/mnt/scorpio-target
PODMAN_TMP="$BTRFS_TOP/.podman-tmp"
STORAGE_BOUND=0
VARTMP_BOUND=0
cleanup() {
    set +e
    (( VARTMP_BOUND )) && umount /var/tmp 2>/dev/null
    (( STORAGE_BOUND )) && umount /var/lib/containers/storage 2>/dev/null
    rm -rf "$PODMAN_TMP" 2>/dev/null
    umount -R "$MNT" 2>/dev/null
    rmdir "$MNT" 2>/dev/null
    umount "$BTRFS_TOP" 2>/dev/null
    rmdir "$BTRFS_TOP" 2>/dev/null
}
trap cleanup EXIT

mkdir -p "$BTRFS_TOP" "$MNT"

[[ "$DISK" == *[0-9] ]] && P="${DISK}p" || P="${DISK}"
echo "Partitioning ${DISK}..."
wipefs -af "$DISK"
sgdisk --zap-all "$DISK"
sgdisk -n 1:0:+1G -t 1:ef00 -c 1:scorpio-efi "$DISK"
sgdisk -n 2:0:+1G -t 2:8300 -c 2:scorpio-boot "$DISK"
sgdisk -n 3:0:0   -t 3:8300 -c 3:scorpio-root "$DISK"
partprobe "$DISK"
udevadm settle

mkfs.fat -F 32 -n SCORPIO-EFI "${P}1"
mkfs.ext4 -F -L scorpio-boot "${P}2"
mkfs.btrfs -f -L scorpio-root "${P}3"

mount -o subvolid=5,noatime,compress-force=zstd:1,discard=async,space_cache=v2 "${P}3" "$BTRFS_TOP"
btrfs subvolume create "$BTRFS_TOP/root"

mount -o subvol=root,noatime,compress-force=zstd:1,discard=async,space_cache=v2 "${P}3" "$MNT"
mkdir -p "$MNT/boot"
mount "${P}2" "$MNT/boot"
mkdir -p "$MNT/boot/efi"
mount "${P}1" "$MNT/boot/efi"

PULL_ARGS=()
INSTALL_EXTRA=()
if [[ "${INSECURE_REGISTRY:-0}" == "1" ]]; then
    PULL_ARGS+=(--tls-verify=false)
    INSTALL_EXTRA+=(--skip-fetch-check)
fi
if [[ -n "${EXTRA_KARG:-}" ]]; then
    INSTALL_EXTRA+=(--karg="$EXTRA_KARG")
fi

# Bind-mount target disk as podman storage and /var/tmp so low-RAM live ISOs never exhaust overlay space.
mkdir -p "$PODMAN_TMP/storage" "$PODMAN_TMP/tmp" /var/lib/containers/storage
chmod 1777 "$PODMAN_TMP/tmp"
mount --bind "$PODMAN_TMP/storage" /var/lib/containers/storage
STORAGE_BOUND=1
mount --bind "$PODMAN_TMP/tmp" /var/tmp
VARTMP_BOUND=1
export TMPDIR="$PODMAN_TMP/tmp"

echo "Pulling ${IMAGE_REF}..."
podman pull "${PULL_ARGS[@]}" "$IMAGE_REF"

BOOT_UUID="$(blkid -s UUID -o value "${P}2")"
echo "Installing bootc image..."
PODMAN_TTY=()
if [[ -t 1 && "$(tty 2>/dev/null || true)" != /dev/ttyS* ]]; then
    PODMAN_TTY=(-t)
fi
podman run --rm "${PODMAN_TTY[@]}" --privileged --pid=host \
    --security-opt label=type:unconfined_t \
    -v "$MNT:/target" \
    -v /dev:/dev \
    -v /var/lib/containers:/var/lib/containers \
    -v "$PODMAN_TMP/tmp:/var/tmp" \
    "$IMAGE_REF" bootc install to-filesystem \
    --root-mount-spec=LABEL=scorpio-root \
    --boot-mount-spec="UUID=${BOOT_UUID}" \
    --target-imgref="$IMAGE_REF" \
    --karg=rootflags=subvol=root,noatime,compress-force=zstd:1,discard=async,space_cache=v2 \
    --skip-finalize \
    "${INSTALL_EXTRA[@]}" \
    /target

echo "Seeding deployment state..."
DEPLOY=$(echo "$MNT"/ostree/deploy/*/deploy/*.0)
DEP_VAR=$(echo "$MNT"/ostree/deploy/*/var)

EFI_UUID="$(blkid -s UUID -o value "${P}1")"
if ! grep -q '[[:space:]]/boot/efi[[:space:]]' "$DEPLOY/etc/fstab"; then
    printf 'UUID=%s /boot/efi vfat umask=0077,shortname=winnt 0 2\n' "$EFI_UUID" >> "$DEPLOY/etc/fstab"
fi

grep -q '^c3r5b8:' "$DEPLOY/etc/passwd" || systemd-sysusers --root="$DEPLOY"
hash=$(printf '%s\n' "$PASS" | openssl passwd -6 -stdin)
printf 'c3r5b8:%s\nroot:%s\n' "$hash" "$hash" | chpasswd --root="$DEPLOY" -e

printf '%s\n' "$HOST" > "$DEPLOY/etc/hostname"
systemd-machine-id-setup --root="$DEPLOY"

install -d -m 0700 -o 1000 -g 1000 "$DEP_VAR/home/c3r5b8"
install -d -m 0700 -o 1000 -g 1000 "$DEP_VAR/home/c3r5b8/.ssh"
install -d -m 0700 -o 1000 -g 1000 "$DEP_VAR/home/c3r5b8/.config"

podman run --rm "$IMAGE_REF" cat /usr/share/scorpio/authorized_keys > "$DEP_VAR/home/c3r5b8/.ssh/authorized_keys"
chown 1000:1000 "$DEP_VAR/home/c3r5b8/.ssh/authorized_keys"
chmod 0600 "$DEP_VAR/home/c3r5b8/.ssh/authorized_keys"

umount "$MNT/boot/efi"
DEPLOY_REL="${DEPLOY#"$MNT"}"
DEP_VAR_REL="${DEP_VAR#"$MNT"}"
DEP_STATEROOT_REL="${DEP_VAR_REL%/var}"
podman run --rm --privileged \
    --security-opt label=type:unconfined_t \
    -v "$MNT:/target" \
    "$IMAGE_REF" \
    bash -ceu '
        setfiles -r "/target$1" /etc/selinux/targeted/contexts/files/file_contexts "/target$1/etc"
        setfiles -r "/target$2" /etc/selinux/targeted/contexts/files/file_contexts "/target$3/home/c3r5b8"
        setfiles -r "/target"   /etc/selinux/targeted/contexts/files/file_contexts "/target/boot/efi"
    ' _ "$DEPLOY_REL" "$DEP_STATEROOT_REL" "$DEP_VAR_REL"

umount /var/tmp
VARTMP_BOUND=0
umount /var/lib/containers/storage
STORAGE_BOUND=0
rm -rf "$PODMAN_TMP"
unset TMPDIR

sync
echo "Done. Reboot and remove the ISO."
