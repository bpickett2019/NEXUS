#!/bin/bash
# AI CEO OS - Installation Configuration (Optional)
#
# This file can be used to pre-configure installation parameters.
# Alternatively, pass them as environment variables to install.sh
#
# Usage:
#   1. Edit this file with your settings
#   2. Run: ./install.sh
#
# Or use environment variables:
#   TARGET_DISK=/dev/sda SSH_PUBLIC_KEY="..." ./install.sh

# Target disk for installation (e.g., /dev/sda, /dev/vda, /dev/nvme0n1)
# Leave empty for interactive prompt
TARGET_DISK="${TARGET_DISK:-}"

# System hostname
AICEO_HOSTNAME="${AICEO_HOSTNAME:-aiceo-os}"

# SSH public key for 'aiceo' user (ed25519 recommended)
# Example: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... user@host"
SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"

# Timezone (default: UTC)
TIMEZONE="${TIMEZONE:-UTC}"

# Locale (default: en_US.UTF-8)
LOCALE="${LOCALE:-en_US.UTF-8}"
