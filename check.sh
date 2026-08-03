#!/usr/bin/env bash
set -Eeuo pipefail

COMFY_DIR="${COMFY_DIR:-/workspace/ComfyUI}"
PYTHON="$COMFY_DIR/venv/bin/python"

if [[ ! -x "$PYTHON" ]]; then
  echo "ComfyUI installation was not found at $COMFY_DIR" >&2
  exit 1
fi

"$PYTHON" - <<'PY'
import os
import platform
import subprocess
import torch

print("System")
print("------")
print("OS:", platform.platform())
print("Python:", platform.python_version())
print("PyTorch:", torch.__version__)
print("CUDA build:", torch.version.cuda)
print("CUDA available:", torch.cuda.is_available())

if torch.cuda.is_available():
    device = torch.cuda.current_device()
    props = torch.cuda.get_device_properties(device)
    print("GPU:", torch.cuda.get_device_name(device))
    print("VRAM:", f"{props.total_memory / 1024**3:.2f} GB")

print("\nComfyUI")
print("-------")
comfy_dir = os.environ.get("COMFY_DIR", "/workspace/ComfyUI")
try:
    commit = subprocess.check_output(
        ["git", "-C", comfy_dir, "rev-parse", "--short", "HEAD"],
        text=True
    ).strip()
    print("Path:", comfy_dir)
    print("Git commit:", commit)
except Exception:
    print("Path:", comfy_dir)
    print("Git commit: unavailable")
PY
