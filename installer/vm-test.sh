#!/usr/bin/bash
set -euo pipefail

MODE="${1:-boot}"
DISK="${2:-/tmp/scorpio-vm/disk.qcow2}"
ISO="${3:-/tmp/Fedora-KDE-Desktop-Live-45-1.4.x86_64.iso}"
RAM="${RAM:-4096}"
CPUS="${CPUS:-4}"
SSH_PORT="${SSH_PORT:-2222}"
if [[ -z "${OVMF_CODE:-}" ]]; then
    if [[ -f /usr/share/edk2/ovmf/OVMF_CODE.fd ]]; then
        OVMF_CODE=/usr/share/edk2/ovmf/OVMF_CODE.fd
    else
        OVMF_CODE=/run/libvirt/nix-ovmf/edk2-x86_64-code.fd
    fi
fi
if [[ -z "${OVMF_VARS_SRC:-}" ]]; then
    if [[ -f /usr/share/edk2/ovmf/OVMF_VARS.fd ]]; then
        OVMF_VARS_SRC=/usr/share/edk2/ovmf/OVMF_VARS.fd
    elif [[ -f /run/libvirt/nix-ovmf/edk2-i386-vars.fd ]]; then
        OVMF_VARS_SRC=/run/libvirt/nix-ovmf/edk2-i386-vars.fd
    else
        OVMF_VARS_SRC="$(find /nix/store -maxdepth 3 -name 'OVMF_VARS.fd' 2>/dev/null | head -1)"
    fi
fi

VM_DIR="$(dirname "$DISK")"
mkdir -p "$VM_DIR"
VARS="${VM_DIR}/OVMF_VARS.fd"

if [[ ! -f "$VARS" ]]; then
    cp "$OVMF_VARS_SRC" "$VARS"
    chmod 644 "$VARS"
fi

if [[ ! -f "$DISK" ]]; then
    qemu-img create -f qcow2 "$DISK" 40G
fi

ARGS=(
    -machine q35,accel=kvm
    -cpu host
    -smp "$CPUS"
    -m "$RAM"
    -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}"
    -drive "if=pflash,format=raw,file=${VARS}"
    -drive "if=virtio,format=qcow2,file=${DISK}"
    -netdev "user,id=net0,hostfwd=tcp:127.0.0.1:${SSH_PORT}-:22"
    -device virtio-net-pci,netdev=net0
    -serial "file:${VM_DIR}/serial.log"
    -monitor "unix:${VM_DIR}/monitor.sock,server,nowait"
)

if [[ "$MODE" == "install" ]]; then
    ARGS+=(-cdrom "$ISO" -boot d)
fi

if [[ "${GUI:-0}" == "1" ]]; then
    ARGS+=(-device virtio-vga-gl -display gtk,gl=on)
else
    ARGS+=(-display vnc=127.0.0.1:${VNC_DISP:-9})
fi

exec qemu-system-x86_64 "${ARGS[@]}"
