#!/usr/bin/env bash
# Lab 09: Command Router
# Teaches: CLI subcommand architecture

set -euo pipefail

STATE_FILE="lab-state.txt"

cmd_create() {
    local name=$1
    if [[ -z "$name" ]]; then
        echo "Error: name required" >&2
        return 1
    fi
    
    if grep -q "^$name\$" "$STATE_FILE" 2>/dev/null; then
        echo "Error: '$name' already exists" >&2
        return 1
    fi
    
    echo "$name" >> "$STATE_FILE"
    echo "Created: $name"
}

cmd_list() {
    if [[ ! -f "$STATE_FILE" ]]; then
        echo "No items."
        return
    fi
    
    sort "$STATE_FILE"
}

cmd_delete() {
    local name=$1
    if [[ -z "$name" ]]; then
        echo "Error: name required" >&2
        return 1
    fi
    
    if [[ ! -f "$STATE_FILE" ]]; then
        echo "Error: '$name' not found" >&2
        return 1
    fi
    
    if ! grep -q "^$name\$" "$STATE_FILE"; then
        echo "Error: '$name' not found" >&2
        return 1
    fi
    
    grep -v "^$name\$" "$STATE_FILE" > "$STATE_FILE.tmp"
    mv "$STATE_FILE.tmp" "$STATE_FILE"
    echo "Deleted: $name"
}

cmd_inspect() {
    local name=$1
    if [[ -z "$name" ]]; then
        echo "Error: name required" >&2
        return 1
    fi
    
    if grep -q "^$name\$" "$STATE_FILE" 2>/dev/null; then
        echo "Name: $name"
        echo "Status: exists"
    else
        echo "Error: '$name' not found" >&2
        return 1
    fi
}

# Main command router
if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGS...]" >&2
    echo "Commands: create, list, delete, inspect" >&2
    exit 1
fi

command=$1
shift

case "$command" in
    create)
        cmd_create "$@"
        ;;
    list)
        cmd_list "$@"
        ;;
    delete)
        cmd_delete "$@"
        ;;
    inspect)
        cmd_inspect "$@"
        ;;
    *)
        echo "Unknown command: $command" >&2
        exit 1
        ;;
esac
