#!/usr/bin/env bash
#
# typewriter-edge.sh — image → geometric typewriter art (hardened version)
#
# Uses edge detection to match character geometry to image features:
#   - Vertical edges favor | ! l 1
#   - Horizontal edges favor - _ =
#   - Diagonals favor / \
#   - Intersections favor + # %
#   - Dense areas favor @ # 8
#
# Requires:
#   ImageMagick
#   awk
#
# Usage:
#   ./typewriter-edge.sh image.jpg [WIDTH]
#   ./typewriter-edge.sh --trace image.jpg 120
#

set -Eeuo pipefail
IFS=$'\n\t'

# Source shared libraries
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/log.sh"
source "$SCRIPT_DIR/lib/utils.sh"

# Error handling
trap 'on_error $? $LINENO' ERR

# Debug mode
DEBUG="${DEBUG:-0}"
[[ "${1:-}" == "--trace" ]] && { DEBUG=1; shift; }
if (( DEBUG )); then
    PS4='+ ${BASH_SOURCE##*/}:${LINENO}:${FUNCNAME[0]:-main}(): '
    set -x
fi

# Exit codes
readonly EX_OK=0
readonly EX_USAGE=2
readonly EX_NOINPUT=66
readonly EX_SOFTWARE=70
readonly EX_UNAVAIL=69

# Dependency check
require_cmd convert identify awk || exit $EX_UNAVAIL

# Parse arguments
if [[ $# -lt 1 ]]; then
    echo "Usage: $0 [--trace] IMAGE [WIDTH]" >&2
    exit $EX_USAGE
fi

image=${1:?Usage: $0 IMAGE [WIDTH]}
width=${2:-120}

# Input validation
[[ -f "$image" ]] || { log_error "No such file: $image"; exit $EX_NOINPUT; }
[[ -r "$image" ]] || { log_error "File not readable: $image"; exit $EX_NOINPUT; }

if ! identify "$image" &>/dev/null; then
    log_error "Not a valid image: $image"
    exit $EX_NOINPUT
fi

if ! [[ "$width" =~ ^[0-9]+$ ]] || (( width <= 0 )); then
    log_error "Width must be a positive integer: $width"
    exit $EX_USAGE
fi

log_info "Processing image: $image (width: $width)"

# Calculate height
read -r iw ih < <(identify -format '%w %h' "$image")
height=$(awk -v w="$width" -v iw="$iw" -v ih="$ih" \
    'BEGIN { printf "%d", w * ih / iw * 0.50 }')

log_info "Dimensions: ${iw}x${ih} → ${width}x${height}"

# Create temporary files for different edge channels
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

gray="$tmp_dir/gray.txt"
edges_h="$tmp_dir/edges_h.txt"
edges_v="$tmp_dir/edges_v.txt"
edges_d1="$tmp_dir/edges_d1.txt"
edges_d2="$tmp_dir/edges_d2.txt"

# Generate grayscale with timing
run_stage "grayscale" \
    convert "$image" \
        -colorspace Gray \
        -contrast-stretch 1%x1% \
        -resize "${width}x${height}!" \
        -depth 8 \
        txt:- \
    > "$gray"

# Horizontal edges (Sobel horizontal)
run_stage "edges-horizontal" \
    convert "$image" \
        -colorspace Gray \
        -resize "${width}x${height}!" \
        -define morphology:compose=Lighten \
        -morphology Convolve Sobel:0 \
        -depth 8 \
        txt:- \
    > "$edges_h"

# Vertical edges (Sobel vertical)
run_stage "edges-vertical" \
    convert "$image" \
        -colorspace Gray \
        -resize "${width}x${height}!" \
        -define morphology:compose=Lighten \
        -morphology Convolve Sobel:90 \
        -depth 8 \
        txt:- \
    > "$edges_v"

# Diagonal edges
run_stage "edges-diagonal-45" \
    convert "$image" \
        -colorspace Gray \
        -resize "${width}x${height}!" \
        -define morphology:compose=Lighten \
        -morphology Convolve Sobel:45 \
        -depth 8 \
        txt:- \
    > "$edges_d1"

run_stage "edges-diagonal-135" \
    convert "$image" \
        -colorspace Gray \
        -resize "${width}x${height}!" \
        -define morphology:compose=Lighten \
        -morphology Convolve Sobel:135 \
        -depth 8 \
        txt:- \
    > "$edges_d2"

# Process with awk
log_info "Starting character mapping"

awk -v width="$width" -v height="$height" '
BEGIN {
    # Character sets by tonal region and geometric feature
    # Repetitions create probability weights
    
    # For each darkness band, define character sets by direction
    # Format: chars_<darkness>_<direction>
    
    # Very light (0-25)
    chars_0_any = "    .."
    
    # Light (25-60)
    chars_1_v = ".,;:'\'''\''|!"      # vertical preference
    chars_1_h = ".,;:-_"         # horizontal preference
    chars_1_d = ".,;:/\\"        # diagonal preference
    chars_1_x = ".,;:+*"         # intersection preference
    chars_1_n = ".,;:."          # no strong edge
    
    # Medium-light (60-100)
    chars_2_v = ":;-!|||l1"
    chars_2_h = ":;--__="
    chars_2_d = ":;//\\\\"
    chars_2_x = ":;++**"
    chars_2_n = ":;-,."
    
    # Medium (100-145)
    chars_3_v = "|||!!!//l1I"
    chars_3_h = "---___==+"
    chars_3_d = "///\\\\\\\\"
    chars_3_x = "+++***#"
    chars_3_n = "||//+="
    
    # Medium-dark (145-190)
    chars_4_v = "|||!l1I#"
    chars_4_h = "===___-tf"
    chars_4_d = "//\\\\\\\\"
    chars_4_x = "+++***##%"
    chars_4_n = "**tf0O"
    
    # Dark (190-225)
    chars_5_v = "|||lI#8"
    chars_5_h = "===__tfoe"
    chars_5_d = "//\\\\"
    chars_5_x = "##%%@@"
    chars_5_n = "00OO%%"
    
    # Very dark (225+)
    chars_6_any = "@@@#####88"
    
    pixels_parsed = 0
    expected_pixels = width * height
}

FNR == 1 {
    file_index++
    next
}

/^[0-9]+,[0-9]+:/ {
    split($1, xy, ",")
    x = xy[1]
    y = xy[2]
    sub(":", "", y)
    
    # Extract gray value
    if (match($0, /gray\(([0-9.]+)%\)/, a))
        val = a[1] * 2.55
    else if (match($0, /gray\(([0-9]+)\)/, a))
        val = a[1]
    else
        next
    
    # Store values from different files
    if (file_index == 1) {
        gray[x,y] = val
    } else if (file_index == 2) {
        edge_h[x,y] = val
    } else if (file_index == 3) {
        edge_v[x,y] = val
    } else if (file_index == 4) {
        edge_d1[x,y] = val
    } else if (file_index == 5) {
        edge_d2[x,y] = val
        pixels_parsed++
        
        # Now we have all values, compute character
        g = 255 - gray[x,y]  # darkness
        eh = edge_h[x,y]
        ev = edge_v[x,y]
        ed1 = edge_d1[x,y]
        ed2 = edge_d2[x,y]
        
        # Determine dominant edge direction
        max_edge = eh
        direction = "h"
        
        if (ev > max_edge) { max_edge = ev; direction = "v" }
        if (ed1 > max_edge) { max_edge = ed1; direction = "d" }
        if (ed2 > max_edge) { max_edge = ed2; direction = "d" }
        
        # Check for intersection (multiple strong edges)
        edge_count = 0
        if (eh > 50) edge_count++
        if (ev > 50) edge_count++
        if (ed1 > 50) edge_count++
        if (ed2 > 50) edge_count++
        
        if (edge_count >= 2 && max_edge > 80) {
            direction = "x"  # intersection
        } else if (max_edge < 30) {
            direction = "n"  # no edge
        }
        
        # Select character set based on darkness and direction
        if (g < 25) {
            chars = chars_0_any
        } else if (g < 60) {
            if (direction == "v") chars = chars_1_v
            else if (direction == "h") chars = chars_1_h
            else if (direction == "d") chars = chars_1_d
            else if (direction == "x") chars = chars_1_x
            else chars = chars_1_n
        } else if (g < 100) {
            if (direction == "v") chars = chars_2_v
            else if (direction == "h") chars = chars_2_h
            else if (direction == "d") chars = chars_2_d
            else if (direction == "x") chars = chars_2_x
            else chars = chars_2_n
        } else if (g < 145) {
            if (direction == "v") chars = chars_3_v
            else if (direction == "h") chars = chars_3_h
            else if (direction == "d") chars = chars_3_d
            else if (direction == "x") chars = chars_3_x
            else chars = chars_3_n
        } else if (g < 190) {
            if (direction == "v") chars = chars_4_v
            else if (direction == "h") chars = chars_4_h
            else if (direction == "d") chars = chars_4_d
            else if (direction == "x") chars = chars_4_x
            else chars = chars_4_n
        } else if (g < 225) {
            if (direction == "v") chars = chars_5_v
            else if (direction == "h") chars = chars_5_h
            else if (direction == "d") chars = chars_5_d
            else if (direction == "x") chars = chars_5_x
            else chars = chars_5_n
        } else {
            chars = chars_6_any
        }
        
        # Deterministic selection based on coordinates
        # This ensures the same image always produces the same output
        n = length(chars)
        k = ((x * 17 + y * 31) % n) + 1
        c = substr(chars, k, 1)
        
        output[x,y] = c
    }
}

END {
    # Sanity check: did we parse the expected number of pixels?
    if (pixels_parsed != expected_pixels) {
        printf "WARNING: Expected %d pixels, parsed %d\n", expected_pixels, pixels_parsed > "/dev/stderr"
    }
    
    # Output the result row by row
    for (row = 0; row < height; row++) {
        line = ""
        for (col = 0; col < width; col++) {
            line = line output[col, row]
        }
        # Remove trailing spaces
        sub(/[ ]+$/, "", line)
        print line
    }
}
' "$gray" "$edges_h" "$edges_v" "$edges_d1" "$edges_d2"

log_success "Conversion complete"
exit $EX_OK
