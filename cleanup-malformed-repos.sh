#!/usr/bin/env bash
#
# cleanup-malformed-repos.sh — Detect and clean up malformed files (hardened)
#
# Detects and cleans up malformed directories/files created by repository cloning errors
#
# Usage:
#   ./cleanup-malformed-repos.sh [--dry-run] [--force] [--scan-path PATH]
#

set -Eeuo pipefail
IFS=$'\n\t'

# Source shared libraries
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/log.sh"
source "$SCRIPT_DIR/lib/utils.sh"

# Error handling
trap 'on_error $? $LINENO' ERR

# Exit codes
readonly EX_OK=0
readonly EX_USAGE=2
readonly EX_NOINPUT=66

# Default configuration
DRY_RUN=false
FORCE=false
SCAN_PATH="${PWD}"
PATTERN="Local repository already exists:"

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --force)
            FORCE=true
            shift
            ;;
        --scan-path)
            SCAN_PATH="$2"
            shift 2
            ;;
        -h|--help)
            cat <<EOF
Usage: $0 [OPTIONS]

Options:
  --dry-run         Show what would be deleted without actually deleting
  --force           Skip interactive confirmation
  --scan-path PATH  Path to scan (default: current directory)
  -h, --help        Show this help message
EOF
            exit $EX_OK
            ;;
        *)
            log_error "Unknown option: $1"
            exit $EX_USAGE
            ;;
    esac
done

# Function to display item details
display_item() {
    local item="$1"
    local size
    
    if [[ -d "$item" ]]; then
        size=$(du -sh "$item" 2>/dev/null | cut -f1)
        log_warning "Directory: ${item} (Size: ${size})"
    elif [[ -f "$item" ]]; then
        size=$(du -h "$item" 2>/dev/null | cut -f1)
        log_warning "File: ${item} (Size: ${size})"
    else
        log_warning "Unknown type: ${item}"
    fi
}

# Function to remove item
remove_item() {
    local item="$1"
    
    if [[ -d "$item" ]]; then
        rm -rf "$item"
        log_success "Removed directory: ${item}"
    elif [[ -f "$item" ]]; then
        rm -f "$item"
        log_success "Removed file: ${item}"
    fi
}

# Main execution
main() {
    log_info "Starting malformed repository cleanup"
    log_info "Scan path: ${SCAN_PATH}"
    log_info "Dry run: ${DRY_RUN}"
    echo ""
    
    # Check if scan path exists
    if [[ ! -d "$SCAN_PATH" ]]; then
        log_error "Scan path does not exist: ${SCAN_PATH}"
        exit $EX_NOINPUT
    fi
    
    # Find malformed items
    local items=()
    while IFS= read -r -d '' item; do
        items+=("$item")
    done < <(find "$SCAN_PATH" -maxdepth 1 -name "${PATTERN}*" -print0 2>/dev/null)
    
    # Process results
    if [[ ${#items[@]} -eq 0 ]]; then
        log_success "No malformed files or directories found!"
        exit $EX_OK
    fi
    
    log_warning "Found ${#items[@]} malformed item(s):"
    echo ""
    
    # Display all items
    for item in "${items[@]}"; do
        display_item "$item"
    done
    
    echo ""
    
    # Remove items
    if [[ "$DRY_RUN" == true ]]; then
        log_info "Dry run mode: No files were deleted"
        log_info "Run without --dry-run to actually delete these items"
    else
        # Interactive confirmation unless --force
        if [[ "$FORCE" != true ]]; then
            read -rp "Delete ${#items[@]} item(s)? [y/N] " confirm
            if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
                log_info "Aborted."
                exit $EX_OK
            fi
        fi
        
        log_warning "Removing ${#items[@]} item(s)..."
        for item in "${items[@]}"; do
            remove_item "$item"
        done
        echo ""
        log_success "Cleanup complete! Removed ${#items[@]} item(s)"
    fi
}

# Run main function
main
