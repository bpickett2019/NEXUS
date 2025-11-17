#!/bin/bash
# AI CEO OS - Cloud Image Installation Script
# Story 001: Minimal Arch Linux Base (WORKING METHOD)
#
# This script uses the official Arch Linux cloud image (qcow2) which is the
# PROVEN WORKING METHOD from Story 001 successful deployment.
#
# The bootstrap method (bootstrap-arch.sh) FAILED due to disk space issues in
# tmpfs rescue environment. This cloud image method succeeded.
#
# Reference: Story 001 Deployment Completion Notes (lines 613-705)
# Deployed successfully to: 91.99.53.224 (Hetzner CX22)

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_step() { echo -e "${BLUE}${BOLD}[STEP]${NC} $1"; }

# Configuration
TARGET_DISK="${TARGET_DISK:-/dev/sda}"
SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"
HOSTNAME="${AICEO_HOSTNAME:-aiceo-os}"
CLOUD_IMAGE_URL="https://geo.mirror.pkgbuild.com/images/latest/Arch-Linux-x86_64-cloudimg.qcow2"

log_info "=== Arch Linux Cloud Image Installation ==="
log_info "Target disk: $TARGET_DISK"
log_info "Hostname: $HOSTNAME"
log_info "Method: Official Arch Linux cloud image (qcow2)"
echo ""

# Check if running in rescue mode
if [ ! -f /etc/arch-release ]; then
    log_warn "Not running in Arch Linux environment"
    log_info "This is expected - we're in Hetzner Debian rescue mode"
fi

# Step 1: Install required tools
log_step "Step 1/9: Installing required tools"
apt-get update -qq
apt-get install -y -qq qemu-utils wget
log_info "✓ Tools installed (qemu-utils, wget)"

# Step 2: Download Arch Linux cloud image
log_step "Step 2/9: Downloading Arch Linux cloud image"
log_info "URL: $CLOUD_IMAGE_URL"
log_info "This may take 2-3 minutes (~700MB download)..."

cd /tmp
wget -q --show-progress "$CLOUD_IMAGE_URL" -O arch-cloudimg.qcow2

log_info "✓ Cloud image downloaded"

# Step 3: Write image to disk
log_step "Step 3/9: Writing cloud image to disk"
log_info "Writing to $TARGET_DISK (this will take 1-2 minutes)..."

qemu-img convert -f qcow2 -O raw arch-cloudimg.qcow2 "$TARGET_DISK"

log_info "✓ Image written to disk"

# Step 4: Resize root partition to use full disk
log_step "Step 4/9: Resizing root partition"
log_info "Expanding root partition to use full disk space..."

# Get partition info
PART_NUM=$(lsblk -ln -o NAME "${TARGET_DISK}" | tail -1 | sed 's/[^0-9]//g')
ROOT_PART="${TARGET_DISK}${PART_NUM}"

# Resize partition
parted -s "$TARGET_DISK" resizepart "$PART_NUM" 100%

# Inform kernel of partition changes
partprobe "$TARGET_DISK"
sleep 2

log_info "✓ Partition resized"

# Step 5: Mount filesystem and resize
log_step "Step 5/9: Mounting and expanding filesystem"
mount "$ROOT_PART" /mnt

# Resize btrfs filesystem
btrfs filesystem resize max /mnt

log_info "✓ Filesystem expanded"

# Step 6: Customize cloud image
log_step "Step 6/9: Customizing system"

# Mount necessary filesystems for chroot
mount --bind /dev /mnt/dev
mount --bind /proc /mnt/proc
mount --bind /sys /mnt/sys
mount -t tmpfs tmpfs /mnt/tmp

log_info "Configuring system in chroot..."

chroot /mnt /bin/bash <<CHROOT_EOF
set -euo pipefail

# Set hostname
echo "$HOSTNAME" > /etc/hostname

# Configure hosts file
cat > /etc/hosts <<EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   $HOSTNAME.localdomain $HOSTNAME
EOF

# Create aiceo user
if ! id aiceo &>/dev/null; then
    useradd -m -G wheel -s /bin/bash aiceo
    echo "aiceo ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/aiceo
    chmod 440 /etc/sudoers.d/aiceo
fi

# Configure SSH
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

# Enable SSH service
systemctl enable sshd

# Install required packages
pacman -Sy --noconfirm
pacman -S --noconfirm base-devel sudo openssh networkmanager

# Enable NetworkManager
systemctl enable NetworkManager

# Enable time sync
systemctl enable systemd-timesyncd

# Disable systemd-time-wait-sync to optimize boot time (Story 001 optimization)
systemctl disable systemd-time-wait-sync.service 2>/dev/null || true

echo "✓ System configured"
CHROOT_EOF

# Step 7: Set up SSH key
log_step "Step 7/9: Configuring SSH key"

if [ -n "$SSH_PUBLIC_KEY" ]; then
    mkdir -p /mnt/home/aiceo/.ssh
    echo "$SSH_PUBLIC_KEY" > /mnt/home/aiceo/.ssh/authorized_keys
    chmod 700 /mnt/home/aiceo/.ssh
    chmod 600 /mnt/home/aiceo/.ssh/authorized_keys
    chroot /mnt chown -R aiceo:aiceo /home/aiceo/.ssh
    log_info "✓ SSH key installed for user 'aiceo'"
else
    log_warn "No SSH_PUBLIC_KEY provided!"
    log_warn "You will need to add your SSH key manually after boot"
fi

# Step 8: Cleanup and unmount
log_step "Step 8/9: Cleanup"

umount /mnt/tmp
umount /mnt/sys
umount /mnt/proc
umount /mnt/dev
umount /mnt

log_info "✓ Filesystems unmounted"

# Step 9: Installation complete
log_step "Step 9/9: Installation Complete"

cat <<EOF

${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}
${GREEN}${BOLD}✓ Arch Linux Installation Successful!${NC}
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

System Configuration:
  Hostname:    ${HOSTNAME}
  User:        aiceo (passwordless sudo)
  SSH:         Key-based authentication only
  Networking:  NetworkManager (DHCP)
  Filesystem:  btrfs (expanded to full disk)
  Boot:        Optimized (<10 seconds expected)

Next Steps:
  1. ${BOLD}Disable rescue mode via Hetzner API${NC}
  2. ${BOLD}Reboot the server${NC}
  3. Wait 60 seconds for boot
  4. ${BOLD}SSH in: ssh -i <key> aiceo@<ip-address>${NC}
  5. Verify installation: systemctl status

${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

EOF

if [ -z "$SSH_PUBLIC_KEY" ]; then
    cat <<EOF
${YELLOW}⚠️  SSH Key Required:${NC}
   Before rebooting, you must add your SSH public key.
   The system will be inaccessible without it!

EOF
fi
