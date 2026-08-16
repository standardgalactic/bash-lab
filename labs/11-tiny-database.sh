#!/usr/bin/env bash
# Lab 11: Tiny Database
# Teaches: Files as databases, TSV, text processing

set -euo pipefail

DB_FILE="tiny-db.tsv"

db_add() {
    local name=$1
    local value=$2
    
    if [[ -z "$name" || -z "$value" ]]; then
        echo "Usage: $0 add NAME VALUE" >&2
        return 1
    fi
    
    # Check if exists
    if [[ -f "$DB_FILE" ]] && grep -q "^$name"$'\t' "$DB_FILE"; then
        echo "Error: '$name' already exists" >&2
        return 1
    fi
    
    printf '%s\t%s\n' "$name" "$value" >> "$DB_FILE"
    echo "Added: $name = $value"
}

db_get() {
    local name=$1
    
    if [[ ! -f "$DB_FILE" ]]; then
        echo "Error: database empty" >&2
        return 1
    fi
    
    local value
    value=$(grep "^$name"$'\t' "$DB_FILE" | cut -f2)
    
    if [[ -z "$value" ]]; then
        echo "Error: '$name' not found" >&2
        return 1
    fi
    
    echo "$value"
}

db_list() {
    if [[ ! -f "$DB_FILE" ]]; then
        echo "Database empty."
        return
    fi
    
    sort "$DB_FILE" | while IFS=$'\t' read -r name value; do
        printf '%-20s %s\n' "$name" "$value"
    done
}

db_remove() {
    local name=$1
    
    if [[ ! -f "$DB_FILE" ]]; then
        echo "Error: database empty" >&2
        return 1
    fi
    
    if ! grep -q "^$name"$'\t' "$DB_FILE"; then
        echo "Error: '$name' not found" >&2
        return 1
    fi
    
    grep -v "^$name"$'\t' "$DB_FILE" > "$DB_FILE.tmp"
    mv "$DB_FILE.tmp" "$DB_FILE"
    echo "Removed: $name"
}

# Command router
if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGS...]" >&2
    echo "Commands: add NAME VALUE, get NAME, list, remove NAME" >&2
    exit 1
fi

command=$1
shift

case "$command" in
    add)
        db_add "$@"
        ;;
    get)
        db_get "$@"
        ;;
    list)
        db_list "$@"
        ;;
    remove)
        db_remove "$@"
        ;;
    *)
        echo "Unknown command: $command" >&2
        exit 1
        ;;
esac
