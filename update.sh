#!/usr/bin/env bash
set -Eeuo pipefail

COMFY_DIR="${COMFY_DIR:-/workspace/ComfyUI}"

log() {
  printf '\n\033[1;35m[runpod-comfyui]\033[0m %s\n' "$*"
}

if [[ ! -d "$COMFY_DIR/.git" ]]; then
  echo "ComfyUI was not found at $COMFY_DIR" >&2
  exit 1
fi

PYTHON="$COMFY_DIR/venv/bin/python"
PIP="$COMFY_DIR/venv/bin/pip"

if [[ ! -x "$PYTHON" ]]; then
  echo "Python virtual environment was not found." >&2
  exit 1
fi

log "Updating ComfyUI"
git -C "$COMFY_DIR" pull --ff-only

log "Updating ComfyUI dependencies without replacing PyTorch"
TMP_REQ="$(mktemp)"
grep -vE '^(torch|torchvision|torchaudio)([<>= ].*)?$' \
  "$COMFY_DIR/requirements.txt" > "$TMP_REQ"
"$PIP" install --upgrade -r "$TMP_REQ"
rm -f "$TMP_REQ"

if [[ -f "$COMFY_DIR/manager_requirements.txt" ]]; then
  log "Updating the built-in ComfyUI Manager"
  "$PIP" install --upgrade -r "$COMFY_DIR/manager_requirements.txt"
fi

log "Update completed."
