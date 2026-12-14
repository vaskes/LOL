#!/usr/bin/env python3
"""The pass of the model of the upscale over a folder of pictures, in
batches, on the GPU of the host, without the server of ComfyUI.

The server of ComfyUI makes one picture at a time, and the overhead of the
server (the upload, the queue, the poll, the download) is the most of the
time of a picture of 176x120.  This tool makes the pictures in batches: the
model is the same, the tiles are the same (a picture of 176x120 is one
tile), the clamping is the same, so the pictures are the same.

The tool runs where the model and torch are: the container of ComfyUI on the
kit (the model of the upscale lies in the folder of the models of the
server).  The check of the equality of the two passes:

    python3 tools/graphics/esrgan_batch.py --path=game/graphics/maps_x4/x1 \\
        --model=/opt/comfyui/models/upscale_models/4x-PocketMonsters-Alpha.pth \\
        --output=game/graphics/maps_x4/x4 --batch=16

    python3 tools/graphics/esrgan_batch.py --path=a --model=m --output=b \\
        --compare=the folder of the pictures of the server
"""
import argparse
import os
import sys
import time

import numpy as np
import torch
from PIL import Image


def load_model(path):
    """The model of the upscale: the same loader as the server uses."""
    from spandrel import ModelLoader

    state = torch.load(path, map_location="cpu", weights_only=True)
    if "module.layers.0.residual_group.blocks.0.norm1.weight" in state:
        state = {key[len("module."):]: value for key, value in state.items()}
    model = ModelLoader().load_from_state_dict(state).eval()
    if torch.cuda.is_available():
        model = model.to("cuda")
    return model


def pictures_of(folder):
    out = []
    for base, dirs, names in os.walk(folder):
        dirs.sort()
        for name in sorted(names):
            if name.lower().endswith(".png"):
                out.append(os.path.join(base, name))
    return out


def read_picture(path):
    """The picture as the node of the load of the server reads it: the
    RGBA of the file, in the scale of 0 to 1."""
    with Image.open(path) as image:
        image = image.convert("RGBA")
        array = np.array(image).astype("float32") / 255.0
    return array


def upscale(model, array, device):
    """The pass of the model: the whole picture, the clamping of the
    server, the scale of 0 to 255 without the round."""
    tensor = torch.from_numpy(array).unsqueeze(0).to(device)
    in_img = tensor.movedim(-1, -3).float()
    with torch.no_grad():
        out = model(in_img)
    out = torch.clamp(out, min=0.0, max=1.0)
    out = out.movedim(-3, -1).cpu().numpy()
    return np.clip(out[0] * 255.0, 0, 255).astype(np.uint8)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--path", required=True, help="the folder of the pictures")
    parser.add_argument("--model", required=True, help="the file of the model")
    parser.add_argument("--output", required=True, help="the folder of the results")
    parser.add_argument("--batch", type=int, default=16)
    parser.add_argument("--limit", type=int, default=0)
    parser.add_argument("--skip_existing", action="store_true")
    parser.add_argument("--compare", default="",
                        help="the folder of the pictures of the server")
    args = parser.parse_args()

    if not os.path.isdir(args.path):
        print("there is no such folder: %s" % args.path, file=sys.stderr)
        return 1

    device = "cuda" if torch.cuda.is_available() else "cpu"
    model = load_model(args.model)
    print("the model: %s, the device: %s" % (os.path.basename(args.model), device))

    pictures = pictures_of(args.path)
    if args.limit > 0:
        pictures = pictures[:args.limit]

    todo = []
    for path in pictures:
        relative = os.path.relpath(path, args.path)
        target = os.path.join(args.output, relative)
        if args.skip_existing and os.path.exists(target):
            continue
        todo.append((path, target))

    print("the pictures: %d, the work: %d, the batch: %d"
          % (len(pictures), len(todo), args.batch))

    started = time.time()
    done = 0
    index = 0
    while index < len(todo):
        batch = todo[index:index + args.batch]
        arrays = np.stack([read_picture(path) for path, target in batch])
        with torch.no_grad():
            tensor = torch.from_numpy(arrays).to(device)
            in_img = tensor.movedim(-1, -3).float()
            out = model(in_img)
            out = torch.clamp(out, min=0.0, max=1.0)
            out = out.movedim(-3, -1).cpu().numpy()
        for position, (path, target) in enumerate(batch):
            pixels = np.clip(out[position] * 255.0, 0, 255).astype(np.uint8)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            Image.fromarray(pixels).save(target, compress_level=4)
            done += 1
        index += len(batch)
        if done % 200 < args.batch:
            print("  the pictures: %d of %d (%.1f s)"
                  % (done, len(todo), time.time() - started))

    print("the pictures that are made: %d, the time: %.1f s"
          % (done, time.time() - started))

    if args.compare:
        return compare(args.output, args.compare)
    return 0


def compare(left, right):
    """The check of the equality of the two passes: the number of the
    pixels that differ and the size of the difference."""
    pictures = pictures_of(left)
    same = 0
    different = 0
    worst = 0
    for path in pictures:
        relative = os.path.relpath(path, left)
        other = os.path.join(right, relative)
        if not os.path.exists(other):
            continue
        with Image.open(path) as image:
            a = np.array(image.convert("RGBA")).astype(np.int16)
        with Image.open(other) as image:
            b = np.array(image.convert("RGBA")).astype(np.int16)
        if a.shape != b.shape:
            different += 1
            continue
        delta = np.abs(a - b)
        if delta.max() == 0:
            same += 1
        else:
            different += 1
            worst = max(worst, int(delta.max()))
    print("the check of the two passes: %d pictures are the same, %d differ (the worst difference: %d)"
          % (same, different, worst))
    return 0


if __name__ == "__main__":
    sys.exit(main())
