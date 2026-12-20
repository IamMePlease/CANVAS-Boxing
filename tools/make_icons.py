#!/usr/bin/env python3
"""Generate launcher icons (PNG) - binary assets are not committed, CI runs this."""
from PIL import Image, ImageDraw

def draw(size, bg=True):
    img = Image.new("RGBA", (size, size), (18, 18, 24, 255) if bg else (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = size / 512.0
    # gold championship belt strap
    d.rounded_rectangle([40*s, 300*s, 472*s, 420*s], radius=30*s, fill=(140, 20, 30, 255))
    d.rounded_rectangle([40*s, 300*s, 472*s, 420*s], radius=30*s, outline=(217, 166, 46, 255), width=max(2, int(10*s)))
    # centre plate
    d.ellipse([176*s, 270*s, 336*s, 450*s], fill=(217, 166, 46, 255), outline=(120, 85, 10, 255), width=max(2, int(8*s)))
    d.ellipse([216*s, 310*s, 296*s, 410*s], fill=(32, 48, 64, 255))
    # side plates
    for x in (80, 380):
        d.ellipse([x*s, 320*s, (x+60)*s, 400*s], fill=(217, 166, 46, 255))
    # red glove
    d.rounded_rectangle([156*s, 60*s, 356*s, 300*s], radius=90*s, fill=(190, 30, 40, 255))
    d.rounded_rectangle([300*s, 170*s, 400*s, 300*s], radius=50*s, fill=(170, 25, 35, 255))
    d.rectangle([156*s, 260*s, 356*s, 310*s], fill=(240, 240, 240, 255))
    return img

draw(512).save("icon.png")
draw(512).save("icon_512.png")
draw(192).save("icon_192.png")
draw(432, bg=False).save("icon_fg.png")
Image.new("RGBA", (432, 432), (18, 18, 24, 255)).save("icon_bg.png")
print("icons written")
