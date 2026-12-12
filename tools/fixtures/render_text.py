#!/usr/bin/env python3
# Renders self-made OCR test fixtures with the bundled Noto fonts (SIL OFL-1.1).
# Usage: render_text.py <font.ttf> <text-file> <out.png> [--size 40] [--rotate 0]
import argparse

from PIL import Image, ImageDraw, ImageFont


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("font")
    parser.add_argument("text")
    parser.add_argument("out")
    parser.add_argument("--size", type=int, default=40)
    parser.add_argument("--rotate", type=int, default=0)
    args = parser.parse_args()

    with open(args.text, encoding="utf-8") as f:
        lines = f.read().strip().splitlines()
    font = ImageFont.truetype(args.font, args.size)
    line_height = int(args.size * 1.6)
    width = max(int(font.getlength(line)) for line in lines) + 2 * args.size
    height = line_height * len(lines) + 2 * args.size
    image = Image.new("L", (width, height), 255)
    draw = ImageDraw.Draw(image)
    for i, line in enumerate(lines):
        draw.text((args.size, args.size + i * line_height), line, font=font, fill=0)
    if args.rotate:
        image = image.rotate(args.rotate, expand=True, fillcolor=255)
    image.save(args.out)


if __name__ == "__main__":
    main()
