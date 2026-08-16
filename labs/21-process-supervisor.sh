#!/usr/bin/env bash
# Lab 21: Process Supervisor
# Teaches: Supervision, fault handling

set -euo pipefail

if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGS...]" >&2
    exit 1
fi

max_restarts=5
restart_count=0
backoff=1

while (( restart_count < max_restarts )); do
    echo "Starting: $*" >&2
    
    "$@" &
    pid=$!
    
    echo "Process started (PID: $pid)" >&2
    
    wait "$pid"
    exit_code=$?
    
    if (( exit_code == 0 )); then
        echo "Process exited normally." >&2
        exit 0
    fi
    
    (( restart_count++ ))
    echo "Process crashed (exit: $exit_code, restart: $restart_count/$max_restarts)" >&2
    
    if (( restart_count < max_restarts )); then
        echo "Restarting in ${backoff}s..." >&2
        sleep "$backoff"
        (( backoff *= 2 ))
    fi
done

echo "Max restarts reached. Giving up." >&2
exit 1
