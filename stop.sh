#!/usr/bin/env bash
set -Eeuo pipefail

if pgrep -f "ComfyUI/main.py" >/dev/null 2>&1; then
  pkill -f "ComfyUI/main.py"
  echo "ComfyUI stopped."
else
  echo "ComfyUI is not running."
fi
