#!/bin/bash
# Capture names only. Custom taps still require manual review.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
out=../.local/macos
mkdir -p "$out"
export HOMEBREW_NO_AUTO_UPDATE=1
brew leaves | LC_ALL=C sort -u > "$out/formulae.txt"
brew list --cask -1 | LC_ALL=C sort -u > "$out/casks.txt"
wc -l "$out/formulae.txt" "$out/casks.txt"
