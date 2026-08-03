#!/usr/bin/env bash
set -Eeuo pipefail

COMFY_DIR="${COMFY_DIR:-/workspace/ComfyUI}"
PORT="${PORT:-8188}"

if [[ ! -x "$COMFY_DIR/venv/bin/python" ]]; then
  echo "ComfyUI is not installed. Run ./install.sh first." >&2
  exit 1
fi

cd "$COMFY_DIR"
exec "$COMFY_DIR/venv/bin/python" main.py \
  --listen 0.0.0.0 \
  --port "$PORT" \
  --enable-manager
