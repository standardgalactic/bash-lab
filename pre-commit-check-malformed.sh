#!/bin/bash
#
# pre-commit-check-malformed.sh
# Git pre-commit hook to detect and prevent committing malformed files
#
# Install:
#   cp pre-commit-check-malformed.sh .git/hooks/pre-commit
#   chmod +x .git/hooks/pre-commit
#

set -euo pipefail

# Patterns to detect
MALFORMED_PATTERNS=(
    "Local repository already exists:"
    "cannot preserve mount namespace"
    "unexpected eof from helper process"
)

# Color codes
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check staged files
check_staged_files() {
    local found_issues=false
    
    # Get list of staged files
    while IFS= read -r file; do
        # Check filename for malformed patterns
        for pattern in "${MALFORMED_PATTERNS[@]}"; do
            if [[ "$file" == *"$pattern"* ]]; then
                echo -e "${RED}ERROR: Malformed filename detected:${NC}"
                echo "  $file"
                echo "  Pattern: $pattern"
                echo ""
                found_issues=true
            fi
        done
    done < <(git diff --cached --name-only --diff-filter=ACM)
    
    if [[ "$found_issues" == true ]]; then
        echo -e "${YELLOW}Commit aborted.${NC}"
        echo "Please remove or rename the malformed files before committing."
        echo ""
        echo "Run this to find malformed files:"
        echo "  ./cleanup-malformed-repos.sh --dry-run"
        return 1
    fi
    
    return 0
}

# Main execution
if ! check_staged_files; then
    exit 1
fi

exit 0
