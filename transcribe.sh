#!/usr/bin/env bash
# transcribe — a wrapper around whisperx with sensible defaults
# for diarized dialog transcription on CPU.
#
# Usage (inside container):
#   transcribe <audio_file> [extra whisperx args...]
#
# Typical usage from host (see docker-compose.yml):
#   docker compose run --rm transcribe input/recording.m4a

set -euo pipefail

if [[ $# -eq 0 || "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    cat <<'EOF'
WhisperX transcription + diarization

Usage:
    transcribe <audio_file> [extra whisperx args...]

Environment variables:
    HF_TOKEN          (required) HuggingFace token for pyannote diarization
    WHISPER_MODEL     Whisper model: tiny|base|small|medium|large-v2|large-v3
                      default: medium
    LANGUAGE          Language code (en, de, fr, ...) — auto-detect if unset
    COMPUTE_TYPE      int8 (CPU, default) | float16 (GPU) | float32
    DEVICE            cpu (default) | cuda
    MIN_SPEAKERS      Hint for diarization (optional)
    MAX_SPEAKERS      Hint for diarization (optional)
    OUTPUT_DIR        Where to write transcripts. Default: /data/output
    OUTPUT_FORMAT     all | txt | srt | vtt | json | tsv. Default: all

Outputs (in OUTPUT_DIR, one per format):
    <basename>.txt    Plain text with speaker labels
    <basename>.srt    Subtitles
    <basename>.vtt    Subtitles (WebVTT)
    <basename>.json   Full structured output (segments, words, speakers)
    <basename>.tsv    Tab-separated segments

Examples:
    transcribe input/meeting.m4a
    WHISPER_MODEL=large-v3 transcribe input/interview.m4a
    MIN_SPEAKERS=2 MAX_SPEAKERS=2 transcribe input/dialog.m4a
EOF
    exit 0
fi

AUDIO_FILE="$1"
shift || true

if [[ -z "${HF_TOKEN:-}" ]]; then
    echo "ERROR: HF_TOKEN is not set." >&2
    echo "Get a token at https://huggingface.co/settings/tokens and accept the terms at:" >&2
    echo "  https://huggingface.co/pyannote/speaker-diarization-community-1" >&2
    echo "  https://huggingface.co/pyannote/segmentation-3.0" >&2
    exit 2
fi

if [[ ! -f "$AUDIO_FILE" ]]; then
    echo "ERROR: audio file not found: $AUDIO_FILE" >&2
    exit 2
fi

WHISPER_MODEL="${WHISPER_MODEL:-medium}"
COMPUTE_TYPE="${COMPUTE_TYPE:-int8}"
DEVICE="${DEVICE:-cpu}"
OUTPUT_DIR="${OUTPUT_DIR:-/data/output}"
OUTPUT_FORMAT="${OUTPUT_FORMAT:-all}"

mkdir -p "$OUTPUT_DIR"

# Build optional args
EXTRA_ARGS=()
[[ -n "${LANGUAGE:-}"      ]] && EXTRA_ARGS+=(--language "$LANGUAGE")
[[ -n "${MIN_SPEAKERS:-}"  ]] && EXTRA_ARGS+=(--min_speakers "$MIN_SPEAKERS")
[[ -n "${MAX_SPEAKERS:-}"  ]] && EXTRA_ARGS+=(--max_speakers "$MAX_SPEAKERS")

echo "==> Transcribing: $AUDIO_FILE"
echo "    Model:        $WHISPER_MODEL"
echo "    Device:       $DEVICE  (compute_type=$COMPUTE_TYPE)"
echo "    Output dir:   $OUTPUT_DIR"
echo

whisperx "$AUDIO_FILE" \
    --model "$WHISPER_MODEL" \
    --device "$DEVICE" \
    --compute_type "$COMPUTE_TYPE" \
    --diarize \
    --hf_token "$HF_TOKEN" \
    --output_dir "$OUTPUT_DIR" \
    --output_format "$OUTPUT_FORMAT" \
    --print_progress True \
    "${EXTRA_ARGS[@]}" \
    "$@"

echo
echo "==> Done. Files in $OUTPUT_DIR:"
ls -1 "$OUTPUT_DIR" | sed 's/^/    /'
