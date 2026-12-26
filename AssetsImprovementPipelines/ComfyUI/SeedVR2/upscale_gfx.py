#!/usr/bin/env python3
"""The upscale of the graphics of the port with the workflow of ComfyUI.

The tool sends every picture of a folder to the server of ComfyUI with the
workflow of the upscale of SeedVR2, takes the picture back and writes it into
the folder of the output:

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_gfx.py \
        --path=game/graphics/png --upscale_factor=4 \
        --output=AssetsImproved

The factor 4 is the production pass of the port.  The factor 2 is unstable
and gives a bad blurry or unusable result.

The README of the folder (AssetsImprovementPipelines/ComfyUI/SeedVR2/README.md) holds
the whole list of what the pipeline needs: the server of ComfyUI, the
nodes, the models, the licences and the hardware.

The rule of the size: the picture grows by the factor in every direction, the
width of the picture times the factor is the width of the result and the
height of the picture times the factor is the height of the result (the
scene of 320x200 with the factor 2 is 640x400, the monster of 56x96 is
112x192).  The node of the upscaler does not take the width: the field
resolution is the SHORT side of the result (the node keeps the proportion
of the picture) and the field max_resolution is the limit of every side, so
the wrapper asks for the short side times the factor and sets the limit to
the long side times the factor.  That is the mode exact, the default.

The mode --resolution_mode=x is the other rule: the width of the picture
times the factor is the resolution AND the limit, so the picture is fitted
into a box of the width of the picture times the factor.  A picture that is
wider than it is tall grows by the factor (the scene of 320x200 is 640x400),
but a picture that is taller than it is wide (the monster of 56x96) is
squeezed by the limit (64x112, not 112x192): the node renders the picture at
the resolution and then scales both sides down to the limit, so the detail
that the model has made is thrown away.  The wrapper says when the limit
squeezes the picture.

The alpha is kept: the workflow joins the picture with its alpha before the
upscaler (the node JoinImageWithAlpha) and the upscaler gives the alpha back
(the output of the node has the same number of the channels as its input).
The alpha of the model is not the alpha of the picture: the model makes
transparent pixels of its own (a picture that is opaque in the whole comes
back with holes in it), so the alpha of the original is scaled up and put back
(the mode original, the default).  The mode model keeps the alpha that the
server gave, and the mode none leaves the picture without an alpha.

The server is ComfyUI: the tool talks to it over its API (the upload of the
picture, the queue of the workflow, the history of the prompt and the
download of the result).  Only the standard library of Python is used and
the library of the pictures (PIL).
"""
import argparse
import copy
import io
import json
import os
import sys
import time
import urllib.parse
import urllib.request
import uuid

from PIL import Image


HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_WORKFLOW = os.path.join(HERE, "seedvr2_upscale.json")
DEFAULT_SERVER = "http://127.0.0.1:8188"

RESAMPLES = {
    "bilinear": Image.Resampling.BILINEAR,
    "bicubic": Image.Resampling.BICUBIC,
    "lanczos": Image.Resampling.LANCZOS,
    "nearest": Image.Resampling.NEAREST,
}

UPSCALER_CLASS = "SeedVR2VideoUpscaler"
LOAD_IMAGE_CLASS = "LoadImage"
SAVE_IMAGE_CLASS = "SaveImage"


class Comfy:
    """The client of the API of ComfyUI: the upload of a picture, the queue
    of a workflow, the wait for the prompt and the download of the result.
    """

    def __init__(self, server, timeout=120):
        self.server = server.rstrip("/")
        self.timeout = timeout
        self.client_id = str(uuid.uuid4())

    def _request(self, url, data=None, headers=None):
        request = urllib.request.Request(url, data=data, headers=headers or {})
        with urllib.request.urlopen(request, timeout=self.timeout) as response:
            return response.read()

    def upload(self, path, name):
        """The picture goes into the folder of the inputs of the server.  The
        picture is a path of a file or the bytes of a picture.
        """
        if isinstance(path, (bytes, bytearray)):
            data = bytes(path)
        else:
            with open(path, "rb") as handle:
                data = handle.read()
        boundary = "----lolupscale" + uuid.uuid4().hex
        body = bytearray()
        for field, value in (("type", "input"), ("overwrite", "true")):
            body += ("--%s\r\nContent-Disposition: form-data; name=\"%s\"\r\n\r\n%s\r\n"
                     % (boundary, field, value)).encode("utf-8")
        body += ("--%s\r\nContent-Disposition: form-data; name=\"image\"; "
                 "filename=\"%s\"\r\nContent-Type: application/octet-stream\r\n\r\n"
                 % (boundary, name)).encode("utf-8")
        body += data
        body += ("\r\n--%s--\r\n" % boundary).encode("utf-8")
        answer = json.loads(self._request(
            self.server + "/upload/image", data=bytes(body),
            headers={"Content-Type": "multipart/form-data; boundary=" + boundary}
        ).decode("utf-8"))
        if "name" not in answer:
            raise RuntimeError("the server did not take the picture: %s" % answer)
        return answer["name"]

    def queue(self, workflow):
        """The workflow goes into the queue of the server."""
        payload = json.dumps({"prompt": workflow,
                              "client_id": self.client_id}).encode("utf-8")
        answer = json.loads(self._request(
            self.server + "/prompt", data=payload,
            headers={"Content-Type": "application/json"}
        ).decode("utf-8"))
        if "prompt_id" not in answer:
            raise RuntimeError("the server did not take the workflow: %s" % answer)
        return answer["prompt_id"]

    def wait(self, prompt_id, timeout=1800, poll=2.0):
        """The history of the prompt is read until the prompt is done."""
        deadline = time.time() + timeout
        while time.time() < deadline:
            history = json.loads(self._request(
                self.server + "/history/" + prompt_id).decode("utf-8"))
            entry = history.get(prompt_id)
            if entry:
                status = entry.get("status", {})
                if status.get("completed"):
                    return entry
                if status.get("status_str") == "error":
                    raise RuntimeError("the workflow failed: %s"
                                       % json.dumps(status)[:400])
            time.sleep(poll)
        raise RuntimeError("the workflow did not finish in %d seconds" % timeout)

    def fetch(self, filename, subfolder="", kind="output"):
        """The picture of the result comes back from the server."""
        query = urllib.parse.urlencode({"filename": filename,
                                        "subfolder": subfolder,
                                        "type": kind})
        return self._request(self.server + "/view?" + query)


def find_node(workflow, class_type):
    """The node of the workflow of the class: the first one."""
    for node_id, node in workflow.items():
        if node.get("class_type") == class_type:
            return node_id, node
    return None, None


def resolution_of(width, height, factor, mode):
    """The resolution of the workflow and the limit of every side."""
    if mode == "exact":
        return (int(round(min(width, height) * factor)),
                int(round(max(width, height) * factor)))
    value = int(round(width * factor))
    return value, value


def even_of(value):
    """The even number that is not bigger than the value: the node asks for
    the even numbers, so the size of the picture that it makes is even.
    """
    size = int(round(value))
    if size % 2:
        size -= 1
    return size if size >= 2 else 2


def expected_size(width, height, resolution, limit):
    """The size of the picture that the node makes: the short side becomes
    the resolution, the proportion is kept and the limit cuts every side.
    """
    short = float(min(width, height))
    scale = resolution / short
    w = width * scale
    h = height * scale
    longest = max(w, h)
    if limit and longest > limit:
        scale = limit / longest
        w *= scale
        h *= scale
    return even_of(w), even_of(h)


def put_alpha(original, result, mode):
    """The alpha of the picture is kept.  The alpha of the model is not the
    alpha of the picture (the model makes transparent pixels of its own), so
    the alpha of the original is scaled up and put back; the mode model keeps
    the alpha that the server gave.
    """
    if mode == "none":
        return result
    if mode == "model":
        return result if result.mode == "RGBA" else result.convert("RGBA")
    with Image.open(original) as source:
        has_alpha = source.mode in ("RGBA", "LA") or (
            source.mode == "P" and "transparency" in source.info)
        if not has_alpha:
            return result
        alpha = source.convert("RGBA").getchannel("A")
    if alpha.size != result.size:
        alpha = alpha.resize(result.size, Image.LANCZOS)
    out = result.convert("RGBA")
    out.putalpha(alpha)
    return out


def put_palette(original, result, mode):
    """The result is put back into the palette of the original picture.  The
    sprites of the game are 16 colours (the VGA palette of 1994), and the
    model makes thousands of them, so the picture of the model is reduced back
    to the colours of the original: the art stays the art of the game.  The
    alpha of the picture is not touched.
    """
    if mode == "none":
        return result
    with Image.open(original) as source:
        colors = source.convert("RGB").getcolors(maxcolors=256)
        if not colors:
            return result
        palette = source.convert("RGB").quantize(colors=min(256, len(colors)))
    out = result.convert("RGB").quantize(palette=palette,
                                          dither=Image.Dither.NONE).convert("RGBA")
    alpha = result.getchannel("A")
    if alpha.size != out.size:
        alpha = alpha.resize(out.size, Image.LANCZOS)
    out.putalpha(alpha)
    return out


def pictures_of(path):
    """Every picture of the folder, in the order of the names."""
    out = []
    for base, dirs, names in os.walk(path):
        dirs.sort()
        for name in sorted(names):
            if name.lower().endswith(".png"):
                out.append(os.path.join(base, name))
    return out


def suffix_of(factor):
    """The name of the folder of the output: the path and the factor."""
    if float(factor) == int(factor):
        return "_x%d" % int(factor)
    return "_x%s" % ("%g" % factor).replace(".", "_")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--path", required=True,
                        help="the folder of the pictures")
    parser.add_argument("--upscale_factor", type=float, default=2.0,
                        help="the factor of the upscale")
    parser.add_argument("--output", default=None,
                        help="the folder of the output (the default: the path with the suffix of the factor)")
    parser.add_argument("--server", default=DEFAULT_SERVER,
                        help="the server of ComfyUI")
    parser.add_argument("--workflow", default=DEFAULT_WORKFLOW,
                        help="the workflow of the upscale")
    parser.add_argument("--resolution_mode", choices=("exact", "x"), default="exact",
                        help="the rule of the size: exact (the default, the factor in every direction) or x (the width times the factor is the resolution and the limit)")
    parser.add_argument("--alpha", choices=("original", "model", "none"), default="original",
                        help="the alpha of the picture: the alpha of the original that is scaled up (the default), the alpha of the model, or none")
    parser.add_argument("--palette", choices=("none", "original"), default="none",
                        help="the palette of the result: the colours of the original picture (the sprites of the game are 16 colours) or none")
    parser.add_argument("--pre_scale", type=float, default=1.0,
                        help="the factor of the math scale of the picture BEFORE the model sees it (1: no scale; the model works better with a picture that is not too small)")
    parser.add_argument("--pre_resample", choices=tuple(RESAMPLES), default="bilinear",
                        help="the filter of the math scale (the default is the lerp: bilinear)")
    parser.add_argument("--seed", type=int, default=None,
                        help="the seed of the workflow")
    parser.add_argument("--limit", type=int, default=0,
                        help="the number of the pictures (0: all of them)")
    parser.add_argument("--timeout", type=int, default=1800,
                        help="the seconds of one picture")
    parser.add_argument("--skip_existing", action="store_true",
                        help="the pictures that are in the output are not made again")
    parser.add_argument("--dry_run", action="store_true",
                        help="the plan is printed and nothing goes to the server")
    args = parser.parse_args()

    if not os.path.isdir(args.path):
        print("there is no such folder: %s" % args.path, file=sys.stderr)
        return 1
    if not os.path.isfile(args.workflow):
        print("there is no such workflow: %s" % args.workflow, file=sys.stderr)
        return 1

    output = args.output or (args.path.rstrip("/") + suffix_of(args.upscale_factor))
    pictures = pictures_of(args.path)
    if args.limit > 0:
        pictures = pictures[:args.limit]

    with open(args.workflow, "r", encoding="utf-8") as handle:
        template = json.load(handle)
    upscaler_id, upscaler = find_node(template, UPSCALER_CLASS)
    if upscaler is None:
        print("the workflow has no node of the class %s" % UPSCALER_CLASS,
              file=sys.stderr)
        return 1
    if find_node(template, LOAD_IMAGE_CLASS)[1] is None:
        print("the workflow has no node of the class %s" % LOAD_IMAGE_CLASS,
              file=sys.stderr)
        return 1
    saver_id, saver = find_node(template, SAVE_IMAGE_CLASS)

    print("the pictures: %d, the factor: %g, the mode: %s"
          % (len(pictures), args.upscale_factor, args.resolution_mode))
    print("the folder of the output: %s" % output)

    client = None if args.dry_run else Comfy(args.server)
    done = 0
    problems = 0
    started = time.time()
    for index, path in enumerate(pictures):
        relative = os.path.relpath(path, args.path)
        target = os.path.join(output, relative)
        with Image.open(path) as image:
            width, height = image.size
            payload = path
            if args.pre_scale != 1.0:
                # the picture is scaled by the math before the model sees it:
                # the size of the model is the size of the picture that goes
                # to it, so the model works with a picture that is not too
                # small (the sprites of the game are very small)
                new_width = max(2, int(round(width * args.pre_scale)))
                new_height = max(2, int(round(height * args.pre_scale)))
                scaled = image.convert("RGBA").resize(
                    (new_width, new_height), RESAMPLES[args.pre_resample])
                buffer = io.BytesIO()
                scaled.save(buffer, format="PNG")
                payload = buffer.getvalue()
                width, height = scaled.size
        resolution, limit = resolution_of(width, height, args.upscale_factor,
                                           args.resolution_mode)
        wanted = expected_size(width, height, resolution, limit)
        squeezed = (wanted[0] != int(round(width * args.upscale_factor))
                    or wanted[1] != int(round(height * args.upscale_factor)))
        if args.dry_run:
            print("  %s: %dx%d -> %dx%d (the resolution %d, the limit %d)"
                  % (relative, width, height, wanted[0], wanted[1],
                     resolution, limit))
            if args.pre_scale != 1.0:
                print("      the math scale x%g (%s) before the model"
                      % (args.pre_scale, args.pre_resample))
            if squeezed:
                print("      the limit of the node squeezes the picture: %dx%d "
                      "instead of %dx%d (the mode %s)"
                      % (wanted[0], wanted[1],
                         int(round(width * args.upscale_factor)),
                         int(round(height * args.upscale_factor)),
                         args.resolution_mode))
            continue
        if args.skip_existing and os.path.exists(target):
            continue
        folder = os.path.dirname(target)
        if folder:
            os.makedirs(folder, exist_ok=True)
        try:
            name = "u%06d_%s" % (index, os.path.basename(path))
            uploaded = client.upload(payload, name)
            workflow = copy.deepcopy(template)
            # the nodes of the copy of the workflow are the ones that are
            # changed: the template of the workflow stays as it is
            inputs = find_node(workflow, UPSCALER_CLASS)[1].setdefault("inputs", {})
            inputs["resolution"] = resolution
            inputs["max_resolution"] = limit
            if args.seed is not None:
                inputs["seed"] = args.seed
            loader = find_node(workflow, LOAD_IMAGE_CLASS)[1]
            loader.setdefault("inputs", {})["image"] = uploaded
            saver_node = find_node(workflow, SAVE_IMAGE_CLASS)[1]
            if saver_node is not None:
                saver_node.setdefault("inputs", {})["filename_prefix"] = "lol_upscale"
            prompt_id = client.queue(workflow)
            entry = client.wait(prompt_id, args.timeout)
            images = entry.get("outputs", {}).get(saver_id, {}).get("images", [])
            if not images:
                raise RuntimeError("the server gave no picture")
            info = images[0]
            data = client.fetch(info.get("filename", ""),
                                 info.get("subfolder", ""),
                                 info.get("type", "output"))
            result = Image.open(io.BytesIO(data))
            result.load()
            result = put_alpha(path, result, args.alpha)
            result = put_palette(path, result, args.palette)
            result.save(target)
            done += 1
            print("  %s: %dx%d -> %dx%d %s"
                  % (relative, width, height, result.size[0], result.size[1],
                     result.mode))
            if squeezed:
                print("      the limit of the node squeezed the picture: %dx%d "
                      "instead of %dx%d (the mode %s)"
                      % (result.size[0], result.size[1],
                         int(round(width * args.upscale_factor)),
                         int(round(height * args.upscale_factor)),
                         args.resolution_mode))
        except Exception as error:
            problems += 1
            print("  %s: ERROR %s" % (relative, error), file=sys.stderr)

    print("the pictures that are made: %d, the problems: %d, the time: %ds"
          % (done, problems, int(time.time() - started)))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
