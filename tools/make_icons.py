#!/usr/bin/env python3
"""Generate launcher icons from the remastered CANVAS icon art.

Binary assets are not committed, so the master art travels as base64 text
(tools/icon_master.b64, red glove over gold championship belt) and CI
runs this to produce the PNGs. Adaptive foreground keeps the subject
inside the safe zone; background is a blurred, darkened full-bleed of
the same art so masked icons still read as one picture.
"""
import base64
import io
import os

from PIL import Image, ImageEnhance, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(HERE, "icon_master.b64"), "rb") as fh:
    master = Image.open(io.BytesIO(base64.b64decode(fh.read()))).convert("RGB")


def square(size):
    return master.resize((size, size), Image.LANCZOS)


def foreground(size):
    # Subject inside the adaptive-icon safe zone (~66% centre circle).
    inner = int(size * 0.64)
    art = master.resize((inner, inner), Image.LANCZOS).convert("RGBA")
    # Feather the art's edges so no square seam shows over the background.
    feather = max(6, inner // 14)
    alpha = Image.new("L", (inner, inner), 255)
    px = alpha.load()
    for y in range(inner):
        for x in range(inner):
            edge = min(x, y, inner - 1 - x, inner - 1 - y)
            if edge < feather:
                px[x, y] = int(255 * edge / feather)
    art.putalpha(alpha)
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    img.paste(art, ((size - inner) // 2, (size - inner) // 2))
    return img


def background(size):
    bg = master.resize((size, size), Image.LANCZOS)
    bg = bg.filter(ImageFilter.GaussianBlur(radius=size / 28.0))
    bg = ImageEnhance.Brightness(bg).enhance(0.55)
    return bg.convert("RGBA")


square(512).save("icon.png")
square(512).save("icon_512.png")
square(192).save("icon_192.png")
foreground(432).save("icon_fg.png")
background(432).save("icon_bg.png")
print("icons written")
