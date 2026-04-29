# whisperx-docker

Self-contained, local audio transcription with **speaker diarization**.
Drop an audio/video file in `data/input/`, run one command, get labeled transcripts in `data/output/`.
Works with any commonly-used audio or video format

Built on [WhisperX](https://github.com/m-bain/whisperX) (Whisper + word-level alignment + pyannote diarization).

---

## One-time setup

### 1. HuggingFace token

Pyannote's diarization model is gated, so an HF account and agreement on two model pages are needed.

1. Create an account at <https://huggingface.co/join>.
2. Visit each of these pages while logged in and **Agree to access**:
   - <https://huggingface.co/pyannote/speaker-diarization-community-1 >
   - <https://huggingface.co/pyannote/segmentation-3.0>
3. Generate a **read** token at <https://huggingface.co/settings/tokens>.

### 2. Configure the project

```bash
cp .env.example .env
# edit .env !
mkdir -p data/input data/output
```

### 3. Build the image

```bash
docker compose build
```

First build pulls PyTorch CPU (~250 MB) and WhisperX. Takes a few minutes.
Subsequent builds are cached.

---

## Usage

### 1. Drop the audiofile file into `data/input/`:

### 2. Run:

*Convinience:*
```bash
./run.sh
```
Full command:
```bash
docker compose run --rm transcribe input/recording.m4a
```

That's it. On first run, WhisperX downloads the Whisper model (~1.5 GB for `medium`) and the pyannote diarization model into a persistent Docker volume, so future runs skip the download.

Output files appear in `data/output/`:

| Filename | What it is |
| -------- | -------- |
| `recording.txt`  | plain text with `[SPEAKER_00]` / `[SPEAKER_01]` tags |
| `recording.srt`  | subtitles |
| `recording.vtt`  | WebVTT subtitles |
| `recording.json` | full structured output (segments, word timings, speakers) |
| `recording.tsv`  | tab-separated segments |

### Cleanup

To cleanup files in the input/output folders (keeps .gitkeep) run:

```bash
./cleanup.sh
```

### Hinting speaker count

If you know how many people are in the dialog, the result is much better: set in env.

### Picking a model

`medium` is optimal if running on CPU. For higher accuracy at the cost of time: large-v3

You can set this permanently in `.env`.

### Language

WhisperX auto-detects, but specifying is better: set in env.

---

## GPU mode (optional)

If an NVIDIA GPU is available and the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/) installed:

1. Edit the `Dockerfile`: change the PyTorch index URL from `cpu` to `cu121` (or whatever matches the installed driver driver).
2. Edit `docker-compose.yml`: uncomment the `deploy:` block.
3. In `.env`, set:
   ```
   DEVICE=cuda
   COMPUTE_TYPE=float16
   ```
4. Rebuild: `docker compose build`.

---

## Production / batch use

The container is stateless. To process a whole folder:

```bash
for f in data/input/*.m4a; do
    docker compose run --rm transcribe "input/$(basename "$f")"
done
```

Or wire it into a job queue / cron / Airflow / whatever.

---

## Updating

```bash
docker compose build --no-cache
```

To bump WhisperX, edit the version in the `Dockerfile`.

---

## Troubleshooting

**"401 Unauthorized" from huggingface** — you didn't accept the terms on both pyannote model pages, or your token is wrong / lacks read scope.

**"Could not load library libcudnn..."** — you're trying to use GPU mode without the matching CUDA build of PyTorch. Either fix the Dockerfile or stay on CPU.

**Diarization labels are wrong / off-by-one** — set `MIN_SPEAKERS` and `MAX_SPEAKERS` to the exact count.

**Out of memory on `large-v3`** — options (deps on case): drop to `medium`; increase Docker's memory limit; create swapfile
