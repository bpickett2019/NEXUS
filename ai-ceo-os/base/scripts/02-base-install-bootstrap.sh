#!/bin/bash
# AI CEO OS - Base System Installation (Bootstrap Method for Debian Rescue)
# Story 001: Task 2 - Base System Installation
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../common.sh"

log_header "Step 2/5: Base System Installation (Bootstrap Method)"

# Subtask 2.1: Download and extract Arch bootstrap
log_info "Subtask 2.1: Downloading Arch Linux bootstrap..."

ARCH_MIRROR="https://mirror.rackspace.com/archlinux"
BOOTSTRAP_URL="${ARCH_MIRROR}/iso/latest/"

# Get the latest bootstrap tarball filename
log_info "Finding latest bootstrap tarball..."
BOOTSTRAP_FILE=$(curl -s "${BOOTSTRAP_URL}" | grep -oP 'archlinux-bootstrap-\d{4}\.\d{2}\.\d{2}-x86_64\.tar\.gz' | head -n1)

if [ -z "$BOOTSTRAP_FILE" ]; then
    log_error "Failed to find bootstrap tarball"
    exit 1
fi

log_info "Downloading ${BOOTSTRAP_FILE}..."
cd /tmp
wget "${BOOTSTRAP_URL}${BOOTSTRAP_FILE}"

log_info "Extracting bootstrap tarball..."
tar xzf "${BOOTSTRAP_FILE}"
rm "${BOOTSTRAP_FILE}"

BOOTSTRAP_ROOT="/tmp/root.x86_64"
log_info "✓ Bootstrap extracted to ${BOOTSTRAP_ROOT}"

# Subtask 2.2: Configure bootstrap environment
log_info "Subtask 2.2: Configuring bootstrap environment..."

# Uncomment mirror in bootstrap's mirrorlist
log_info "Configuring pacman mirrors..."
echo "Server = ${ARCH_MIRROR}/\$repo/os/\$arch" > "${BOOTSTRAP_ROOT}/etc/pacman.d/mirrorlist"

# Initialize pacman keyring in bootstrap
log_info "Initializing pacman keyring (this may take a few minutes)..."
"${BOOTSTRAP_ROOT}/bin/arch-chroot" "${BOOTSTRAP_ROOT}" pacman-key --init
"${BOOTSTRAP_ROOT}/bin/arch-chroot" "${BOOTSTRAP_ROOT}" pacman-key --populate archlinux

log_info "✓ Bootstrap environment configured"

# Subtask 2.3: Install base system to /mnt using bootstrap
log_info "Subtask 2.3: Installing base system packages to /mnt..."
log_info "This may take 5-10 minutes depending on internet speed..."

# Mount necessary filesystems for chroot
mount --bind /mnt "${BOOTSTRAP_ROOT}/mnt"

# Run pacstrap from within bootstrap environment
"${BOOTSTRAP_ROOT}/bin/arch-chroot" "${BOOTSTRAP_ROOT}" pacstrap /mnt \
    base \
    base-devel \
    linux \
    linux-firmware \
    grub \
    efibootmgr \
    networkmanager \
    sudo \
    openssh

log_info "✓ Base system installed to /mnt"

# Subtask 2.4: Generate fstab
log_info "Subtask 2.4: Generating filesystem table..."

genfstab -U /mnt >> /mnt/etc/fstab

log_info "✓ fstab generated:"
cat /mnt/etc/fstab

log_success "Task 2 Complete: Base Arch Linux system installed"
log_info "- Packages: base, linux, grub, networkmanager, sudo, openssh"
log_info "- Filesystem table (fstab) generated"
log_info "- Ready for system configuration (chroot)"
