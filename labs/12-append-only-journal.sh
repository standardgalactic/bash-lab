#!/usr/bin/env bash
# Lab 12: Append-Only Journal
# Teaches: Event logging, events vs. state

set -euo pipefail

JOURNAL_FILE="history.log"

journal_add() {
    if (( $# == 0 )); then
        echo "Usage: $0 add MESSAGE" >&2
        return 1
    fi
    
    local timestamp
    timestamp=$(date -Iseconds)
    
    printf '%s\t%s\n' "$timestamp" "$*" >> "$JOURNAL_FILE"
    echo "Recorded: $*"
}

journal_query() {
    if [[ ! -f "$JOURNAL_FILE" ]]; then
        echo "Journal empty."
        return
    fi
    
    local filter=${1:-}
    
    if [[ -z "$filter" ]]; then
        # Show all
        cat "$JOURNAL_FILE"
    elif [[ "$filter" == "today" ]]; then
        # Show today's entries
        local today
        today=$(date -I)
        grep "^$today" "$JOURNAL_FILE" || echo "No entries for today."
    else
        # Search for pattern
        grep -i "$filter" "$JOURNAL_FILE" || echo "No matches found."
    fi
}

journal_count() {
    if [[ ! -f "$JOURNAL_FILE" ]]; then
        echo "0"
        return
    fi
    
    wc -l < "$JOURNAL_FILE"
}

# Command router
if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGS...]" >&2
    echo "Commands: add MESSAGE, query [PATTERN], count" >&2
    exit 1
fi

command=$1
shift

case "$command" in
    add)
        journal_add "$@"
        ;;
    query)
        journal_query "$@"
        ;;
    count)
        journal_count
        ;;
    *)
        echo "Unknown command: $command" >&2
        exit 1
        ;;
esac
