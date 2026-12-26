#!/usr/bin/env bash
# Local candidates only. Never install or publish the raw list.
set -euo pipefail
export LC_ALL=C
umask 077
cd "$(dirname "$0")"
out=../../.local/linux
mkdir -p "$out"
pacman -Qqe | sort -u > "$out/explicit.txt"
{ pacman -Qqm || test "$?" -eq 1; } | sort -u > "$out/foreign.txt"
pacman -Qq | sort -u > "$out/installed.txt"
sort -u packages/*.txt > "$out/approved.txt"
comm -23 "$out/explicit.txt" "$out/approved.txt" > "$out/unlisted.txt"
comm -23 "$out/approved.txt" "$out/installed.txt" > "$out/missing.txt"
if command -v npm >/dev/null; then
  npm list --global --depth=0 --json | jq -r '.dependencies // {} | keys[]' > "$out/npm.txt"
fi
if command -v rustup >/dev/null && rustup show active-toolchain >/dev/null; then
  rustup component list --installed > "$out/rust.txt"
fi
if [[ -d "$HOME/.local/share/nvim/mason/packages" ]]; then
  find "$HOME/.local/share/nvim/mason/packages" -mindepth 1 -maxdepth 1 -printf '%f\n' | sort > "$out/mason.txt"
fi
wc -l "$out/"{approved,explicit,missing,unlisted}.txt
