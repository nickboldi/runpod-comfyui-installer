#!/usr/bin/env bash
set -Eeuo pipefail

WORKSPACE="${WORKSPACE:-/workspace}"
COMFY_DIR="${COMFY_DIR:-$WORKSPACE/ComfyUI}"

echo "This will permanently remove:"
echo "  $COMFY_DIR"
echo "  $WORKSPACE/start-comfyui.sh"
echo
read -r -p "Type DELETE to continue: " confirmation

if [[ "$confirmation" != "DELETE" ]]; then
  echo "Uninstall cancelled."
  exit 0
fi

rm -rf "$COMFY_DIR"
rm -f "$WORKSPACE/start-comfyui.sh"

echo "ComfyUI was removed."
