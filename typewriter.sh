#!/usr/bin/env bash
#
# typewriter.sh — image → weighted typewriter art
#
# Requires:
#   ImageMagick
#   awk
#
# Usage:
#   ./typewriter.sh image.jpg
#   ./typewriter.sh image.jpg 140
#   ./typewriter.sh image.jpg 140 > portrait.txt
#

set -euo pipefail

image=${1:?Usage: $0 IMAGE [WIDTH]}
width=${2:-120}

# Typewriter characters arranged approximately by ink density.
#
# The repetitions are intentional: they WEIGHT characters.
# A character occupying more positions in the ramp gets a
# larger luminance interval.
#
# light ----------------------------------------------> dark
ramp="  ..'',::;;--__!!|||//\\\\((()))+++===***ttffooee00OO&&%%@@@#####"

# Terminal/typewriter characters are roughly twice as tall as wide,
# so compensate vertically.
read -r iw ih < <(
    identify -format '%w %h' "$image"
)

height=$(
    awk -v w="$width" -v iw="$iw" -v ih="$ih" \
        'BEGIN { printf "%d", w * ih / iw * 0.50 }'
)

convert "$image" \
    -colorspace Gray \
    -contrast-stretch 1%x1% \
    -resize "${width}x${height}!" \
    -depth 8 \
    txt:- |
awk -v ramp="$ramp" '
BEGIN {
    n = length(ramp)
}

/^[0-9]+,[0-9]+:/ {
    split($1, xy, ",")
    x = xy[1]
    y = xy[2]
    sub(":", "", y)

    # ImageMagick gives gray(N)
    if (match($0, /gray\(([0-9.]+)%\)/, a))
        gray = a[1] * 2.55
    else if (match($0, /gray\(([0-9]+)\)/, a))
        gray = a[1]
    else
        next

    # White -> beginning of ramp
    # Black -> end of ramp
    darkness = 255 - gray

    i = int(darkness / 256 * n) + 1

    if (i < 1) i = 1
    if (i > n) i = n

    if (NR > 1 && y != oldy)
        printf "\n"

    printf "%s", substr(ramp, i, 1)
    oldy = y
}

END {
    printf "\n"
}
'
