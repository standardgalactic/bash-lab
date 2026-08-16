#!/usr/bin/env bash
# Lab 27: Environment Inspector
# Teaches: Process context, environment

echo "=== Process Information ==="
echo "PID: $$"
echo "PPID: $PPID"
echo "User: $USER"
echo "Home: $HOME"
echo "Shell: $SHELL"
echo

echo "=== Working Directory ==="
echo "PWD: $PWD"
echo "OLDPWD: ${OLDPWD:-<not set>}"
echo

echo "=== Terminal ==="
if [[ -t 0 ]]; then
    echo "stdin: terminal"
else
    echo "stdin: pipe/redirect"
fi

if [[ -t 1 ]]; then
    echo "stdout: terminal"
else
    echo "stdout: pipe/redirect"
fi
echo

echo "=== Path ==="
echo "PATH:"
echo "$PATH" | tr ':' '\n' | sed 's/^/  /'
echo

echo "=== Environment Variables (sample) ==="
env | grep -E '^(HOME|USER|SHELL|TERM|LANG)=' | sort
