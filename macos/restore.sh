#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if ! grep -Eq '^(brew|cask) "' Brewfile; then
  echo "No reviewed packages yet. Run inventory.sh and review the local lists."
  exit 0
fi
if [[ ${1:-} == --apply ]]; then
  brew bundle install --file=Brewfile --no-upgrade
else
  brew bundle check --file=Brewfile --verbose
fi
