#!/usr/bin/env bash
# Lab 18: Bad Pipeline
# Teaches: Why stdout vs stderr matters (deliberately wrong!)

echo "Processing input..." # WRONG - goes to stdout
cat                        # Actual data
echo "Done processing."    # WRONG - corrupts output

# This program demonstrates what NOT to do.
# Diagnostic messages pollute the data stream.
# 
# Try: echo "hello" | ./18-bad-pipeline.sh | wc -l
# You'll count 3 lines instead of 1!
#
# Fix: Send diagnostics to stderr with >&2
# echo "Processing input..." >&2
