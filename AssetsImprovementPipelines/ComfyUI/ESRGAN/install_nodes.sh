#!/bin/bash
# The install of the nodes of the pipeline on the host of the kit.
#
# The folder of the custom nodes of ComfyUI is /opt/comfyui/custom_nodes on
# the host (it is mounted into the container as /app/ComfyUI/custom_nodes).
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
mkdir -p /opt/comfyui/custom_nodes/lol_esrgan_alpha
cp "$HERE/custom_nodes/lol_esrgan_alpha/__init__.py" /opt/comfyui/custom_nodes/lol_esrgan_alpha/
cp "$HERE/custom_nodes/lol_esrgan_alpha/nodes.py" /opt/comfyui/custom_nodes/lol_esrgan_alpha/
echo "the nodes are in /opt/comfyui/custom_nodes/lol_esrgan_alpha"
docker restart comfyui80
echo "the container of ComfyUI is restarted"
