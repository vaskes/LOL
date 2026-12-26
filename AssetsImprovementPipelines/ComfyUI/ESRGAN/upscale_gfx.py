#!/usr/bin/env python3
"""The direct pass of an ESRGAN model of the pixel art over a folder of the
pack of the PNGs.

The models of the pixel art (the class of the tasks of the pixel art, against
the diffusion that paints the sense of the picture again):

* **4x-PixelPerfectV4** (Mutin Choler) -- the sprite standard, the model of
  the HD restatement of the sprites of Golden Axe; the group CPS and the
  group WSA;
* **4x-PocketMonsters-Alpha** (Joey) -- the model with the alpha in the box:
  the RGBA goes through in one pass; the group SHP, where the alpha matters.

The wrapper talks to the server of ComfyUI over its API with the standard
library of Python (urllib), so the only library it needs is the one of the
pictures.

    python3 AssetsImprovementPipelines/ComfyUI/ESRGAN/upscale_gfx.py \
        --path=game/graphics/png/CPS \
        --model=4x-PixelPerfectV4.pth \
        --workflow=AssetsImprovementPipelines/ComfyUI/ESRGAN/esrgan_pp4.json \
        --output=AssetsImproved/CPS \
        --server=http://127.0.0.1:8188 --skip_existing

The models lie in the folder of the models of the server:
/opt/comfyui/models/upscale_models on the host of the kit (the folder is
mounted into the container of ComfyUI as /app/ComfyUI/models/upscale_models).

The nodes that carry the alpha in one pass ("Load Image (RGBA)" and "Upscale
Image (using Model, RGBA in one pass)") are in the package of the tree of the
kit: /opt/comfyui/custom_nodes/lol_esrgan_alpha.
"""
import argparse
import json
import os
import sys
import time
import urllib.parse
import urllib.request
import uuid

LOAD_NODE = "LoadImage"
LOAD_RGBA_NODE = "LoadImageRGBA"
MODEL_NODE = "UpscaleModelLoader"
UPSCALE_NODE = "ImageUpscaleWithModel"
UPSCALE_RGBA_NODE = "UpscaleImageWithAlphaModel"
SAVE_NODE = "SaveImage"


class Comfy:
    """The client of the API of ComfyUI: the upload of a picture, the queue
    of a workflow, the wait for the prompt and the download of the result.
    """

    def __init__(self, server, timeout=300):
        self.server = server.rstrip("/")
        self.timeout = timeout
        self.client_id = str(uuid.uuid4())

    def _request(self, url, data=None, headers=None):
        request = urllib.request.Request(url, data=data, headers=headers or {})
        with urllib.request.urlopen(request, timeout=self.timeout) as response:
            return response.read()

    def upload(self, path, name):
        """The picture goes into the folder of the inputs of the server."""
        with open(path, "rb") as handle:
            data = handle.read()
        boundary = "----lolesrgan" + uuid.uuid4().hex
        body = bytearray()
        for field, value in (("type", "input"), ("overwrite", "true")):
            body += ('--%s\r\nContent-Disposition: form-data; name="%s"\r\n\r\n%s\r\n'
                     % (boundary, field, value)).encode("utf-8")
        body += ('--%s\r\nContent-Disposition: form-data; name="image"; '
                 'filename="%s"\r\nContent-Type: application/octet-stream\r\n\r\n'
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
        payload = json.dumps({"prompt": workflow,
                              "client_id": self.client_id}).encode("utf-8")
        answer = json.loads(self._request(
            self.server + "/prompt", data=payload,
            headers={"Content-Type": "application/json"}).decode("utf-8"))
        return answer["prompt_id"]

    def wait(self, prompt_id, timeout=600):
        """The wait for the prompt: the answer is the picture of the result."""
        started = time.time()
        while time.time() - started < timeout:
            history = json.loads(self._request(
                self.server + "/history/" + prompt_id).decode("utf-8"))
            if prompt_id in history:
                entry = history[prompt_id]
                status = entry.get("status", {})
                if status.get("status_str") == "error":
                    message = ""
                    for item in status.get("messages", []):
                        if item[0] == "execution_error":
                            message = str(item[1].get("exception_message"))
                    raise RuntimeError("the server: " + message)
                for node in entry.get("outputs", {}).values():
                    for image in node.get("images", []):
                        return image
                raise RuntimeError("the server gave no picture")
            time.sleep(0.15)
        raise RuntimeError("the server did not answer in %d s" % timeout)

    def download(self, image):
        query = ("filename=%s&subfolder=%s&type=%s"
                 % (urllib.parse.quote(image.get("filename", "")),
                    urllib.parse.quote(image.get("subfolder", "")),
                    urllib.parse.quote(image.get("type", "output"))))
        return self._request(self.server + "/view?" + query)


def nodes_of(workflow, class_type):
    return [key for key, node in workflow.items() if node.get("class_type") == class_type]


def picture_of(folder):
    """Every picture of the tree of the pack."""
    out = []
    for base, dirs, names in os.walk(folder):
        dirs.sort()
        for name in sorted(names):
            if name.lower().endswith(".png"):
                out.append(os.path.join(base, name))
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--path", required=True,
                        help="the folder of the source pictures")
    parser.add_argument("--model", required=True,
                        help="the file of the model in the folder of the models")
    parser.add_argument("--workflow", required=True,
                        help="the file of the workflow (the API format)")
    parser.add_argument("--output", required=True,
                        help="the folder of the results")
    parser.add_argument("--server", default="http://127.0.0.1:8188")
    parser.add_argument("--limit", type=int, default=0)
    parser.add_argument("--skip_existing", action="store_true")
    parser.add_argument("--prefix", default="esrgan",
                        help="the name of the folder of the inputs of the server")
    args = parser.parse_args()

    if not os.path.isdir(args.path):
        print("there is no such folder: %s" % args.path, file=sys.stderr)
        return 1
    with open(args.workflow, "r", encoding="utf-8") as handle:
        template = json.load(handle)

    model_node = nodes_of(template, MODEL_NODE)
    if len(model_node) != 1:
        print("the workflow has no node of the class %s" % MODEL_NODE, file=sys.stderr)
        return 1
    loader = nodes_of(template, LOAD_NODE) + nodes_of(template, LOAD_RGBA_NODE)
    if len(loader) != 1:
        print("the workflow has no node of the class of the load of a picture",
              file=sys.stderr)
        return 1
    upscaler = nodes_of(template, UPSCALE_NODE) + nodes_of(template, UPSCALE_RGBA_NODE)
    if len(upscaler) != 1:
        print("the workflow has no node of the class of the upscale",
              file=sys.stderr)
        return 1
    saver = nodes_of(template, SAVE_NODE)
    if len(saver) != 1:
        print("the workflow has no node of the class %s" % SAVE_NODE, file=sys.stderr)
        return 1

    pictures = picture_of(args.path)
    if args.limit > 0:
        pictures = pictures[:args.limit]

    print("the pictures: %d, the model: %s, the workflow: %s"
          % (len(pictures), args.model, os.path.basename(args.workflow)))
    print("the folder of the output: %s" % args.output)

    client = Comfy(args.server)
    done = 0
    problems = 0
    started = time.time()
    for index, path in enumerate(pictures):
        relative = os.path.relpath(path, args.path)
        target = os.path.join(args.output, relative)
        if args.skip_existing and os.path.exists(target):
            continue
        os.makedirs(os.path.dirname(target), exist_ok=True)
        name = "%s/%s" % (args.prefix, relative.replace(os.sep, "/"))
        try:
            uploaded = client.upload(path, os.path.basename(name))
        except Exception as exc:
            print("  the upload of %s failed: %s" % (relative, exc), file=sys.stderr)
            problems += 1
            continue

        workflow = json.loads(json.dumps(template))
        workflow[model_node[0]]["inputs"]["model_name"] = args.model
        workflow[loader[0]]["inputs"][list(workflow[loader[0]]["inputs"].keys())[0]] = uploaded
        workflow[saver[0]]["inputs"]["filename_prefix"] = name[:-4]

        try:
            prompt_id = client.queue(workflow)
            image = client.wait(prompt_id)
            data = client.download(image)
            with open(target, "wb") as handle:
                handle.write(data)
            done += 1
        except Exception as exc:
            print("  %s failed: %s" % (relative, exc), file=sys.stderr)
            problems += 1
            continue

        if (index + 1) % 50 == 0:
            elapsed = time.time() - started
            rate = done / elapsed if elapsed > 0 else 0
            left = (len(pictures) - index - 1) / rate if rate > 0 else 0
            print("  %d of %d, %.2f s a picture, the left: %.0f min"
                  % (index + 1, len(pictures), elapsed / max(done, 1), left / 60.0),
                  flush=True)

    elapsed = time.time() - started
    print("the pictures that are made: %d, the problems: %d, the time: %ds"
          % (done, problems, int(elapsed)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
