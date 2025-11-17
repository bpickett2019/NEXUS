#!/bin/bash
# Task 2: Install Base System
# Installs essential Ubuntu packages using debootstrap

set -euo pipefail

GREEN='\033[0;32m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

# Load disk configuration from previous step
if [ -f /tmp/disk-config.sh ]; then
    source /tmp/disk-config.sh
fi

# Verify mount point exists
if ! mountpoint -q /mnt; then
    echo "Error: /mnt is not mounted. Run 01-partition.sh first."
    exit 1
fi

# Subtask 2.1: Install base packages with debootstrap
log_info "Subtask 2.1: Installing base system packages..."
log_info "This may take 5-10 minutes depending on internet speed..."

# Install debootstrap if not available
if ! command -v debootstrap &> /dev/null; then
    log_info "Installing debootstrap..."
    apt-get update
    apt-get install -y debootstrap
fi

# Run debootstrap to install Ubuntu 22.04 LTS (jammy) base system
debootstrap jammy /mnt http://archive.ubuntu.com/ubuntu

log_info "✓ Base system packages installed"

# Subtask 2.2: Generate fstab
log_info "Subtask 2.2: Generating fstab with UUIDs..."

# Get UUIDs for partitions
ROOT_UUID=$(blkid -s UUID -o value "${PART_ROOT}")
EFI_UUID=$(blkid -s UUID -o value "${PART_EFI}")

# Generate fstab
cat > /mnt/etc/fstab <<EOF
# /etc/fstab: static file system information.
#
# Use 'blkid' to print the universally unique identifier for a
# device; this may be used with UUID= as a more robust way to name devices
# that works even if disks are added and removed. See fstab(5).
#
# <file system> <mount point>   <type>  <options>       <dump>  <pass>

# Root filesystem
UUID=${ROOT_UUID}  /               ext4    errors=remount-ro 0       1

# EFI System Partition
UUID=${EFI_UUID}  /boot           vfat    umask=0077      0       1
EOF

log_info "✓ fstab generated"

# Subtask 2.3: Verify fstab entries
log_info "Subtask 2.3: Verifying fstab entries..."
echo ""
echo "Generated fstab:"
cat /mnt/etc/fstab
echo ""

# Check for UUID-based mounts
if ! grep -q "UUID=" /mnt/etc/fstab; then
    echo "Warning: fstab does not contain UUID-based mounts!"
    exit 1
fi

# Verify both partitions are in fstab
fstab_entries=$(grep -c "^UUID=" /mnt/etc/fstab || true)
if [ "${fstab_entries}" -lt 2 ]; then
    echo "Warning: Expected at least 2 UUID entries in fstab (root and EFI), found ${fstab_entries}"
    exit 1
fi

log_info "✓ fstab verified (UUID-based mounts for ${fstab_entries} partitions)"

log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_info "Task 2 Complete: Base system installed"
log_info "- Method: debootstrap (Ubuntu 22.04 LTS jammy)"
log_info "- fstab: UUID-based mounts configured"
log_info "- Ready for chroot configuration"
