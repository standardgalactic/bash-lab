#!/usr/bin/env bash
# Lab 07: Retry
# Teaches: Commands as arguments, exit status

if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGS...]" >&2
    exit 1
fi

until "$@"; do
    echo "Command failed. Retrying in 1 second..." >&2
    sleep 1
done

echo "Command succeeded." >&2
