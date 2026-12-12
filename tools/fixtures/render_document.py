#!/usr/bin/env python3
# Synthetic "page on a desk" photo for document-detection tests.
import sys

from PIL import Image, ImageDraw

img = Image.new("RGB", (800, 600), (70, 60, 50))
draw = ImageDraw.Draw(img)
draw.polygon([(150, 90), (640, 120), (690, 520), (110, 480)], fill=(245, 245, 240))
for i in range(8):
    y = 160 + i * 38
    draw.line([(190, y), (600, y + 4)], fill=(40, 40, 40), width=6)
img.save(sys.argv[1])
