#!/usr/bin/env bash
# Lab 20: Parallel Map
# Teaches: Concurrent execution over files

set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 FILE [FILE...]" >&2
    echo "Counts lines in each file concurrently" >&2
    exit 1
fi

pids=()

for file in "$@"; do
    (
        if [[ -f "$file" ]]; then
            count=$(wc -l < "$file")
            printf '%s: %d lines\n' "$file" "$count"
        else
            echo "$file: not a file" >&2
        fi
    ) &
    
    pids+=($!)
done

# Wait for all
for pid in "${pids[@]}"; do
    wait "$pid"
done
