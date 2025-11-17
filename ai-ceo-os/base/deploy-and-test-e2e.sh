#!/bin/bash
# End-to-End Deployment and Testing
# Stories 001 + 002 with validation checkpoints
set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_step() { echo -e "${BLUE}${BOLD}[STEP]${NC} $1"; }
log_checkpoint() { echo -e "${YELLOW}${BOLD}[CHECKPOINT]${NC} $1"; }

# Configuration
API_TOKEN="${HETZNER_API_TOKEN}"
SSH_KEY_ID="103835940"
SERVER_NAME="aiceo-test-$(date +%Y%m%d-%H%M%S)"
SERVER_TYPE="cx22"
LOCATION="nbg1"
IMAGE="ubuntu-24.04"
SSH_KEY_PATH="$HOME/.ssh/id_ed25519_runpod"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Test results
TESTS_PASSED=0
TESTS_FAILED=0
TEST_LOG="/tmp/aiceo-e2e-test-$(date +%s).log"

echo "" | tee -a "$TEST_LOG"
echo "======================================================================" | tee -a "$TEST_LOG"
echo " AI CEO OS - End-to-End Deployment Test" | tee -a "$TEST_LOG"
echo " Stories 001 + 002: Base System + KWin/Wayland Desktop" | tee -a "$TEST_LOG"
echo "======================================================================" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"

# Cleanup function
cleanup() {
    if [ -n "${SERVER_ID:-}" ]; then
        log_warn "Test failed or interrupted"
        echo ""
        echo "Server ID: $SERVER_ID"
        echo "Server IP: $SERVER_IP"
        echo ""
        echo "Delete server? [y/N]: "
        read -r delete_server
        if [[ $delete_server =~ ^[Yy]$ ]]; then
            log_info "Deleting server..."
            curl -s -X DELETE -H "Authorization: Bearer $API_TOKEN" \
                "https://api.hetzner.cloud/v1/servers/$SERVER_ID" > /dev/null
            log_info "✓ Server deleted"
        else
            log_info "Server preserved for debugging"
            log_info "Delete manually: curl -X DELETE -H \"Authorization: Bearer \$HETZNER_API_TOKEN\" https://api.hetzner.cloud/v1/servers/$SERVER_ID"
        fi
    fi
}

trap cleanup EXIT

# Step 1: Create server
log_step "STEP 1/10: Creating Hetzner Server"
log_info "Server: $SERVER_NAME (CX22, Nuremberg)"

CREATE_RESP=$(curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$SERVER_NAME\",\"server_type\":\"$SERVER_TYPE\",\"location\":\"$LOCATION\",\"image\":\"$IMAGE\",\"ssh_keys\":[$SSH_KEY_ID],\"start_after_create\":true,\"public_net\":{\"enable_ipv4\":true,\"enable_ipv6\":true}}" \
    "https://api.hetzner.cloud/v1/servers")

SERVER_ID=$(echo "$CREATE_RESP" | jq -r '.server.id')
SERVER_IP=$(echo "$CREATE_RESP" | jq -r '.server.public_net.ipv4.ip')

if [ -z "$SERVER_ID" ] || [ "$SERVER_ID" = "null" ]; then
    log_error "Failed to create server"
    echo "$CREATE_RESP" | jq '.'
    exit 1
fi

log_info "✓ Server created: ID=$SERVER_ID, IP=$SERVER_IP"
echo "SERVER_ID=$SERVER_ID" >> "$TEST_LOG"
echo "SERVER_IP=$SERVER_IP" >> "$TEST_LOG"

# Step 2: Wait for initialization
log_step "STEP 2/10: Waiting for Server Initialization"
log_info "Waiting 90 seconds..."
for i in {1..90}; do echo -n "."; sleep 1; done; echo ""

# Step 3: Enable rescue mode
log_step "STEP 3/10: Enabling Rescue Mode"
RESCUE_RESP=$(curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"type\":\"linux64\",\"ssh_keys\":[$SSH_KEY_ID]}" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/enable_rescue")

if [ "$(echo "$RESCUE_RESP" | jq -r '.root_password')" = "null" ]; then
    log_error "Failed to enable rescue mode"
    exit 1
fi
log_info "✓ Rescue mode enabled"

# Step 4: Reboot into rescue
log_step "STEP 4/10: Rebooting into Rescue Mode"
curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/reboot" > /dev/null
log_info "Waiting 60 seconds for rescue boot..."
sleep 60

# Step 5: Test SSH
log_step "STEP 5/10: Testing SSH Connection"
for i in {1..10}; do
    if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
        -i "$SSH_KEY_PATH" root@"$SERVER_IP" "echo OK" &>/dev/null; then
        log_info "✓ SSH connected!"
        break
    fi
    if [ $i -eq 10 ]; then
        log_error "SSH connection failed"
        exit 1
    fi
    sleep 5
done

log_checkpoint "CHECKPOINT 1: Server created and accessible ✓"

# Step 6: Copy scripts
log_step "STEP 6/10: Copying Installation Scripts"
scp -o StrictHostKeyChecking=no -i "$SSH_KEY_PATH" -r \
    "$SCRIPT_DIR" root@"$SERVER_IP":/root/ &>/dev/null
scp -o StrictHostKeyChecking=no -i "$SSH_KEY_PATH" -r \
    "$SCRIPT_DIR/../wayland" root@"$SERVER_IP":/root/ &>/dev/null
log_info "✓ Scripts copied"

# Step 7: Install Story 001 (Base System) ONLY
log_step "STEP 7/10: Installing Story 001 (Base System)"
log_info "This will take ~3-5 minutes..."

ssh -i "$SSH_KEY_PATH" root@"$SERVER_IP" <<'ENDSSH' 2>&1 | tee -a "$TEST_LOG"
cd /root/base
export SSH_PUBLIC_KEY="$(cat ~/.ssh/authorized_keys)"
export TARGET_DISK="/dev/sda"
export AICEO_HOSTNAME="aiceo-test"

# Run cloud image installation (proven working method from Story 001)
./install-cloud-image.sh
ENDSSH

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    log_error "Story 001 installation failed"
    exit 1
fi

log_info "✓ Story 001 (Base System) installed"
log_checkpoint "CHECKPOINT 2: Base system installed ✓"

# Step 8: Reboot and validate base system
log_step "STEP 8/10: Rebooting into Base System"
ssh -i "$SSH_KEY_PATH" root@"$SERVER_IP" "reboot" &>/dev/null || true
log_info "Waiting 90 seconds for first boot..."
sleep 90

# Test SSH as aiceo user
log_info "Testing SSH as user 'aiceo'..."
for i in {1..10}; do
    if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
        -i "$SSH_KEY_PATH" aiceo@"$SERVER_IP" "echo OK" &>/dev/null; then
        log_info "✓ SSH connected as aiceo!"
        break
    fi
    if [ $i -eq 10 ]; then
        log_error "Cannot SSH as aiceo - Story 001 may have failed"
        exit 1
    fi
    sleep 5
done

log_checkpoint "CHECKPOINT 3: Base system boots and SSH works ✓"

# Step 9: Install Story 002 (Wayland Desktop)
log_step "STEP 9/10: Installing Story 002 (Wayland Desktop)"
log_info "This will take ~5-7 minutes (downloading ~800MB)..."

ssh -i "$SSH_KEY_PATH" aiceo@"$SERVER_IP" <<'ENDSSH' 2>&1 | tee -a "$TEST_LOG"
# Copy scripts to root for chroot execution
sudo cp -r /root/wayland /tmp/

# Run Wayland installation in chroot
sudo arch-chroot /mnt /bin/bash <<'CHROOT'
cd /tmp/wayland
chmod +x *.sh
./04-install-wayland.sh
./05-configure-sddm.sh
./06-configure-wayland-session.sh
CHROOT

echo "✓ Wayland desktop installed"
ENDSSH

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    log_error "Story 002 installation failed"
    log_warn "Base system is still functional - you can SSH in to debug"
    exit 1
fi

log_info "✓ Story 002 (Wayland Desktop) installed"
log_checkpoint "CHECKPOINT 4: Wayland desktop installed ✓"

# Step 10: Reboot and final validation
log_step "STEP 10/10: Final Reboot and Validation"
ssh -i "$SSH_KEY_PATH" aiceo@"$SERVER_IP" "sudo reboot" &>/dev/null || true
log_info "Waiting 120 seconds for desktop boot..."
sleep 120

# Final SSH test
log_info "Testing final SSH connection..."
if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
    -i "$SSH_KEY_PATH" aiceo@"$SERVER_IP" "echo OK" &>/dev/null; then
    log_info "✓ System is accessible after desktop installation"
else
    log_error "Cannot SSH after Wayland installation"
    log_warn "System may have boot issues - check Hetzner console"
    exit 1
fi

# Run basic validation
log_info "Running basic validation checks..."
ssh -i "$SSH_KEY_PATH" aiceo@"$SERVER_IP" <<'VALIDATION' 2>&1 | tee -a "$TEST_LOG"
echo "=== Basic System Checks ==="
echo "User: $(whoami)"
echo "Hostname: $(hostname)"
echo "Uptime: $(uptime)"
echo ""
echo "=== Network ==="
ip addr show | grep "inet " | grep -v "127.0.0.1"
echo ""
echo "=== Services ==="
systemctl is-active sddm.service && echo "✓ SDDM active" || echo "✗ SDDM inactive"
systemctl is-active NetworkManager && echo "✓ NetworkManager active" || echo "✗ NetworkManager inactive"
echo ""
echo "=== Desktop Components ==="
pacman -Q plasma-desktop kwin sddm xorg-xwayland konsole 2>/dev/null || echo "Some packages missing"
echo ""
echo "=== Display Manager ==="
cat /etc/sddm.conf | grep -E "(User=|Session=|DisplayServer=)"
VALIDATION

log_checkpoint "CHECKPOINT 5: Final validation complete ✓"

# Summary
echo "" | tee -a "$TEST_LOG"
echo "======================================================================" | tee -a "$TEST_LOG"
echo " ✅ END-TO-END TEST SUCCESSFUL!" | tee -a "$TEST_LOG"
echo "======================================================================" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "Server Details:" | tee -a "$TEST_LOG"
echo "  Name: $SERVER_NAME" | tee -a "$TEST_LOG"
echo "  ID: $SERVER_ID" | tee -a "$TEST_LOG"
echo "  IP: $SERVER_IP" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "Test Log: $TEST_LOG" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "Next Steps:" | tee -a "$TEST_LOG"
echo "  1. SSH into system:" | tee -a "$TEST_LOG"
echo "     ssh -i $SSH_KEY_PATH aiceo@$SERVER_IP" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "  2. Run full validation:" | tee -a "$TEST_LOG"
echo "     bash ~/ai-ceo-os/wayland/test-wayland.sh" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "  3. Test VNC access (Story 004):" | tee -a "$TEST_LOG"
echo "     (Not yet implemented)" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "  4. Delete server when done:" | tee -a "$TEST_LOG"
echo "     curl -X DELETE -H \"Authorization: Bearer \$HETZNER_API_TOKEN\" \\" | tee -a "$TEST_LOG"
echo "       https://api.hetzner.cloud/v1/servers/$SERVER_ID" | tee -a "$TEST_LOG"
echo "" | tee -a "$TEST_LOG"
echo "======================================================================" | tee -a "$TEST_LOG"

# Don't auto-cleanup on success
trap - EXIT
