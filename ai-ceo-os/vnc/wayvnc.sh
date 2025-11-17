#!/bin/bash
# AI CEO OS - Install wayvnc VNC server
# Story 004: Task 1 - Install wayvnc package

set -euo pipefail

log_info() {
    echo "[INFO] $1"
}

log_success() {
    echo "[SUCCESS] $1"
}

log_error() {
    echo "[ERROR] $1" >&2
}

log_warning() {
    echo "[WARNING] $1"
}

echo "========================================="
echo "Installing wayvnc VNC server"
echo "========================================="

# Check if running with sufficient privileges
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Task 1.1: Check wayvnc availability in Ubuntu 22.04 repos
log_info "Checking wayvnc availability in Ubuntu 22.04 repos..."

if apt-cache show wayvnc &>/dev/null; then
    WAYVNC_VERSION=$(apt-cache policy wayvnc | grep Candidate | awk '{print $2}')
    log_info "Found wayvnc in Ubuntu repos: version $WAYVNC_VERSION"

    # Check if version is >= 0.9.1
    if dpkg --compare-versions "$WAYVNC_VERSION" ge "0.9.1"; then
        log_success "Version $WAYVNC_VERSION meets minimum requirement (0.9.1+)"
        INSTALL_METHOD="apt"
    else
        log_warning "Version $WAYVNC_VERSION is below minimum requirement (0.9.1+)"
        log_info "Will attempt to use PPA or compile from source"
        INSTALL_METHOD="ppa_or_source"
    fi
else
    log_warning "wayvnc not found in default Ubuntu repos"
    log_info "Will attempt to use PPA or compile from source"
    INSTALL_METHOD="ppa_or_source"
fi

# Task 1.2 & 1.3: Add PPA if needed or compile from source
if [ "$INSTALL_METHOD" = "ppa_or_source" ]; then
    log_info "Attempting to add swaywm PPA for wayvnc..."

    # Try adding PPA (may not exist or may be outdated)
    if add-apt-repository -y ppa:swaywm/wayvnc 2>/dev/null && apt-get update -qq; then
        if apt-cache show wayvnc &>/dev/null; then
            WAYVNC_VERSION=$(apt-cache policy wayvnc | grep Candidate | awk '{print $2}')
            log_success "PPA added successfully, wayvnc version: $WAYVNC_VERSION"
            INSTALL_METHOD="apt"
        else
            log_warning "PPA added but wayvnc still not available"
            INSTALL_METHOD="source"
        fi
    else
        log_warning "Failed to add PPA or PPA not available"
        INSTALL_METHOD="source"
    fi
fi

# Install wayvnc
if [ "$INSTALL_METHOD" = "apt" ]; then
    log_info "Installing wayvnc via apt..."

    if apt-get install -y wayvnc; then
        log_success "wayvnc installed successfully via apt"
    else
        log_error "Failed to install wayvnc via apt"
        exit 1
    fi

elif [ "$INSTALL_METHOD" = "source" ]; then
    log_info "Installing wayvnc from source..."
    log_info "Installing build dependencies..."

    # Install build dependencies
    apt-get install -y \
        build-essential \
        meson \
        ninja-build \
        pkg-config \
        libdrm-dev \
        libgbm-dev \
        libxkbcommon-dev \
        libwayland-dev \
        wayland-protocols \
        libaml-dev \
        libpixman-1-dev \
        libturbojpeg0-dev \
        libgnutls28-dev \
        git

    # Clone and build libneatvnc (dependency)
    log_info "Building libneatvnc dependency..."
    cd /tmp
    rm -rf neatvnc wayvnc

    if ! git clone https://github.com/any1/neatvnc.git; then
        log_error "Failed to clone neatvnc repository"
        exit 1
    fi

    cd neatvnc
    if ! meson build && ninja -C build && ninja -C build install; then
        log_error "Failed to build libneatvnc"
        exit 1
    fi

    log_success "libneatvnc built and installed"

    # Clone and build wayvnc
    log_info "Building wayvnc..."
    cd /tmp

    if ! git clone https://github.com/any1/wayvnc.git; then
        log_error "Failed to clone wayvnc repository"
        exit 1
    fi

    cd wayvnc
    if ! meson build && ninja -C build && ninja -C build install; then
        log_error "Failed to build wayvnc"
        exit 1
    fi

    log_success "wayvnc built and installed from source"

    # Update library cache
    ldconfig
fi

# Task 1.4: Verify installation with wayvnc --version
log_info "Verifying wayvnc installation..."

if command -v wayvnc &>/dev/null; then
    INSTALLED_VERSION=$(wayvnc --version 2>&1 | head -n 1 || echo "unknown")
    log_success "wayvnc installed successfully"
    log_info "Version: $INSTALLED_VERSION"
else
    log_error "wayvnc command not found after installation"
    exit 1
fi

# Verify minimum version requirement
if wayvnc --version 2>&1 | grep -qE "wayvnc (0\.9\.[1-9]|0\.[1-9][0-9]|[1-9])"; then
    log_success "wayvnc version meets minimum requirement (0.9.1+)"
else
    log_warning "Could not verify wayvnc version, but command is available"
fi

echo "========================================="
log_success "wayvnc installation complete!"
echo "========================================="
