#!/usr/bin/env bash
# Lab 26: Argument Logger
# Teaches: Shell expansion observation

set -euo pipefail

log_file="argument-log.txt"

echo "=== Argument Logger ===" | tee -a "$log_file"
echo "Time: $(date -Iseconds)" | tee -a "$log_file"
echo "Process: $$" | tee -a "$log_file"
echo "Arguments: $#" | tee -a "$log_file"
echo | tee -a "$log_file"

for i in $(seq 1 $#); do
    printf 'Arg %d: [%s]\n' "$i" "${!i}" | tee -a "$log_file"
done

echo | tee -a "$log_file"
echo "Log saved to: $log_file" >&2
