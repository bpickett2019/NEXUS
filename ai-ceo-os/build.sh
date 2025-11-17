#!/bin/bash
# AI CEO OS - Unified Build Script
# Story 1.6 Task 4: Automated image build for both Hetzner and AWS
#
# This script orchestrates the creation of AI CEO OS images for multi-cloud deployment

set -euo pipefail

# Color output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_step() { echo -e "${BLUE}[STEP]${NC} $1"; }

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"

# Default configuration
VERSION="${VERSION:-v1.0.0}"
BUILD_DATE=$(date +%Y%m%d)
BUILD_HETZNER=false
BUILD_AWS=false

# Parse command line arguments
show_usage() {
    cat <<EOF
AI CEO OS - Automated Build Script

Usage: $0 [OPTIONS]

Options:
  --hetzner         Build Hetzner Cloud snapshot only
  --aws             Build AWS AMI only
  --all             Build both Hetzner and AWS images (default)
  --version VERSION Set version tag (default: v1.0.0)
  --help            Show this help message

Environment Variables:
  VERSION              - Version tag (e.g., v1.0.0)
  HETZNER_API_TOKEN    - Hetzner Cloud API token (required for --hetzner)
  AWS_ACCESS_KEY_ID    - AWS access key (required for --aws)
  AWS_SECRET_ACCESS_KEY - AWS secret key (required for --aws)
  AWS_KEY_NAME         - EC2 key pair name (required for --aws)

Examples:
  # Build both clouds
  $0 --all --version v1.1.0

  # Build Hetzner only
  $0 --hetzner

  # Build AWS only with custom version
  VERSION=v2.0.0 $0 --aws

Output:
  Hetzner snapshot ID: build/hetzner-snapshots.json
  AWS AMI ID: build/aws-amis.json

EOF
}

# Parse arguments
if [ $# -eq 0 ]; then
    # Default: build all
    BUILD_HETZNER=true
    BUILD_AWS=true
fi

while [ $# -gt 0 ]; do
    case "$1" in
        --hetzner)
            BUILD_HETZNER=true
            shift
            ;;
        --aws)
            BUILD_AWS=true
            shift
            ;;
        --all)
            BUILD_HETZNER=true
            BUILD_AWS=true
            shift
            ;;
        --version)
            VERSION="$2"
            shift 2
            ;;
        --help)
            show_usage
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

echo ""
echo "══════════════════════════════════════════════════════════════"
echo " AI CEO OS - Automated Image Builder"
echo " Version: ${VERSION}"
echo " Build Date: ${BUILD_DATE}"
echo "══════════════════════════════════════════════════════════════"
echo ""

# Validate prerequisites
log_step "Validating prerequisites..."

# Check build scripts exist
if [ "$BUILD_HETZNER" = true ] && [ ! -f "${BUILD_DIR}/build-hetzner-snapshot.sh" ]; then
    log_error "Hetzner build script not found: ${BUILD_DIR}/build-hetzner-snapshot.sh"
    exit 1
fi

if [ "$BUILD_AWS" = true ] && [ ! -f "${BUILD_DIR}/build-aws-ami.py" ]; then
    log_error "AWS build script not found: ${BUILD_DIR}/build-aws-ami.py"
    exit 1
fi

# Check cloud-specific prerequisites
if [ "$BUILD_HETZNER" = true ]; then
    if [ -z "${HETZNER_API_TOKEN:-}" ]; then
        log_error "HETZNER_API_TOKEN environment variable not set"
        log_error "Export your Hetzner API token: export HETZNER_API_TOKEN=your-token"
        exit 1
    fi
    log_info "✓ Hetzner API token configured"
fi

if [ "$BUILD_AWS" = true ]; then
    if [ -z "${AWS_ACCESS_KEY_ID:-}" ] || [ -z "${AWS_SECRET_ACCESS_KEY:-}" ]; then
        log_error "AWS credentials not configured"
        log_error "Export: AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY"
        exit 1
    fi
    if [ -z "${AWS_KEY_NAME:-}" ]; then
        log_error "AWS_KEY_NAME environment variable not set"
        log_error "Export your EC2 key pair name: export AWS_KEY_NAME=my-keypair"
        exit 1
    fi
    if ! command -v python3 &> /dev/null; then
        log_error "python3 is required for AWS builds"
        exit 1
    fi
    log_info "✓ AWS credentials configured"
fi

log_info "✓ Prerequisites validated"
echo ""

# Build summary
log_step "Build Plan:"
if [ "$BUILD_HETZNER" = true ]; then
    log_info "  ☑ Hetzner Cloud Snapshot"
fi
if [ "$BUILD_AWS" = true ]; then
    log_info "  ☑ AWS AMI"
fi
echo ""

# Confirmation prompt
read -p "Proceed with build? This will create new VMs and may take 20-30 minutes. (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_warn "Build cancelled by user"
    exit 0
fi
echo ""

# Track build status
HETZNER_SUCCESS=false
AWS_SUCCESS=false
HETZNER_IMAGE_ID=""
AWS_IMAGE_ID=""

# Build Hetzner snapshot
if [ "$BUILD_HETZNER" = true ]; then
    log_step "Building Hetzner Cloud Snapshot..."
    echo ""

    if VERSION="${VERSION}" "${BUILD_DIR}/build-hetzner-snapshot.sh"; then
        HETZNER_SUCCESS=true
        log_info "✓ Hetzner snapshot build completed"

        # Extract snapshot ID from config
        if [ -f "${BUILD_DIR}/hetzner-snapshots.json" ]; then
            HETZNER_IMAGE_ID=$(jq -r '.snapshots[-1].image_id' "${BUILD_DIR}/hetzner-snapshots.json")
            log_info "  Snapshot ID: ${HETZNER_IMAGE_ID}"
        fi
    else
        log_error "✗ Hetzner snapshot build failed"
    fi
    echo ""
fi

# Build AWS AMI
if [ "$BUILD_AWS" = true ]; then
    log_step "Building AWS AMI..."
    echo ""

    if VERSION="${VERSION}" python3 "${BUILD_DIR}/build-aws-ami.py"; then
        AWS_SUCCESS=true
        log_info "✓ AWS AMI build completed"

        # Extract AMI ID from config
        if [ -f "${BUILD_DIR}/aws-amis.json" ]; then
            AWS_IMAGE_ID=$(jq -r '.amis[-1].ami_id' "${BUILD_DIR}/aws-amis.json")
            log_info "  AMI ID: ${AWS_IMAGE_ID}"
        fi
    else
        log_error "✗ AWS AMI build failed"
    fi
    echo ""
fi

# Final summary
echo "══════════════════════════════════════════════════════════════"
echo " Build Summary"
echo "══════════════════════════════════════════════════════════════"
echo ""

if [ "$BUILD_HETZNER" = true ]; then
    if [ "$HETZNER_SUCCESS" = true ]; then
        echo -e "${GREEN}✓${NC} Hetzner Cloud Snapshot: ${HETZNER_IMAGE_ID}"
        echo "  Deploy: ./build/deploy-from-hetzner-snapshot.sh ${HETZNER_IMAGE_ID}"
    else
        echo -e "${RED}✗${NC} Hetzner Cloud Snapshot: FAILED"
    fi
fi

if [ "$BUILD_AWS" = true ]; then
    if [ "$AWS_SUCCESS" = true ]; then
        echo -e "${GREEN}✓${NC} AWS AMI: ${AWS_IMAGE_ID}"
        echo "  Deploy: ./build/deploy-from-aws-ami.py ${AWS_IMAGE_ID}"
    else
        echo -e "${RED}✗${NC} AWS AMI: FAILED"
    fi
fi

echo ""
echo "Version: ${VERSION}"
echo "Build Date: ${BUILD_DATE}"
echo ""

if [ "$BUILD_HETZNER" = true ] && [ -f "${BUILD_DIR}/hetzner-snapshots.json" ]; then
    echo "Hetzner configuration: ${BUILD_DIR}/hetzner-snapshots.json"
fi

if [ "$BUILD_AWS" = true ] && [ -f "${BUILD_DIR}/aws-amis.json" ]; then
    echo "AWS configuration: ${BUILD_DIR}/aws-amis.json"
fi

echo ""

# Exit with error if any build failed
if [ "$BUILD_HETZNER" = true ] && [ "$HETZNER_SUCCESS" = false ]; then
    exit 1
fi

if [ "$BUILD_AWS" = true ] && [ "$AWS_SUCCESS" = false ]; then
    exit 1
fi

log_info "All builds completed successfully!"
