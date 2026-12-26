#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
group=${1:-dev}
case "$group" in dev|desktop|optional) ;; *) echo "Choose dev, desktop or optional" >&2; exit 2;; esac
missing=()
while IFS= read -r name; do
  [[ $name =~ ^[a-z0-9][a-z0-9@+._-]*$ ]] || exit 2
  if ! pacman -Qq "$name" >/dev/null 2>&1; then
    missing+=("$name")
  fi
done <"packages/$group.txt"
echo "${#missing[@]} missing packages in $group"
if (( ${#missing[@]} )); then
  printf '%s\n' "${missing[@]}"
  if [[ ${2:-} == --apply ]]; then
    omarchy pkg add "${missing[@]}"
  fi
fi
