#!/usr/bin/env bash
set -Eeuo pipefail

WORKSPACE="${WORKSPACE:-/workspace}"
COMFY_DIR="${COMFY_DIR:-$WORKSPACE/ComfyUI}"
PYTHON_BIN="${PYTHON_BIN:-python3}"
TORCH_INDEX_URL="${TORCH_INDEX_URL:-https://download.pytorch.org/whl/cu128}"

COMFY_REPO="https://github.com/Comfy-Org/ComfyUI.git"

log() {
  printf '\n\033[1;35m[runpod-comfyui]\033[0m %s\n' "$*"
}

fail() {
  printf '\n\033[1;31m[ERROR]\033[0m %s\n' "$*" >&2
  exit 1
}

command -v git >/dev/null 2>&1 || fail "Git is not installed."
command -v "$PYTHON_BIN" >/dev/null 2>&1 || fail "Python was not found: $PYTHON_BIN"

mkdir -p "$WORKSPACE"

if [[ ! -d "$COMFY_DIR/.git" ]]; then
  if [[ -e "$COMFY_DIR" ]] && [[ -n "$(ls -A "$COMFY_DIR" 2>/dev/null)" ]]; then
    fail "$COMFY_DIR already exists and is not an empty Git repository."
  fi

  log "Cloning ComfyUI into $COMFY_DIR"
  git clone --depth 1 "$COMFY_REPO" "$COMFY_DIR"
else
  log "ComfyUI already exists. Skipping clone."
fi

if [[ ! -d "$COMFY_DIR/venv" ]]; then
  log "Creating Python virtual environment"
  "$PYTHON_BIN" -m venv "$COMFY_DIR/venv"
else
  log "Python virtual environment already exists."
fi

PYTHON="$COMFY_DIR/venv/bin/python"
PIP="$COMFY_DIR/venv/bin/pip"

log "Upgrading pip"
"$PYTHON" -m pip install --upgrade pip

log "Installing PyTorch 2.8.0 for CUDA 12.8"
"$PIP" uninstall -y torch torchvision torchaudio >/dev/null 2>&1 || true
"$PIP" install \
  torch==2.8.0 \
  torchvision==0.23.0 \
  torchaudio==2.8.0 \
  --index-url "$TORCH_INDEX_URL"

log "Installing ComfyUI dependencies without replacing PyTorch"
TMP_REQ="$(mktemp)"
grep -vE '^(torch|torchvision|torchaudio)([<>= ].*)?$' \
  "$COMFY_DIR/requirements.txt" > "$TMP_REQ"
"$PIP" install -r "$TMP_REQ"
rm -f "$TMP_REQ"

if [[ -f "$COMFY_DIR/manager_requirements.txt" ]]; then
  log "Installing the built-in ComfyUI Manager"
  "$PIP" install -r "$COMFY_DIR/manager_requirements.txt"
fi

cat > "$WORKSPACE/start-comfyui.sh" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail

COMFY_DIR="${COMFY_DIR:-/workspace/ComfyUI}"
PORT="${PORT:-8188}"

cd "$COMFY_DIR"
exec "$COMFY_DIR/venv/bin/python" main.py \
  --listen 0.0.0.0 \
  --port "$PORT" \
  --enable-manager
EOF

chmod +x "$WORKSPACE/start-comfyui.sh"

log "Verifying PyTorch and GPU access"
"$PYTHON" - <<'PY'
import torch

print("PyTorch:", torch.__version__)
print("CUDA build:", torch.version.cuda)
print("CUDA available:", torch.cuda.is_available())

if torch.cuda.is_available():
    print("GPU:", torch.cuda.get_device_name(0))
else:
    print("WARNING: CUDA is not available.")
PY

log "Installation completed successfully."
printf '\nStart ComfyUI with:\n  %s\n\n' "$WORKSPACE/start-comfyui.sh"
