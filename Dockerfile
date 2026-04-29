FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/models \
    TORCH_HOME=/models/torch \
    XDG_CACHE_HOME=/models

RUN apt-get update && apt-get install -y --no-install-recommends \
        ffmpeg \
        git \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# PyTorch CPU build
# If an NVIDIA GPU available, swap the index URL for the matching CUDA build,
# e.g. https://download.pytorch.org/whl/cu121
RUN pip install --no-cache-dir \
        torch==2.3.1 \
        torchaudio==2.3.1 \
        --index-url https://download.pytorch.org/whl/cpu

RUN pip install --no-cache-dir "whisperx>=3.3.0"

RUN mkdir -p /models /data

WORKDIR /data

COPY transcribe.sh /usr/local/bin/transcribe
RUN chmod +x /usr/local/bin/transcribe

ENTRYPOINT ["transcribe"]
CMD ["--help"]