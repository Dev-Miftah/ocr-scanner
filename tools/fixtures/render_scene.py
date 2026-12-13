#!/usr/bin/env python3
# Renders a self-made "scene text" fixture: a bold word inside a thick dark ring on a textured
# coloured background, plus a small caption. Tesseract's layout analysis tends to treat the ring
# as a picture and skip the word, which the sparse-text second pass must recover.
# Usage: render_scene.py <font.ttf> <out.png> [--word SCAN]
import argparse
import random

from PIL import Image, ImageDraw, ImageFilter, ImageFont


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("font")
    parser.add_argument("out")
    parser.add_argument("--word", default="SCAN")
    parser.add_argument("--caption", default="example.org - 4815162342")
    parser.add_argument("--size", type=int, default=46)
    parser.add_argument("--stroke", type=int, default=2)
    args = parser.parse_args()

    random.seed(7)
    width, height = 380, 280
    image = Image.new("RGB", (width, height), (238, 214, 60))
    pixels = image.load()
    for y in range(height):
        for x in range(width):
            r, g, b = pixels[x, y]
            n = random.randint(-14, 14)
            pixels[x, y] = (r + n, g + n, b + n // 2)
    image = image.filter(ImageFilter.GaussianBlur(0.8))

    draw = ImageDraw.Draw(image)
    cx, cy, radius = 252, 118, 74
    draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=(250, 232, 110))
    draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), outline=(25, 25, 30), width=9)
    draw.line((cx + 50, cy + 56, cx + 102, cy + 136), fill=(25, 25, 30), width=16)

    # A stroke emboldens the regular weight; the bundled Noto set has no bold file.
    font = ImageFont.truetype(args.font, args.size)
    word_width = font.getlength(args.word)
    ink = (20, 20, 20)
    draw.text((cx - word_width / 2, cy - args.size * 0.65), args.word, font=font, fill=ink, stroke_width=args.stroke, stroke_fill=ink)

    small = ImageFont.truetype(args.font, 11)
    image.paste((255, 255, 255), (0, height - 18, width, height))
    caption_width = small.getlength(args.caption)
    draw.text(((width - caption_width) / 2, height - 16), args.caption, font=small, fill=(10, 10, 10))
    image.save(args.out)


if __name__ == "__main__":
    main()
