#!/usr/bin/env bash
# Lab 01: Hello Arguments
# Teaches: Programs as transformations of supplied input

echo "Program: $0"
echo "Arguments: $#"
echo

for arg in "$@"; do
    echo "  $arg"
done
