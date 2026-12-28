#!/usr/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE_REF="${1:-HEAD}"
HAS_CHANGES=0

tmp_old="$(mktemp)"
tmp_new="$(mktemp)"
trap 'rm -f "$tmp_old" "$tmp_new" "${tmp_new}.lines" "${tmp_new}.meta" "${tmp_new}.body"' EXIT

diff_file() {
    local label="$1" rel="$2"
    local cur="${REPO_ROOT}/${rel}"
    [[ -f "$cur" ]] || return 0
    if git -C "$REPO_ROOT" show "${BASE_REF}:${rel}" > "$tmp_old" 2>/dev/null; then
        if ! cmp -s "$tmp_old" "$cur"; then
            HAS_CHANGES=1
            echo "### ${label}"
            echo '```diff'
            diff -u "$tmp_old" "$cur" | tail -n +3 || true
            echo '```'
            echo
        fi
    else
        HAS_CHANGES=1
        echo "### ${label} (new)"
        echo '```'
        cat "$cur"
        echo '```'
        echo
    fi
}

diff_host() {
    local host="$1"
    local rel="manifests/${host}.txt"
    local cur="${REPO_ROOT}/${rel}"
    [[ -f "$cur" ]] || return 0
    if ! git -C "$REPO_ROOT" show "${BASE_REF}:${rel}" > "$tmp_old" 2>/dev/null; then
        HAS_CHANGES=1
        echo "### ${host} (initial: $(wc -l < "$cur") RPMs)"
        echo
        return 0
    fi
    cmp -s "$tmp_old" "$cur" && return 0
    HAS_CHANGES=1
    echo "### ${host}"
    {
        awk -F'\t' '
            NR==FNR { old[$1]=$2; next }
            { new[$1]=$2 }
            END {
                add=0; rem=0; up=0; maj="";
                for (p in new) {
                    if (!(p in old)) { add++; print "[A] " p " " new[p] }
                    else if (old[p] != new[p]) {
                        up++; print "[U] " p " " old[p] " -> " new[p];
                        if (p ~ /^(kernel|systemd|plasma-desktop|kwin|mesa-dri-drivers|bootc|podman)$/) {
                            split(old[p], oa, /[.-]/); split(new[p], na, /[.-]/);
                            if (oa[1] != na[1]) maj = maj "- **" p "**: `" old[p] "` -> `" new[p] "`\n";
                        }
                    }
                }
                for (p in old) if (!(p in new)) { rem++; print "[R] " p " " old[p] }
                printf "**%d upgraded, %d added, %d removed**\n\n", up, add, rem > "/dev/stderr";
                if (maj != "") print "**Major bumps:**\n" maj "\n" > "/dev/stderr";
            }
        ' "$tmp_old" "$cur" 2> "${tmp_new}.meta"
    } | LC_ALL=C sort > "${tmp_new}.lines"
    cat "${tmp_new}.meta"
    echo '```text'
    head -n 200 "${tmp_new}.lines"
    total="$(wc -l < "${tmp_new}.lines")"
    (( total > 200 )) && echo "... ($((total - 200)) more lines truncated)"
    echo '```'
    echo
    rm -f "${tmp_new}.lines" "${tmp_new}.meta"
}

: > "${tmp_new}.body"
{
    diff_file "Base Image & Build Tooling" "manifests/tools.txt"
    diff_host "shaula"
} > "${tmp_new}.body"

if [[ ! -s "${tmp_new}.body" ]]; then
    echo "No package, container, or tooling changes detected." >&2
    exit 2
fi

cat "${tmp_new}.body"
