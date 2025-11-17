#!/bin/bash
# Task 10: Verification and Testing
# Validates all acceptance criteria after first boot

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

log_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASS++))
}

log_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAIL++))
}

log_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AI CEO OS - Story 001 Validation Script"
echo "Testing all Acceptance Criteria (AC-001 through AC-008)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# AC-001: Boot time < 30 seconds
echo "Testing AC-001: Boot time < 30 seconds"
if command -v systemd-analyze &> /dev/null; then
    boot_time=$(systemd-analyze | grep "Startup finished" | grep -oP '\d+\.\d+s' | tail -1 | sed 's/s//')
    if (( $(echo "$boot_time < 30" | bc -l) )); then
        log_pass "Boot time: ${boot_time}s (< 30s target)"
    else
        log_fail "Boot time: ${boot_time}s (exceeds 30s target)"
    fi
    systemd-analyze
else
    log_fail "systemd-analyze not available"
fi
echo ""

# AC-002: SSH key-based authentication configured
echo "Testing AC-002: SSH key authentication (password auth disabled)"
if grep -qE "^PasswordAuthentication no" /etc/ssh/sshd_config* 2>/dev/null || \
   grep -qE "^PasswordAuthentication no" /etc/ssh/sshd_config.d/* 2>/dev/null; then
    log_pass "PasswordAuthentication disabled"
else
    log_fail "PasswordAuthentication not disabled in sshd_config"
fi

if grep -qE "^PubkeyAuthentication yes" /etc/ssh/sshd_config* 2>/dev/null || \
   grep -qE "^PubkeyAuthentication yes" /etc/ssh/sshd_config.d/* 2>/dev/null; then
    log_pass "PubkeyAuthentication enabled"
else
    log_fail "PubkeyAuthentication not explicitly enabled"
fi

if [ -f /home/aiceo/.ssh/authorized_keys ]; then
    log_pass "authorized_keys file exists"
    key_count=$(grep -c "^ssh-" /home/aiceo/.ssh/authorized_keys 2>/dev/null || echo "0")
    if [ "$key_count" -gt 0 ]; then
        log_pass "SSH keys configured ($key_count key(s))"
    else
        log_fail "No SSH keys in authorized_keys"
    fi
else
    log_fail "authorized_keys file not found"
fi
echo ""

# AC-003: Network connectivity
echo "Testing AC-003: Network connectivity"
if ping -c 3 8.8.8.8 &> /dev/null; then
    log_pass "IP connectivity (ping 8.8.8.8)"
else
    log_fail "No IP connectivity"
fi

if ping -c 3 google.com &> /dev/null; then
    log_pass "DNS resolution (ping google.com)"
else
    log_fail "DNS resolution failed"
fi

if systemctl is-active NetworkManager &> /dev/null; then
    log_pass "NetworkManager service active"
else
    log_fail "NetworkManager service not active"
fi
echo ""

# AC-004: Passwordless sudo for 'aiceo'
echo "Testing AC-004: Passwordless sudo for 'aiceo'"
if sudo -l -U aiceo 2>/dev/null | grep -q "NOPASSWD"; then
    log_pass "User 'aiceo' has NOPASSWD sudo"
else
    log_fail "NOPASSWD sudo not configured for 'aiceo'"
fi

if [ "$(whoami)" = "aiceo" ]; then
    if timeout 2 sudo ls /root &> /dev/null; then
        log_pass "Sudo execution works without password"
    else
        log_fail "Sudo execution failed"
    fi
fi
echo ""

# AC-005: All systemd services healthy
echo "Testing AC-005: systemd services (zero failed units)"
failed_count=$(systemctl --failed --no-legend | wc -l)
if [ "$failed_count" -eq 0 ]; then
    log_pass "No failed systemd services"
else
    log_fail "$failed_count failed systemd service(s)"
    systemctl --failed
fi
echo ""

# AC-006: Disk partitions
echo "Testing AC-006: Disk partitions (/boot EFI 512MB, / root)"
boot_partition=$(df /boot 2>/dev/null | tail -1 | awk '{print $1}' || echo "")
root_partition=$(df / | tail -1 | awk '{print $1}')

if [ -n "$boot_partition" ] && [ -n "$root_partition" ]; then
    log_pass "Partitions mounted: /boot=$boot_partition, /=$root_partition"
else
    log_fail "Partition detection failed"
fi

boot_size=$(df -BM /boot 2>/dev/null | tail -1 | awk '{print $2}' | sed 's/M//' || echo "0")
if [ "$boot_size" -ge 200 ] && [ "$boot_size" -le 550 ]; then
    log_pass "/boot partition size: ${boot_size}MB (~512MB target)"
else
    log_fail "/boot partition size: ${boot_size}MB (expected ~512MB)"
fi

boot_fstype=$(df -T /boot 2>/dev/null | tail -1 | awk '{print $2}' || echo "unknown")
root_fstype=$(df -T / | tail -1 | awk '{print $2}')
if [ "$boot_fstype" = "vfat" ]; then
    log_pass "/boot filesystem: vfat (FAT32)"
else
    log_fail "/boot filesystem: $boot_fstype (expected vfat)"
fi
if [ "$root_fstype" = "ext4" ]; then
    log_pass "/ filesystem: ext4"
else
    log_fail "/ filesystem: $root_fstype (expected ext4)"
fi

echo ""
log_info "Disk layout:"
lsblk
echo ""

# AC-007: Required packages installed
echo "Testing AC-007: Required base packages"
required_packages=("linux-generic" "linux-firmware" "grub-efi-amd64" "openssh-server" "sudo" "network-manager")
for pkg in "${required_packages[@]}"; do
    if dpkg -l "$pkg" 2>/dev/null | grep -q "^ii"; then
        log_pass "Package installed: $pkg"
    else
        log_fail "Package missing: $pkg"
    fi
done
echo ""

# AC-008: Time synchronization
echo "Testing AC-008: Time synchronization"
if systemctl is-active systemd-timesyncd &> /dev/null; then
    log_pass "systemd-timesyncd service active"
else
    log_fail "systemd-timesyncd service not active"
fi

if timedatectl status | grep -q "NTP service: active"; then
    log_pass "NTP service active"
else
    log_fail "NTP service not active"
fi

log_info "Time status:"
timedatectl status
echo ""

# Summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Validation Summary"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}PASSED: $PASS${NC}"
echo -e "${RED}FAILED: $FAIL${NC}"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo -e "${GREEN}✓ All acceptance criteria validated successfully!${NC}"
    echo "Story 001: Minimal Ubuntu 22.04 LTS Base - COMPLETE"
    exit 0
else
    echo -e "${RED}✗ Some acceptance criteria failed validation${NC}"
    echo "Review failed checks above and remediate issues"
    exit 1
fi
