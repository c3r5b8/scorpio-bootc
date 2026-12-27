#!/usr/bin/bash
set -euo pipefail

mkdir -p /usr/share/fonts/firacode-nerd-font /usr/share/fonts/mozilla-fira /usr/share/scorpio
nf_ver=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/ryanoasis/nerd-fonts/releases/latest)
nf_ver=${nf_ver##*/}
curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/${nf_ver}/FiraCode.tar.xz" \
    | tar -xJ -C /usr/share/fonts/firacode-nerd-font --wildcards '*.ttf'
curl -fsSL https://github.com/mozilla/Fira/archive/refs/heads/master.tar.gz \
    | tar -xz -C /usr/share/fonts/mozilla-fira --strip-components=2 Fira-master/ttf
fc-cache -f
printf 'firacode-nerd-font %s\n' "$nf_ver" >> /usr/share/scorpio/versions
