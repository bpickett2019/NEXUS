# AI CEO OS - Base System Installation

**Story 001: Minimal Ubuntu 22.04 LTS Base**

This directory contains automated installation scripts for the AI CEO OS base system - a minimal, secure Ubuntu 22.04 LTS foundation with SSH access, networking, and passwordless sudo.

## 📋 What Gets Installed

- **Base System**: Ubuntu 22.04 LTS with kernel and firmware
- **Boot**: GRUB UEFI bootloader
- **Networking**: NetworkManager (DHCP by default)
- **Remote Access**: OpenSSH (key-based authentication only)
- **User**: `aiceo` with passwordless sudo privileges
- **Time Sync**: systemd-timesyncd
- **Security**: Password authentication disabled, minimal package set

## 🚀 Quick Start

### Prerequisites

1. **Cloud Instance** (recommended) OR **Local VM**:
   - **Hetzner Cloud**: CX21 instance (~€5/month)
   - **AWS EC2**: t3.medium instance
   - **Local VM**: VirtualBox/UTM with 20GB disk

2. **Ubuntu 22.04 LTS ISO Boot Environment**:
   - Hetzner: Enable "Rescue Mode" (Linux 64-bit)
   - AWS: Use Ubuntu 22.04 LTS AMI
   - Local: Download Ubuntu Server ISO and boot VM

3. **SSH Public Key** (ed25519 recommended):
   ```bash
   # Generate if you don't have one:
   ssh-keygen -t ed25519 -C "aiceo-os"
   cat ~/.ssh/id_ed25519.pub
   ```

### Installation Steps

#### Step 1: Boot into Ubuntu 22.04 Server ISO

**Hetzner:**
- Go to server panel → "Rescue" tab
- Enable "Linux 64-bit" rescue mode
- Reset server
- SSH into rescue system: `ssh root@<ip>`

**AWS:**
- Launch instance with Ubuntu 22.04 LTS AMI
- Connect via EC2 Instance Connect or SSH

**Local VM:**
- Boot from Ubuntu Server ISO
- At prompt, you're already in the live environment

#### Step 2: Download Installation Scripts

```bash
# Update system clock
timedatectl set-ntp true

# Download scripts (replace URL with your repo location)
# Option A: If you have git access
apt-get update
apt-get install -y git
git clone <your-repo-url> /tmp/ai-ceo-os
cd /tmp/ai-ceo-os/ai-ceo-os/base

# Option B: If uploading manually
# On your local machine:
scp -r ai-ceo-os/base root@<ip>:/tmp/
# Then on remote:
cd /tmp/base
```

#### Step 3: Run Installation

**Interactive Mode** (prompts for disk):
```bash
chmod +x install.sh
SSH_PUBLIC_KEY="ssh-ed25519 AAA... your@email" ./install.sh
```

**Non-Interactive Mode** (specify all parameters):
```bash
TARGET_DISK=/dev/sda \
SSH_PUBLIC_KEY="ssh-ed25519 AAA... your@email" \
AICEO_HOSTNAME="aiceo-os" \
./install.sh
```

**Using Config File**:
```bash
# Edit configuration
vim config/install-config.sh

# Run with config
./install.sh
```

#### Step 4: Reboot

```bash
reboot
```

#### Step 5: Validate Installation

After reboot, SSH into your new system:

```bash
ssh aiceo@<ip-address>
```

Run validation script:

```bash
# Copy validation script to the system first
# (or include it in /tmp before unmount during install)

chmod +x 10-validate.sh
./10-validate.sh
```

Expected output: All acceptance criteria pass ✓

## 📁 Directory Structure

```
ai-ceo-os/base/
├── install.sh                  # Master orchestrator script
├── scripts/
│   ├── 01-partition.sh        # Disk partitioning (Task 1)
│   ├── 02-base-install.sh     # Base system install (Task 2)
│   ├── 03-configure-chroot.sh # System configuration (Tasks 3-8)
│   └── 10-validate.sh         # Post-install validation (Task 10)
├── config/
│   └── install-config.sh      # Optional configuration file
└── README.md                  # This file
```

## 🔒 Security Features

- **SSH**: Key-based authentication ONLY (passwords disabled)
- **Sudo**: Passwordless for `aiceo` user (required for automation)
- **Minimal Packages**: Only essential packages installed
- **UEFI Boot**: Modern secure boot support
- **Firewall**: None installed (configure in future stories based on needs)

## ✅ Acceptance Criteria Validation

The installation satisfies all Story 001 acceptance criteria:

- **AC-001**: System boots to login in < 30 seconds
- **AC-002**: SSH key-based authentication working
- **AC-003**: Network connectivity (ping 8.8.8.8, DNS resolution)
- **AC-004**: User `aiceo` has passwordless sudo
- **AC-005**: All systemd services start successfully
- **AC-006**: Disk partitioned: /boot (512MB EFI), / (remaining)
- **AC-007**: All required packages installed
- **AC-008**: Time synchronization active

Run `./scripts/10-validate.sh` after first boot to verify all criteria.

## 🛠️ Troubleshooting

### Installation Fails During Partitioning

**Problem**: Disk already has partitions or is in use

**Solution**:
```bash
# Check current partitions
lsblk

# If needed, wipe disk (DESTRUCTIVE!)
wipefs -a /dev/sda

# Re-run installation
./install.sh
```

### Cannot SSH After Reboot

**Problem**: No SSH key configured or wrong IP

**Solution**:
```bash
# Check if SSH key was added during install
# Boot into rescue mode and check:
mount /dev/sda2 /mnt
cat /mnt/home/aiceo/.ssh/authorized_keys

# Add key manually if missing:
echo "ssh-ed25519 AAA..." >> /mnt/home/aiceo/.ssh/authorized_keys
chmod 600 /mnt/home/aiceo/.ssh/authorized_keys
chown 1000:1000 /mnt/home/aiceo/.ssh/authorized_keys
umount /mnt
reboot
```

### System Won't Boot

**Problem**: GRUB installation failed

**Solution**:
```bash
# Boot into rescue/ISO mode
mount /dev/sda2 /mnt
mount /dev/sda1 /mnt/boot
chroot /mnt

# Reinstall GRUB
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
update-grub

# Exit and reboot
exit
umount -R /mnt
reboot
```

### Network Not Working

**Problem**: NetworkManager not starting

**Solution**:
```bash
# Check service status
systemctl status NetworkManager

# Enable and start if needed
sudo systemctl enable NetworkManager
sudo systemctl start NetworkManager

# Check connections
nmcli device status
nmcli connection show
```

## 🔄 Re-running Installation

The scripts are idempotent where possible, but **partitioning is destructive**. To reinstall:

1. Boot back into ISO/rescue mode
2. Re-run `./install.sh`
3. It will prompt before destroying data

For cloud instances, easier to:
1. Delete instance
2. Create new instance
3. Run installation fresh

## 📚 References

- [Ubuntu Server Installation Guide](https://ubuntu.com/server/docs/install/general)
- [Story 001: Minimal Ubuntu 22.04 LTS Base](../../docs/technical/EE/stories/1-1-minimal-ubuntu-base.md)
- [Epic 001: AI CEO OS Foundation](../../docs/technical/EE/epics/epic-001-ai-ceo-os.md)

## 🎯 Next Steps

After Story 001 is complete:

- **Story 002**: KWin + Wayland desktop environment
- **Story 003**: Automation toolchain (ydotool, wlr-randr)
- **Story 004**: VNC streaming server
- **Story 005**: Flatpak application platform
- **Story 006**: VM image packaging (Hetzner snapshot + AWS AMI)

## 📝 Notes

- These scripts automate the manual steps from Story 001 tasks
- Designed for unattended/scripted deployment
- Cloud-friendly (Hetzner, AWS compatible)
- Story 006 will create reusable VM images
- This story focuses on installation automation, not image creation
