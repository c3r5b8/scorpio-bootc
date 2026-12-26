#!/usr/bin/bash
set -euo pipefail

rm -rf /tmp/* /var/tmp/*
find /run -xdev -mindepth 1 -depth ! -name '.containerenv' -exec rm -df {} + 2>/dev/null || true
rm -rf /var/cache/libdnf5 /var/cache/dnf /var/log/dnf* /var/lib/dnf/repos

# Record expected depth-1 /var/{lib,spool,srv,www}/* entries for scorpio-drift.
mkdir -p /usr/share/scorpio
{
    for d in /var/lib /var/spool /var/srv /var/www; do
        if [[ -d "$d" ]]; then
            find "$d" -mindepth 1 -maxdepth 1 -printf '%p\n'
        fi
    done
    rpm -qal 2>/dev/null \
        | grep -E '^/var/(lib|spool|srv|www)/' \
        | awk -F/ 'NF>=4 {print "/"$2"/"$3"/"$4}'
    if compgen -G '/usr/lib/tmpfiles.d/*.conf' >/dev/null; then
        awk '/^[dDfFLCqvbw][+!]*[[:space:]]+\/var\/(lib|spool|srv|www)\// {print $2}' /usr/lib/tmpfiles.d/*.conf \
            | sed 's#/\+$##' \
            | awk -F/ 'NF>=4 {print "/"$2"/"$3"/"$4}'
    fi
    grep -hE '^StateDirectory=' /usr/lib/systemd/system/*.service /usr/lib/systemd/system/*/*.conf 2>/dev/null \
        | sed 's/^StateDirectory=//' \
        | tr ' ' '\n' \
        | awk -F/ 'NF && $1 != "" && $1 !~ /^%/ {print "/var/lib/"$1}'
    printf '%s\n' /var/lib/bootc /var/lib/ostree /var/lib/rpm-ostree
} | LC_ALL=C sort -u > /usr/share/scorpio/var-baseline.txt
