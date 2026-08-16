#!/usr/bin/env bash
# Lab 19: Background Farm
# Teaches: Background processes, job control

set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 NUM_JOBS" >&2
    exit 1
fi

num_jobs=$1
pids=()

echo "Launching $num_jobs background jobs..."

for (( i = 1; i <= num_jobs; i++ )); do
    (
        sleep_time=$((RANDOM % 5 + 1))
        sleep "$sleep_time"
        echo "Job $i completed (slept ${sleep_time}s)"
    ) &
    
    pids+=($!)
    echo "Started job $i (PID: ${pids[-1]})"
done

echo
echo "Waiting for all jobs to complete..."

for pid in "${pids[@]}"; do
    wait "$pid"
    echo "PID $pid finished"
done

echo
echo "All jobs completed!"
