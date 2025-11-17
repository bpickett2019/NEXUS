#!/bin/bash
# AI CEO OS - Master Installation Script with Wayland Desktop
# Story 001: Minimal Arch Linux Base + Story 002: KWin + Wayland Stack
#
# This script orchestrates the complete Arch Linux installation with desktop environment.
# Run this from the Arch Linux ISO boot environment or Hetzner rescue mode.
#
# Usage:
#   ./install-with-wayland.sh                    # Interactive mode
#   TARGET_DISK=/dev/sda ./install-with-wayland.sh   # Specify disk
#   SSH_PUBLIC_KEY="ssh-ed25519 AAA..." ./install-with-wayland.sh   # Add SSH key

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
log_info "Story 001: Minimal Arch Linux Base"
log_info "Story 002: KWin + Wayland Stack"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root"
    exit 1
fi

# Check if in Arch ISO environment
if [ ! -f /etc/arch-release ]; then
    log_error "Not running in Arch Linux environment"
    exit 1
fi

# Export configuration for child scripts
export AICEO_HOSTNAME="${AICEO_HOSTNAME:-aiceo-os}"
export TARGET_DISK="${TARGET_DISK:-}"
export SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"

if [ -z "$SSH_PUBLIC_KEY" ]; then
    log_warn "No SSH_PUBLIC_KEY provided"
    log_warn "You will need to manually add your SSH key after installation"
    log_warn "Set via: SSH_PUBLIC_KEY=\"ssh-ed25519 AAA...\" ./install-with-wayland.sh"
    echo ""
fi

# Make scripts executable
chmod +x "${SCRIPT_DIR}"/scripts/*.sh
chmod +x "${SCRIPT_DIR}"/../wayland/*.sh

# Step 1: Partition and mount disks
log_header "Step 1/6: Disk Partitioning"
"${SCRIPT_DIR}/scripts/01-partition.sh"

# Step 2: Install base system
log_header "Step 2/6: Base System Installation"
"${SCRIPT_DIR}/scripts/02-base-install.sh"

# Step 3: Configure base system (via chroot)
log_header "Step 3/6: Base System Configuration"
log_info "Entering chroot environment for base configuration..."

# Copy configuration scripts to new system
cp "${SCRIPT_DIR}/scripts/03-configure-chroot.sh" /mnt/tmp/

# Execute base configuration inside chroot
arch-chroot /mnt /bin/bash -c "
    export AICEO_HOSTNAME='${AICEO_HOSTNAME}'
    export SSH_PUBLIC_KEY='${SSH_PUBLIC_KEY}'
    chmod +x /tmp/03-configure-chroot.sh
    /tmp/03-configure-chroot.sh
"

# Cleanup
rm /mnt/tmp/03-configure-chroot.sh

# Step 4: Install Wayland Desktop (via chroot)
log_header "Step 4/6: Wayland Desktop Installation"
log_info "Installing KWin + Plasma Desktop..."

# Copy Wayland installation scripts to new system
mkdir -p /mnt/tmp/wayland
cp "${SCRIPT_DIR}"/../wayland/04-install-wayland.sh /mnt/tmp/wayland/
cp "${SCRIPT_DIR}"/../wayland/05-configure-sddm.sh /mnt/tmp/wayland/
cp "${SCRIPT_DIR}"/../wayland/06-configure-wayland-session.sh /mnt/tmp/wayland/

# Execute Wayland installation inside chroot
arch-chroot /mnt /bin/bash <<'CHROOT_SCRIPT'
cd /tmp/wayland
chmod +x *.sh

# Run Wayland installation scripts
./04-install-wayland.sh
./05-configure-sddm.sh
./06-configure-wayland-session.sh

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Wayland Desktop Installation Complete"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
CHROOT_SCRIPT

# Copy test script to user's home
mkdir -p /mnt/home/aiceo/ai-ceo-os/wayland
cp "${SCRIPT_DIR}"/../wayland/test-wayland.sh /mnt/home/aiceo/ai-ceo-os/wayland/
cp "${SCRIPT_DIR}"/../wayland/README.md /mnt/home/aiceo/ai-ceo-os/wayland/
chown -R 1000:1000 /mnt/home/aiceo/ai-ceo-os
chmod +x /mnt/home/aiceo/ai-ceo-os/wayland/test-wayland.sh

# Cleanup
rm -rf /mnt/tmp/wayland

# Step 5: Unmount and prepare for reboot
log_header "Step 5/6: Finalization"
log_info "Unmounting filesystems..."
umount -R /mnt
log_info "✓ Filesystems unmounted"

# Step 6: Installation complete
log_header "Step 6/6: Installation Complete"

cat <<EOF
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}
${GREEN}${BOLD}✓ AI CEO OS Installation Successful!${NC}
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

System Configuration:
  Hostname:    ${AICEO_HOSTNAME}
  User:        aiceo (passwordless sudo)
  SSH:         Key-based authentication only
  Networking:  NetworkManager (DHCP)
  Bootloader:  GRUB (UEFI)
  Desktop:     KWin + Wayland (auto-login)
  Display Mgr: SDDM (auto-login as 'aiceo')

Next Steps:
  1. Remove installation media (ISO/USB)
  2. Reboot the system: ${BOLD}reboot${NC}
  3. System will auto-login to Plasma Desktop
  4. SSH in: ${BOLD}ssh aiceo@<ip-address>${NC}
  5. Run validation: ${BOLD}~/ai-ceo-os/wayland/test-wayland.sh${NC}

Story 001 Validation:
  ${BOLD}bash /usr/local/bin/validate-base.sh${NC} (if available)

Story 002 Validation:
  ${BOLD}bash ~/ai-ceo-os/wayland/test-wayland.sh${NC}

EOF

if [ -z "$SSH_PUBLIC_KEY" ]; then
    cat <<EOF
${YELLOW}⚠️  SSH Key Required:${NC}
   Before rebooting, add your SSH public key to:
   ${BOLD}/mnt/home/aiceo/.ssh/authorized_keys${NC}

EOF
fi

cat <<EOF
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

Ready to reboot? Type: ${BOLD}reboot${NC}
EOF
