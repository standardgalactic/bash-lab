# Typewriter Art — Bash Pipeline Implementation

Pure Bash/ImageMagick/awk pipeline for converting images to weighted typewriter ASCII art.

## Philosophy

Unlike conventional ASCII art converters that use alphabetical ramps like ` .:-=+*#%@`, these tools treat typewriter characters as having both **measured ink weight** and **geometric properties**.

### Key Insights

1. **Character Repetition = Probability Weight**
   ```bash
   ramp="  ..'',::;;--__!!|||//\\\\((()))+++===***"
   ```
   Here `|` appears 3 times, giving it a larger tonal interval than single-occurrence characters.

2. **Geometric Matching**
   Characters have shapes that correspond to image features:
   - Vertical edges → `| ! l 1 I`
   - Horizontal edges → `- _ =`
   - Diagonals → `/ \`
   - Intersections/crossings → `+ # % @`
   - Dense blobs → `@ # 8`

3. **Deterministic Selection**
   ```awk
   k = ((x * 17 + y * 31) % length(chars)) + 1
   c = substr(chars, k, 1)
   ```
   Using coordinates for selection (not `rand()`) ensures the same image always produces identical output.

## Tools

### `typewriter.sh` — Basic Weighted Conversion

Simple brightness-to-character mapping with weighted ramps.

**Usage:**
```bash
./typewriter.sh image.jpg
./typewriter.sh image.jpg 140
./typewriter.sh image.jpg 160 > portrait.txt
```

**How it works:**
1. ImageMagick extracts image dimensions
2. Calculates output height with 0.5 aspect correction (characters are ~2× taller than wide)
3. Converts to grayscale, applies contrast stretch
4. Resizes to target dimensions
5. Outputs pixel data as text
6. awk maps brightness to weighted character ramp

**Example:**
```bash
# Delicate marks (like first reference image)
./typewriter.sh photo.jpg 160 > delicate.txt

# To increase contrast, edit the script and change:
#   -contrast-stretch 1%x1%
# to:
#   -contrast-stretch 2%x2%
```

### `typewriter-edge.sh` — Geometric Edge-Aware Conversion

Sophisticated version that matches character geometry to image structure using edge detection.

**Usage:**
```bash
./typewriter-edge.sh image.jpg
./typewriter-edge.sh image.jpg 150 > portrait.txt
```

**How it works:**
1. Generates grayscale version
2. Computes 4 edge directions using Sobel filters:
   - Horizontal (0°)
   - Vertical (90°)
   - Diagonal (45°)
   - Anti-diagonal (135°)
3. For each pixel, determines:
   - Darkness level (6 bands)
   - Dominant edge direction or intersection
4. Selects from direction-specific character set
5. Uses deterministic coordinate-based selection from weighted character pool

**Character Selection Logic:**
```
Darkness 0-25:   very light    →  "  .."
Darkness 25-60:  light         →  vertical: ".,;:'|!"
                                   horizontal: ".,;:-_"
                                   diagonal: ".,;:/\"
                                   intersection: ".,;:+*"
Darkness 60-100: medium-light  →  vertical: ":;-!|||l1"
                                   etc.
...
Darkness 225+:   very dark     →  "@@@#####88"
```

## Installation

```bash
# Install ImageMagick
sudo apt update
sudo apt install imagemagick

# Make scripts executable
chmod +x typewriter.sh typewriter-edge.sh

# Optional: add to PATH
mkdir -p ~/bin
ln -s $(pwd)/typewriter.sh ~/bin/
ln -s $(pwd)/typewriter-edge.sh ~/bin/
export PATH="$HOME/bin:$PATH"  # Add to ~/.bashrc
```

## Examples

### Basic Usage

```bash
# Quick preview at 120 columns
./typewriter.sh photo.jpg

# Wider output
./typewriter.sh photo.jpg 180 > wide.txt

# View in less
./typewriter.sh portrait.jpg 150 | less

# Save to file
./typewriter.sh landscape.jpg 200 > landscape.txt
```

### Edge-Aware Version

```bash
# Portrait with geometric character matching
./typewriter-edge.sh portrait.jpg 120 > portrait-edges.txt

# Architectural photo (emphasizes straight lines)
./typewriter-edge.sh building.jpg 160 > building.txt

# High-contrast face
./typewriter-edge.sh face.jpg 140 > face.txt
```

### Comparison

```bash
# Generate both versions side by side
./typewriter.sh photo.jpg 80 > basic.txt
./typewriter-edge.sh photo.jpg 80 > edges.txt

# View difference
diff -y basic.txt edges.txt | less
```

## Customization

### Adjusting Character Weights

Edit the `ramp` variable in `typewriter.sh`:

```bash
# More vertical texture (emphasize |)
ramp="  ..'',::;;--__!!|||||//\\\\((()))+++===***"

# Heavier overall
ramp="  ..::-|||//++===***ttooOO&&%%@@@#####"

# Minimal character set
ramp="  .,;-|/+=*#"
```

### Contrast Adjustment

In either script, modify the ImageMagick contrast-stretch:

```bash
# Subtle (preserves detail)
-contrast-stretch 0.5%x0.5%

# Default
-contrast-stretch 1%x1%

# Aggressive (high contrast, loses detail)
-contrast-stretch 3%x3%
```

### Aspect Ratio

The default 0.50 assumes terminal characters are 2:1 tall:wide. Adjust if needed:

```bash
# Slightly shorter
height=$(awk ... 'BEGIN { printf "%d", w * ih / iw * 0.45 }')

# Slightly taller
height=$(awk ... 'BEGIN { printf "%d", w * ih / iw * 0.55 }')
```

### Edge-Aware Character Sets

In `typewriter-edge.sh`, edit the character set variables:

```bash
# Example: emphasize pipes in medium-dark vertical edges
chars_4_v = "|||||||!l1I#"  # More pipes

# Example: add letters for texture
chars_3_n = "||//+=mnoce"   # Add letters to no-edge set
```

## Implementation Notes

### Why Bash?

1. **Unix Philosophy**: Small tools chained together
2. **ImageMagick**: Industry-standard image processing
3. **awk**: Perfect for text/number manipulation
4. **No dependencies**: Just standard Unix tools
5. **Portable**: Runs anywhere with bash and ImageMagick

### Performance

Both scripts are reasonably fast:
- 120-column output: ~1-3 seconds
- 200-column output: ~3-8 seconds

The edge-aware version is slower due to multiple Sobel passes but still completes in under 10 seconds for typical images.

### Determinism

The coordinate-based selection ensures:
```bash
# These produce IDENTICAL output
./typewriter-edge.sh photo.jpg 150 > out1.txt
./typewriter-edge.sh photo.jpg 150 > out2.txt
diff out1.txt out2.txt  # No differences
```

## Advanced: Creating Custom Variants

### Anaglyph/Stereo Text Art

```bash
# Generate left and right eye views
./typewriter.sh photo-left.jpg 100 > left.txt
./typewriter.sh photo-right.jpg 100 > right.txt

# Combine with ANSI color codes (red/cyan)
paste -d '' \
    <(sed 's/^/\x1b[31m/' left.txt) \
    <(sed 's/^/\x1b[36m/' right.txt) \
    > stereo.txt
```

### Animation Frames

```bash
# Convert video frames to ASCII
for frame in frames/*.jpg; do
    ./typewriter.sh "$frame" 80 > "ascii/$(basename "$frame" .jpg).txt"
done

# Play animation
for txt in ascii/*.txt; do
    clear
    cat "$txt"
    sleep 0.1
done
```

### Batch Processing

```bash
# Process all images in directory
for img in photos/*.jpg; do
    basename=$(basename "$img" .jpg)
    ./typewriter-edge.sh "$img" 140 > "ascii/${basename}.txt"
    echo "Processed: $basename"
done
```

## Comparison with Python Version

The Python version (`typewriter.py`, `typewriter_empirical.py`) remains useful for:
- Empirical glyph density measurement
- Font-specific character ordering
- Spatial pattern matching (future enhancement)

The Bash version excels at:
- Simplicity and Unix philosophy
- Pipeline integration
- No Python dependencies
- Direct ImageMagick control

Use whichever fits your workflow better!

## Future Enhancements

### Spatial Pattern Matching

Instead of just edge direction, match the actual spatial pattern:

```bash
# Extract 3×3 pixel neighborhood
# Compare to pre-rendered glyph patterns
# Select best-matching character
```

This would require pre-computing character bitmaps and doing pattern correlation, which is feasible in awk but complex.

### Dithering

Add error diffusion to distribute quantization error:

```bash
# Floyd-Steinberg dithering in awk
# Propagate character selection error to neighbors
```

### Color Support

Map RGB → characters with ANSI color codes:

```bash
# Extract RGB channels
# Select character by luminance
# Add ANSI escape codes for color
```

## Troubleshooting

### ImageMagick not found

```bash
sudo apt install imagemagick
```

### ImageMagick policy restrictions

If you get policy errors:

```bash
sudo sed -i 's/rights="none" pattern="TXT"/rights="read|write" pattern="TXT"/' \
    /etc/ImageMagick-6/policy.xml
```

### Output too wide for terminal

```bash
# Reduce width
./typewriter.sh image.jpg 80

# Or save to file
./typewriter.sh image.jpg 150 > out.txt
less -S out.txt  # -S disables line wrapping
```

### Characters look wrong

Check your terminal font:
- Use a true monospace font (Courier, Consolas, DejaVu Sans Mono)
- Ensure consistent character cell dimensions
- Some fonts render `|` and `-` differently

## References

- ImageMagick: https://imagemagick.org/
- Sobel edge detection: https://en.wikipedia.org/wiki/Sobel_operator
- ASCII art history: https://en.wikipedia.org/wiki/ASCII_art
- Typewriter art: Historical examples use character overstriking for halftoning

## License

Public domain. Use freely.
