#!/usr/bin/env bash
set -euo pipefail

repo_url="https://github.com/Kblv37/bit.git"
install_dir="${HOME}/.local/share/bit"

if [[ -d "$install_dir/.git" ]]; then
    git -C "$install_dir" pull --ff-only
elif [[ -e "$install_dir" ]]; then
    printf 'Install path exists but is not a Git clone: %s\n' "$install_dir" >&2
    exit 1
else
    mkdir -p "$(dirname -- "$install_dir")"
    git clone "$repo_url" "$install_dir"
fi
cd "$install_dir"
./install.sh "$@"
printf 'Next: source ~/.bashrc, then run: bit help\n'
