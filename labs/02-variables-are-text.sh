#!/usr/bin/env bash
# Lab 02: Variables Are Text
# Teaches: Quoting, whitespace, command substitution

echo "=== Whitespace Matters ==="
greeting="Hello World"
echo "greeting = $greeting"

echo -e "\n=== Command Substitution ==="
current_dir=$(pwd)
echo "current_dir = $current_dir"

echo -e "\n=== Unquoted vs. Quoted ==="
multi_word="one two three"
echo "Without quotes: $multi_word"
echo "With quotes: \"$multi_word\""
