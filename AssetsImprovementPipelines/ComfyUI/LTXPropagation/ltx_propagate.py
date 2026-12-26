#!/usr/bin/env python3
"""ComfyUI API wrapper for the LTX-2.5 propagation workflow.

The workflow takes TWO directories:
  * the first loader (node 506) takes ONLY the first frame of directory 1
    (`image_load_cap=1`, `skip_first_images=0`);
  * the second loader (node 20) takes EVERY frame of directory 2 except the
    first (`skip_first_images=1`, `image_load_cap=0`).

The corrected repository workflow is `ltx_propagate_api.json` (36 API nodes,
no disabled CreateVideo/SaveVideo nodes).  The operator's attachment had
`skip_first_images=0` on node 20 and `image_load_cap=0` on node 506; node 43
RandomNoise also carried `control_after_generate=randomize` in the human file.
Both defects are corrected in the repository files and enforced here.  The
noise seed stays 744424747691511 in every place.

The combined guide batch (node 504) is padded to the next LTX `8n+1` length by
`LayerUtility: Pad Image Batch to 8n+1` (node 507) with copies of the last
frame at the tail; the padded batch size drives node 30 length and node 32
audio frames, and `LayerUtility: Restore Pad Image Batch` (node 508) crops the
decoded output back to the original count.  For the 12-frame ACCEPT members
12 -> 17 -> 12 output frames; the wrapper expects the restored original count,
not the padded grid length.

For source dimensions not divisible by 32 (64 of the 298 current common WSA
members, all with an even remainder; minimum padded size 64x64), nodes 509-512
compute the next multiple of 32 and the centred padding offset with
ComfyMathExpression, node 513 (KJNodes ImagePadKJ, edge_pixel, target width/
height) pads the temporal batch spatially, node 30 uses the padded dimensions,
and node 514 (ImageCrop at the computed offset and original width/height)
restores the exact source dimensions after VAEDecode before the temporal
restore.  The wrapper still requires every output PNG to equal the first-frame
width/height.

Four named presets are provided:
  minimax_seedvr : first frame minimax_ltx_x4, subsequent frames AssetsImproved
  minimax_qwen   : first frame minimax_ltx_x4, subsequent frames qwen21_x4
  qwen_seedvr    : first frame qwen21_x4,    subsequent frames AssetsImproved
  qwen_qwen      : first frame qwen21_x4,    subsequent frames qwen21_x4

The wrapper sets only node 506.directory, node 20.directory and node 48's
filename_prefix per job, polls ComfyUI history, downloads every image saved by
node 48, validates the PNGs, writes them atomically as frame_000.png..., prunes
all server temporaries, and exits non-zero on failure.  Results stay outside
git under <out>/WSA/<member>/ unless an explicit --out is supplied.
"""
import argparse
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from typing import Any, Dict, List, NamedTuple, Optional, Tuple

EXPECTED_SEED = 744424747691511
EXPECTED_PROMPT = (
    "Use the reference video for motion, timing, camera movement, composition,\n"
    "and unchanged scene content, while consistently propagating the visual edit\n"
    "established in the first frame throughout the video."
)
EXPECTED_NEGATIVE = (
    "blurry, low resolution, ugly, garbled mess, compression artifacts, glitch, "
    "stop motion, still image, pixelated, robotic voice, oversaturated"
)
DEFAULT_SERVER = "http://127.0.0.1:8188"
DEFAULT_COMFY_OUTPUT_DIR = "/opt/comfyui/output80"
HOST_ROOT = "/home/vaskes/lolbuild"
LOLBUILD_ROOT = os.path.join(HOST_ROOT, "lolbuild")
COMFY_ROOT = "/app/ComfyUI/input/lolbuild"
DEFAULT_STATE_TSV = "ltx_prop_state.tsv"
DEFAULT_WORKFLOW = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                "ltx_propagate_api.json")
SCENARIOS = {
    "minimax_seedvr": {
        "first_pack": "minimax_ltx_x4",
        "second_pack": "AssetsImproved",
        "out_pack": "ltx_prop_minimax_seedvr",
    },
    "minimax_qwen": {
        "first_pack": "minimax_ltx_x4",
        "second_pack": "qwen21_x4",
        "out_pack": "ltx_prop_minimax_qwen",
    },
    "qwen_seedvr": {
        "first_pack": "qwen21_x4",
        "second_pack": "AssetsImproved",
        "out_pack": "ltx_prop_qwen_seedvr",
    },
    "qwen_qwen": {
        "first_pack": "qwen21_x4",
        "second_pack": "qwen21_x4",
        "out_pack": "ltx_prop_qwen_qwen",
    },
}
EXPECTED_IDS = {
    "1", "2", "3", "4", "5", "6", "10", "11", "12", "20", "30", "31", "32",
    "33", "40", "41", "42", "43", "44", "45", "46", "47", "48", "52", "63",
    "64", "504", "506", "507", "508", "509", "510", "511", "512", "513", "514",
}
MODEL_CHECKS = (
    ("1", "UNETLoader", "unet_name"),
    ("2", "LoraLoaderModelOnly", "lora_name"),
    ("4", "CLIPLoader", "clip_name"),
    ("5", "VAELoader", "vae_name"),
    ("6", "VAELoader", "vae_name"),
)
PNG_SIG = b"\x89PNG\r\n\x1a\n"


class OutputValidationError(RuntimeError):
    """ComfyUI produced a frame that does not meet the LTX output contract."""


class PngInfo(NamedTuple):
    width: int
    height: int
    bit_depth: int
    colour_type: int


class Logger:
    def __init__(self, path: str = ""):
        self.fp = None
        if path:
            os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
            self.fp = open(path, "a", encoding="utf-8")

    def __call__(self, message: str) -> None:
        line = "%s %s" % (time.strftime("%Y-%m-%d %H:%M:%S"), message)
        print(line, flush=True)
        if self.fp is not None:
            self.fp.write(line + "\n")
            self.fp.flush()

    def close(self) -> None:
        if self.fp is not None:
            self.fp.close()
            self.fp = None


def parse_png_header(data: bytes) -> PngInfo:
    if len(data) < 33 or not data.startswith(PNG_SIG):
        raise ValueError("not a PNG file")
    if data[12:16] != b"IHDR":
        raise ValueError("PNG does not start with IHDR")
    width = int.from_bytes(data[16:20], "big")
    height = int.from_bytes(data[20:24], "big")
    if width <= 0 or height <= 0:
        raise ValueError("invalid PNG dimensions")
    return PngInfo(width, height, data[24], data[25])


def read_png_info(path: str) -> Optional[PngInfo]:
    try:
        with open(path, "rb") as fp:
            return parse_png_header(fp.read(33))
    except (OSError, ValueError):
        return None


def validate_final_png(data: bytes, expected: Optional[PngInfo] = None) -> PngInfo:
    info = parse_png_header(data)
    if info.bit_depth != 8:
        raise OutputValidationError("output is not 8-bit: %d" % info.bit_depth)
    if info.colour_type not in (2, 6):
        raise OutputValidationError("output is not RGB/RGBA: type %d"
                                    % info.colour_type)
    if expected is not None and (info.width, info.height) != (expected.width,
                                                               expected.height):
        raise OutputValidationError(
            "output size %dx%d != first-frame size %dx%d"
            % (info.width, info.height, expected.width, expected.height))
    return info


def sha256_file(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as fp:
        for block in iter(lambda: fp.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def write_atomic(path: str, data: bytes, run_id: str) -> None:
    parent = os.path.dirname(os.path.abspath(path))
    os.makedirs(parent, exist_ok=True)
    tmp = "%s.tmp.%s.%d" % (path, run_id, os.getpid())
    with open(tmp, "wb") as fp:
        fp.write(data)
        fp.flush()
        os.fsync(fp.fileno())
    os.replace(tmp, path)


def safe_join(root: str, rel: str) -> str:
    root_abs = os.path.abspath(root)
    target = os.path.abspath(os.path.join(root_abs, rel))
    if os.path.commonpath([root_abs, target]) != root_abs or target == root_abs:
        raise ValueError("unsafe relative path: %r" % rel)
    return target


def frame_key(name: str) -> Tuple[int, str]:
    match = re.match(r"^frame_(\d+)\.png$", name)
    return (int(match.group(1)) if match else 10 ** 12, name)


def list_png_files(directory: str) -> List[str]:
    if not os.path.isdir(directory):
        raise FileNotFoundError("directory not found: %s" % directory)
    names = []
    for name in os.listdir(directory):
        full = os.path.join(directory, name)
        if os.path.isfile(full) and name.lower().endswith(".png"):
            names.append(name)
    names.sort(key=frame_key)
    return names


def selected_files(first_dir: str, second_dir: str) -> Tuple[List[str], List[str],
                                                              List[str], List[str]]:
    """Return directory listings plus the exact LTX loader selections."""
    first_all = list_png_files(first_dir)
    second_all = list_png_files(second_dir)
    if not first_all:
        raise RuntimeError("first directory has no PNG frames: %s" % first_dir)
    if len(second_all) < 2:
        raise RuntimeError("second directory must hold at least two PNG frames "
                           "(first is skipped): %s [%d]" % (second_dir, len(second_all)))
    first_used = first_all[:1]
    second_used = second_all[1:]
    return first_all, second_all, first_used, second_used


def padded_ltx_frames(frames: int) -> int:
    """Smallest LTX 8n+1 length >= frames (what node 507 produces)."""
    if frames < 1:
        return 0
    return 8 * ((frames - 1 + 7) // 8) + 1


def expected_output_frames(second_loaded: int) -> int:
    """Restored output count: one first-directory frame + second-loader frames."""
    if second_loaded < 1:
        return 0
    return 1 + second_loaded


def host_to_comfy_dir(directory: str) -> str:
    host = os.path.abspath(directory)
    mount = os.path.abspath(HOST_ROOT)
    if os.path.commonpath([mount, host]) != mount or host == mount:
        raise RuntimeError("directory is not under %s: %s" % (HOST_ROOT, directory))
    rel = os.path.relpath(host, mount).replace(os.sep, "/")
    return COMFY_ROOT + "/" + rel


def host_to_comfy_checked(directory: str) -> str:
    return host_to_comfy_dir(directory)


def expect(condition: bool, message: str) -> None:
    if not condition:
        raise ValueError(message)


def validate_workflow(wf: Dict[str, Any]) -> None:
    expect(isinstance(wf, dict), "workflow is not a JSON object")
    expect(set(wf) == EXPECTED_IDS,
           "workflow node ids mismatch: %s" % sorted(set(wf) ^ EXPECTED_IDS))
    classes = {
        "1": "UNETLoader", "2": "LoraLoaderModelOnly", "3": "ModelAttentionBackend",
        "4": "CLIPLoader", "5": "VAELoader", "6": "VAELoader",
        "10": "CLIPTextEncode", "11": "CLIPTextEncode", "12": "LTXVConditioning",
        "20": "VHS_LoadImagesPath", "30": "EmptyLTXVLatentVideo",
        "31": "LTXAddVideoICLoRAGuide", "32": "LTXVEmptyLatentAudio",
        "33": "LTXVConcatAVLatent", "40": "CFGGuider", "41": "BasicScheduler",
        "42": "KSamplerSelect", "43": "RandomNoise",
        "44": "SamplerCustomAdvanced", "45": "LTXVSeparateAVLatent",
        "46": "LTXVCropGuides", "47": "VAEDecode", "48": "SaveImage",
        "52": "GetImageSize", "63": "FloatConstant", "64": "INTConstant",
        "504": "ImageBatchMulti", "506": "VHS_LoadImagesPath",
        "507": "LayerUtility: Pad Image Batch to 8n+1",
        "508": "LayerUtility: Restore Pad Image Batch",
        "509": "ComfyMathExpression", "510": "ComfyMathExpression",
        "511": "ComfyMathExpression", "512": "ComfyMathExpression",
        "513": "ImagePadKJ", "514": "ImageCrop",
    }
    for node_id, cls in classes.items():
        expect(wf[node_id].get("class_type") == cls,
               "node %s must be %s" % (node_id, cls))
    # Two directory loaders: first takes exactly one frame; second skips the first.
    expect(wf["506"]["inputs"].get("image_load_cap") == 1,
           "node 506 image_load_cap must be 1 (only first frame of directory 1)")
    expect(wf["506"]["inputs"].get("skip_first_images") == 0,
           "node 506 skip_first_images must be 0")
    expect(wf["20"]["inputs"].get("skip_first_images") == 1,
           "node 20 skip_first_images must be 1 (all directory-2 frames except first)")
    expect(wf["20"]["inputs"].get("image_load_cap") == 0,
           "node 20 image_load_cap must be 0 (all subsequent frames)")
    expect(wf["506"]["inputs"].get("select_every_nth") == 1,
           "node 506 select_every_nth must be 1")
    expect(wf["20"]["inputs"].get("select_every_nth") == 1,
           "node 20 select_every_nth must be 1")
    expect(wf["504"]["inputs"].get("inputcount") == 2,
           "node 504 inputcount must be 2")
    expect(wf["504"]["inputs"].get("image_1") == ["506", 0],
           "node 504 image_1 must be 506")
    expect(wf["504"]["inputs"].get("image_2") == ["20", 0],
           "node 504 image_2 must be 20")
    i507 = wf["507"]["inputs"]
    expect(i507.get("images") == ["504", 0],
           "node 507 images must come from combined batch 504")
    expect(i507.get("multiplier") == 8, "node 507 multiplier must be 8")
    expect(i507.get("remainder") == 1, "node 507 remainder must be 1")
    expect(wf["52"]["inputs"].get("image") == ["507", 0],
           "node 52 image must come from padded batch 507")
    i509 = wf["509"]["inputs"]
    expect(i509.get("expression") == "ceil(a / 32) * 32",
           "node 509 spatial padded-width expression mismatch")
    expect(i509.get("values.a") == ["52", 0],
           "node 509 source width must be from GetImageSize 52.0")
    i510 = wf["510"]["inputs"]
    expect(i510.get("expression") == "ceil(a / 32) * 32",
           "node 510 spatial padded-height expression mismatch")
    expect(i510.get("values.a") == ["52", 1],
           "node 510 source height must be from GetImageSize 52.1")
    i511 = wf["511"]["inputs"]
    expect(i511.get("expression") == "floor((a - b) / 2)",
           "node 511 spatial x-offset expression mismatch")
    expect(i511.get("values.a") == ["509", 1] and
           i511.get("values.b") == ["52", 0],
           "node 511 x-offset inputs must be padded width 509.1 and width 52.0")
    i512 = wf["512"]["inputs"]
    expect(i512.get("expression") == "floor((a - b) / 2)",
           "node 512 spatial y-offset expression mismatch")
    expect(i512.get("values.a") == ["510", 1] and
           i512.get("values.b") == ["52", 1],
           "node 512 y-offset inputs must be padded height 510.1 and height 52.1")
    i513 = wf["513"]["inputs"]
    expect(i513.get("image") == ["507", 0],
           "node 513 image must come from temporal-padded batch 507")
    expect(i513.get("left") == 0 and i513.get("right") == 0 and
           i513.get("top") == 0 and i513.get("bottom") == 0 and
           i513.get("extra_padding") == 0,
           "node 513 manual padding inputs must be 0 (target mode)")
    expect(i513.get("pad_mode") == "edge_pixel",
           "node 513 pad_mode must be edge_pixel")
    expect(i513.get("color") == "0, 0, 0", "node 513 color must be 0, 0, 0")
    expect(i513.get("target_width") == ["509", 1] and
           i513.get("target_height") == ["510", 1],
           "node 513 target width/height must come from 509.1/510.1")
    i514 = wf["514"]["inputs"]
    expect(i514.get("image") == ["47", 0],
           "node 514 image must come from VAEDecode 47")
    expect(i514.get("width") == ["52", 0] and i514.get("height") == ["52", 1],
           "node 514 restore width/height must come from original GetImageSize 52")
    expect(i514.get("x") == ["511", 1] and i514.get("y") == ["512", 1],
           "node 514 crop offsets must come from 511.1/512.1")
    i30 = wf["30"]["inputs"]
    expect(i30.get("width") == ["509", 1] and i30.get("height") == ["510", 1],
           "node 30 width/height must come from spatial padded 509.1/510.1")
    expect(i30.get("length") == ["52", 2],
           "node 30 length must come from padded GetImageSize 52.2")
    expect(i30.get("batch_size") == ["64", 0],
           "node 30 batch_size must come from node 64")
    i32 = wf["32"]["inputs"]
    expect(i32.get("frames_number") == ["52", 2],
           "node 32 frames_number must come from padded GetImageSize 52.2")
    expect(i32.get("frame_rate") == ["63", 0],
           "node 32 frame_rate must come from node 63")
    expect(i32.get("batch_size") == ["64", 0],
           "node 32 batch_size must come from node 64")
    expect(i32.get("audio_vae") == ["6", 0],
           "node 32 audio_vae must be node 6")
    i31 = wf["31"]["inputs"]
    expect(i31.get("positive") == ["12", 0] and i31.get("negative") == ["12", 1],
           "node 31 positive/negative must come from node 12")
    expect(i31.get("vae") == ["5", 0], "node 31 vae must be node 5")
    expect(i31.get("latent") == ["30", 0], "node 31 latent must be node 30")
    expect(i31.get("image") == ["513", 0],
           "node 31 image must come from spatial-padded node 513")
    expect(i31.get("frame_idx") == 0, "node 31 frame_idx must be 0")
    expect(i31.get("strength") == 1, "node 31 strength must be 1")
    expect(i31.get("latent_downscale_factor") == 1,
           "node 31 latent_downscale_factor must be 1")
    expect(i31.get("crop") == "disabled", "node 31 crop must be disabled")
    expect(i31.get("use_streaming") is False, "node 31 use_streaming must be false")
    expect(i31.get("use_tiled_encode") is False,
           "node 31 use_tiled_encode must be false")
    i12 = wf["12"]["inputs"]
    expect(i12.get("positive") == ["10", 0] and i12.get("negative") == ["11", 0],
           "node 12 positive/negative must come from nodes 10/11")
    expect(i12.get("frame_rate") == ["63", 0],
           "node 12 frame_rate must come from node 63")
    expect(wf["10"]["inputs"].get("text") == EXPECTED_PROMPT,
           "node 10 positive prompt mismatch")
    expect(wf["10"]["inputs"].get("clip") == ["4", 0],
           "node 10 clip must be node 4")
    expect(wf["11"]["inputs"].get("text") == EXPECTED_NEGATIVE,
           "node 11 negative prompt mismatch")
    expect(wf["11"]["inputs"].get("clip") == ["4", 0],
           "node 11 clip must be node 4")
    expect(wf["63"]["inputs"].get("value") == 24, "node 63 must be 24")
    expect(wf["64"]["inputs"].get("value") == 1, "node 64 must be 1")
    expect(wf["33"]["inputs"].get("video_latent") == ["31", 2],
           "node 33 video_latent must be node 31.2")
    expect(wf["33"]["inputs"].get("audio_latent") == ["32", 0],
           "node 33 audio_latent must be node 32")
    expect(wf["40"]["inputs"].get("model") == ["3", 0],
           "node 40 model must be node 3")
    expect(wf["40"]["inputs"].get("positive") == ["31", 0],
           "node 40 positive must be node 31")
    expect(wf["40"]["inputs"].get("negative") == ["31", 1],
           "node 40 negative must be node 31")
    expect(wf["40"]["inputs"].get("cfg") == 1, "node 40 cfg must be 1")
    expect(wf["41"]["inputs"].get("model") == ["3", 0],
           "node 41 model must be node 3")
    expect(wf["41"]["inputs"].get("scheduler") == "simple",
           "node 41 scheduler must be simple")
    expect(wf["41"]["inputs"].get("steps") == 8, "node 41 steps must be 8")
    expect(wf["41"]["inputs"].get("denoise") == 1, "node 41 denoise must be 1")
    expect(wf["42"]["inputs"].get("sampler_name") == "euler",
           "node 42 sampler must be euler")
    expect(wf["43"]["inputs"].get("noise_seed") == EXPECTED_SEED,
           "node 43 noise_seed mismatch")
    expect(wf["43"]["inputs"].get("control_after_generate", "fixed") == "fixed",
           "node 43 control_after_generate must be fixed or absent")
    expect(wf["44"]["inputs"].get("noise") == ["43", 0],
           "node 44 noise must be node 43")
    expect(wf["44"]["inputs"].get("guider") == ["40", 0],
           "node 44 guider must be node 40")
    expect(wf["44"]["inputs"].get("sampler") == ["42", 0],
           "node 44 sampler must be node 42")
    expect(wf["44"]["inputs"].get("sigmas") == ["41", 0],
           "node 44 sigmas must be node 41")
    expect(wf["44"]["inputs"].get("latent_image") == ["33", 0],
           "node 44 latent_image must be node 33")
    expect(wf["45"]["inputs"].get("av_latent") == ["44", 0],
           "node 45 av_latent must be node 44")
    expect(wf["46"]["inputs"].get("positive") == ["31", 0],
           "node 46 positive must be node 31")
    expect(wf["46"]["inputs"].get("negative") == ["31", 1],
           "node 46 negative must be node 31")
    expect(wf["46"]["inputs"].get("latent") == ["45", 0],
           "node 46 latent must be node 45")
    expect(wf["47"]["inputs"].get("samples") == ["46", 2],
           "node 47 samples must be node 46.2")
    expect(wf["47"]["inputs"].get("vae") == ["5", 0],
           "node 47 vae must be node 5")
    i508 = wf["508"]["inputs"]
    expect(i508.get("images") == ["514", 0],
           "node 508 images must come from spatial-crop node 514")
    expect(i508.get("original_batch_length") == ["507", 1],
           "node 508 original_batch_length must come from pad node 507.1")
    expect(wf["48"]["inputs"].get("images") == ["508", 0],
           "node 48 images must come from restore node 508")
    expect(isinstance(wf["48"]["inputs"].get("filename_prefix"), str),
           "node 48 filename_prefix must be a string")
    expect(wf["2"]["inputs"].get("model") == ["1", 0],
           "node 2 model must be node 1")
    expect(wf["2"]["inputs"].get("lora_name") == "LTX/LTX25_Ripple_v11.safetensors",
           "node 2 lora_name mismatch")
    expect(wf["2"]["inputs"].get("strength_model") == 1.35,
           "node 2 strength_model must be 1.35")
    expect(wf["3"]["inputs"].get("model") == ["2", 0],
           "node 3 model must be node 2")
    expect(wf["3"]["inputs"].get("attention") == "comfy kitchen attention",
           "node 3 attention mismatch")
    expect(wf["1"]["inputs"].get("unet_name")
           == "ltx-2.5-22b-distilled-transformer-comfy-int8-convrot.safetensors",
           "node 1 unet_name mismatch")
    expect(wf["4"]["inputs"].get("clip_name")
           == "gemma4-12b-with-proj-ltx-2.5-comfy-int8-convrot.safetensors",
           "node 4 clip_name mismatch")
    expect(wf["4"]["inputs"].get("type") == "ltxv", "node 4 type must be ltxv")
    expect(wf["5"]["inputs"].get("vae_name") == "ltx-2.5-video-vae-conv-bf16.safetensors",
           "node 5 vae_name mismatch")
    expect(wf["6"]["inputs"].get("vae_name") == "ltx-2.5-audio-vae-bf16.safetensors",
           "node 6 vae_name mismatch")


def load_workflow(path: str) -> Dict[str, Any]:
    with open(path, "rb") as fp:
        raw = fp.read()
    digest = sha256_bytes(raw)
    try:
        workflow = json.loads(raw.decode("utf-8"))
    except json.JSONDecodeError as exc:
        raise ValueError("workflow is not valid JSON: %s" % exc)
    validate_workflow(workflow)
    return workflow, digest


class ComfyClient:
    def __init__(self, server: str):
        self.server = server.rstrip("/")

    def request(self, path: str, data: Optional[Dict[str, Any]] = None,
                timeout: float = 60.0) -> bytes:
        headers = {}
        body = None
        if data is not None:
            body = json.dumps(data).encode("utf-8")
            headers["Content-Type"] = "application/json"
        request = urllib.request.Request(self.server + path, data=body,
                                         headers=headers)
        try:
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return response.read()
        except urllib.error.HTTPError as exc:
            detail = exc.read().decode("utf-8", "replace")[:3000]
            raise RuntimeError("HTTP %s %s: %s" % (exc.code, path, detail))

    def get_json(self, path: str, timeout: float = 30.0) -> Dict[str, Any]:
        raw = self.request(path, None, timeout)
        try:
            return json.loads(raw.decode("utf-8")) if raw else {}
        except json.JSONDecodeError as exc:
            raise RuntimeError("invalid JSON from %s: %s" % (path, exc))

    def post_json(self, path: str, body: Dict[str, Any],
                  timeout: float = 120.0) -> Dict[str, Any]:
        raw = self.request(path, body, timeout)
        try:
            return json.loads(raw.decode("utf-8")) if raw else {}
        except json.JSONDecodeError as exc:
            raise RuntimeError("invalid JSON from %s: %s" % (path, exc))

    def download(self, image: Dict[str, Any], timeout: float = 300.0) -> bytes:
        query = urllib.parse.urlencode({
            "filename": image.get("filename", ""),
            "subfolder": image.get("subfolder", "") or "",
            "type": image.get("type", "output") or "output",
        })
        return self.request("/view?" + query, None, timeout)

    def object_choices(self, cls: str, input_name: str) -> Optional[List[str]]:
        data = self.get_json("/object_info/" + urllib.parse.quote(cls, safe=""),
                             timeout=60)
        spec = data.get(cls)
        if not isinstance(spec, dict):
            raise RuntimeError("server has no class %s" % cls)
        required = spec.get("input", {}).get("required", {})
        requirement = required.get(input_name)
        if requirement is None:
            raise RuntimeError("%s has no required input %s" % (cls, input_name))
        choices = requirement[0] if requirement else None
        return choices if isinstance(choices, list) else None


def preflight(client: ComfyClient, workflow: Dict[str, Any], log: Logger,
              run_id: str) -> None:
    queue = client.get_json("/queue")
    running = queue.get("queue_running") or []
    pending = queue.get("queue_pending") or []
    if running or pending:
        raise RuntimeError("ComfyUI queue is not empty: running=%d pending=%d"
                           % (len(running), len(pending)))
    for node_id, cls, input_name in MODEL_CHECKS:
        name = workflow[node_id]["inputs"].get(input_name)
        choices = client.object_choices(cls, input_name)
        if choices is not None and name not in choices:
            raise RuntimeError("model %r is absent from %s.%s"
                               % (name, cls, input_name))
    for class_name in sorted({v["class_type"] for v in workflow.values()}):
        if class_name in ("VHS_LoadImagesPath", "SaveImage"):
            continue
        data = client.get_json("/object_info/" + urllib.parse.quote(class_name, safe=""),
                               timeout=60)
        if class_name not in data:
            raise RuntimeError("server lacks node class %s" % class_name)
    log("SERVER preflight OK; queue empty; LTX models/classes available; "
        "run_id=%s" % run_id)


def delete_prefix(output_dir: str, prefix: str) -> int:
    removed = 0
    if not prefix or os.sep in prefix or prefix in (".", ".."):
        raise ValueError("unsafe output prefix: %r" % prefix)
    directory = os.path.abspath(output_dir)
    if not os.path.isdir(directory):
        return 0
    for name in os.listdir(directory):
        if name.startswith(prefix) and os.path.isfile(os.path.join(directory, name)):
            try:
                os.unlink(os.path.join(directory, name))
                removed += 1
            except FileNotFoundError:
                pass
    return removed


def cancel_prompt(client: ComfyClient, prompt_id: str, log: Logger) -> None:
    try:
        client.post_json("/queue", {"delete": [prompt_id]}, timeout=30)
    except Exception as exc:
        log("  WARN delete queue %s: %s" % (prompt_id, exc))
    try:
        queue = client.get_json("/queue", timeout=30)
        running_ids = []
        for item in queue.get("queue_running") or []:
            if isinstance(item, list) and len(item) > 1:
                running_ids.append(item[1])
            elif isinstance(item, dict):
                running_ids.append(item.get("prompt_id"))
        if prompt_id in running_ids:
            client.post_json("/interrupt", {}, timeout=30)
            log("  INTERRUPT sent for %s" % prompt_id)
            for _ in range(30):
                q = client.get_json("/queue", timeout=30)
                if not (q.get("queue_running") or q.get("queue_pending")):
                    break
                time.sleep(1.0)
    except Exception as exc:
        log("  WARN cancel %s: %s" % (prompt_id, exc))


def run_job(client: ComfyClient, base_workflow: Dict[str, Any],
            first_dir: str, second_dir: str, prefix: str,
            timeout_s: float, output_dir: str, log: Logger
            ) -> Tuple[List[Tuple[Dict[str, Any], bytes]], float]:
    workflow = json.loads(json.dumps(base_workflow))
    workflow["506"]["inputs"]["directory"] = host_to_comfy_checked(first_dir)
    workflow["20"]["inputs"]["directory"] = host_to_comfy_checked(second_dir)
    workflow["48"]["inputs"]["filename_prefix"] = prefix
    submitted = client.post_json("/prompt", {
        "prompt": workflow,
        "client_id": "ltx_prop_" + uuid.uuid4().hex,
    }, timeout=120)
    if submitted.get("node_errors") or submitted.get("error"):
        raise RuntimeError("prompt rejected: %s"
                           % json.dumps(submitted, ensure_ascii=False)[:3000])
    prompt_id = submitted.get("prompt_id")
    if not prompt_id:
        raise RuntimeError("no prompt_id returned: %s" % submitted)
    started = time.time()
    try:
        while time.time() - started < timeout_s:
            history = client.get_json("/history/" + prompt_id, timeout=30)
            if history:
                item = history.get(prompt_id) or next(iter(history.values()))
                status = item.get("status") or {}
                if status.get("status_str") == "error" or any(
                        isinstance(msg, list) and msg and msg[0] == "execution_error"
                        for msg in status.get("messages", [])):
                    raise RuntimeError("execution error: %s"
                                       % json.dumps(status, ensure_ascii=False)[:3000])
                if not status.get("completed"):
                    time.sleep(2.0)
                    continue
                node_out = (item.get("outputs") or {}).get("48") or {}
                images = node_out.get("images") or []
                if not images:
                    raise RuntimeError("no images on output node 48")
                images = sorted(images, key=lambda im: im.get("filename", ""))
                downloaded = []
                for image in images:
                    data = client.download(image, timeout=300)
                    downloaded.append((image, data))
                return downloaded, round(time.time() - started, 2)
            time.sleep(2.0)
        raise RuntimeError("timeout waiting for %s after %.0fs"
                           % (prompt_id, timeout_s))
    except Exception:
        cancel_prompt(client, prompt_id, log)
        raise
    finally:
        removed = delete_prefix(output_dir, prefix)
        if removed:
            log("  PRUNED prefix=%s files=%d" % (prefix, removed))


def validate_outputs(downloaded: List[Tuple[Dict[str, Any], bytes]],
                     first_info: PngInfo) -> List[PngInfo]:
    if not downloaded:
        raise OutputValidationError("no output images downloaded")
    infos = []
    for image, data in downloaded:
        info = validate_final_png(data, first_info)
        infos.append(info)
    return infos


def write_outputs(target_dir: str, downloaded: List[Tuple[Dict[str, Any], bytes]],
                  run_id: str) -> int:
    os.makedirs(target_dir, exist_ok=True)
    total = 0
    for index, (_image, data) in enumerate(downloaded):
        path = os.path.join(target_dir, "frame_%03d.png" % index)
        write_atomic(path, data, run_id)
        total += len(data)
    return total


def normalize_member(member: str) -> str:
    member = member.strip().lstrip("/")
    if member.startswith("WSA/"):
        member = member[4:]
    if not member or os.path.isabs(member) or ".." in member.split(os.sep):
        raise ValueError("unsafe member path: %r" % member)
    return member.replace("\\", "/")


def discover_members(first_pack_root: str, second_pack_root: str) -> List[str]:
    first_wsa = os.path.join(first_pack_root, "WSA")
    second_wsa = os.path.join(second_pack_root, "WSA")
    if not os.path.isdir(first_wsa) or not os.path.isdir(second_wsa):
        raise RuntimeError("WSA pack roots missing: %s / %s"
                           % (first_wsa, second_wsa))
    members = set()
    for dirpath, _dirnames, filenames in os.walk(first_wsa):
        if any(name.lower().endswith(".png") for name in filenames):
            rel = os.path.relpath(dirpath, first_wsa)
            second_dir = os.path.join(second_wsa, rel)
            if os.path.isdir(second_dir) and any(
                    os.path.isfile(os.path.join(second_dir, n))
                    and n.lower().endswith(".png")
                    for n in os.listdir(second_dir)):
                members.add(rel.replace(os.sep, "/"))
    return sorted(members)


def resolve_job(args: argparse.Namespace) -> Tuple[str, str, str, str, str]:
    """Return (scenario, first_dir, second_dir, out_root, member)."""
    scenario = args.scenario or "custom"
    first_dir = args.first_dir
    second_dir = args.second_dir
    out_root = args.out
    member = args.member
    if args.scenario:
        cfg = SCENARIOS[args.scenario]
        if not first_dir:
            first_dir = os.path.join(LOLBUILD_ROOT, cfg["first_pack"], "WSA",
                                     normalize_member(member)) if member else None
        if not second_dir:
            second_dir = os.path.join(LOLBUILD_ROOT, cfg["second_pack"], "WSA",
                                      normalize_member(member)) if member else None
        if not out_root:
            out_root = os.path.join(LOLBUILD_ROOT, cfg["out_pack"])
    if args.member and first_dir and second_dir:
        member = normalize_member(args.member)
        first_dir = os.path.join(first_dir, member) if os.path.basename(first_dir) != member else first_dir
        second_dir = os.path.join(second_dir, member) if os.path.basename(second_dir) != member else second_dir
    if first_dir and second_dir and not member:
        base1 = os.path.basename(os.path.abspath(first_dir).rstrip(os.sep))
        base2 = os.path.basename(os.path.abspath(second_dir).rstrip(os.sep))
        if base1 != base2:
            raise RuntimeError("first/second directories have different member names: "
                               "%r / %r" % (base1, base2))
        member = base1
    if first_dir and second_dir:
        if not out_root:
            raise RuntimeError("--out is required for explicit --first-dir/--second-dir")
        return scenario, os.path.abspath(first_dir), os.path.abspath(second_dir), \
            os.path.abspath(out_root), normalize_member(member)
    if not args.scenario:
        raise RuntimeError("choose --scenario or pass both --first-dir and --second-dir")
    cfg = SCENARIOS[args.scenario]
    first_root = os.path.join(LOLBUILD_ROOT, cfg["first_pack"])
    second_root = os.path.join(LOLBUILD_ROOT, cfg["second_pack"])
    if not out_root:
        out_root = os.path.join(LOLBUILD_ROOT, cfg["out_pack"])
    if args.member:
        m = normalize_member(args.member)
        return scenario, os.path.join(first_root, "WSA", m), \
            os.path.join(second_root, "WSA", m), os.path.abspath(out_root), m
    raise RuntimeError("specify --member <name> or use explicit --first-dir/--second-dir")


def resolve_jobs(args: argparse.Namespace) -> List[Tuple[str, str, str, str, str]]:
    """Return the list of (scenario, first_dir, second_dir, out_root, member)."""
    if args.member or args.first_dir or args.second_dir:
        scenario, first_dir, second_dir, out_root, member = resolve_job(args)
        return [(scenario, first_dir, second_dir, out_root, member)]
    if not args.scenario:
        raise RuntimeError("choose --scenario or pass both --first-dir and --second-dir")
    cfg = SCENARIOS[args.scenario]
    first_root = os.path.join(LOLBUILD_ROOT, cfg["first_pack"])
    second_root = os.path.join(LOLBUILD_ROOT, cfg["second_pack"])
    out_root = os.path.abspath(args.out) if args.out else \
        os.path.abspath(os.path.join(LOLBUILD_ROOT, cfg["out_pack"]))
    jobs = []
    for member in discover_members(first_root, second_root):
        jobs.append((args.scenario,
                     os.path.join(first_root, "WSA", member),
                     os.path.join(second_root, "WSA", member),
                     out_root, member))
    if not jobs:
        raise RuntimeError("no common WSA members found in both packs")
    return jobs


def parse_args(argv: Optional[List[str]] = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run the LTX-2.5 propagation workflow on two directories.")
    parser.add_argument("--scenario", choices=sorted(SCENARIOS),
                        help="named test scenario: minimax_seedvr, minimax_qwen, qwen_seedvr, qwen_qwen")
    parser.add_argument("--first-dir", default=None,
                        help="host directory of the first frame (node 506; cap=1)")
    parser.add_argument("--second-dir", default=None,
                        help="host directory of subsequent frames (node 20; skip first)")
    parser.add_argument("--out", default=None,
                        help="output pack root (default: ltx_prop_<scenario>)")
    parser.add_argument("--member", default=None,
                        help="member directory under WSA (e.g. ACCEPT.WSA)")
    parser.add_argument("--workflow", default=DEFAULT_WORKFLOW,
                        help="corrected LTX API workflow JSON")
    parser.add_argument("--server", default=DEFAULT_SERVER,
                        help="ComfyUI API base URL")
    parser.add_argument("--comfy-output-dir", default=DEFAULT_COMFY_OUTPUT_DIR,
                        help="host path of ComfyUI output dir pruned per job")
    parser.add_argument("--frame-timeout", type=float, default=3600.0,
                        help="seconds to wait for one propagation job")
    parser.add_argument("--retries", type=int, default=1,
                        help="extra attempts after a failed job")
    parser.add_argument("--max-failures", type=int, default=3,
                        help="stop batch after this many failed members")
    parser.add_argument("--dry-run", action="store_true",
                        help="validate workflow/inputs and print plan; contact nothing")
    parser.add_argument("--force", action="store_true",
                        help="rerun even if output frame_000.png already exists")
    parser.add_argument("--log", default="", help="optional log file")
    return parser.parse_args(argv)


def main(argv: Optional[List[str]] = None) -> int:
    args = parse_args(argv)
    log = Logger(args.log)
    try:
        jobs = resolve_jobs(args)
        workflow, workflow_sha = load_workflow(os.path.abspath(args.workflow))
        plans = []
        for scenario, first_dir, second_dir, out_root, member in jobs:
            first_all, second_all, first_used, second_used = selected_files(
                first_dir, second_dir)
            first_info = read_png_info(os.path.join(first_dir, first_used[0]))
            if first_info is None:
                raise RuntimeError("first frame is not a valid PNG: %s"
                                   % first_used[0])
            expected_frames = expected_output_frames(len(second_used))
            target_dir = safe_join(out_root, os.path.join("WSA", member))
            existing = [n for n in list_png_files(target_dir)
                        if n.startswith("frame_")] if os.path.isdir(target_dir) else []
            log("LTX_PROP_START scenario=%s member=%s first_dir=%s second_dir=%s "
                "out=%s workflow=%s sha=%s seed=%d noise_control=fixed "
                "node506_cap=1 node20_skip=1 first_total=%d first_used=%s "
                "second_total=%d second_used=%d expected_frames=%d first_dims=%dx%d"
                % (scenario, member, first_dir, second_dir, out_root,
                   os.path.abspath(args.workflow), workflow_sha, EXPECTED_SEED,
                   len(first_all), first_used[0], len(second_all),
                   len(second_used), expected_frames, first_info.width,
                   first_info.height))
            log("  FIRST_DIRECTORY count=%d cap=1 -> uses ONLY %s"
                % (len(first_all), first_used[0]))
            log("  SECOND_DIRECTORY count=%d skip_first=1 -> uses %d files: %s .. %s"
                % (len(second_all), len(second_used), second_used[0], second_used[-1]))
            if args.dry_run:
                log("DRYRUN_DONE target=%s member=%s expected_frames=%d existing=%d"
                    % (target_dir, member, expected_frames, len(existing)))
            plans.append({
                "scenario": scenario, "member": member, "first_dir": first_dir,
                "second_dir": second_dir, "out_root": out_root,
                "first_used": first_used,
                "second_used": second_used, "first_info": first_info,
                "expected_frames": expected_frames, "target_dir": target_dir,
                "existing": existing,
            })
        if args.dry_run:
            work = sum(1 for p in plans if not (p["existing"] and not args.force))
            skipped = len(plans) - work
            log("LTX_PROP_PLAN jobs=%d work=%d skipped=%d"
                % (len(plans), work, skipped))
            return 0
        active = [p for p in plans
                  if not (p["existing"] and not args.force)]
        client = ComfyClient(args.server)
        run_id = uuid.uuid4().hex[:12]
        if active:
            preflight(client, workflow, log, run_id)
        started = time.time()
        produced = skipped = failed = 0
        bytes_sum = 0
        for plan in plans:
            scenario = plan["scenario"]
            member = plan["member"]
            target_dir = plan["target_dir"]
            first_dir = plan["first_dir"]
            second_dir = plan["second_dir"]
            if plan["existing"] and not args.force:
                skipped += 1
                log("SKIP_EXISTS scenario=%s member=%s target=%s frames=%d"
                    % (scenario, member, target_dir, len(plan["existing"])))
                continue
            last_error: Optional[str] = None
            total_bytes = 0
            for attempt in range(1, args.retries + 2):
                try:
                    prefix = "ltx_prop_tmp_%s_%s_%s" % (
                        run_id, scenario, re.sub(r"[^A-Za-z0-9_.-]", "_", member))
                    downloaded, secs = run_job(
                        client, workflow, first_dir, second_dir, prefix,
                        args.frame_timeout, args.comfy_output_dir, log)
                    if len(downloaded) != plan["expected_frames"]:
                        raise OutputValidationError(
                            "output frame count %d != restored original %d "
                            "(first 1 + second loader skip=1 %d subsequent frames; "
                            "padded grid %d)"
                            % (len(downloaded), plan["expected_frames"],
                               len(plan["second_used"]),
                               padded_ltx_frames(plan["expected_frames"])))
                    infos = validate_outputs(downloaded, plan["first_info"])
                    os.makedirs(target_dir, exist_ok=True)
                    old_frames = [n for n in os.listdir(target_dir)
                                  if n.startswith("frame_") and n.endswith(".png")]
                    for name in old_frames:
                        os.unlink(os.path.join(target_dir, name))
                    total_bytes = write_outputs(target_dir, downloaded, run_id)
                    bytes_sum += total_bytes
                    produced += 1
                    log("DONE scenario=%s member=%s frames=%d bytes=%d sec=%.2f "
                        "dims=%dx%d colour_types=%s first_sha=%s target=%s"
                        % (scenario, member, len(downloaded), total_bytes, secs,
                           infos[0].width, infos[0].height,
                           ",".join(sorted({str(i.colour_type) for i in infos})),
                           sha256_file(os.path.join(first_dir, plan["first_used"][0])),
                           target_dir))
                    last_error = None
                    break
                except OutputValidationError as exc:
                    last_error = "output validation: %s" % exc
                    log("ERROR attempt=%d/%d %s" % (attempt, args.retries + 1,
                                                   last_error))
                    break
                except Exception as exc:
                    last_error = str(exc).replace("\n", " ")[:800]
                    log("ERROR attempt=%d/%d %s" % (attempt, args.retries + 1,
                                                   last_error))
                    time.sleep(2.0)
            if last_error is not None:
                failed += 1
                log("FAILED scenario=%s member=%s error=%s" % (
                    scenario, member, last_error))
                if failed >= args.max_failures:
                    log("STOP failed=%d max_failures=%d" % (failed, args.max_failures))
                    break
        elapsed = time.time() - started
        log("LTX_PROP_DONE jobs=%d produced=%d skipped=%d failed=%d bytes=%d "
            "elapsed=%.1f" % (len(plans), produced, skipped, failed, bytes_sum, elapsed))
        return 0 if failed == 0 else 1
    finally:
        log.close()


if __name__ == "__main__":
    sys.exit(main())
