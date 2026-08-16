#!/bin/bash
#
# install-cleanup-tools.sh
# Quick installer for malformed repository cleanup tools
#

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*"
}

echo "==================================================================="
echo "  Malformed Repository Cleanup Tools - Quick Install"
echo "==================================================================="
echo ""

# Make scripts executable
log_info "Making scripts executable..."
chmod +x cleanup-malformed-repos.sh
chmod +x safe-git-clone.sh
chmod +x pre-commit-check-malformed.sh
log_success "Scripts are now executable"
echo ""

# Optional: Add to PATH
echo "Optional setup steps:"
echo ""
echo "1. Add scripts to your PATH (choose one method):"
echo ""
echo "   Method A - Create symbolic links in ~/bin:"
echo "     mkdir -p ~/bin"
echo "     ln -s $(pwd)/cleanup-malformed-repos.sh ~/bin/"
echo "     ln -s $(pwd)/safe-git-clone.sh ~/bin/"
echo "     export PATH=\"\$HOME/bin:\$PATH\"  # Add to ~/.bashrc"
echo ""
echo "   Method B - Add this directory to PATH:"
echo "     export PATH=\"$(pwd):\$PATH\"  # Add to ~/.bashrc"
echo ""
echo "2. Install pre-commit hook in a repository:"
echo "     cp $(pwd)/pre-commit-check-malformed.sh /path/to/repo/.git/hooks/pre-commit"
echo ""
echo "3. Run cleanup on your github directory:"
echo "     $(pwd)/cleanup-malformed-repos.sh --dry-run --scan-path ~/github"
echo ""
log_success "Installation complete!"
echo ""
echo "Read MALFORMED_CLEANUP_README.md for detailed usage instructions."
