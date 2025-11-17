#!/bin/bash
# Task 1: Prepare Installation Environment
# Creates EFI partition (512MB) and root partition (remaining space)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../config/install-config.sh" 2>/dev/null || true

# Color output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Subtask 1.1: Verify we're in live environment
log_info "Subtask 1.1: Verifying Ubuntu ISO environment..."
if [ ! -f /etc/lsb-release ]; then
    log_error "Not running in Ubuntu environment!"
    exit 1
fi
log_info "✓ Ubuntu ISO environment confirmed"

# Subtask 1.2: Verify internet connectivity
log_info "Subtask 1.2: Verifying internet connectivity..."
if ! ping -c 3 ubuntu.com &>/dev/null; then
    log_error "No internet connectivity! Cannot proceed."
    log_info "Try: dhclient or systemctl start NetworkManager"
    exit 1
fi
log_info "✓ Internet connectivity verified"

# Determine target disk
if [ -z "${TARGET_DISK:-}" ]; then
    log_warn "TARGET_DISK not set. Available disks:"
    lsblk -d -n -o NAME,SIZE,TYPE | grep disk
    echo ""
    read -p "Enter target disk (e.g., sda, vda, nvme0n1): " disk_input
    TARGET_DISK="/dev/${disk_input}"
fi

# Confirm destructive operation
log_warn "⚠️  WARNING: This will DESTROY all data on ${TARGET_DISK}"
lsblk "${TARGET_DISK}" || exit 1
echo ""
read -p "Type 'yes' to continue: " confirmation
if [ "${confirmation}" != "yes" ]; then
    log_error "Aborted by user"
    exit 1
fi

# Subtask 1.3: Partition disk
log_info "Subtask 1.3: Partitioning disk ${TARGET_DISK}..."

# Detect disk naming convention
if [[ "${TARGET_DISK}" =~ nvme ]]; then
    PART_EFI="${TARGET_DISK}p1"
    PART_ROOT="${TARGET_DISK}p2"
else
    PART_EFI="${TARGET_DISK}1"
    PART_ROOT="${TARGET_DISK}2"
fi

# Create GPT partition table and partitions
parted -s "${TARGET_DISK}" mklabel gpt
parted -s "${TARGET_DISK}" mkpart primary fat32 1MiB 513MiB
parted -s "${TARGET_DISK}" set 1 esp on
parted -s "${TARGET_DISK}" mkpart primary ext4 513MiB 100%

log_info "✓ Partitions created:"
lsblk "${TARGET_DISK}"

# Subtask 1.4: Format partitions
log_info "Subtask 1.4: Formatting partitions..."
mkfs.fat -F32 "${PART_EFI}"
mkfs.ext4 -F "${PART_ROOT}"
log_info "✓ Partitions formatted (EFI: FAT32, Root: ext4)"

# Subtask 1.5: Mount filesystems
log_info "Subtask 1.5: Mounting filesystems..."
mount "${PART_ROOT}" /mnt
mkdir -p /mnt/boot
mount "${PART_EFI}" /mnt/boot
log_info "✓ Filesystems mounted:"
df -h /mnt /mnt/boot

# Save partition info for later scripts
cat > /tmp/disk-config.sh <<EOF
export TARGET_DISK="${TARGET_DISK}"
export PART_EFI="${PART_EFI}"
export PART_ROOT="${PART_ROOT}"
EOF

log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_info "Task 1 Complete: Installation environment ready"
log_info "- EFI partition: ${PART_EFI} (512MB, FAT32)"
log_info "- Root partition: ${PART_ROOT} (ext4)"
log_info "- Mounted at: /mnt"
