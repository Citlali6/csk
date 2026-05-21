from pathlib import Path
from PIL import Image
import argparse

def rgb888_to_rgb565(r, g, b):
    return ((r >> 3) << 11) | ((g >> 2) << 5) | (b >> 3)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("input")
    parser.add_argument("output")
    parser.add_argument("--width", type=int, default=800)
    parser.add_argument("--height", type=int, default=600)
    args = parser.parse_args()

    img = Image.open(args.input).convert("RGB").resize((args.width, args.height))
    out = Path(args.output)
    with out.open("w", encoding="ascii") as f:
        for y in range(args.height):
            for x in range(args.width):
                r, g, b = img.getpixel((x, y))
                f.write(f"{rgb888_to_rgb565(r, g, b):04x}\n")

if __name__ == "__main__":
    main()
