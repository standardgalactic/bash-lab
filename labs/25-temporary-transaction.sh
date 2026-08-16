#!/usr/bin/env bash
# Lab 25: Temporary Transaction
# Teaches: Transactional patterns, atomicity

set -euo pipefail

if (( $# < 2 )); then
    echo "Usage: $0 INPUT OUTPUT" >&2
    exit 1
fi

input=$1
output=$2

# Create temporary file
temp=$(mktemp)
trap "rm -f '$temp'" EXIT

echo "Processing $input..." >&2

# Do work in temporary file
if ! tr '[:lower:]' '[:upper:]' < "$input" > "$temp"; then
    echo "Error: Processing failed" >&2
    exit 1
fi

# Validate output
if [[ ! -s "$temp" ]]; then
    echo "Error: Output is empty" >&2
    exit 1
fi

# Atomic move
mv "$temp" "$output"
echo "Success: Created $output" >&2
