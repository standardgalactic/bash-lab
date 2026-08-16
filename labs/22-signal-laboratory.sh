#!/usr/bin/env bash
# Lab 22: Signal Laboratory
# Teaches: Signal handling, cleanup

set -euo pipefail

temp_file=""

cleanup() {
    echo
    echo "Cleanup running..." >&2
    if [[ -n "$temp_file" && -f "$temp_file" ]]; then
        rm -f "$temp_file"
        echo "Removed temporary file: $temp_file" >&2
    fi
}

handle_interrupt() {
    echo
    echo "Interrupted! Cleaning up..." >&2
    exit 130
}

# Register traps
trap cleanup EXIT
trap handle_interrupt INT TERM

# Create temporary resource
temp_file=$(mktemp)
echo "Created temporary file: $temp_file" >&2

echo "Doing work... (press Ctrl+C to interrupt)" >&2
echo "Temporary resource will be cleaned up no matter how we exit." >&2
echo

# Simulate long-running work
for (( i = 1; i <= 20; i++ )); do
    echo "Step $i/20" >> "$temp_file"
    echo "Working... $i/20" >&2
    sleep 1
done

echo
echo "Work completed normally." >&2
