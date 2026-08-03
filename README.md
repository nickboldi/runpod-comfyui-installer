# RunPod ComfyUI Installer

A simple installer for running ComfyUI on RunPod with a persistent Network Volume.

The project installs and configures:

- ComfyUI
- Python virtual environment
- PyTorch 2.8.0 with CUDA 12.8
- Built-in ComfyUI Manager
- HTTP access on port `8188`
- A reusable startup script at `/workspace/start-comfyui.sh`

## Recommended RunPod configuration

### Template

Use:

```text
RunPyTorch 2.8.0
```

### GPU

Recommended options include:

- NVIDIA RTX 4090
- NVIDIA RTX 5090
- NVIDIA RTX A5000
- NVIDIA RTX A6000

### Storage

Container Disk:

```text
30 GB
```

Network Volume mount path:

```text
/workspace
```

### Exposed HTTP ports

```text
8888
8188
```

- `8888` for JupyterLab
- `8188` for ComfyUI

### Exposed TCP port

```text
22
```

## Installation

Clone the repository:

```bash
cd /workspace
git clone https://github.com/nickboldi/runpod-comfyui-installer.git
cd runpod-comfyui-installer
```

Make the scripts executable:

```bash
chmod +x *.sh
```

Run the installer:

```bash
./install.sh
```

The default installation path is:

```text
/workspace/ComfyUI
```

## Start ComfyUI

From the repository:

```bash
./start.sh
```

Or use the generated startup script:

```bash
/workspace/start-comfyui.sh
```

Then open the RunPod HTTP service for port `8188`.

The proxy URL normally follows this format:

```text
https://POD_ID-8188.proxy.runpod.net/
```

## Stop ComfyUI

```bash
./stop.sh
```

## Update ComfyUI

```bash
./update.sh
```

The update script updates ComfyUI, its Python dependencies, and the built-in Manager without replacing the pinned PyTorch installation.

## Check the installation

```bash
./check.sh
```

This displays:

- operating system
- Python version
- PyTorch version
- CUDA version
- detected GPU
- available VRAM
- current ComfyUI Git commit

## Uninstall

```bash
./uninstall.sh
```

The uninstall script removes only:

```text
/workspace/ComfyUI
/workspace/start-comfyui.sh
```

It does not remove other files from your Network Volume.

## Custom installation path

```bash
COMFY_DIR=/workspace/MyComfyUI ./install.sh
```

Use the same variable when starting or updating:

```bash
COMFY_DIR=/workspace/MyComfyUI ./start.sh
```

## Custom port

```bash
PORT=8190 ./start.sh
```

Remember to expose the same HTTP port in the RunPod template.

## Why PyTorch is pinned

Installing the newest unpinned PyTorch package may pull a CUDA build that requires a newer NVIDIA driver than the RunPod host provides.

This installer pins:

```text
PyTorch 2.8.0
Torchvision 0.23.0
Torchaudio 2.8.0
CUDA 12.8 wheels
```

This configuration was tested successfully with an RTX 4090 and the RunPyTorch 2.8.0 template.

## Repository files

```text
install.sh     Install ComfyUI and dependencies
start.sh       Start ComfyUI
stop.sh        Stop ComfyUI
update.sh      Update ComfyUI and Manager
check.sh       Display installation and GPU information
uninstall.sh   Remove the ComfyUI installation
```

## License

MIT
