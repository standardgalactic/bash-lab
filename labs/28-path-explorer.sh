#!/usr/bin/env bash
# Lab 28: PATH Explorer
# Teaches: Command resolution

set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 COMMAND" >&2
    exit 1
fi

command=$1

echo "Searching for: $command"
echo "PATH directories:"
echo

found=false

# Split PATH and search each directory
IFS=':' read -ra directories <<< "$PATH"

for dir in "${directories[@]}"; do
    echo "  $dir"
    
    candidate="$dir/$command"
    
    if [[ -f "$candidate" ]]; then
        if [[ -x "$candidate" ]]; then
            echo "    ✓ Found (executable): $candidate"
            found=true
        else
            echo "    ✗ Found but not executable: $candidate"
        fi
    fi
done

echo

if $found; then
    echo "Command '$command' found in PATH"
    exit 0
else
    echo "Command '$command' not found in PATH"
    exit 1
fi
