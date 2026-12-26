"""The nodes of the port: the upscale that keeps the alpha.

The node of ComfyUI ("Upscale Image (using Model)") separates the alpha of
the picture and gives the RGB to the model, then it makes the alpha bigger
with the bilinear filter: the transparent parts of the picture come black.
The models of the pixel art that are trained with the alpha
(4x_PocketMonsters-Alpha and the other of Joey) want the RGBA in one pass:
the first layer of them takes 4 channels.

The package has the two nodes that serve it:

* **Load Image (RGBA)** -- the node of ComfyUI gives the picture without the
  alpha, this one reads the file as it is;
* **Upscale Image (using Model, with the alpha)** -- it gives the whole
  picture to the model when the model takes four channels, and it keeps the
  alpha with the nearest neighbour when the model takes three.  It does the
  tiling itself: the helper of ComfyUI (comfy.utils.tiled_scale) builds the
  picture of the result with three channels and cannot carry the alpha.
"""

from .nodes import UpscaleImageWithAlphaModel, LoadImageRGBA

NODE_CLASS_MAPPINGS = {
    "UpscaleImageWithAlphaModel": UpscaleImageWithAlphaModel,
    "LoadImageRGBA": LoadImageRGBA,
}
NODE_DISPLAY_NAME_MAPPINGS = {
    "UpscaleImageWithAlphaModel": "Upscale Image (using Model, with the alpha)",
    "LoadImageRGBA": "Load Image (RGBA)",
}
