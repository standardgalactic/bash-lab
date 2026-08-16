#!/usr/bin/env bash
# Lab 16: Contains
# Teaches: Filtering, pattern matching

if (( $# == 0 )); then
    echo "Usage: $0 PATTERN" >&2
    exit 1
fi

grep "$1"
