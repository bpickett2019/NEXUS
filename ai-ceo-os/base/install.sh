#!/bin/bash
# AI CEO OS - Master Installation Script
# Story 001: Minimal Ubuntu 22.04 LTS Base
#
# This script orchestrates the complete Ubuntu 22.04 LTS installation process.
# Run this from the Ubuntu Server ISO boot environment.
#
# Usage:
#   ./install.sh                    # Interactive mode
#   TARGET_DISK=/dev/sda ./install.sh   # Specify disk
#   SSH_PUBLIC_KEY="ssh-ed25519 AAA..." ./install.sh   # Add SSH key

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Color output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

log_header() {
    echo ""
    echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}${BOLD}$1${NC}"
    echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Pre-flight checks
log_header "AI CEO OS - Installation Starting"
log_info "Story 001: Minimal Ubuntu 22.04 LTS Base"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root"
    exit 1
fi

# Check if in Ubuntu environment
if [ ! -f /etc/lsb-release ]; then
    log_error "Not running in Ubuntu environment"
    exit 1
fi

# Verify Ubuntu version
if ! grep -q "Ubuntu" /etc/lsb-release || ! grep -q "22.04" /etc/lsb-release; then
    log_warn "Not Ubuntu 22.04 LTS - proceeding anyway"
    cat /etc/lsb-release
fi

# Export configuration for child scripts
export AICEO_HOSTNAME="${AICEO_HOSTNAME:-aiceo-os}"
export TARGET_DISK="${TARGET_DISK:-}"
export SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"

if [ -z "$SSH_PUBLIC_KEY" ]; then
    log_warn "No SSH_PUBLIC_KEY provided"
    log_warn "You will need to manually add your SSH key after installation"
    log_warn "Set via: SSH_PUBLIC_KEY=\"ssh-ed25519 AAA...\" ./install.sh"
    echo ""
fi

# Make scripts executable
chmod +x "${SCRIPT_DIR}"/scripts/*.sh

# Step 1: Partition and mount disks
log_header "Step 1/5: Disk Partitioning"
"${SCRIPT_DIR}/scripts/01-partition.sh"

# Step 2: Install base system
log_header "Step 2/5: Base System Installation"
"${SCRIPT_DIR}/scripts/02-base-install.sh"

# Step 3: Configure system (via chroot)
log_header "Step 3/5: System Configuration"
log_info "Entering chroot environment for configuration..."

# Copy configuration script to new system
cp "${SCRIPT_DIR}/scripts/03-configure-chroot.sh" /mnt/tmp/

# Execute configuration inside chroot
chroot /mnt /bin/bash -c "
    export AICEO_HOSTNAME='${AICEO_HOSTNAME}'
    export SSH_PUBLIC_KEY='${SSH_PUBLIC_KEY}'
    chmod +x /tmp/03-configure-chroot.sh
    /tmp/03-configure-chroot.sh
"

# Cleanup
rm /mnt/tmp/03-configure-chroot.sh

# Step 4: Unmount and prepare for reboot (Task 9)
log_header "Step 4/5: Finalization"
log_info "Task 9: Unmounting filesystems..."
umount -R /mnt
log_info "✓ Filesystems unmounted"

# Step 5: Installation complete
log_header "Step 5/5: Installation Complete"

cat <<EOF
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}
${GREEN}${BOLD}✓ AI CEO OS Installation Successful!${NC}
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

System Configuration:
  OS:          Ubuntu 22.04 LTS
  Hostname:    ${AICEO_HOSTNAME}
  User:        aiceo (passwordless sudo)
  SSH:         Key-based authentication only
  Networking:  NetworkManager (DHCP)
  Bootloader:  GRUB (UEFI)

Next Steps:
  1. Remove installation media (ISO/USB)
  2. Reboot the system: ${BOLD}reboot${NC}
  3. After boot, SSH in: ${BOLD}ssh aiceo@<ip-address>${NC}
  4. Run validation: ${BOLD}./10-validate.sh${NC}

EOF

if [ -z "$SSH_PUBLIC_KEY" ]; then
    cat <<EOF
${YELLOW}⚠️  SSH Key Required:${NC}
   Before rebooting, add your SSH public key to:
   ${BOLD}/mnt/home/aiceo/.ssh/authorized_keys${NC}

   Or mount the system after reboot and add the key:
   ${BOLD}mount /dev/sdX2 /mnt
   echo "ssh-ed25519 AAA..." >> /mnt/home/aiceo/.ssh/authorized_keys${NC}

EOF
fi

cat <<EOF
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

Ready to reboot? Type: ${BOLD}reboot${NC}
EOF
