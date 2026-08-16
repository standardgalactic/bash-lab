#!/usr/bin/env bash
# Lab 13: State From History
# Teaches: Event sourcing, derived state

set -euo pipefail

EVENT_LOG="counter-events.log"

counter_increment() {
    local amount=${1:-1}
    echo "+$amount" >> "$EVENT_LOG"
    echo "Incremented by $amount"
}

counter_decrement() {
    local amount=${1:-1}
    echo "-$amount" >> "$EVENT_LOG"
    echo "Decremented by $amount"
}

counter_value() {
    if [[ ! -f "$EVENT_LOG" ]]; then
        echo "0"
        return
    fi
    
    local total=0
    
    while IFS= read -r event; do
        # Parse event: +5, -3, etc.
        if [[ "$event" =~ ^([+-])([0-9]+)$ ]]; then
            local op=${BASH_REMATCH[1]}
            local value=${BASH_REMATCH[2]}
            
            if [[ "$op" == "+" ]]; then
                (( total += value ))
            else
                (( total -= value ))
            fi
        fi
    done < "$EVENT_LOG"
    
    echo "$total"
}

counter_history() {
    if [[ ! -f "$EVENT_LOG" ]]; then
        echo "No history."
        return
    fi
    
    local total=0
    local line=1
    
    while IFS= read -r event; do
        if [[ "$event" =~ ^([+-])([0-9]+)$ ]]; then
            local op=${BASH_REMATCH[1]}
            local value=${BASH_REMATCH[2]}
            
            if [[ "$op" == "+" ]]; then
                (( total += value ))
            else
                (( total -= value ))
            fi
            
            printf '%3d: %s (total: %d)\n' "$line" "$event" "$total"
            (( line++ ))
        fi
    done < "$EVENT_LOG"
}

counter_reset() {
    rm -f "$EVENT_LOG"
    echo "Counter reset."
}

# Command router
if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGS...]" >&2
    echo "Commands: inc [N], dec [N], value, history, reset" >&2
    exit 1
fi

command=$1
shift

case "$command" in
    inc|increment)
        counter_increment "$@"
        ;;
    dec|decrement)
        counter_decrement "$@"
        ;;
    value|current)
        counter_value
        ;;
    history)
        counter_history
        ;;
    reset)
        counter_reset
        ;;
    *)
        echo "Unknown command: $command" >&2
        exit 1
        ;;
esac
