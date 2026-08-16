#!/usr/bin/env bash
# Lab 30: Tiny Shell
# Capstone: Miniature shell implementation
# Teaches: What actually happens when you type a command

set -euo pipefail

echo "Tiny Shell v1.0"
echo "Type 'exit' to quit"
echo

# Simple tokenizer: splits on whitespace (doesn't handle quotes properly)
tokenize() {
    local line=$1
    read -ra tokens <<< "$line"
    printf '%s\n' "${tokens[@]}"
}

# Find executable in PATH
resolve_command() {
    local cmd=$1
    
    # If it's a path, use as-is
    if [[ "$cmd" == */* ]]; then
        echo "$cmd"
        return
    fi
    
    # Search PATH
    IFS=':' read -ra directories <<< "$PATH"
    for dir in "${directories[@]}"; do
        candidate="$dir/$cmd"
        if [[ -x "$candidate" ]]; then
            echo "$candidate"
            return
        fi
    done
    
    # Not found
    return 1
}

# Main shell loop
while true; do
    # Prompt
    printf 'tiny-sh> '
    
    # Read command
    read -r line || break
    
    # Skip empty lines
    [[ -z "$line" ]] && continue
    
    # Built-in: exit
    if [[ "$line" == "exit" ]]; then
        echo "Goodbye!"
        break
    fi
    
    # Built-in: cd
    if [[ "$line" =~ ^cd[[:space:]]+(.+)$ ]]; then
        dir=${BASH_REMATCH[1]}
        if cd "$dir" 2>/dev/null; then
            continue
        else
            echo "tiny-sh: cd: $dir: No such directory" >&2
            continue
        fi
    fi
    
    # Tokenize
    read -ra args <<< "$line"
    
    if (( ${#args[@]} == 0 )); then
        continue
    fi
    
    command=${args[0]}
    
    # Resolve command
    if ! executable=$(resolve_command "$command"); then
        echo "tiny-sh: $command: command not found" >&2
        continue
    fi
    
    # Execute
    "$executable" "${args[@]:1}"
    exit_code=$?
    
    # Show exit code if non-zero
    if (( exit_code != 0 )); then
        echo "tiny-sh: exit code: $exit_code" >&2
    fi
done
