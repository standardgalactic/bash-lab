#!/bin/bash
#
# safe-git-clone.sh
# A wrapper around git clone that properly handles errors and prevents
# malformed directory creation
#
# Usage:
#   ./safe-git-clone.sh <repository-url> [target-directory]
#

set -euo pipefail

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $*" >&2
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*" >&2
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

# Show usage
show_usage() {
    cat <<EOF
Usage: $0 <repository-url> [target-directory]

A safe wrapper around git clone that prevents directory creation errors.

Arguments:
  repository-url      Git repository URL to clone
  target-directory    Optional target directory (default: auto-detect from URL)

Examples:
  $0 https://github.com/user/repo.git
  $0 https://github.com/user/repo.git my-repo
  $0 git@github.com:user/repo.git custom-dir

EOF
}

# Extract repository name from URL
extract_repo_name() {
    local url="$1"
    local name
    
    # Remove .git suffix if present
    name="${url%.git}"
    
    # Get the last component of the path
    name="${name##*/}"
    
    echo "$name"
}

# Main function
main() {
    # Check arguments
    if [[ $# -lt 1 ]]; then
        log_error "Missing repository URL"
        show_usage
        exit 1
    fi
    
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        show_usage
        exit 0
    fi
    
    local repo_url="$1"
    local target_dir="${2:-}"
    
    # Auto-detect target directory if not provided
    if [[ -z "$target_dir" ]]; then
        target_dir=$(extract_repo_name "$repo_url")
        log_info "Auto-detected target directory: ${target_dir}"
    fi
    
    # Check if target already exists
    if [[ -e "$target_dir" ]]; then
        log_error "Target already exists: ${target_dir}"
        log_error "Please choose a different directory or remove the existing one"
        exit 1
    fi
    
    # Perform the clone with proper error handling
    log_info "Cloning ${repo_url} into ${target_dir}..."
    
    if git clone "$repo_url" "$target_dir" 2>&1; then
        log_success "Successfully cloned repository to ${target_dir}"
        exit 0
    else
        local exit_code=$?
        log_error "Git clone failed with exit code ${exit_code}"
        
        # Clean up any partial clone
        if [[ -d "$target_dir" ]]; then
            log_info "Cleaning up partial clone..."
            rm -rf "$target_dir"
        fi
        
        exit "$exit_code"
    fi
}

# Run main function
main "$@"
