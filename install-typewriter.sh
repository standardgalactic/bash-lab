#!/usr/bin/env bash
#
# install-typewriter.sh — Install typewriter art tools
#

set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $*"
}

echo "=================================================================="
echo "  Typewriter Art Tools - Installation"
echo "=================================================================="
echo ""

# Check for ImageMagick
log_info "Checking for ImageMagick..."

if command -v magick &>/dev/null; then
    version=$(magick -version | head -1)
    log_success "Found: $version"
elif command -v convert &>/dev/null; then
    version=$(convert -version | head -1)
    log_success "Found: $version (using 'convert' command)"
    log_warning "Consider upgrading to ImageMagick 7 for 'magick' command"
    
    # Patch scripts to use 'convert' instead of 'magick'
    log_info "Patching scripts to use 'convert' instead of 'magick'..."
    sed -i 's/magick identify/identify/g' typewriter.sh typewriter-edge.sh
    sed -i 's/magick "/convert "/g' typewriter.sh typewriter-edge.sh
    log_success "Scripts patched"
else
    log_warning "ImageMagick not found!"
    echo ""
    echo "Please install ImageMagick:"
    echo ""
    echo "  Ubuntu/Debian:"
    echo "    sudo apt update && sudo apt install imagemagick"
    echo ""
    echo "  macOS:"
    echo "    brew install imagemagick"
    echo ""
    echo "  Fedora:"
    echo "    sudo dnf install ImageMagick"
    echo ""
    exit 1
fi

# Check for awk
log_info "Checking for awk..."
if command -v awk &>/dev/null; then
    log_success "Found: $(awk -W version 2>&1 | head -1 || echo 'awk')"
else
    log_warning "awk not found (should be available on all Unix systems)"
    exit 1
fi

# Make scripts executable
log_info "Making scripts executable..."
chmod +x typewriter.sh typewriter-edge.sh
log_success "Scripts are executable"

echo ""
log_success "Installation complete!"
echo ""
echo "Usage:"
echo "  ./typewriter.sh image.jpg [width]"
echo "  ./typewriter-edge.sh image.jpg [width]"
echo ""
echo "Examples:"
echo "  ./typewriter.sh photo.jpg 120"
echo "  ./typewriter-edge.sh portrait.jpg 150 > output.txt"
echo ""
echo "Read TYPEWRITER_ART.md for full documentation."
echo ""
