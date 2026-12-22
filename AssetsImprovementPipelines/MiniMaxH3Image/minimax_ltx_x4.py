#!/usr/bin/env python3
"""Build the first-frame MiniMax H3 Image pack for the LTX propagation stage.

The tool walks the factor-4 pack produced by SeedVR2 (``AssetsImproved``), takes
the first frame (``frame_000.png``) of every CPS sequence and every WSA sequence,
runs each frame through the MiniMax H3 Image API workflow, and writes the edited
pictures into ``minimax_ltx_x4`` with exactly the same relative directory layout
as the source pack.  Only the first frames are baked here; the remaining frames
of the WSA sequences are left to the later waves.

CPS is included in full because the new animations are composited over those
screens; CPS and WSA belong to one unified upscale/edit pipeline, not two
separate preparation paths.  The source pack is never modified and no picture
is committed to git: the output pack stays beside the port's asset directories.

Typical run from the root of the port:

    python3 AssetsImprovementPipelines/MiniMaxH3Image/minimax_ltx_x4.py \\
        --source AssetsImproved --out minimax_ltx_x4 \\
        --server http://127.0.0.1:8188 \\
        --comfy-input-dir /opt/comfyui/input \\
        --comfy-output-dir /opt/comfyui/output80

Use ``--dry-run`` to validate the workflow and print the plan without writing or
contacting ComfyUI.  A valid existing output is skipped on resume; ``--force``
rebakes it; ``--limit N`` is for a small smoke run.  The state file records the
source and output sha256 for every finished frame and lives at
``<out>/minimax_ltx_state.tsv`` by default.
"""

from __future__ import annotations

import argparse
import copy
import datetime
import hashlib
import json
import os
import re
import struct
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from dataclasses import dataclass
from typing import Any, Dict, Iterable, List, Optional, Sequence, Tuple

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_WORKFLOW = os.path.join(HERE, "minimax_h3_i2i_api.json")
DEFAULT_SERVER = "http://127.0.0.1:8188"
DEFAULT_SOURCE = "AssetsImproved"
DEFAULT_OUTPUT = "minimax_ltx_x4"
DEFAULT_COMFY_INPUT_DIR = os.environ.get("COMFY_INPUT_DIR", "/opt/comfyui/input")
DEFAULT_COMFY_OUTPUT_DIR = os.environ.get("COMFY_OUTPUT_DIR", "/opt/comfyui/output80")

KINDS = ("CPS", "WSA")
FRAME_RE = re.compile(r"^frame_\d+[.]png$")
FIRST_FRAME = "frame_000.png"
STATE_NAME = "minimax_ltx_state.tsv"
STATE_HEADER = ["png", "sha256_source", "sha256_output", "width", "height",
                "colour_type", "time"]
PNG_MAGIC = b"\x89PNG\r\n\x1a\n"

EXPECTED_SEED = 6912467726990
UNET_MODEL = "minimax_i2i/minimax_h3_image_pruned_int8_convrot.safetensors"
CLIP_TEXT_MODEL = "minimax_i2i/qwen3vl_32b_minimax_h3_int8_convrot.safetensors"
CLIP_ENHANCER_MODEL = "minimax_i2i/qwen3.5_9b_w4a8_gptq.safetensors"
VAE_MODEL = "minimax_i2i/minimax_h3_image_vae_fp16.safetensors"
USER_PROMPT = ("Enhance the quality of <Picture 1> into a clean, sharp, "
               "high-detail version of this single frame, removing blur and "
               "compression noise. Keep the style, composition, colors, "
               "lighting and all objects exactly as in <Picture 1>; do not "
               "add, remove or rearrange anything.")
EXPECTED_NODE_IDS = frozenset({"29", "30", "31", "32", "33", "34", "35", "36",
                               "37", "38", "39", "40", "41", "42", "43", "44",
                               "45", "48", "50", "56", "61", "65", "66", "67",
                               "68"})
EXPECTED_CLASSES = {
    "29": "UNETLoader", "30": "CLIPLoader", "31": "VAELoader",
    "32": "MiniMaxH3ImageConditioning", "33": "ConditioningZeroOut",
    "34": "TextGenerateV2", "35": "CLIPLoader", "36": "PrimitiveStringMultiline",
    "37": "PreviewAny", "38": "KSampler", "39": "PrimitiveStringMultiline",
    "40": "StringReplace", "41": "ComfySwitchNode", "42": "VAEDecode",
    "43": "PrimitiveStringMultiline", "44": "JsonExtractString",
    "45": "LoadImage", "48": "ResizeImageMaskNode", "50": "GetImageSize",
    "56": "ResizeImageMaskNode", "61": "PrimitiveBoolean",
    "65": "ImageResizeKJv2", "66": "GetImageSize",
    "67": "SaveImageAdvanced", "68": "JoinImageWithAlpha",
}


def now_text() -> str:
    return datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def sha256_file(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


@dataclass(frozen=True)
class PngInfo:
    width: int
    height: int
    bit_depth: int
    colour_type: int

    @property
    def colour_name(self) -> str:
        return {0: "Gray", 2: "RGB", 3: "Palette", 4: "GrayAlpha",
                6: "RGBA"}.get(self.colour_type, "unknown")


def parse_png_header(data: bytes) -> PngInfo:
    """Read the IHDR fields of a PNG; raise ValueError when it is not a PNG."""
    if len(data) < 33 or data[:8] != PNG_MAGIC:
        raise ValueError("not a PNG file")
    if data[12:16] != b"IHDR":
        raise ValueError("PNG does not start with an IHDR chunk")
    width, height = struct.unpack(">II", data[16:24])
    bit_depth, colour_type = data[24], data[25]
    if width < 1 or height < 1:
        raise ValueError("PNG has zero dimensions")
    return PngInfo(width, height, bit_depth, colour_type)


def read_png_info(path: str) -> Optional[PngInfo]:
    """Return the PNG header information, or None when the file is not a PNG."""
    try:
        with open(path, "rb") as handle:
            return parse_png_header(handle.read(33))
    except (OSError, ValueError):
        return None


class OutputValidationError(ValueError):
    """The downloaded final PNG does not satisfy the pack's image contract."""


def validate_final_png(data: bytes, expected_width: int, expected_height: int,
                       exact_size: bool = False) -> PngInfo:
    """Validate the final RGBA PNG and its size against the source frame box.

    The attached workflow resizes the generated frame with
    ImageResizeKJv2(keep_proportion="resize"), which fits the generated aspect
    into the source width x height box; sources whose sides are not multiples
    of 32 can therefore come back a few pixels smaller on one side.  The runner
    records and accepts that fit by default, refuses expansion, and can reject
    any difference with ``--exact-size``.
    """
    info = parse_png_header(data)
    if info.bit_depth != 8 or info.colour_type != 6:
        raise OutputValidationError("output must be 8-bit RGBA, got %d-bit %s"
                                    % (info.bit_depth, info.colour_name))
    if info.width > expected_width or info.height > expected_height:
        raise OutputValidationError("output size %dx%d exceeds source %dx%d"
                                    % (info.width, info.height,
                                       expected_width, expected_height))
    if exact_size and (info.width != expected_width
                       or info.height != expected_height):
        raise OutputValidationError("output size %dx%d != source %dx%d"
                                    % (info.width, info.height,
                                       expected_width, expected_height))
    return info


def _expect_value(workflow: Dict[str, Any], node_id: str, key: str,
                  expected: Any) -> None:
    inputs = workflow[node_id].get("inputs", {})
    actual = inputs.get(key)
    if actual != expected:
        raise ValueError("workflow node %s.%s must be %r, got %r"
                         % (node_id, key, expected, actual))


def validate_workflow(workflow: Dict[str, Any]) -> None:
    """Validate the exact operator MiniMax H3 Image API graph.

    The validation refuses an edited or foreign graph before any picture is
    sent: a wrong seed, model, prompt, resize setting or output chain would bake
    a wrong pack silently.  The attachment is the primitive; the runner changes
    only node 45's uploaded input name and node 67's temporary output prefix.
    """
    if not isinstance(workflow, dict):
        raise ValueError("workflow must be a JSON object")
    if set(workflow) != set(EXPECTED_NODE_IDS):
        missing = sorted(set(EXPECTED_NODE_IDS) - set(workflow))
        extra = sorted(set(workflow) - set(EXPECTED_NODE_IDS))
        raise ValueError("workflow nodes mismatch: missing=%s extra=%s"
                         % (missing, extra))
    for node_id in sorted(EXPECTED_NODE_IDS, key=int):
        node = workflow[node_id]
        if node.get("class_type") != EXPECTED_CLASSES[node_id]:
            raise ValueError("node %s class must be %s, got %r"
                             % (node_id, EXPECTED_CLASSES[node_id],
                                node.get("class_type")))
    for node_id, key, expected in [
            ("29", "unet_name", UNET_MODEL),
            ("29", "weight_dtype", "default"),
            ("30", "clip_name", CLIP_TEXT_MODEL),
            ("30", "type", "minimax"),
            ("31", "vae_name", VAE_MODEL),
            ("35", "clip_name", CLIP_ENHANCER_MODEL),
            ("35", "type", "minimax"),
            ("32", "prompt", ["37", 0]),
            ("32", "width", ["50", 0]),
            ("32", "height", ["50", 1]),
            ("32", "clip", ["30", 0]),
            ("32", "vae", ["31", 0]),
            ("32", "images.image_1", ["48", 0]),
            ("33", "conditioning", ["32", 0]),
            ("34", "prompt", ["40", 0]),
            ("34", "max_length", 8196),
            ("34", "sampling_mode", "on"),
            ("34", "sampling_mode.temperature", 1),
            ("34", "sampling_mode.top_k", 20),
            ("34", "sampling_mode.top_p", 0.95),
            ("34", "sampling_mode.min_p", 0),
            ("34", "sampling_mode.repetition_penalty", 1),
            ("34", "sampling_mode.presence_penalty", 0),
            ("34", "sampling_mode.seed", 0),
            ("34", "thinking", True),
            ("34", "use_default_template", True),
            ("34", "mtp", "auto"),
            ("34", "clip", ["35", 0]),
            ("34", "images.image1", ["48", 0]),
            ("34", "system_prompt", ["36", 0]),
            ("37", "source", ["41", 0]),
            ("38", "seed", EXPECTED_SEED),
            ("38", "steps", 6),
            ("38", "cfg", 1),
            ("38", "sampler_name", "euler"),
            ("38", "scheduler", "simple"),
            ("38", "denoise", 1),
            ("38", "model", ["29", 0]),
            ("38", "positive", ["32", 0]),
            ("38", "negative", ["33", 0]),
            ("38", "latent_image", ["32", 1]),
            ("40", "string", ["39", 0]),
            ("40", "find", "{input text}"),
            ("40", "replace", ["43", 0]),
            ("41", "switch", ["61", 0]),
            ("41", "on_false", ["43", 0]),
            ("41", "on_true", ["44", 0]),
            ("42", "samples", ["38", 0]),
            ("42", "vae", ["31", 0]),
            ("44", "json_string", ["34", 0]),
            ("44", "key", "expanded_caption"),
            ("45", "image", "frame_000.png"),
            ("48", "resize_type", "scale to multiple"),
            ("48", "resize_type.multiple", 32),
            ("48", "scale_method", "area"),
            ("48", "input", ["56", 0]),
            ("50", "image", ["48", 0]),
            ("56", "resize_type", "scale total pixels"),
            ("56", "resize_type.megapixels", 16),
            ("56", "scale_method", "area"),
            ("56", "input", ["45", 0]),
            ("61", "value", True),
            ("65", "width", ["66", 0]),
            ("65", "height", ["66", 1]),
            ("65", "upscale_method", "area"),
            ("65", "keep_proportion", "resize"),
            ("65", "pad_color", "0, 0, 0"),
            ("65", "crop_position", "center"),
            ("65", "divisible_by", 0),
            ("65", "device", "gpu"),
            ("65", "image", ["42", 0]),
            ("66", "image", ["45", 0]),
            ("67", "filename_prefix", "ComfyUI"),
            ("67", "format", "png"),
            ("67", "format.bit_depth", "8-bit"),
            ("67", "format.input_color_space", "sRGB"),
            ("67", "format.channels", "auto"),
            ("67", "images", ["68", 0]),
            ("68", "image", ["65", 0]),
            ("68", "alpha", ["45", 1])]:
        _expect_value(workflow, node_id, key, expected)
    _expect_value(workflow, "43", "value", USER_PROMPT)
    seed_control = workflow["38"]["inputs"].get("control_after_generate",
                                                "fixed")
    if seed_control != "fixed":
        raise ValueError("KSampler 38 control_after_generate must be 'fixed', "
                         "got %r" % seed_control)
    if not workflow["36"]["inputs"].get("value", "").startswith(
            "Reason in the thinking section first."):
        raise ValueError("workflow system prompt 36 is not the attachment text")
    task_prompt = workflow["39"]["inputs"].get("value", "")
    if ("You are an expert at enhancing a short image-editing instruction"
            not in task_prompt) or "{input text}" not in task_prompt:
        raise ValueError("workflow task prompt 39 is not the attachment text")


def load_workflow(path: str) -> Dict[str, Any]:
    with open(path, encoding="utf-8") as handle:
        workflow = json.load(handle)
    validate_workflow(workflow)
    return workflow


@dataclass(frozen=True)
class Task:
    rel: str
    source: str


def _safe_join(root: str, rel: str) -> str:
    rel_norm = rel.replace("\\", "/")
    if rel_norm.startswith("/") or ".." in rel_norm.split("/"):
        raise ValueError("unsafe relative path: %r" % rel)
    target = os.path.normpath(os.path.join(root, *rel_norm.split("/")))
    root_norm = os.path.normpath(os.path.abspath(root))
    if os.path.commonpath([os.path.abspath(target), root_norm]) != root_norm:
        raise ValueError("path escapes the output root: %r" % rel)
    return target


def discover_tasks(source_root: str,
                   kinds: Sequence[str] = KINDS) -> List[Task]:
    """Find every first frame under the requested CPS/WSA sequence folders.

    A sequence folder is any directory below CPS or WSA that carries one or
    more frame_NNN.png files.  It must contain frame_000.png; that first frame
    is the task.  Nested sequence folders such as BRIDGE.CPS/ENG_INTRO3.PAK
    and WRITE3E.WSA/ENG_GENERAL.PAK are included with their relative path
    preserved.  Directories without frame files are ignored.
    """
    if not os.path.isdir(source_root):
        raise ValueError("source root is not a directory: %s" % source_root)
    tasks: List[Task] = []
    for kind in kinds:
        kind_root = os.path.join(source_root, kind)
        if not os.path.isdir(kind_root):
            raise ValueError("source pack has no %s directory: %s"
                             % (kind, kind_root))
        for dirpath, dirnames, filenames in os.walk(kind_root,
                                                     followlinks=False):
            dirnames.sort()
            filenames.sort()
            frames = [name for name in filenames if FRAME_RE.match(name)]
            if not frames:
                continue
            if FIRST_FRAME not in frames:
                rel_dir = os.path.relpath(dirpath, source_root).replace(
                    os.sep, "/")
                raise ValueError("sequence %s has frames but no %s"
                                 % (rel_dir, FIRST_FRAME))
            source = os.path.join(dirpath, FIRST_FRAME)
            rel = os.path.relpath(source, source_root).replace(os.sep, "/")
            if rel.startswith("/") or ".." in rel.split("/"):
                raise ValueError("unsafe source path: %s" % source)
            tasks.append(Task(rel=rel, source=source))
    tasks.sort(key=lambda item: item.rel)
    seen = set()
    for task in tasks:
        if task.rel in seen:
            raise ValueError("duplicate first-frame path: %s" % task.rel)
        seen.add(task.rel)
    if not tasks:
        raise ValueError("no first frames found under %s" % source_root)
    return tasks


@dataclass(frozen=True)
class StateEntry:
    sha256_source: str
    sha256_output: str
    width: int
    height: int
    colour_type: int
    time: str


def load_state(path: str) -> Dict[str, StateEntry]:
    if not os.path.exists(path):
        return {}
    state: Dict[str, StateEntry] = {}
    with open(path, encoding="utf-8", newline="") as handle:
        lines = [line.rstrip("\r\n") for line in handle if line.strip()]
    if not lines:
        return state
    header = lines[0].split("\t")
    if header != STATE_HEADER:
        raise ValueError("unexpected state header in %s: %s" % (path, header))
    for line in lines[1:]:
        row = line.split("\t")
        if len(row) != len(STATE_HEADER):
            continue
        rel, src, out, width, height, colour, stamp = row
        if not rel or rel.startswith("/") or ".." in rel.split("/"):
            continue
        try:
            state[rel] = StateEntry(src, out, int(width), int(height),
                                    int(colour), stamp)
        except ValueError:
            continue
    return state


def save_state(path: str, state: Dict[str, StateEntry]) -> None:
    directory = os.path.dirname(os.path.abspath(path))
    if directory:
        os.makedirs(directory, exist_ok=True)
    temporary = path + ".tmp"
    with open(temporary, "w", encoding="utf-8", newline="") as handle:
        handle.write("\t".join(STATE_HEADER) + "\n")
        for rel in sorted(state):
            entry = state[rel]
            handle.write("\t".join([
                rel, entry.sha256_source, entry.sha256_output,
                str(entry.width), str(entry.height), str(entry.colour_type),
                entry.time,
            ]) + "\n")
    os.replace(temporary, path)


def read_header(task: Task) -> PngInfo:
    with open(task.source, "rb") as handle:
        info = parse_png_header(handle.read(33))
    if info.bit_depth != 8:
        raise ValueError("source frame must be 8-bit: %s" % task.source)
    return info


def plan_task(task: Task, state: Dict[str, StateEntry], out_root: str,
              force: bool, exact_size: bool = False
              ) -> Tuple[str, str, PngInfo, str]:
    """Return (action, target, source_info, source_sha).

    action is work, up_to_date or adopted.  An unregistered valid output is
    adopted only when it is not older than its source frame (the same rule as
    SeedVR2's x4_state adoption after a stale re-bake).  An output whose stored
    source or output digest changed is stale and is baked again.
    """
    source_info = read_header(task)
    source_sha = sha256_file(task.source)
    target = _safe_join(out_root, task.rel)
    if force:
        return "work", target, source_info, source_sha
    output_info = read_png_info(target)
    if output_info is None:
        return "work", target, source_info, source_sha
    if (output_info.width > source_info.width
            or output_info.height > source_info.height
            or output_info.bit_depth != 8 or output_info.colour_type != 6):
        return "work", target, source_info, source_sha
    if exact_size and (output_info.width != source_info.width
                       or output_info.height != source_info.height):
        return "work", target, source_info, source_sha
    output_sha = sha256_file(target)
    entry = state.get(task.rel)
    if entry is not None:
        if (entry.sha256_source == source_sha
                and entry.sha256_output == output_sha
                and entry.width == output_info.width
                and entry.height == output_info.height):
            return "up_to_date", target, source_info, source_sha
        return "work", target, source_info, source_sha
    if os.path.getmtime(target) >= os.path.getmtime(task.source):
        state[task.rel] = StateEntry(source_sha, output_sha,
                                     output_info.width, output_info.height, 6,
                                     now_text())
        return "adopted", target, source_info, source_sha
    return "work", target, source_info, source_sha


class ComfyError(RuntimeError):
    """A failed ComfyUI API call or workflow execution."""


class ComfyClient:
    """Small standard-library ComfyUI API client for the MiniMax workflows."""

    def __init__(self, server: str, timeout: float = 120.0) -> None:
        self.server = server.rstrip("/")
        self.timeout = timeout
        self.client_id = str(uuid.uuid4())

    def _request(self, path: str, data: Optional[bytes] = None,
                 headers: Optional[Dict[str, str]] = None,
                 timeout: Optional[float] = None) -> bytes:
        url = self.server + path
        request = urllib.request.Request(
            url, data=data, headers=headers or {},
            method="POST" if data is not None else "GET")
        try:
            with urllib.request.urlopen(
                    request, timeout=timeout if timeout is not None
                    else self.timeout) as response:
                return response.read()
        except urllib.error.HTTPError as error:
            detail = error.read().decode("utf-8", "replace")[:2000]
            raise ComfyError("HTTP %s %s: %s" % (error.code, path, detail))
        except (urllib.error.URLError, OSError) as error:
            raise ComfyError("request %s failed: %s" % (path, error))

    def api_json(self, path: str, payload: Optional[Dict[str, Any]] = None,
                 timeout: Optional[float] = None) -> Dict[str, Any]:
        if payload is None:
            body = None
            headers = {}
        else:
            body = json.dumps(payload).encode("utf-8")
            headers = {"Content-Type": "application/json"}
        raw = self._request(path, data=body, headers=headers, timeout=timeout)
        return json.loads(raw.decode("utf-8")) if raw else {}

    def object_info(self, class_name: str) -> Dict[str, Any]:
        payload = self.api_json("/object_info/" + class_name, timeout=60)
        return payload.get(class_name, {})

    def queue(self) -> Dict[str, Any]:
        return self.api_json("/queue", timeout=30)

    def upload_image(self, source_path: str, name: str,
                     timeout: Optional[float] = None) -> Dict[str, Any]:
        boundary = "----minimaxltx" + uuid.uuid4().hex
        with open(source_path, "rb") as handle:
            image = handle.read()
        body = bytearray()
        body += ("--%s\r\nContent-Disposition: form-data; name=\"image\"; "
                 "filename=\"%s\"\r\nContent-Type: image/png\r\n\r\n"
                 % (boundary, name)).encode("utf-8")
        body += image
        body += ("\r\n--%s\r\nContent-Disposition: form-data; name=\"overwrite\""
                 "\r\n\r\ntrue\r\n" % boundary).encode("utf-8")
        body += ("--%s--\r\n" % boundary).encode("utf-8")
        raw = self._request(
            "/upload/image", data=bytes(body),
            headers={"Content-Type": "multipart/form-data; boundary=" + boundary},
            timeout=timeout if timeout is not None else max(self.timeout, 300))
        return json.loads(raw.decode("utf-8"))

    def submit(self, workflow: Dict[str, Any]) -> str:
        payload = self.api_json("/prompt", {"prompt": workflow,
                                           "client_id": self.client_id},
                                timeout=180)
        prompt_id = payload.get("prompt_id")
        if not prompt_id:
            raise ComfyError("no prompt_id in submit reply: %s"
                             % json.dumps(payload, ensure_ascii=False)[:2000])
        return str(prompt_id)

    def history(self, prompt_id: str) -> Dict[str, Any]:
        raw = self._request("/history/" + urllib.parse.quote(prompt_id),
                            timeout=30)
        return json.loads(raw.decode("utf-8")) if raw else {}

    def download(self, filename: str, subfolder: str = "",
                 kind: str = "output",
                 timeout: Optional[float] = None) -> bytes:
        query = urllib.parse.urlencode({
            "filename": filename, "subfolder": subfolder or "",
            "type": kind or "output"})
        return self._request("/view?" + query,
                             timeout=timeout if timeout is not None else 300)

    def interrupt(self) -> None:
        self._request("/interrupt", data=b"{}",
                      headers={"Content-Type": "application/json"}, timeout=30)

    def queue_ids(self) -> Tuple[List[str], List[str]]:
        def ids(items: Iterable[Any]) -> List[str]:
            found = []
            for item in items:
                if isinstance(item, dict):
                    value = item.get("prompt_id")
                elif isinstance(item, (list, tuple)) and len(item) > 1:
                    value = item[1]
                else:
                    value = None
                if value is not None:
                    found.append(str(value))
            return found
        queue = self.queue()
        return ids(queue.get("queue_running", [])), ids(
            queue.get("queue_pending", []))

    def cancel_job(self, prompt_id: str) -> None:
        """Cancel only this prompt: delete it if pending, interrupt if running."""
        try:
            running, pending = self.queue_ids()
            if prompt_id in pending:
                self.api_json("/queue", {"delete": [prompt_id]}, timeout=30)
            if prompt_id in running:
                self.interrupt()
        except ComfyError:
            # The job may have finished between the queue read and the call.
            pass

    def wait_for(self, prompt_id: str, timeout_s: float,
                 poll_s: float = 2.0) -> Dict[str, Any]:
        started = time.time()
        while time.time() - started < timeout_s:
            history = self.history(prompt_id)
            if history:
                item = history.get(prompt_id) or next(iter(history.values()))
                status = item.get("status", {})
                errors = [m for m in status.get("messages", [])
                          if isinstance(m, list) and m
                          and m[0] == "execution_error"]
                if status.get("status_str") == "error" or errors:
                    raise ComfyError("execution error: %s"
                                     % json.dumps(status, ensure_ascii=False)[:2500])
                if status.get("completed"):
                    return item
            time.sleep(poll_s)
        self.cancel_job(prompt_id)
        raise TimeoutError("timeout after %.0fs waiting for prompt %s"
                           % (timeout_s, prompt_id))


def _combo_choices(info: Dict[str, Any], field: str) -> Optional[List[Any]]:
    inputs = info.get("input", {})
    for section in ("required", "optional"):
        spec = inputs.get(section, {}).get(field)
        if not spec:
            continue
        values = spec[0]
        if isinstance(values, list):
            return values
        if isinstance(spec, dict):
            options = spec.get("options")
            if isinstance(options, list):
                return options
    return None


def preflight(client: ComfyClient, workflow: Dict[str, Any]) -> None:
    """Check that the server has the required classes and model files."""
    classes = sorted({node["class_type"] for node in workflow.values()})
    infos: Dict[str, Dict[str, Any]] = {}
    for class_name in classes:
        info = client.object_info(class_name)
        if not info:
            raise ComfyError("ComfyUI server has no node class %s" % class_name)
        infos[class_name] = info
    for loader, field, value in (
            ("UNETLoader", "unet_name", UNET_MODEL),
            ("CLIPLoader", "clip_name", CLIP_TEXT_MODEL),
            ("CLIPLoader", "clip_name", CLIP_ENHANCER_MODEL),
            ("VAELoader", "vae_name", VAE_MODEL)):
        choices = _combo_choices(infos[loader], field)
        if choices is not None and value not in choices:
            raise ComfyError("model %s is missing from %s.%s"
                             % (value, loader, field))
    clip_types = _combo_choices(infos["CLIPLoader"], "type")
    if clip_types is not None and "minimax" not in clip_types:
        raise ComfyError("CLIPLoader type minimax is unavailable")


def ensure_queue_idle(client: ComfyClient) -> None:
    running, pending = client.queue_ids()
    if running or pending:
        raise ComfyError("ComfyUI queue is busy: running=%d pending=%d; "
                         "wait until it is empty before baking the pack"
                         % (len(running), len(pending)))


def _remove_file(path: str) -> bool:
    try:
        os.unlink(path)
        return True
    except OSError:
        return False


def _output_path(output_dir: Optional[str], image: Dict[str, Any]) -> Optional[str]:
    if not output_dir:
        return None
    if image.get("type", "output") != "output":
        return None
    filename = image.get("filename") or ""
    subfolder = image.get("subfolder") or ""
    if not filename:
        return None
    path = os.path.abspath(os.path.join(output_dir, subfolder, filename))
    root = os.path.abspath(output_dir)
    if os.path.commonpath([root, path]) != root:
        raise ComfyError("server returned an output path outside %s: %s"
                         % (root, path))
    return path


def _collect_images(item: Dict[str, Any]) -> List[Tuple[str, Dict[str, Any]]]:
    images = []
    for node_id, output in (item.get("outputs") or {}).items():
        if isinstance(output, dict):
            for image in output.get("images") or []:
                if isinstance(image, dict):
                    images.append((str(node_id), image))
    return images


def prune_server_outputs(item: Dict[str, Any], output_dir: Optional[str]) -> int:
    """Remove every output file from this job's server output folder."""
    removed = 0
    if not output_dir:
        return removed
    for _node_id, image in _collect_images(item):
        path = _output_path(output_dir, image)
        if path and _remove_file(path):
            removed += 1
    return removed


def _upload_local_path(input_dir: Optional[str], name: str,
                       subfolder: str = "") -> Optional[str]:
    if not input_dir:
        return None
    path = os.path.abspath(os.path.join(input_dir, subfolder, name))
    root = os.path.abspath(input_dir)
    if os.path.commonpath([root, path]) != root:
        raise ComfyError("uploaded input path escapes %s: %s" % (root, path))
    return path


def run_one(client: ComfyClient, base_workflow: Dict[str, Any], task: Task,
            source_info: PngInfo, upload_name: str, output_prefix: str,
            timeout_s: float, input_dir: Optional[str],
            output_dir: Optional[str], log: Any,
            exact_size: bool = False) -> Tuple[bytes, PngInfo,
                                               Dict[str, Any], float]:
    """Upload one source frame, run the workflow, and return the final PNG."""
    upload = client.upload_image(task.source, upload_name)
    returned_name = upload.get("name") or upload_name
    subfolder = upload.get("subfolder") or ""
    load_name = (subfolder.rstrip("/") + "/" if subfolder else "") + returned_name
    local_upload = _upload_local_path(input_dir, returned_name, subfolder)
    w = copy.deepcopy(base_workflow)
    w["45"]["inputs"]["image"] = load_name
    w["67"]["inputs"]["filename_prefix"] = output_prefix
    started = time.time()
    prompt_id = None
    try:
        prompt_id = client.submit(w)
        item = client.wait_for(prompt_id, timeout_s)
        outputs = item.get("outputs") or {}
        final_node = outputs.get("67") or {}
        final_images = (final_node.get("images") or []
                        if isinstance(final_node, dict) else [])
        if not final_images:
            raise ComfyError("history has no output images at node 67")
        chosen = final_images[0]
        data = client.download(chosen.get("filename"),
                               chosen.get("subfolder", ""),
                               chosen.get("type", "output"))
        info = validate_final_png(data, source_info.width, source_info.height,
                                  exact_size=exact_size)
        removed = prune_server_outputs(item, output_dir)
        if output_dir and removed < len(_collect_images(item)):
            log("  WARNING: %d server output file(s) could not be removed"
                % (len(_collect_images(item)) - removed))
        return data, info, chosen, time.time() - started
    except KeyboardInterrupt:
        if prompt_id:
            client.cancel_job(prompt_id)
        raise
    except Exception:
        if prompt_id:
            try:
                history = client.history(prompt_id)
                if history:
                    item = history.get(prompt_id) or next(iter(history.values()))
                    prune_server_outputs(item, output_dir)
            except Exception:
                pass
        raise
    finally:
        if local_upload:
            _remove_file(local_upload)


def write_atomic(target: str, data: bytes, run_id: str) -> None:
    directory = os.path.dirname(target)
    if directory:
        os.makedirs(directory, exist_ok=True)
    temporary = target + ".%s.tmp" % run_id
    try:
        with open(temporary, "wb") as handle:
            handle.write(data)
        os.replace(temporary, target)
    finally:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass


class Logger:
    def __init__(self, path: str = "") -> None:
        self.path = path
        if path:
            directory = os.path.dirname(os.path.abspath(path))
            if directory:
                os.makedirs(directory, exist_ok=True)

    def __call__(self, message: str) -> None:
        line = "%s %s" % (now_text(), message)
        print(line, flush=True)
        if self.path:
            with open(self.path, "a", encoding="utf-8") as handle:
                handle.write(line + "\n")


def parse_args(argv: Optional[Sequence[str]] = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--source", default=DEFAULT_SOURCE,
                        help="the factor-4 SeedVR2 pack (AssetsImproved)")
    parser.add_argument("--out", default=DEFAULT_OUTPUT,
                        help="the output pack (minimax_ltx_x4)")
    parser.add_argument("--workflow", default=DEFAULT_WORKFLOW,
                        help="the MiniMax H3 Image API workflow JSON")
    parser.add_argument("--server", default=DEFAULT_SERVER,
                        help="the ComfyUI API base URL")
    parser.add_argument("--state", default=None,
                        help="state TSV (default: <out>/%s)" % STATE_NAME)
    parser.add_argument("--log", default="", help="optional log file")
    parser.add_argument("--kinds", nargs="+", choices=KINDS, default=list(KINDS),
                        help="source kinds to scan (CPS and/or WSA)")
    parser.add_argument("--limit", type=int, default=0,
                        help="process only the first N selected tasks (smoke test)")
    parser.add_argument("--force", action="store_true",
                        help="bake selected frames again even when outputs exist")
    parser.add_argument("--exact-size", action="store_true",
                        help="require output dimensions equal the source frame")
    parser.add_argument("--dry-run", action="store_true",
                        help="print the plan only; do not contact ComfyUI or write")
    parser.add_argument("--comfy-input-dir",
                        default=DEFAULT_COMFY_INPUT_DIR,
                        help="host path of the ComfyUI input folder, pruned after upload")
    parser.add_argument("--comfy-output-dir",
                        default=DEFAULT_COMFY_OUTPUT_DIR,
                        help="host path of the ComfyUI output folder, pruned after job")
    parser.add_argument("--frame-timeout", type=float, default=1800.0,
                        help="seconds to wait for one frame")
    parser.add_argument("--retries", type=int, default=1,
                        help="additional attempts after a failed frame")
    return parser.parse_args(argv)


def main(argv: Optional[Sequence[str]] = None) -> int:
    args = parse_args(argv)
    source_root = os.path.abspath(args.source)
    out_root = os.path.abspath(args.out)
    workflow_path = os.path.abspath(args.workflow)
    state_path = (os.path.abspath(args.state) if args.state
                  else os.path.join(out_root, STATE_NAME))
    log = Logger(args.log)

    try:
        workflow = load_workflow(workflow_path)
        tasks = discover_tasks(source_root, args.kinds)
    except (OSError, ValueError, json.JSONDecodeError) as error:
        log("ERROR: %s" % error)
        return 2
    if args.limit:
        tasks = tasks[:args.limit]
    if not tasks:
        log("ERROR: no tasks selected")
        return 2
    counts = {kind: sum(1 for task in tasks if task.rel.startswith(kind + "/"))
              for kind in args.kinds}
    log("MINIMAX_LTX_X4_START source=%s out=%s workflow=%s seed=%d steps=6 "
        "cfg=1 tasks=%d kinds=%s limit=%d dry_run=%s"
        % (source_root, out_root, workflow_path, EXPECTED_SEED,
           len(tasks), ",".join("%s=%d" % (k, counts[k])
                               for k in args.kinds if counts.get(k)),
           args.limit, args.dry_run))
    try:
        state = load_state(state_path)
    except (OSError, ValueError) as error:
        log("ERROR: cannot read state: %s" % error)
        return 2

    plan = []
    size_fit = 0
    for task in tasks:
        action, target, source_info, source_sha = plan_task(
            task, state, out_root, args.force, args.exact_size)
        plan.append((task, action, target, source_info, source_sha))
        if action == "work" and os.path.exists(target):
            existing = read_png_info(target)
            if existing and (existing.width != source_info.width
                             or existing.height != source_info.height):
                size_fit += 1
    planned = {"work": 0, "up_to_date": 0, "adopted": 0}
    source_bytes = 0
    for task, action, target, info, sha in plan:
        planned[action] += 1
        source_bytes += os.stat(task.source).st_size
        log("  PLAN %-10s %s %dx%d %s"
            % (action, task.rel, info.width, info.height, info.colour_name))
    log("PLAN total=%d work=%d up_to_date=%d adopted=%d source_bytes=%d "
        "existing_size_fit=%d exact_size=%s"
        % (len(plan), planned["work"], planned["up_to_date"],
           planned["adopted"], source_bytes, size_fit, args.exact_size))
    if args.dry_run:
        log("DRYRUN_DONE planned_work=%d up_to_date=%d adopted=%d"
            % (planned["work"], planned["up_to_date"], planned["adopted"]))
        return 0

    client = ComfyClient(args.server)
    try:
        preflight(client, workflow)
        ensure_queue_idle(client)
    except (ComfyError, ValueError) as error:
        log("ERROR: ComfyUI preflight failed: %s" % error)
        return 3
    run_id = uuid.uuid4().hex[:12]
    upload_name = "minimax_ltx_x4_%s.png" % run_id
    log("SERVER preflight OK; queue empty; run_id=%s" % run_id)
    if planned["adopted"]:
        save_state(state_path, state)

    done = produced = skipped = failed = 0
    bytes_sum = 0
    seconds_sum = 0.0
    started = time.time()
    failures: List[str] = []
    for index, (task, action, target, source_info, source_sha) in enumerate(
            plan, 1):
        if action != "work":
            skipped += 1
            done += 1
            log("[%d/%d] SKIP %s %s (%s)" % (index, len(plan), action,
                                             task.rel, task.source))
            continue
        last_error: Optional[str] = None
        for attempt in range(args.retries + 1):
            output_prefix = "minimax_ltx_tmp_%s_%s_%d" % (
                run_id, hashlib.sha256(task.rel.encode("utf-8")).hexdigest()[:12],
                attempt + 1)
            try:
                data, info, image, secs = run_one(
                    client, workflow, task, source_info, upload_name,
                    output_prefix, args.frame_timeout, args.comfy_input_dir,
                    args.comfy_output_dir, log, exact_size=args.exact_size)
                write_atomic(target, data, run_id)
                output_sha = hashlib.sha256(data).hexdigest()
                state[task.rel] = StateEntry(source_sha, output_sha,
                                             info.width, info.height,
                                             info.colour_type, now_text())
                save_state(state_path, state)
                produced += 1
                done += 1
                bytes_sum += len(data)
                seconds_sum += secs
                average = seconds_sum / produced if produced else 0.0
                fit_note = (""
                            if (info.width, info.height) ==
                            (source_info.width, source_info.height)
                            else " source_dims=%dx%d" % (source_info.width,
                                                         source_info.height))
                log("[%d/%d] DONE %s bytes=%d sec=%.2f elapsed=%.1f avg=%.2f "
                    "dims=%dx%d %s%s server=%s"
                    % (index, len(plan), task.rel, len(data), secs,
                       time.time() - started, average, info.width,
                       info.height, info.colour_name, fit_note,
                       image.get("filename")))
                last_error = None
                break
            except Exception as error:
                last_error = str(error).replace("\n", " ")[:800]
                log("[%d/%d] ERROR attempt=%d %s: %s"
                    % (index, len(plan), attempt + 1, task.rel, last_error))
                if isinstance(error, OutputValidationError):
                    break
                if attempt < args.retries:
                    time.sleep(3.0)
        if last_error is not None:
            failed += 1
            done += 1
            failures.append("%s: %s" % (task.rel, last_error))
        if index % 10 == 0:
            log("PROGRESS done=%d/%d produced=%d skipped=%d failed=%d bytes=%d"
                % (done, len(plan), produced, skipped, failed, bytes_sum))

    elapsed = time.time() - started
    log("MINIMAX_LTX_X4_DONE total=%d done=%d produced=%d skipped=%d failed=%d "
        "bytes=%d elapsed=%.1f avg=%.2f state=%s"
        % (len(plan), done, produced, skipped, failed, bytes_sum, elapsed,
           (elapsed / produced) if produced else 0.0, state_path))
    if failures:
        for failure in failures[:30]:
            log("FAILED %s" % failure)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
