#!/usr/bin/env bash
# Delete all files from data/input/ and data/output/ (keeps .gitkeep).
# Usage:
#   ./cleanup.sh        # asks for confirmation
#   ./cleanup.sh -y     # skip confirmation
set -euo pipefail
cd "$(dirname "$0")"

IN_COUNT=$(find data/input  -mindepth 1 -maxdepth 1 ! -name '.gitkeep' 2>/dev/null | wc -l)
OUT_COUNT=$(find data/output -mindepth 1 -maxdepth 1 ! -name '.gitkeep' 2>/dev/null | wc -l)

if (( IN_COUNT == 0 && OUT_COUNT == 0 )); then
    echo "Nothing to clear."
    exit 0
fi

echo "Will delete:"
echo "  $IN_COUNT  file(s) in data/input/"
echo "  $OUT_COUNT file(s) in data/output/"

if [[ "${1:-}" != "-y" ]]; then
    read -rp "Continue? [y/N] " REPLY
    [[ "$REPLY" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
fi

find data/input  -mindepth 1 -maxdepth 1 ! -name '.gitkeep' -exec rm -rf {} +
find data/output -mindepth 1 -maxdepth 1 ! -name '.gitkeep' -exec rm -rf {} +
echo "Cleared."