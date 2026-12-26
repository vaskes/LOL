#!/usr/bin/env python3
"""The pass of the SeedVR2 over a group of the pack as a SEQUENCE of the
frames of every member (the workflow of the operator).

The workflow of the operator takes the frames of a member as a sequence
(the node of the video helper suite reads the folder of the frames), the
temporal overlap of 3 frames joins the parts of the sequence, and the model
gives the sequence back.  The tool stages the frames of the member in the
folder of the inputs of the server, asks the server, takes the frames of the
result back and writes them into the folder of the output:

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_sequence.py \
        --path=game/graphics/png/WSA \
        --workflow=AssetsImprovementPipelines/ComfyUI/SeedVR2/seedvr2_4k_sequence.json \
        --output=AssetsImproved/WSA \
        --factor=4 --server=http://127.0.0.1:8188 --skip_existing

The rule of the size is the same as the rule of the pass of the single
pictures: the short side of the result is the resolution of the node and the
limit of every side is the long side, so the picture grows by the factor in
every direction (the scene of 320x200 with the factor 4 is 1280x800).

The alpha is the alpha of the original: the model makes transparent pixels of
its own, so the alpha of the original is scaled up and put back (the mode
original, the default).  The palette of the result is the palette of the model
(the mode none, the default).
"""
import argparse
import copy
import io
import json
import os
import re
import shutil
import sys
import time
import urllib.parse
import urllib.request
import uuid

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_WORKFLOW = os.path.join(HERE, "seedvr2_4k_sequence.json")
DEFAULT_SERVER = "http://127.0.0.1:8188"

UPSCALER_CLASS = "SeedVR2VideoUpscaler"
BUDGET = 16000000
DIT_CLASS = "SeedVR2LoadDiTModel"
VAE_CLASS = "SeedVR2LoadVAEModel"
LOAD_PATH_CLASS = "VHS_LoadImagesPath"
SAVE_IMAGE_CLASS = "SaveImage"


class Comfy:
    """The client of the API of ComfyUI: the queue of the workflow, the wait
    for the prompt and the download of the result.
    """

    def __init__(self, server, timeout=120):
        self.server = server.rstrip("/")
        self.timeout = timeout
        self.client_id = str(uuid.uuid4())

    def _request(self, url, data=None, headers=None):
        request = urllib.request.Request(url, data=data, headers=headers or {})
        with urllib.request.urlopen(request, timeout=self.timeout) as response:
            return response.read()

    def queue(self, workflow):
        payload = json.dumps({"prompt": workflow,
                              "client_id": self.client_id}).encode("utf-8")
        answer = json.loads(self._request(
            self.server + "/prompt", data=payload,
            headers={"Content-Type": "application/json"}
        ).decode("utf-8"))
        if "prompt_id" not in answer:
            raise RuntimeError("the server did not take the workflow: %s" % answer)
        return answer["prompt_id"]

    def wait(self, prompt_id, timeout=7200, poll=2.0):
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
                    message = ""
                    for item in status.get("messages", []):
                        if item[0] == "execution_error":
                            message = "%s | %s" % (item[1].get("exception_message"),
                                                 item[1].get("exception_type"))
                    raise RuntimeError("the workflow failed: %s" % message[:600])
            time.sleep(poll)
        raise RuntimeError("the workflow did not finish in %d seconds" % timeout)

    def fetch(self, filename, subfolder="", kind="output"):
        query = urllib.parse.urlencode({"filename": filename,
                                        "subfolder": subfolder,
                                        "type": kind})
        return self._request(self.server + "/view?" + query)


def find_node(workflow, class_type):
    for node_id, node in workflow.items():
        if node.get("class_type") == class_type:
            return node_id, node
    return None, None


def even_of(value):
    """The even number that is not bigger than the value: the node asks for
    the even numbers, so the size of the picture that it makes is even.
    """
    size = int(round(value))
    if size % 2:
        size -= 1
    return size if size >= 2 else 2


def resolution_of(width, height, factor):
    """The resolution of the node and the limit of every side: the factor in
    every direction.
    """
    return (even_of(min(width, height) * factor),
            even_of(max(width, height) * factor))


def put_alpha(original, result, mode, resample="nearest"):
    """The alpha of the picture is kept: the alpha of the original is scaled
    up and put back.  The mode model keeps the alpha that the server gave.
    The filter of the scale is the nearest neighbour (the default): the alpha
    of the pack is binary, so the alpha of the result is binary too and the
    silhouette of the sprite is the same one.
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
        filter_of = (Image.Resampling.NEAREST if resample == "nearest"
                     else Image.Resampling.LANCZOS)
        alpha = alpha.resize(result.size, filter_of)
    out = result.convert("RGBA")
    out.putalpha(alpha)
    return out


def members_of(path):
    """Every member of the group with its frames (in the order of the names)."""
    out = []
    for name in sorted(os.listdir(path)):
        folder = os.path.join(path, name)
        if not os.path.isdir(folder):
            continue
        frames = []
        for base, dirs, names in os.walk(folder):
            dirs.sort()
            for item in sorted(names):
                if item.lower().endswith(".png"):
                    frames.append(os.path.relpath(os.path.join(base, item), folder))
        if frames:
            out.append((name, frames))
    return out


def safe_name(name):
    """The name of the member as the name of a folder: the names of the pack
    have the spaces and the apostrophes.
    """
    return re.sub(r"[^A-Za-z0-9_.-]", "_", name)


def padded_size(width, height):
    """The size of the canvas of the model: every side is a multiple of 8
    (the latent of the VAE of the model is 8 times smaller, so the size of
    the picture that is not a multiple of 8 breaks the decode).  The picture is
    put in the left upper corner of the canvas, the rest of it is transparent,
    and the result is cut back to the size of the picture.
    """
    return (max(8, ((width + 7) // 8) * 8), max(8, ((height + 7) // 8) * 8))


def stage_frames(folder, frames, stage_dir, total, canvas):
    """The frames of the member go into the folder of the inputs of the
    server: every frame is RGBA (the node of the sequence needs one shape of
    the pictures), the order of the names is the order of the frames.  The
    sequence is padded to the number of the whole chunks: the last frame is
    repeated (the pictures that are extra are thrown away after the pass).
    """
    shutil.rmtree(stage_dir, ignore_errors=True)
    os.makedirs(stage_dir, exist_ok=True)
    for index in range(total):
        relative = frames[min(index, len(frames) - 1)]
        with Image.open(os.path.join(folder, relative)) as image:
            picture = image.convert("RGBA")
            if picture.size != canvas:
                sheet = Image.new("RGBA", canvas, (0, 0, 0, 0))
                sheet.paste(picture, (0, 0))
                picture = sheet
            picture.save(os.path.join(stage_dir, "f%05d.png" % index))
    return stage_dir


def batch_of(width, height, factor, wanted):
    """The size of the batch of the model: the memory of the card is the
    limit, so the number of the frames of the chunk depends on the size of
    the picture of the result.  The budget is the number of the pixels of the
    chunk (the node wants the sizes of the form 4n+1: 1, 5, 9, 13...).
    """
    if wanted:
        return wanted
    pixels = width * factor * height * factor
    batch = 33
    while batch > 1 and batch * pixels > BUDGET:
        batch -= 4
    return batch


def chunk_of(frames, rule, overlap):
    """The chunk of the model and the length of the staged sequence.

    The node of the alpha wants the chunk of the size of the form 4n+1 (the
    frames of the temporal window of the model: 1, 5, 9, 13...), so the chunk
    is the smallest number of that form that is not less than the number of
    the frames (and not more than the rule of the memory of the card), and the
    staged sequence is padded to the whole number of the chunks: every chunk
    of the sequence has the same number of the frames.
    """
    batch = rule
    if frames < rule:
        batch = 1
        while batch < frames:
            batch += 4
    step = batch - overlap if batch > overlap else 1
    total = batch
    while total < frames:
        total += step
    return batch, total, step


def number_of(name):
    """The number of the file of the result: prefix_00001.png."""
    found = re.findall(r"(\d+)\.png$", name)
    return int(found[-1]) if found else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--path", required=True,
                        help="the folder of the group of the pack")
    parser.add_argument("--output", required=True,
                        help="the folder of the results")
    parser.add_argument("--workflow", default=DEFAULT_WORKFLOW,
                        help="the file of the workflow (the API format)")
    parser.add_argument("--factor", type=float, default=4.0,
                        help="the factor of the upscale")
    parser.add_argument("--server", default=DEFAULT_SERVER,
                        help="the server of ComfyUI")
    parser.add_argument("--model", default="seedvr2_7b_fp16.safetensors",
                        help="the file of the model of the DiT")
    parser.add_argument("--stage", default="/opt/comfyui/input/seq",
                        help="the folder of the staging on the host (it is "
                             "the folder of the inputs of the server)")
    parser.add_argument("--stage_in_server", default="/app/ComfyUI/input/seq",
                        help="the same folder as the server sees it")
    parser.add_argument("--alpha", choices=("original", "model", "none"),
                        default="original",
                        help="the alpha of the picture: the alpha of the "
                             "original that is scaled up (the default), the "
                             "alpha of the model, or none")
    parser.add_argument("--only", default="",
                        help="the name of the one member (the default: all)")
    parser.add_argument("--limit_members", type=int, default=0,
                        help="the number of the members (0: all of them)")
    parser.add_argument("--model_alpha", action="store_true",
                        help="the model takes the four channels (the alpha is "
                             "glued back to the RGB by the node of the workflow "
                             "of the operator; the node breaks on the sequences "
                             "of more than one chunk, so the default is off)")
    parser.add_argument("--alpha_resample", choices=("nearest", "lanczos"),
                        default="nearest",
                        help="the filter of the scale of the alpha of the "
                             "original (the default: the nearest neighbour, the "
                             "alpha of the pack is binary)")
    parser.add_argument("--batch_size", type=int, default=0,
                        help="the size of the batch of the model (0: the rule "
                             "of the memory of the card)")
    parser.add_argument("--uniform_batch_size", action="store_true",
                        help="the last chunk of the sequence is padded to the "
                             "size of the batch (the node of the alpha does "
                             "not know the padding, so the default is off)")
    parser.add_argument("--timeout", type=int, default=7200,
                        help="the seconds of one member")
    parser.add_argument("--skip_existing", action="store_true",
                        help="the members that are in the output are not made again")
    parser.add_argument("--dry_run", action="store_true",
                        help="the plan is printed and nothing goes to the server")
    args = parser.parse_args()

    if not os.path.isdir(args.path):
        print("there is no such folder: %s" % args.path, file=sys.stderr)
        return 1
    with open(args.workflow, "r", encoding="utf-8") as handle:
        template = json.load(handle)

    for class_type in (UPSCALER_CLASS, DIT_CLASS, VAE_CLASS,
                       LOAD_PATH_CLASS, SAVE_IMAGE_CLASS):
        if find_node(template, class_type)[1] is None:
            print("the workflow has no node of the class %s" % class_type,
                  file=sys.stderr)
            return 1

    members = members_of(args.path)
    if args.only:
        members = [item for item in members if item[0] == args.only]
    if args.limit_members > 0:
        members = members[:args.limit_members]
    frames_total = sum(len(frames) for _, frames in members)
    print("the members: %d, the frames: %d, the factor: %g"
          % (len(members), frames_total, args.factor))
    print("the folder of the output: %s" % args.output)

    client = None if args.dry_run else Comfy(args.server)
    done = 0
    problems = 0
    frames_done = 0
    started = time.time()
    for name, frames in members:
        folder = os.path.join(args.path, name)
        if args.skip_existing and all(
                os.path.exists(os.path.join(args.output, name, relative))
                for relative in frames):
            continue
        with Image.open(os.path.join(folder, frames[0])) as image:
            width, height = image.size
        canvas = padded_size(width, height)
        resolution, limit = resolution_of(canvas[0], canvas[1], args.factor)
        if args.dry_run:
            print("  %s: %d frames, %dx%d -> %dx%d (the resolution %d, the limit %d)"
                  % (name, len(frames), width, height,
                     int(round(width * args.factor)), int(round(height * args.factor)),
                     resolution, limit))
            continue

        key = safe_name(name)
        stage_dir = os.path.join(args.stage, key)
        try:
            workflow = copy.deepcopy(template)
            inputs = find_node(workflow, UPSCALER_CLASS)[1].setdefault("inputs", {})
            inputs["resolution"] = resolution
            inputs["max_resolution"] = limit
            # the padding of the last chunk to the size of the batch breaks the
            # node of the alpha (the sizes of the tensors do not match: the
            # real number of the frames and the padded one)
            inputs["uniform_batch_size"] = bool(args.uniform_batch_size)
            overlap = int(inputs.get("temporal_overlap", 3))
            dit = find_node(workflow, DIT_CLASS)[1].setdefault("inputs", {})
            dit["model"] = args.model
            loader_id, loader = find_node(workflow, LOAD_PATH_CLASS)
            loader = loader.setdefault("inputs", {})
            loader["directory"] = os.path.join(args.stage_in_server, key)
            if not args.model_alpha:
                # the model takes three channels (the RGB): the node of the alpha
                # of the pack of the node does not know the overlap of the
                # chunks (it mixes the real number of the frames and the padded
                # one), and the alpha of the result is the alpha of the original
                # anyway (the runner puts it back)
                upscaler_id, upscaler = find_node(workflow, UPSCALER_CLASS)
                upscaler.setdefault("inputs", {})["image"] = [loader_id, 0]
            loader["image_load_cap"] = 0
            loader["skip_first_images"] = 0
            loader["select_every_nth"] = 1
            saver_id, saver = find_node(workflow, SAVE_IMAGE_CLASS)
            saver.setdefault("inputs", {})["filename_prefix"] = "seq/%s" % key

            # the memory of the card is the limit: when the batch does not fit,
            # the member is asked again with a batch that is smaller
            rule = batch_of(width, height, args.factor, args.batch_size)
            batch, total, step = chunk_of(len(frames), rule, overlap)
            images = []
            while True:
                stage_frames(folder, frames, stage_dir, total, canvas)
                inputs["batch_size"] = batch
                inputs["temporal_overlap"] = overlap if batch > overlap else 0
                prompt_id = client.queue(workflow)
                try:
                    entry = client.wait(prompt_id, args.timeout)
                except Exception as error:
                    if "out of memory" in str(error).lower() and batch > 5:
                        batch = max(5, batch - 4)
                        batch, total, step = chunk_of(len(frames), batch, overlap)
                        print("  %s: not enough memory, the batch is %d now"
                              % (name, batch), flush=True)
                        continue
                    raise
                images = entry.get("outputs", {}).get(saver_id, {}).get("images", [])
                break
            if not images:
                raise RuntimeError("the server gave no picture")
            images.sort(key=lambda item: number_of(item.get("filename", "")))
            if len(images) != total:
                print("  %s: WARNING the server gave %d frames, the sequence is %d"
                      % (name, len(images), total), file=sys.stderr)
            for index, info in enumerate(images):
                if index >= len(frames):
                    break
                data = client.fetch(info.get("filename", ""),
                                    info.get("subfolder", ""),
                                    info.get("type", "output"))
                result = Image.open(io.BytesIO(data))
                result.load()
                wanted = (int(round(width * args.factor)),
                          int(round(height * args.factor)))
                if result.size != wanted:
                    # the canvas of the model is cut back to the size of the
                    # picture of the member
                    result = result.crop((0, 0, wanted[0], wanted[1]))
                result = put_alpha(os.path.join(folder, frames[index]), result,
                                   args.alpha, args.alpha_resample)
                target = os.path.join(args.output, name, frames[index])
                os.makedirs(os.path.dirname(target), exist_ok=True)
                result.save(target)
            frames_done += len(frames)
            done += 1
            elapsed = time.time() - started
            left = (frames_total - frames_done) / max(frames_done / max(elapsed, 1), 1e-6)
            print("  %s: %d frames, %dx%d -> %dx%d, %.1f s a frame, the left: %.1f h"
                  % (name, len(frames), width, height,
                     int(round(width * args.factor)), int(round(height * args.factor)),
                     elapsed / max(frames_done, 1), left / 3600.0), flush=True)
        except Exception as error:
            problems += 1
            print("  %s: ERROR %s" % (name, error), file=sys.stderr, flush=True)
        finally:
            shutil.rmtree(stage_dir, ignore_errors=True)

    print("the members that are made: %d, the frames: %d, the problems: %d, "
          "the time: %ds" % (done, frames_done, problems, int(time.time() - started)))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
