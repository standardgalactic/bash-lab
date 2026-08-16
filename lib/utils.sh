#!/usr/bin/env bash
#
# lib/utils.sh — Shared utility functions
#

# Error trace handler
on_error() {
    local exit_code=$1 line_no=$2
    echo "ERROR: exit ${exit_code} at line ${line_no}" >&2
    echo "  command: ${BASH_COMMAND}" >&2
    local i
    for (( i = ${#FUNCNAME[@]} - 1; i >= 1; i-- )); do
        echo "    called from ${FUNCNAME[$i]} (${BASH_SOURCE[$i]}:${BASH_LINENO[$i-1]})" >&2
    done
}

# Dependency checker
require_cmd() {
    local missing=()
    for cmd in "$@"; do
        command -v "$cmd" &>/dev/null || missing+=("$cmd")
    done
    if (( ${#missing[@]} )); then
        log_error "Missing required commands: ${missing[*]}"
        return 127
    fi
}

# Stage runner with timing
run_stage() {
    local name="$1"; shift
    local start end duration
    start=$(date +%s.%N)
    
    log_info "Starting stage: $name"
    
    if ! "$@"; then
        log_error "Stage failed: $name"
        return 1
    fi
    
    end=$(date +%s.%N)
    duration=$(awk -v s="$start" -v e="$end" 'BEGIN{printf "%.2f", e-s}')
    log_info "Stage '$name' completed in ${duration}s"
}
