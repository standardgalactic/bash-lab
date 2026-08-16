#!/usr/bin/env python3
"""
typewriter_empirical.py

Enhanced typewriter ASCII art that measures actual glyph ink density
from font rendering rather than using manually-ordered character sets.

This creates font-specific, empirical character ordering based on
measured ink coverage.
"""

from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageOps
import argparse
import os


def measure_glyph_density(char, font, cell_width=10, cell_height=20):
    """
    Render a character and measure its ink density (0.0 to 1.0).
    
    Returns:
        float: Proportion of black pixels in the character cell
    """
    # Create image for rendering
    img = Image.new('L', (cell_width, cell_height), color=255)
    draw = ImageDraw.Draw(img)
    
    # Draw the character
    try:
        draw.text((0, 0), char, fill=0, font=font)
    except Exception:
        # If character can't be rendered, return 0
        return 0.0
    
    # Count black pixels
    pixels = list(img.getdata())
    total_pixels = len(pixels)
    
    # Calculate ink coverage (darkness)
    ink_sum = sum(255 - p for p in pixels)
    max_ink = 255 * total_pixels
    
    density = ink_sum / max_ink if max_ink > 0 else 0.0
    
    return density


def build_empirical_palette(font, charset=None, cell_width=10, cell_height=20):
    """
    Build a palette by measuring actual glyph ink density.
    
    Returns:
        list: Characters sorted by ink density (light to dark)
        dict: Character -> density mapping
    """
    if charset is None:
        # Default character set for typewriter art
        charset = (
            " '`\".,;:_-!|/\\()[]{}+=*<>?~"
            "abcdefghijklmnopqrstuvwxyz"
            "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
            "0123456789"
            "&%@#"
        )
    
    # Measure density for each character
    densities = {}
    
    for char in charset:
        density = measure_glyph_density(char, font, cell_width, cell_height)
        densities[char] = density
    
    # Sort by density (ascending)
    sorted_chars = sorted(densities.keys(), key=lambda c: densities[c])
    
    return sorted_chars, densities


def luminance_to_char_empirical(value, palette, gamma=1.0):
    """
    Convert pixel brightness to character using empirical palette.
    
    value: 0 = black, 255 = white
    """
    brightness = value / 255.0
    brightness = brightness ** gamma
    darkness = 1.0 - brightness
    
    index = round(darkness * (len(palette) - 1))
    index = max(0, min(index, len(palette) - 1))
    
    return palette[index]


def image_to_typewriter_empirical(
    image_path,
    font_path=None,
    font_size=12,
    width=120,
    aspect=0.50,
    contrast=1.5,
    gamma=1.0,
    invert=False,
    charset=None,
    show_palette=False,
):
    """
    Convert image to typewriter art using empirical glyph measurements.
    """
    # Load or use default font
    if font_path and os.path.exists(font_path):
        font = ImageFont.truetype(font_path, font_size)
    else:
        try:
            # Try to load a monospace font
            font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", font_size)
        except Exception:
            try:
                font = ImageFont.truetype("/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf", font_size)
            except Exception:
                # Fall back to default
                font = ImageFont.load_default()
    
    # Build empirical palette
    cell_width = font_size // 2
    cell_height = font_size
    
    palette, densities = build_empirical_palette(
        font, 
        charset=charset,
        cell_width=cell_width,
        cell_height=cell_height
    )
    
    if show_palette:
        print("Empirical Character Palette (light → dark):")
        print("-" * 60)
        for i, char in enumerate(palette):
            density = densities[char]
            bar = "█" * int(density * 40)
            display_char = char if char != ' ' else '␣'
            print(f"{i:3d}  '{display_char}'  {density:.4f}  {bar}")
        print("-" * 60)
        print()
    
    # Load and process image
    img = Image.open(image_path)
    
    if img.mode == "RGBA":
        background = Image.new("RGBA", img.size, "white")
        background.alpha_composite(img)
        img = background.convert("RGB")
    
    img = ImageOps.grayscale(img)
    
    if invert:
        img = ImageOps.invert(img)
    
    img = ImageEnhance.Contrast(img).enhance(contrast)
    
    # Resize
    ratio = img.height / img.width
    height = max(1, round(width * ratio * aspect))
    img = img.resize((width, height), Image.Resampling.LANCZOS)
    
    # Convert to ASCII
    rows = []
    for y in range(height):
        row = []
        for x in range(width):
            value = img.getpixel((x, y))
            row.append(luminance_to_char_empirical(value, palette, gamma))
        rows.append("".join(row).rstrip())
    
    return "\n".join(rows), palette, densities


def main():
    parser = argparse.ArgumentParser(
        description="Convert image to typewriter art with empirical glyph measurement."
    )
    
    parser.add_argument("image", help="Input image file")
    parser.add_argument("-o", "--output", default="typewriter_empirical.txt")
    parser.add_argument("-w", "--width", type=int, default=120)
    
    parser.add_argument(
        "--font",
        help="Path to TTF font file (uses system monospace if not specified)"
    )
    
    parser.add_argument(
        "--font-size",
        type=int,
        default=12,
        help="Font size for glyph rendering (default: 12)"
    )
    
    parser.add_argument(
        "--aspect",
        type=float,
        default=0.50,
        help="Character cell aspect ratio correction (default: 0.50)"
    )
    
    parser.add_argument(
        "--contrast",
        type=float,
        default=1.5,
        help="Image contrast enhancement (default: 1.5)"
    )
    
    parser.add_argument(
        "--gamma",
        type=float,
        default=1.0,
        help="Tone distribution gamma (default: 1.0, try 0.7-1.5)"
    )
    
    parser.add_argument(
        "--charset",
        help="Custom character set to use (default: typewriter-style set)"
    )
    
    parser.add_argument(
        "--show-palette",
        action="store_true",
        help="Display the empirically-measured character palette"
    )
    
    parser.add_argument(
        "--invert",
        action="store_true",
        help="Invert image brightness"
    )
    
    args = parser.parse_args()
    
    art, palette, densities = image_to_typewriter_empirical(
        args.image,
        font_path=args.font,
        font_size=args.font_size,
        width=args.width,
        aspect=args.aspect,
        contrast=args.contrast,
        gamma=args.gamma,
        invert=args.invert,
        charset=args.charset,
        show_palette=args.show_palette,
    )
    
    with open(args.output, "w", encoding="utf-8") as f:
        f.write(art)
        f.write("\n")
    
    print(art)
    print(f"\nWritten to {args.output}")
    print(f"Used {len(palette)} characters with empirical ink density ordering")


if __name__ == "__main__":
    main()
