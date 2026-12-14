import os
import torch
import numpy as np
from PIL import Image
import folder_paths
import comfy.utils
import comfy.model_management


def _starts(total, tile, step):
    """The places of the tiles: they cover the whole picture."""
    if total <= tile:
        return [0]
    places = []
    pos = 0
    while pos + tile < total:
        places.append(pos)
        pos += step
    places.append(total - tile)
    return places


def _tiled_scale(in_img, model, scale, tile=512, overlap=48):
    """The upscale of a picture with any number of the channels.

    The helper of ComfyUI (comfy.utils.tiled_scale) builds the picture of
    the result with three channels, so it cannot carry the alpha in one
    pass.  This one works with the channels that come.
    """
    b, c, h, w = in_img.shape
    step = max(tile - 2 * overlap, 1)
    out = torch.empty((b, c, h * scale, w * scale), device=in_img.device, dtype=torch.float32)
    for y0 in _starts(h, tile, step):
        for x0 in _starts(w, tile, step):
            y1 = min(y0 + tile, h)
            x1 = min(x0 + tile, w)
            patch = in_img[:, :, y0:y1, x0:x1]
            res = model(patch.float())
            oy_in = overlap if y0 > 0 else 0
            oy_out = overlap if y1 < h else 0
            ox_in = overlap if x0 > 0 else 0
            ox_out = overlap if x1 < w else 0
            src_y0 = oy_in * scale
            src_y1 = res.shape[2] - oy_out * scale
            src_x0 = ox_in * scale
            src_x1 = res.shape[3] - ox_out * scale
            dst_y0 = (y0 + oy_in) * scale
            dst_y1 = (y1 - oy_out) * scale
            dst_x0 = (x0 + ox_in) * scale
            dst_x1 = (x1 - ox_out) * scale
            out[:, :, dst_y0:dst_y1, dst_x0:dst_x1] = res[:, :, src_y0:src_y1, src_x0:src_x1]
    return out


def _channels_of(upscale_model):
    """The number of the channels that the model takes: the first layer of
    it tells it (the models with the alpha in the box take four)."""
    model = getattr(upscale_model, "model", None)
    if model is None:
        return 3
    for module in model.modules():
        weight = getattr(module, "weight", None)
        if weight is not None and getattr(weight, "dim", lambda: 0)() == 4:
            return int(weight.shape[1])
    return 3


class LoadImageRGBA:
    """The load of a picture with the alpha.

    The node of ComfyUI ("Load Image") gives the picture without the alpha:
    the models that are trained with the alpha want the RGBA in one pass.
    This node reads the file as it is, with the four channels.
    """

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {"filename": ("STRING", {"default": ""})}}

    RETURN_TYPES = ("IMAGE",)
    FUNCTION = "load"
    CATEGORY = "image/loaders"

    def load(self, filename):
        path = filename
        if not os.path.isabs(path):
            path = os.path.join(folder_paths.get_input_directory(), filename)
        if not os.path.isfile(path):
            raise Exception("there is no such picture: " + path)
        with Image.open(path) as image:
            image = image.convert("RGBA")
            array = np.array(image).astype("float32") / 255.0
        tensor = torch.from_numpy(array).unsqueeze(0)
        return (tensor,)


class UpscaleImageWithAlphaModel:
    """The upscale of a picture with the alpha kept.

    The node of ComfyUI ("Upscale Image (using Model)") separates the alpha
    and gives the RGB to the model, then it makes the alpha bigger with the
    bilinear filter: the transparent parts of the picture come black.  The
    models of the pixel art that are trained with the alpha
    (4x_PocketMonsters-Alpha and the other of Joey) want the RGBA in one
    pass: the first layer of them takes 4 channels.

    This node gives the whole picture to the model when the model takes four
    channels, and it keeps the alpha with the nearest neighbour when the
    model takes three (the alpha of the pack of the game is 0 or 255, so the
    nearest neighbour keeps it exact and leaves no halo).
    """

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {"upscale_model": ("UPSCALE_MODEL",), "image": ("IMAGE",)}}

    RETURN_TYPES = ("IMAGE",)
    FUNCTION = "upscale"
    CATEGORY = "image/upscaling"

    def upscale(self, upscale_model, image):
        device = upscale_model.patcher.load_device
        in_img = image.movedim(-1, -3).to(device)
        channels = in_img.shape[1]
        wanted = _channels_of(upscale_model)
        alpha = None
        if wanted >= 4:
            if channels == 3:
                in_img = torch.cat([in_img, torch.ones_like(in_img[:, :1])], dim=1)
        else:
            if channels == 4:
                alpha = in_img[:, 3:4]
                in_img = in_img[:, :3]

        comfy.model_management.load_models_gpu([upscale_model.patcher], memory_required=0, force_full_load=True)

        tile = 512
        overlap = 48
        oom = True
        while oom:
            try:
                s = _tiled_scale(in_img, upscale_model, int(upscale_model.scale), tile=tile, overlap=overlap)
                oom = False
            except Exception as exc:
                comfy.model_management.raise_non_oom(exc)
                tile //= 2
                if tile < 128:
                    raise exc

        if alpha is not None:
            a = torch.nn.functional.interpolate(alpha, size=(s.shape[2], s.shape[3]), mode="nearest")
            s = torch.cat((s, a), dim=1)

        s = torch.clamp(s, min=0.0, max=1.0).to(comfy.model_management.intermediate_dtype())
        return (s.movedim(-3, -1),)
