#!/bin/bash
# Arch Linux Bootstrap Installation for Hetzner Debian Rescue Mode
# Based on: https://wiki.archlinux.org/title/Install_Arch_Linux_from_existing_Linux
#
# ⚠️  WARNING: THIS METHOD FAILED IN PRODUCTION TESTING
# This script has known issues with disk space in tmpfs rescue environment.
# Multiple attempts to fix pacman cache issues were unsuccessful.
#
# ✅ USE install-cloud-image.sh INSTEAD (proven working method from Story 001)
#
# This file is kept for debugging/reference purposes only.
# See Story 001 Deployment Completion Notes (lines 653-656) for details.
#
# This script bootstraps Arch Linux from the Hetzner Debian rescue system

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Configuration
TARGET_DISK="${TARGET_DISK:-/dev/sda}"
SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"
HOSTNAME="${AICEO_HOSTNAME:-aiceo-os-001}"
ARCH_MIRROR="https://geo.mirror.pkgbuild.com"

log_info "=== Arch Linux Bootstrap Installation ==="
log_info "Target disk: $TARGET_DISK"
log_info "Hostname: $HOSTNAME"

# Step 1: Partition disk
log_info "Step 1: Partitioning disk..."
parted -s "$TARGET_DISK" -- mklabel gpt
parted -s "$TARGET_DISK" -- mkpart primary fat32 1MiB 513MiB
parted -s "$TARGET_DISK" -- set 1 esp on
parted -s "$TARGET_DISK" -- mkpart primary ext4 513MiB 100%
log_info "✓ Disk partitioned"

# Format partitions
log_info "Formatting partitions..."
mkfs.fat -F32 "${TARGET_DISK}1"
mkfs.ext4 -F "${TARGET_DISK}2"
log_info "✓ Partitions formatted"

# Step 2: Mount filesystems
log_info "Step 2: Mounting filesystems..."
mount "${TARGET_DISK}2" /mnt
mkdir -p /mnt/boot
mount "${TARGET_DISK}1" /mnt/boot
log_info "✓ Filesystems mounted"

# Step 3: Download and extract Arch bootstrap
log_info "Step 3: Downloading Arch Linux bootstrap..."
cd /tmp
BOOTSTRAP_URL="${ARCH_MIRROR}/iso/latest/archlinux-bootstrap-x86_64.tar.zst"
log_info "Downloading from: $BOOTSTRAP_URL"
curl -L -o archlinux-bootstrap.tar.zst "$BOOTSTRAP_URL"
log_info "✓ Bootstrap downloaded"

log_info "Extracting bootstrap..."
# Install zstd if not present
if ! command -v zstd &> /dev/null; then
    apt-get update -qq && apt-get install -y -qq zstd
fi
tar -I zstd -xf archlinux-bootstrap.tar.zst -C /tmp
log_info "✓ Bootstrap extracted to /tmp/root.x86_64"

# Step 4: Configure bootstrap environment
log_info "Step 4: Configuring bootstrap..."
echo "Server = $ARCH_MIRROR/\$repo/os/\$arch" > /tmp/root.x86_64/etc/pacman.d/mirrorlist

# Bind-mount /mnt into bootstrap so pacstrap can access it
mkdir -p /tmp/root.x86_64/mnt
mount --bind /mnt /tmp/root.x86_64/mnt

log_info "✓ Mirrorlist configured and /mnt bind-mounted"

# Step 5: Initialize pacman keyring and install base system (all in bootstrap chroot)
log_info "Step 5: Initializing keyring and installing base system..."
log_info "This will take ~5-8 minutes (downloading ~800MB)..."

# Run everything in the bootstrap chroot with /mnt bind-mounted
/tmp/root.x86_64/bin/arch-chroot /tmp/root.x86_64 /bin/bash <<'INSTALL_EOF'
set -euo pipefail

# Initialize pacman keyring
pacman-key --init
pacman-key --populate archlinux

# Use pacstrap to install to /mnt (which is bind-mounted from host)
pacstrap -c /mnt base base-devel linux linux-firmware grub efibootmgr networkmanager openssh sudo

echo "✓ Base system installed to /mnt"
INSTALL_EOF

# Cleanup bind mount
umount /tmp/root.x86_64/mnt || true

log_info "✓ Base system installed"

# Step 7: Generate fstab
log_info "Step 7: Generating fstab..."
/tmp/root.x86_64/usr/bin/genfstab -U /mnt >> /mnt/etc/fstab
log_info "✓ fstab generated"

# Step 8: Configure the new system (chroot into actual installation)
log_info "Step 8: Configuring system..."
arch-chroot /mnt /bin/bash <<CHROOT_EOF
set -euo pipefail

# Timezone
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
hwclock --systohc

# Locale
sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# Hostname
echo "$HOSTNAME" > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   $HOSTNAME.localdomain $HOSTNAME
EOF

# Install and configure GRUB
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB || true
grub-mkconfig -o /boot/grub/grub.cfg

# Network
systemctl enable NetworkManager

# SSH
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config
systemctl enable sshd

# Create user
useradd -m -G wheel -s /bin/bash aiceo
echo "aiceo ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/aiceo
chmod 440 /etc/sudoers.d/aiceo

# SSH key
mkdir -p /home/aiceo/.ssh
echo "$SSH_PUBLIC_KEY" > /home/aiceo/.ssh/authorized_keys
chmod 700 /home/aiceo/.ssh
chmod 600 /home/aiceo/.ssh/authorized_keys
chown -R aiceo:aiceo /home/aiceo/.ssh

# Time sync
systemctl enable systemd-timesyncd

echo "✓ System configured"
CHROOT_EOF

log_info "✓ System configured"

# Step 9: Cleanup and unmount
log_info "Step 9: Cleaning up..."
umount -R /mnt
log_info "✓ Installation complete!"

log_info "=== Installation Successful ==="
log_info "Next steps:"
log_info "  1. Disable rescue mode via Hetzner API"
log_info "  2. Reboot the server"
log_info "  3. SSH in as: ssh -i <key> aiceo@<ip>"
