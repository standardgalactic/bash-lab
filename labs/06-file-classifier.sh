#!/usr/bin/env bash
# Lab 06: File Classifier
# Teaches: File test predicates, argument iteration

if (( $# == 0 )); then
    echo "Usage: $0 PATH [PATH...]" >&2
    exit 1
fi

for path in "$@"; do
    if [[ ! -e "$path" ]]; then
        echo "$path: does not exist"
    elif [[ -L "$path" ]]; then
        echo "$path: symbolic link"
    elif [[ -d "$path" ]]; then
        echo "$path: directory"
    elif [[ -x "$path" ]]; then
        echo "$path: executable file"
    elif [[ -f "$path" ]]; then
        echo "$path: regular file"
    else
        echo "$path: unknown type"
    fi
done
