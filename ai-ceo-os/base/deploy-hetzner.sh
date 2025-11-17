#!/bin/bash
# Hetzner Cloud Automated Deployment Script
# Story 001: Minimal Arch Linux Base
#
# Prerequisites:
# 1. Hetzner Cloud API token: export HETZNER_API_TOKEN="your-token"
# 2. SSH key: ~/.ssh/id_ed25519_runpod (your key)
#
# Usage:
#   ./deploy-hetzner.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Color output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

log_header() {
    echo ""
    echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}${BOLD}$1${NC}"
    echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Configuration
SERVER_NAME="aiceo-os-001"
SERVER_TYPE="cx22"  # 2 vCPU, 4 GB RAM, 40 GB SSD, €5.83/month
LOCATION="nbg1"     # Nuremberg, Germany (works reliably)
IMAGE="ubuntu-24.04" # Placeholder - we'll use rescue mode for Arch installation
SSH_KEY_PATH="$HOME/.ssh/id_ed25519_runpod"
SSH_PUBLIC_KEY_PATH="${SSH_KEY_PATH}.pub"

log_header "Hetzner Cloud - AI CEO OS Deployment"

# Step 1: Check prerequisites
log_info "Checking prerequisites..."

if [ -z "${HETZNER_API_TOKEN:-}" ]; then
    log_error "HETZNER_API_TOKEN not set!"
    echo ""
    echo "Please get your API token from:"
    echo "  https://console.hetzner.cloud/ → Project → Security → API Tokens"
    echo ""
    echo "Then run:"
    echo "  export HETZNER_API_TOKEN=\"your-token-here\""
    echo "  ./deploy-hetzner.sh"
    exit 1
fi

if [ ! -f "$SSH_PUBLIC_KEY_PATH" ]; then
    log_error "SSH public key not found: $SSH_PUBLIC_KEY_PATH"
    exit 1
fi

if ! command -v curl &> /dev/null; then
    log_error "curl not found. Please install: brew install curl"
    exit 1
fi

if ! command -v jq &> /dev/null; then
    log_warn "jq not found. Installing via Homebrew..."
    brew install jq
fi

SSH_PUBLIC_KEY=$(cat "$SSH_PUBLIC_KEY_PATH")
log_info "✓ Prerequisites checked"

# Step 2: Upload SSH key to Hetzner (if not already uploaded)
log_header "Step 1/6: Configure SSH Key"

SSH_KEY_NAME="aiceo-deploy-key"
log_info "Checking if SSH key exists in Hetzner..."

EXISTING_KEY=$(curl -s -H "Authorization: Bearer $HETZNER_API_TOKEN" \
    "https://api.hetzner.cloud/v1/ssh_keys" | \
    jq -r ".ssh_keys[] | select(.name == \"$SSH_KEY_NAME\") | .id")

if [ -n "$EXISTING_KEY" ]; then
    log_info "SSH key already exists (ID: $EXISTING_KEY)"
    SSH_KEY_ID="$EXISTING_KEY"
else
    log_info "Uploading SSH key to Hetzner..."
    SSH_KEY_RESPONSE=$(curl -s -X POST \
        -H "Authorization: Bearer $HETZNER_API_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{\"name\":\"$SSH_KEY_NAME\",\"public_key\":\"$SSH_PUBLIC_KEY\"}" \
        "https://api.hetzner.cloud/v1/ssh_keys")

    SSH_KEY_ID=$(echo "$SSH_KEY_RESPONSE" | jq -r '.ssh_key.id')

    if [ -z "$SSH_KEY_ID" ] || [ "$SSH_KEY_ID" = "null" ]; then
        log_error "Failed to upload SSH key"
        echo "$SSH_KEY_RESPONSE" | jq '.'
        exit 1
    fi

    log_info "✓ SSH key uploaded (ID: $SSH_KEY_ID)"
fi

# Step 3: Check if server already exists
log_header "Step 2/6: Check Existing Servers"

EXISTING_SERVER=$(curl -s -H "Authorization: Bearer $HETZNER_API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers" | \
    jq -r ".servers[] | select(.name == \"$SERVER_NAME\") | .id")

if [ -n "$EXISTING_SERVER" ]; then
    log_warn "Server '$SERVER_NAME' already exists (ID: $EXISTING_SERVER)"
    read -p "Delete existing server and create new one? [y/N]: " -r confirm
    if [[ $confirm =~ ^[Yy]$ ]]; then
        log_info "Deleting existing server..."
        curl -s -X DELETE \
            -H "Authorization: Bearer $HETZNER_API_TOKEN" \
            "https://api.hetzner.cloud/v1/servers/$EXISTING_SERVER"
        log_info "Waiting 10 seconds for deletion..."
        sleep 10
    else
        log_error "Deployment cancelled"
        exit 1
    fi
fi

# Step 4: Create server
log_header "Step 3/6: Create Hetzner Server"

log_info "Creating server: $SERVER_NAME ($SERVER_TYPE)"
log_info "Location: $LOCATION, Image: $IMAGE"

CREATE_RESPONSE=$(curl -s -X POST \
    -H "Authorization: Bearer $HETZNER_API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
        \"name\": \"$SERVER_NAME\",
        \"server_type\": \"$SERVER_TYPE\",
        \"location\": \"$LOCATION\",
        \"image\": \"$IMAGE\",
        \"ssh_keys\": [$SSH_KEY_ID],
        \"start_after_create\": true,
        \"public_net\": {
            \"enable_ipv4\": true,
            \"enable_ipv6\": true
        },
        \"networks\": []
    }" \
    "https://api.hetzner.cloud/v1/servers")

SERVER_ID=$(echo "$CREATE_RESPONSE" | jq -r '.server.id')
SERVER_IP=$(echo "$CREATE_RESPONSE" | jq -r '.server.public_net.ipv4.ip')

if [ -z "$SERVER_ID" ] || [ "$SERVER_ID" = "null" ]; then
    log_error "Failed to create server"
    echo "$CREATE_RESPONSE" | jq '.'
    exit 1
fi

log_info "✓ Server created!"
log_info "  Server ID: $SERVER_ID"
log_info "  IP Address: $SERVER_IP"

# Step 5: Activate Rescue Mode (Arch Linux environment)
log_header "Step 4/7: Activate Rescue Mode"

log_info "Enabling Arch Linux rescue system..."
RESCUE_RESPONSE=$(curl -s -X POST \
    -H "Authorization: Bearer $HETZNER_API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"type\": \"linux64\", \"ssh_keys\": [$SSH_KEY_ID]}" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/enable_rescue")

ACTION_ID=$(echo "$RESCUE_RESPONSE" | jq -r '.action.id')
RESCUE_PASSWORD=$(echo "$RESCUE_RESPONSE" | jq -r '.root_password')

if [ -z "$ACTION_ID" ] || [ "$ACTION_ID" = "null" ]; then
    log_error "Failed to enable rescue mode"
    echo "$RESCUE_RESPONSE" | jq '.'
    exit 1
fi

log_info "✓ Rescue mode enabled"
log_info "Root password: $RESCUE_PASSWORD (for emergency access)"

# Reboot into rescue mode
log_info "Rebooting server into rescue mode..."
curl -s -X POST \
    -H "Authorization: Bearer $HETZNER_API_TOKEN" \
    "https://api.hetzner.cloud/v1/servers/$SERVER_ID/actions/reboot" > /dev/null

# Step 6: Wait for rescue system to be ready
log_header "Step 5/7: Wait for Rescue System"

log_info "Waiting for server to boot and become accessible..."
for i in {1..30}; do
    log_info "Attempt $i/30..."

    SERVER_STATUS=$(curl -s -H "Authorization: Bearer $HETZNER_API_TOKEN" \
        "https://api.hetzner.cloud/v1/servers/$SERVER_ID" | \
        jq -r '.server.status')

    if [ "$SERVER_STATUS" = "running" ]; then
        # Wait a bit more for SSH to be ready
        sleep 10

        if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 -i "$SSH_KEY_PATH" \
            root@"$SERVER_IP" "echo 'SSH Ready'" &>/dev/null; then
            log_info "✓ Server is ready!"
            break
        fi
    fi

    if [ $i -eq 30 ]; then
        log_error "Server did not become ready in time"
        exit 1
    fi

    sleep 10
done

# Step 7: Copy installation scripts to server
log_header "Step 6/7: Copy Installation Scripts"

log_info "Copying ai-ceo-os/base directory to server..."
scp -o StrictHostKeyChecking=no -i "$SSH_KEY_PATH" -r \
    "${SCRIPT_DIR}" root@"${SERVER_IP}":/root/

log_info "✓ Scripts copied to /root/base/"

# Step 8: Run installation in rescue mode
log_header "Step 7/7: Run Arch Linux Installation"

log_info "Starting AI CEO OS installation..."
echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Installation output (live stream):${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

ssh -o StrictHostKeyChecking=no -i "$SSH_KEY_PATH" root@"$SERVER_IP" <<'ENDSSH'
cd /root/base
export SSH_PUBLIC_KEY="$(cat ~/.ssh/authorized_keys)"
export TARGET_DISK="/dev/sda"
export AICEO_HOSTNAME="aiceo-os-001"

# Run installation (auto-confirm with yes)
echo "yes" | ./install.sh || {
    echo "Installation failed!"
    exit 1
}
ENDSSH

INSTALL_EXIT_CODE=$?

if [ $INSTALL_EXIT_CODE -ne 0 ]; then
    log_error "Installation failed!"
    echo ""
    log_info "Server IP: $SERVER_IP"
    log_info "SSH command: ssh -i $SSH_KEY_PATH root@$SERVER_IP"
    exit 1
fi

log_info "✓ Installation completed!"

# Final summary
log_header "Deployment Complete!"

cat <<EOF
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}
${GREEN}${BOLD}✓ AI CEO OS Successfully Deployed!${NC}
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

Server Details:
  Name:       ${SERVER_NAME}
  Type:       ${SERVER_TYPE} (2 vCPU, 4 GB RAM, 40 GB SSD)
  Location:   ${LOCATION}
  IP Address: ${SERVER_IP}
  Cost:       €5.83/month

Next Steps:

  1. The server will reboot to complete installation
     Wait 1-2 minutes for reboot to complete

  2. SSH into your new AI CEO OS:
     ${BOLD}ssh -i ${SSH_KEY_PATH} aiceo@${SERVER_IP}${NC}

  3. Run validation to verify all acceptance criteria:
     ${BOLD}./10-validate.sh${NC}

  4. Start Story 002 (KWin + Wayland):
     Work directly on this server via SSH

${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

${YELLOW}⏳ Waiting for reboot...${NC}
(Server will be ready in ~60 seconds)

EOF

# Wait for reboot
log_info "Waiting 90 seconds for system reboot..."
sleep 90

# Try to connect
log_info "Testing SSH connection to aiceo@${SERVER_IP}..."
if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 -i "$SSH_KEY_PATH" \
    aiceo@"$SERVER_IP" "echo 'Connection successful!'" &>/dev/null; then
    log_info "✓ SSH connection successful!"
    echo ""
    echo -e "${GREEN}${BOLD}Ready to use!${NC}"
    echo "Connect with: ${BOLD}ssh -i ${SSH_KEY_PATH} aiceo@${SERVER_IP}${NC}"
else
    log_warn "SSH connection not ready yet. Try manually in 1-2 minutes."
    echo "Command: ${BOLD}ssh -i ${SSH_KEY_PATH} aiceo@${SERVER_IP}${NC}"
fi
