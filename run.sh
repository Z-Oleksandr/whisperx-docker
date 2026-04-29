#!/usr/bin/env bash
# Usage:
#   ./run.sh                  # transcribe the only file in data/input/
#   ./run.sh recording.m4a    # transcribe a specific file
set -euo pipefail
cd "$(dirname "$0")"

if [[ $# -ge 1 ]]; then
    FILE="${1#input/}"
else
    mapfile -t FILES < <(find data/input -maxdepth 1 -type f ! -name '.*' -printf '%f\n' | sort)
    case ${#FILES[@]} in
        0) echo "No audio files in data/input/" >&2; exit 1 ;;
        1) FILE="${FILES[0]}" ;;
        *) echo "Multiple files in data/input/ — specify one:" >&2
           printf '  %s\n' "${FILES[@]}" >&2
           exit 1 ;;
    esac
fi

[[ -f "data/input/$FILE" ]] || { echo "File not found: data/input/$FILE" >&2; exit 1; }

echo "==> Transcribing data/input/$FILE"
exec docker compose run --rm transcribe "input/$FILE"