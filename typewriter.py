#!/usr/bin/env python3

import argparse
import logging
import sys

try:
    from PIL import Image, ImageEnhance, ImageOps
except ImportError:
    print("ERROR: Pillow library not found.", file=sys.stderr)
    print("Install with: pip install Pillow", file=sys.stderr)
    sys.exit(1)


# ------------------------------------------------------------
# TYPEWRITER PALETTE
#
# Ordered approximately from least ink to most ink.
# Repeating characters gives them a larger tonal interval,
# which is useful for producing the strong vertical texture
# visible in typewriter/teleprinter art.
# ------------------------------------------------------------

PALETTE = [
    " ", " ",
    "'", "`",
    ".", ",",
    ":", ";",
    "-", "_",
    "!", "!",
    "|", "|", "|",
    "/", "\\",
    "(", ")",
    "+", "+", "+",
    "=", "=",
    "*", "*",
    "t", "f",
    "o", "e",
    "0", "O",
    "&",
    "%", "%",
    "@", "@", "@",
    "#", "#", "#", "#",
]


def luminance_to_char(value, gamma=1.0):
    """
    value: 0 = black, 255 = white

    Convert pixel brightness into an ink-density character.
    Dark pixels receive characters near the END of PALETTE.
    """

    brightness = value / 255.0

    # Gamma lets us redistribute the available characters.
    brightness = brightness ** gamma

    darkness = 1.0 - brightness

    index = round(darkness * (len(PALETTE) - 1))
    index = max(0, min(index, len(PALETTE) - 1))

    return PALETTE[index]


def image_to_typewriter(
    image_path,
    width=120,
    aspect=0.50,
    contrast=1.5,
    gamma=1.0,
    invert=False,
):
    try:
        img = Image.open(image_path)
    except FileNotFoundError:
        logging.error(f"Image file not found: {image_path}")
        sys.exit(66)
    except Exception as e:
        logging.error(f"Failed to open image: {e}")
        sys.exit(1)

    # Remove alpha against white.
    if img.mode == "RGBA":
        background = Image.new("RGBA", img.size, "white")
        background.alpha_composite(img)
        img = background.convert("RGB")

    img = ImageOps.grayscale(img)

    if invert:
        img = ImageOps.invert(img)

    img = ImageEnhance.Contrast(img).enhance(contrast)

    # Characters are normally taller than they are wide.
    ratio = img.height / img.width
    height = max(1, round(width * ratio * aspect))

    img = img.resize((width, height), Image.Resampling.LANCZOS)

    rows = []

    for y in range(height):
        row = []

        for x in range(width):
            value = img.getpixel((x, y))
            row.append(luminance_to_char(value, gamma))

        rows.append("".join(row).rstrip())

    return "\n".join(rows)


def main():
    parser = argparse.ArgumentParser(
        description="Convert an image into weighted typewriter ASCII art."
    )

    parser.add_argument("image")
    parser.add_argument("-o", "--output", default="typewriter.txt")
    parser.add_argument("-w", "--width", type=int, default=120)

    parser.add_argument(
        "--aspect",
        type=float,
        default=0.50,
        help="Character cell height correction (default 0.50)",
    )

    parser.add_argument(
        "--contrast",
        type=float,
        default=1.5,
    )

    parser.add_argument(
        "--gamma",
        type=float,
        default=1.0,
        help="Tone distribution. Try 0.7-1.5.",
    )

    parser.add_argument(
        "--invert",
        action="store_true",
    )
    
    parser.add_argument(
        "--verbose",
        action="store_true",
        help="Enable verbose logging",
    )

    args = parser.parse_args()
    
    # Configure logging
    logging.basicConfig(
        level=logging.DEBUG if args.verbose else logging.WARNING,
        format="%(asctime)s %(levelname)s %(message)s",
    )
    
    # Validate numeric arguments
    if args.width <= 0:
        logging.error("Width must be a positive integer")
        sys.exit(2)
    
    if args.contrast <= 0:
        logging.error("Contrast must be positive")
        sys.exit(2)
    
    if args.gamma <= 0:
        logging.error("Gamma must be positive")
        sys.exit(2)
    
    logging.info(f"Processing image: {args.image}")
    logging.info(f"Output width: {args.width} characters")

    art = image_to_typewriter(
        args.image,
        width=args.width,
        aspect=args.aspect,
        contrast=args.contrast,
        gamma=args.gamma,
        invert=args.invert,
    )

    try:
        with open(args.output, "w", encoding="utf-8") as f:
            f.write(art)
            f.write("\n")
    except Exception as e:
        logging.error(f"Failed to write output file: {e}")
        sys.exit(1)

    print(art)
    logging.info(f"Written to {args.output}")


if __name__ == "__main__":
    main()
