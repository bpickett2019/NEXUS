#!/bin/bash
# Install Arch Linux using official cloud image
# Based on: https://wiki.archlinux.org/title/Arch_Linux_on_a_VPS#Hetzner_Cloud

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }

# Configuration
TARGET_DISK="${TARGET_DISK:-/dev/sda}"
SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"
HOSTNAME="${AICEO_HOSTNAME:-aiceo-os-001}"

log_info "=== Arch Linux Cloud Image Installation ==="

# Step 1: Download Arch cloud image
log_info "Downloading Arch Linux cloud image..."
cd /tmp
curl -L -o archlinux.qcow2 "https://geo.mirror.pkgbuild.com/images/latest/Arch-Linux-x86_64-cloudimg.qcow2"
log_info "✓ Cloud image downloaded"

# Step 2: Write image to disk
log_info "Writing image to $TARGET_DISK..."
qemu-img convert -f qcow2 -O raw archlinux.qcow2 "$TARGET_DISK"
log_info "✓ Image written to disk"

# Step 3: Grow root partition to use full disk
log_info "Expanding root partition..."
growpart "$TARGET_DISK" 2 || log_info "Partition already at max size"
resize2fs "${TARGET_DISK}2" || log_info "Filesystem already resized"
log_info "✓ Partition expanded"

# Step 4: Mount and customize
log_info "Mounting filesystem for customization..."
mkdir -p /mnt
mount "${TARGET_DISK}2" /mnt
mount "${TARGET_DISK}1" /mnt/boot
log_info "✓ Filesystem mounted"

# Step 5: Customize installation
log_info "Customizing system..."

# Set hostname
echo "$HOSTNAME" > /mnt/etc/hostname
cat > /mnt/etc/hosts <<EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   $HOSTNAME.localdomain $HOSTNAME
EOF

# Configure SSH
mkdir -p /mnt/etc/ssh/sshd_config.d
cat > /mnt/etc/ssh/sshd_config.d/99-harden.conf <<'EOF'
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
EOF

# Disable default arch user, create aiceo user
arch-chroot /mnt /bin/bash <<'CHROOT_EOF'
# Remove default arch user
userdel -r arch 2>/dev/null || true

# Create aiceo user
useradd -m -G wheel -s /bin/bash aiceo

# Passwordless sudo
echo "aiceo ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/aiceo
chmod 440 /etc/sudoers.d/aiceo

# Install additional required packages
pacman -Sy --noconfirm base-devel sudo openssh

# Enable services
systemctl enable sshd
systemctl enable systemd-networkd
systemctl enable systemd-resolved
systemctl enable systemd-timesyncd

echo "✓ System customized"
CHROOT_EOF

# Add SSH key for aiceo user
if [ -n "$SSH_PUBLIC_KEY" ]; then
    mkdir -p /mnt/home/aiceo/.ssh
    echo "$SSH_PUBLIC_KEY" > /mnt/home/aiceo/.ssh/authorized_keys
    chmod 700 /mnt/home/aiceo/.ssh
    chmod 600 /mnt/home/aiceo/.ssh/authorized_keys
    arch-chroot /mnt chown -R aiceo:aiceo /home/aiceo/.ssh
    log_info "✓ SSH key installed"
else
    log_info "⚠ No SSH key provided - you won't be able to login!"
fi

log_info "✓ Customization complete"

# Step 6: Unmount and finish
log_info "Unmounting filesystems..."
umount -R /mnt
log_info "✓ Installation complete!"

log_info "=== Next Steps ==="
log_info "1. Disable rescue mode via Hetzner API"
log_info "2. Reboot the server"
log_info "3. SSH in as: ssh -i <key> aiceo@<ip>"
