#!/bin/bash
# Tasks 3-8: System Configuration (runs INSIDE chroot)
# This script is executed via chroot by the installer

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Task 3: Configure System (timezone, locale, hostname)
log_info "━━━ Task 3: System Configuration ━━━"

# Subtask 3.2: Set timezone to UTC
log_info "Subtask 3.2: Setting timezone to UTC..."
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
log_info "✓ Timezone set to UTC"

# Subtask 3.3: Generate /etc/adjtime
log_info "Subtask 3.3: Generating /etc/adjtime..."
hwclock --systohc
log_info "✓ Hardware clock synchronized"

# Subtask 3.4: Configure locale
log_info "Subtask 3.4: Configuring locale (en_US.UTF-8)..."
sed -i 's/^# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
log_info "✓ Locale configured"

# Subtask 3.5: Set hostname
log_info "Subtask 3.5: Setting hostname..."
HOSTNAME="${AICEO_HOSTNAME:-aiceo-os}"
echo "${HOSTNAME}" > /etc/hostname
log_info "✓ Hostname set to: ${HOSTNAME}"

# Subtask 3.6: Configure /etc/hosts
log_info "Subtask 3.6: Configuring /etc/hosts..."
cat > /etc/hosts <<EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   ${HOSTNAME}.localdomain ${HOSTNAME}
EOF
log_info "✓ /etc/hosts configured"

# Task 4: Install and Configure GRUB Bootloader
log_info "━━━ Task 4: GRUB Bootloader ━━━"

# Subtask 4.1: Install GRUB packages
log_info "Subtask 4.1: Installing GRUB and efibootmgr..."
apt-get update
apt-get install -y grub-efi-amd64 efibootmgr linux-generic linux-firmware
log_info "✓ GRUB packages installed"

# Subtask 4.2: Install GRUB to EFI partition
log_info "Subtask 4.2: Installing GRUB to EFI partition..."
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB --no-floppy
log_info "✓ GRUB installed to EFI"

# Subtask 4.3: Generate GRUB configuration
log_info "Subtask 4.3: Generating GRUB config..."
update-grub
log_info "✓ GRUB config generated"

# Subtask 4.4: Verify GRUB EFI entry
log_info "Subtask 4.4: Verifying GRUB EFI entry..."
if efibootmgr | grep -q "GRUB\|ubuntu"; then
    log_info "✓ GRUB EFI entry confirmed:"
    efibootmgr | grep -i "GRUB\|ubuntu"
else
    log_warn "Warning: GRUB entry not found in efibootmgr"
fi

# Task 5: Configure Networking
log_info "━━━ Task 5: Networking Configuration ━━━"

# Subtask 5.1: Install NetworkManager
log_info "Subtask 5.1: Installing NetworkManager..."
apt-get install -y network-manager
log_info "✓ NetworkManager installed"

# Subtask 5.2: Enable NetworkManager service
log_info "Subtask 5.2: Enabling NetworkManager service..."
systemctl enable NetworkManager
log_info "✓ NetworkManager service enabled"

# Subtask 5.3: Verify DHCP default
log_info "Subtask 5.3: NetworkManager will use DHCP by default (no config needed)"

# Task 6: Install and Configure SSH
log_info "━━━ Task 6: SSH Configuration ━━━"

# Subtask 6.1: Install OpenSSH
log_info "Subtask 6.1: Installing OpenSSH..."
apt-get install -y openssh-server
log_info "✓ OpenSSH installed"

# Subtask 6.2: Configure sshd_config
log_info "Subtask 6.2: Configuring SSH (key-only authentication)..."
mkdir -p /etc/ssh/sshd_config.d
cat > /etc/ssh/sshd_config.d/aiceo-security.conf <<'EOF'
# AI CEO OS - Secure SSH Configuration
# Key-based authentication only, no passwords

PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
ChallengeResponseAuthentication no
UsePAM yes
X11Forwarding no
PrintMotd no
AcceptEnv LANG LC_*
EOF
log_info "✓ SSH configured (key-only authentication)"

# Subtask 6.3: Enable SSH service
log_info "Subtask 6.3: Enabling SSH service..."
systemctl enable ssh
log_info "✓ SSH service enabled"

# Subtask 6.4: Verify sshd_config syntax
log_info "Subtask 6.4: Verifying sshd_config syntax..."
if /usr/sbin/sshd -t; then
    log_info "✓ sshd_config syntax valid"
else
    log_warn "Warning: sshd_config syntax check failed"
fi

# Task 7: Create User and Configure Sudo
log_info "━━━ Task 7: User and Sudo Configuration ━━━"

# Subtask 7.1: Install sudo
log_info "Subtask 7.1: Installing sudo..."
apt-get install -y sudo
log_info "✓ sudo installed"

# Subtask 7.2: Create user 'aiceo'
log_info "Subtask 7.2: Creating user 'aiceo'..."
useradd -m -G sudo -s /bin/bash aiceo
log_info "✓ User 'aiceo' created"

# Subtask 7.3: Configure passwordless sudo
log_info "Subtask 7.3: Configuring passwordless sudo..."
mkdir -p /etc/sudoers.d
echo "aiceo ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/aiceo
chmod 440 /etc/sudoers.d/aiceo
log_info "✓ Passwordless sudo configured for 'aiceo'"

# Subtask 7.4-7.6: Setup SSH authorized_keys
log_info "Subtasks 7.4-7.6: Setting up SSH authorized_keys..."
mkdir -p /home/aiceo/.ssh
chmod 700 /home/aiceo/.ssh

# Check if SSH_PUBLIC_KEY is provided
if [ -n "${SSH_PUBLIC_KEY:-}" ]; then
    echo "${SSH_PUBLIC_KEY}" > /home/aiceo/.ssh/authorized_keys
    chmod 600 /home/aiceo/.ssh/authorized_keys
    chown -R aiceo:aiceo /home/aiceo/.ssh
    log_info "✓ SSH key installed for user 'aiceo'"
else
    touch /home/aiceo/.ssh/authorized_keys
    chmod 600 /home/aiceo/.ssh/authorized_keys
    chown -R aiceo:aiceo /home/aiceo/.ssh
    log_warn "No SSH_PUBLIC_KEY provided - you must add SSH key manually after installation"
    log_warn "Add your key to: /home/aiceo/.ssh/authorized_keys"
fi

# Task 8: Configure Time Synchronization
log_info "━━━ Task 8: Time Synchronization ━━━"

# Subtask 8.1: Enable systemd-timesyncd
log_info "Subtask 8.1: Enabling systemd-timesyncd..."
systemctl enable systemd-timesyncd
log_info "✓ systemd-timesyncd enabled"

# Subtask 8.2: Note about time sync verification
log_info "Subtask 8.2: Time sync will be verified after first boot (timedatectl)"

log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_info "Tasks 3-8 Complete: System configured"
log_info "- OS: Ubuntu 22.04 LTS"
log_info "- Timezone: UTC"
log_info "- Locale: en_US.UTF-8"
log_info "- Hostname: ${HOSTNAME}"
log_info "- Bootloader: GRUB (UEFI)"
log_info "- Networking: NetworkManager (DHCP)"
log_info "- SSH: Key-only authentication"
log_info "- User: aiceo (passwordless sudo, sudo group)"
log_info "- Time sync: systemd-timesyncd"
