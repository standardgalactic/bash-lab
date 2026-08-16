#!/usr/bin/env bash
# Lab 29: Tiny Make
# Teaches: Dependency-based incremental computation

set -euo pipefail

if (( $# < 2 )); then
    echo "Usage: $0 SOURCE TARGET" >&2
    echo "Builds TARGET from SOURCE only if needed" >&2
    exit 1
fi

source=$1
target=$2

# Check if source exists
if [[ ! -f "$source" ]]; then
    echo "Error: Source '$source' does not exist" >&2
    exit 1
fi

# Check if target exists and is newer than source
if [[ -f "$target" && "$target" -nt "$source" ]]; then
    echo "Target '$target' is up to date"
    exit 0
fi

# Need to rebuild
echo "Building '$target' from '$source'..."

# Transform: uppercase as example
if tr '[:lower:]' '[:upper:]' < "$source" > "$target"; then
    echo "Success: Built '$target'"
else
    echo "Error: Build failed" >&2
    rm -f "$target"
    exit 1
fi
