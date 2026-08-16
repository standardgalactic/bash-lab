#!/usr/bin/env bash
#
# lib/log.sh — Shared logging functions
#
# Usage:
#   source "$(dirname "${BASH_SOURCE[0]}")/lib/log.sh"
#   log_info "Processing..."
#   log_success "Done!"
#   log_warning "Check this"
#   log_error "Failed!"
#

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Optional log file (set LOG_FILE environment variable)
LOG_FILE="${LOG_FILE:-}"

_log() {
    local level="$1" color="$2"; shift 2
    local msg timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
    msg="${timestamp} [${level}] $*"
    
    # Always to stderr for log messages
    echo -e "${color}[${level}]${NC} $*" >&2
    
    # Optionally to file
    [[ -n "$LOG_FILE" ]] && echo "$msg" >> "$LOG_FILE"
}

log_info()    { _log INFO    "$BLUE"   "$@"; }
log_success() { _log SUCCESS "$GREEN"  "$@"; }
log_warning() { _log WARNING "$YELLOW" "$@"; }
log_error()   { _log ERROR   "$RED"    "$@"; }
