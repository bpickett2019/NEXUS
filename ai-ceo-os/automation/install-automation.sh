#!/bin/bash
# AI CEO OS - Automation Toolchain Installation
# Story 003: Install grim, slurp, wl-clipboard, and ydotool

set -euo pipefail

# Logging functions
log_info() {
    echo "[INFO] $1"
}

log_success() {
    echo "[SUCCESS] $1"
}

log_error() {
    echo "[ERROR] $1" >&2
}

# Color output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "========================================="
echo "AI CEO OS - Automation Toolchain Setup"
echo "========================================="

# Check if running with sufficient privileges
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Task 1.1: Install grim (Wayland screenshot tool)
log_info "Installing grim (Wayland screenshot tool)..."
if apt install -y grim; then
    log_success "grim installed successfully"
else
    log_error "Failed to install grim"
    exit 1
fi

# Task 1.2: Install slurp (region selection)
log_info "Installing slurp (region selection tool)..."
if apt install -y slurp; then
    log_success "slurp installed successfully"
else
    log_error "Failed to install slurp"
    exit 1
fi

# Task 1.3: Install wl-clipboard (clipboard utilities)
log_info "Installing wl-clipboard..."
if apt install -y wl-clipboard; then
    log_success "wl-clipboard installed successfully"
else
    log_error "Failed to install wl-clipboard"
    exit 1
fi

# Task 1.4: Install ydotool
log_info "Installing ydotool (input automation)..."
if apt install -y ydotool 2>/dev/null; then
    log_success "ydotool installed from Ubuntu repos"
else
    log_info "ydotool not available in repos, building from source..."

    # Install build dependencies
    apt install -y git build-essential cmake scdoc

    # Clone and build ydotool
    TMPDIR=$(mktemp -d)
    cd "$TMPDIR"

    if git clone https://github.com/ReimuNotMoe/ydotool.git; then
        cd ydotool
        mkdir -p build
        cd build

        if cmake .. && make && make install; then
            log_success "ydotool built and installed from source"
        else
            log_error "Failed to build ydotool from source"
            cd /
            rm -rf "$TMPDIR"
            exit 1
        fi
    else
        log_error "Failed to clone ydotool repository"
        cd /
        rm -rf "$TMPDIR"
        exit 1
    fi

    cd /
    rm -rf "$TMPDIR"
fi

# Task 1.5: Verify all packages installed
log_info "Verifying installations..."

TOOLS=("ydotool" "ydotoold" "grim" "slurp" "wl-copy" "wl-paste")
ALL_INSTALLED=true

for tool in "${TOOLS[@]}"; do
    if command -v "$tool" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $tool found at $(command -v "$tool")"
    else
        echo -e "${RED}✗${NC} $tool NOT FOUND"
        ALL_INSTALLED=false
    fi
done

if [ "$ALL_INSTALLED" = true ]; then
    echo ""
    log_success "All automation tools installed successfully!"
    echo ""
    echo "Next steps:"
    echo "1. Run ./configure-ydotool-service.sh to set up systemd service"
    echo "2. Run ./create-helper-scripts.sh to install convenience wrappers"
    echo "3. Run /home/aiceo/test-automation.sh to validate installation"
    exit 0
else
    log_error "Some tools failed to install. Please check the output above."
    exit 1
fi
