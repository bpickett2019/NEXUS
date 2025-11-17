#!/bin/bash
# Fixed Hetzner Deployment - Waits for server to fully initialize before rescue mode
set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Configuration
API_TOKEN="${HETZNER_API_TOKEN}"
SSH_KEY_ID="103835940"
SERVER_NAME="aiceo-os-001"
SERVER_TYPE="cx22"
LOCATION="nbg1"  # Nuremberg, Germany
IMAGE="ubuntu-24.04"
SSH_KEY_PATH="$HOME/.ssh/id_ed25519_runpod"

echo ""
echo "======================================================================"
echo " Hetzner Arch Linux Installation - Fixed Timing"
echo "======================================================================"
echo ""

# Step 1: Create server
log_info "Creating server: $SERVER_NAME (CX22, Nuremberg)"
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

# Step 2: Wait for server to fully boot and initialize (CRITICAL FIX)
log_info "Waiting 90 seconds for server to fully initialize..."
for i in {1..90}; do
    echo -n "."
    sleep 1
done
echo ""

# Step 3: Check server status
log_info "Checking server status..."
STATUS=$(curl -s -H "Authorization: Bearer $API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID" | jq -r '.server.status')
log_info "Server status: $STATUS"

# Step 4: Enable rescue mode
log_info "Enabling rescue mode..."
RESCUE_RESP=$(curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"type\":\"linux64\",\"ssh_keys\":[$SSH_KEY_ID]}" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/enable_rescue")

ROOT_PW=$(echo "$RESCUE_RESP" | jq -r '.root_password')

if [ "$ROOT_PW" = "null" ]; then
    log_error "Failed to enable rescue mode"
    echo "$RESCUE_RESP" | jq '.'
    exit 1
fi

log_info "✓ Rescue mode enabled (root password: $ROOT_PW)"

# Step 5: Reboot into rescue mode
log_info "Rebooting into rescue mode..."
curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/reboot" > /dev/null

log_info "Waiting 60 seconds for rescue boot..."
sleep 60

# Step 6: Test SSH connection
log_info "Testing SSH connection..."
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

# Step 7: Copy scripts
log_info "Copying installation scripts..."
scp -o StrictHostKeyChecking=no -i "$SSH_KEY_PATH" -r \
    "$(dirname "$0")" root@"$SERVER_IP":/root/

log_info "✓ Scripts copied to /root/base/"

# Step 8: Run installation
echo ""
echo "======================================================================"
echo " Ready to Install Arch Linux"
echo "======================================================================"
echo ""
echo "Server: $SERVER_NAME ($SERVER_IP)"
echo "Rescue Mode: Active"
echo ""
echo "Run installation? [y/N]: "
read -r auto_install

if [[ $auto_install =~ ^[Yy]$ ]]; then
    log_info "Running Arch Linux installation..."
    ssh -i "$SSH_KEY_PATH" root@"$SERVER_IP" <<'ENDSSH'
cd /root/base
export SSH_PUBLIC_KEY="$(cat ~/.ssh/authorized_keys)"
export TARGET_DISK="/dev/sda"
export AICEO_HOSTNAME="aiceo-os-001"
echo "yes" | ./install.sh
ENDSSH

    log_info "✓ Installation complete!"
    log_info "Server will reboot automatically"
    log_info "Wait 90 seconds, then connect:"
    log_info "  ssh -i $SSH_KEY_PATH aiceo@$SERVER_IP"
else
    echo "Manual installation:"
    echo "  ssh -i $SSH_KEY_PATH root@$SERVER_IP"
    echo "  cd /root/base && SSH_PUBLIC_KEY=\"\$(cat ~/.ssh/authorized_keys)\" ./install.sh"
fi
