#!/bin/bash
# Simplified Hetzner Deployment
# Based on: https://community.hetzner.com/tutorials/how-to-install-archlinux-on-a-hetzner-cloud-server

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check API token
if [ -z "${HETZNER_API_TOKEN:-}" ]; then
    log_error "Set HETZNER_API_TOKEN first"
    exit 1
fi

API_TOKEN="$HETZNER_API_TOKEN"
SSH_KEY_ID="103835940"  # Your uploaded key
SERVER_NAME="aiceo-os-001"

echo ""
echo "======================================================================"
echo " Hetzner Arch Linux Installation - Simplified"
echo "======================================================================"
echo ""
echo "This script will guide you through the Arch installation on Hetzner."
echo "It combines API automation with manual steps where needed."
echo ""

# Check if server exists
log_info "Checking for existing server..."
EXISTING=$(curl -s -H "Authorization: Bearer $API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers" | \
    jq -r ".servers[] | select(.name == \"$SERVER_NAME\") | .id")

if [ -n "$EXISTING" ]; then
    echo "Server '$SERVER_NAME' exists (ID: $EXISTING)"
    read -p "Use this server? [y/N]: " -r use_existing
    if [[ ! $use_existing =~ ^[Yy]$ ]]; then
        log_info "Please delete the server manually or use a different name"
        exit 0
    fi
    SERVER_ID="$EXISTING"
else
    log_info "Creating new server..."
    CREATE_RESP=$(curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"name\":\"$SERVER_NAME\",\"server_type\":\"cx22\",\"location\":\"nbg1\",\"image\":\"ubuntu-24.04\",\"ssh_keys\":[$SSH_KEY_ID]}" \
        "https://api.hetzner.cloud/v1/servers")

    SERVER_ID=$(echo "$CREATE_RESP" | jq -r '.server.id')
    if [ -z "$SERVER_ID" ] || [ "$SERVER_ID" = "null" ]; then
        log_error "Failed to create server"
        echo "$CREATE_RESP" | jq '.'
        exit 1
    fi
    log_info "Server created: ID=$SERVER_ID"
    log_info "Waiting 30 seconds for server to initialize..."
    sleep 30
fi

# Get server IP
SERVER_IP=$(curl -s -H "Authorization: Bearer $API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID" | \
    jq -r '.server.public_net.ipv4.ip')

log_info "Server IP: $SERVER_IP"

# Enable rescue mode
log_info "Enabling rescue mode..."
RESCUE_RESP=$(curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"type\":\"linux64\",\"ssh_keys\":[$SSH_KEY_ID]}" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/enable_rescue")

ROOT_PW=$(echo "$RESCUE_RESP" | jq -r '.root_password')
if [ "$ROOT_PW" = "null" ]; then
    log_error "Failed to enable rescue mode"
    echo "$RESCUE_RESP" | jq '.'
    echo ""
    echo "Possible solutions:"
    echo "1. Go to Hetzner Cloud Console"
    echo "2. Select server '$SERVER_NAME'"
    echo "3. Click 'Rescue' tab"
    echo "4. Enable 'Linux 64bit' rescue mode"
    echo "5. Click 'Reboot into rescue' button"
    echo "6. Then run this script again with SERVER_ID=$SERVER_ID"
    exit 1
fi

log_info "✓ Rescue mode enabled (root password: $ROOT_PW)"

# Reboot into rescue
log_info "Rebooting into rescue mode..."
curl -s -X POST -H "Authorization: Bearer $API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/reboot" > /dev/null

log_info "Waiting 60 seconds for rescue boot..."
sleep 60

# Test SSH
log_info "Testing SSH connection..."
for i in {1..10}; do
    if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
        -i ~/.ssh/id_ed25519_runpod root@"$SERVER_IP" "echo OK" &>/dev/null; then
        log_info "✓ SSH connected!"
        break
    fi
    if [ $i -eq 10 ]; then
        log_error "SSH connection failed"
        exit 1
    fi
    sleep 5
done

# Copy scripts
log_info "Copying installation scripts..."
scp -o StrictHostKeyChecking=no -i ~/.ssh/id_ed25519_runpod -r \
    "$(dirname "$0")" root@"$SERVER_IP":/root/

log_info "✓ Scripts copied"

echo ""
echo "======================================================================"
echo " Ready to Install Arch Linux"
echo "======================================================================"
echo ""
echo "Server: $SERVER_NAME ($SERVER_IP)"
echo "Rescue Mode: Active"
echo "Scripts: Copied to /root/base/"
echo ""
echo "Run installation:"
echo "  ssh -i ~/.ssh/id_ed25519_runpod root@$SERVER_IP"
echo "  cd /root/base"
echo "  SSH_PUBLIC_KEY=\"\$(cat ~/.ssh/authorized_keys)\" ./install.sh"
echo ""
echo "Or run automatically now? [y/N]: "
read -r auto_install

if [[ $auto_install =~ ^[Yy]$ ]]; then
    log_info "Running installation..."
    ssh -i ~/.ssh/id_ed25519_runpod root@"$SERVER_IP" <<'ENDSSH'
cd /root/base
export SSH_PUBLIC_KEY="$(cat ~/.ssh/authorized_keys)"
export TARGET_DISK="/dev/sda"
export AICEO_HOSTNAME="aiceo-os-001"
echo "yes" | ./install.sh
ENDSSH

    log_info "✓ Installation complete!"
    log_info "Server will reboot automatically"
    log_info "Wait 90 seconds, then connect:"
    log_info "  ssh -i ~/.ssh/id_ed25519_runpod aiceo@$SERVER_IP"
else
    echo "Manual installation:"
    echo "  ssh -i ~/.ssh/id_ed25519_runpod root@$SERVER_IP"
    echo "  cd /root/base && SSH_PUBLIC_KEY=\"\$(cat ~/.ssh/authorized_keys)\" ./install.sh"
fi
