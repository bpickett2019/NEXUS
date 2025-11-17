# AI CEO OS

Production-ready custom Linux distribution for AI agent automation, built on Ubuntu 22.04 LTS with complete Wayland desktop environment, automation toolchain, and multi-cloud deployment support.

## Overview

AI CEO OS is a specialized Linux distribution that provides the complete infrastructure for running AI agents with desktop automation capabilities. It includes:

- **Ubuntu 22.04 LTS** base system with secure SSH access
- **KWin + Wayland** compositor with Plasma Desktop minimal
- **Automation Toolchain** (ydotool, grim, slurp, wl-clipboard)
- **VNC Streaming** (wayvnc 0.9.1+) for remote desktop viewing
- **Flatpak Platform** with Flathub repository (18,000+ apps)
- **Multi-Cloud Ready** (Hetzner Cloud + AWS EC2)

## Architecture

AI CEO OS implements a multi-cloud strategy for optimal cost and compliance:

| Cloud Provider | Use Case | Instance Type | Monthly Cost | Compliance |
|----------------|----------|---------------|--------------|------------|
| **Hetzner Cloud** | Regular customers | CX21 | €5.83 ($6.35) | Standard |
| **AWS EC2** | Healthcare customers | t3.medium | $30.37 | HIPAA BAA |

### Cost Efficiency

- **Hetzner**: 90-94% gross margin (target pricing $99-299/month)
- **AWS**: 85-92% gross margin (target pricing $199-399/month)

## Quick Start

### Prerequisites

- **Hetzner Builds**: Hetzner Cloud API token
- **AWS Builds**: AWS credentials (access key + secret key), EC2 key pair
- **Tools**: bash, python3, jq, curl, ssh, scp

### Build AI CEO OS Images

```bash
# Build both Hetzner snapshot and AWS AMI
export HETZNER_API_TOKEN=your-hetzner-token
export AWS_ACCESS_KEY_ID=your-aws-key
export AWS_SECRET_ACCESS_KEY=your-aws-secret
export AWS_KEY_NAME=your-ec2-keypair

./build.sh --all --version v1.0.0
```

### Build Individual Clouds

```bash
# Hetzner only
./build.sh --hetzner

# AWS only
./build.sh --aws
```

### Deploy VMs from Images

```bash
# Deploy from Hetzner snapshot
./build/deploy-from-hetzner-snapshot.sh <snapshot-id> my-vm-name

# Deploy from AWS AMI
./build/deploy-from-aws-ami.py <ami-id> my-vm-name
```

## Project Structure

```
ai-ceo-os/
├── build.sh                    # Unified build script (Hetzner + AWS)
├── README.md                   # This file
│
├── base/                       # Story 1.1: Minimal Ubuntu base
│   ├── install.sh              # Base system installation
│   └── deploy-*.sh             # Deployment helpers
│
├── wayland/                    # Story 1.2: KWin + Wayland stack
│   ├── install-wayland.sh      # Main installer
│   ├── 04-install-wayland.sh   # Package installation
│   ├── 05-configure-sddm.sh    # Auto-login configuration
│   ├── 06-configure-wayland-session.sh  # Session setup
│   └── test-wayland.sh         # Validation tests
│
├── automation/                 # Story 1.3: Automation toolchain
│   ├── install-automation.sh   # ydotool, grim, slurp installer
│   ├── configure-ydotool-service.sh  # Systemd daemon setup
│   ├── create-helper-scripts.sh # Automation helper scripts
│   └── test-automation.sh      # Validation tests
│
├── vnc/                        # Story 1.4: VNC streaming
│   ├── wayvnc.sh               # wayvnc 0.9.1+ installer
│   ├── configure-wayvnc-service.sh  # Systemd service setup
│   ├── install-vnc-tunnel-helper.sh  # SSH tunnel helper
│   └── test-vnc.sh             # Validation tests
│
├── flatpak/                    # Story 1.5: Flatpak application platform
│   ├── install-flatpak.sh      # Flatpak runtime installer
│   ├── flathub.sh              # Flathub repository setup
│   ├── permissions.sh          # Permission overrides
│   ├── kde-integration.sh      # KDE integration
│   ├── install-apps.sh         # Test apps (Firefox, LibreOffice)
│   └── test-flatpak.sh         # Validation tests
│
├── build/                      # Story 1.6: Image packaging
│   ├── build-hetzner-snapshot.sh       # Hetzner snapshot builder
│   ├── deploy-from-hetzner-snapshot.sh # Hetzner deployment
│   ├── build-aws-ami.py                # AWS AMI builder
│   ├── deploy-from-aws-ami.py          # AWS deployment
│   ├── validate-build-scripts.sh       # Build validation
│   ├── hetzner-snapshots.json          # Hetzner image IDs
│   └── aws-amis.json                   # AWS AMI IDs
│
└── cloud-init/                 # Story 1.6: Multi-cloud tenant customization
    ├── user-data.template.yaml         # Cloud-init template
    ├── generate-user-data.py           # User-data generator
    └── README.md                       # Cloud-init documentation
```

## Build Process

### Overview

The build process creates VM images in two stages:

1. **Provision Base VM**: Create Ubuntu 22.04 instance in target cloud
2. **Install AI CEO OS**: Run installation scripts from Stories 1.1-1.5
3. **Validate Components**: Verify all services and tools
4. **Create Image**: Generate snapshot (Hetzner) or AMI (AWS)
5. **Save Configuration**: Store image IDs for deployment

### Hetzner Cloud Snapshot

```bash
# Set environment variables
export HETZNER_API_TOKEN=your-token
export VERSION=v1.0.0

# Build snapshot
./build/build-hetzner-snapshot.sh

# Output: Snapshot ID saved to build/hetzner-snapshots.json
```

**What the script does:**

1. Creates CX22 build server (€6.67/month, deleted after build)
2. Copies ai-ceo-os directory to server
3. Runs installation scripts sequentially:
   - Story 1.2: Wayland desktop
   - Story 1.3: Automation toolchain
   - Story 1.4: VNC server
   - Story 1.5: Flatpak platform
4. Validates all components
5. Shuts down server
6. Creates snapshot via hcloud API
7. Tags snapshot with version and date
8. Deletes build server

**Time**: ~10-15 minutes
**Cost**: ~€0.01 (build server billed hourly)

### AWS AMI

```bash
# Set environment variables
export AWS_ACCESS_KEY_ID=your-key
export AWS_SECRET_ACCESS_KEY=your-secret
export AWS_KEY_NAME=your-keypair
export AWS_REGION=us-east-1
export VERSION=v1.0.0

# Build AMI
./build/build-aws-ami.py

# Output: AMI ID saved to build/aws-amis.json
```

**What the script does:**

1. Creates HIPAA-compliant security group (SSH only)
2. Launches t3.medium instance with encrypted EBS volume
3. Copies ai-ceo-os directory to instance
4. Creates 'aiceo' user (Story 1.1 requirement)
5. Runs installation scripts sequentially (Stories 1.2-1.5)
6. Validates all components
7. Stops instance
8. Creates AMI via boto3 API
9. Tags AMI with version, HIPAA compliance, encryption
10. Terminates build instance and cleans up security group

**Time**: ~15-20 minutes
**Cost**: ~$0.02 (build instance billed hourly)

**HIPAA Compliance Features:**
- EBS encryption at rest (AES-256)
- Encrypted AMI snapshots
- Security group restricts SSH only
- AWS BAA compatible
- Tagged for compliance tracking

## Deployment

### Hetzner Cloud

```bash
# Deploy VM from snapshot
./build/deploy-from-hetzner-snapshot.sh <snapshot-id> tenant-001-vm

# Connect via SSH
ssh -i ~/.ssh/id_ed25519_runpod aiceo@<vm-ip>

# Connect to VNC (via SSH tunnel)
ssh -i ~/.ssh/id_ed25519_runpod -L 5900:localhost:5900 aiceo@<vm-ip>
# Then connect VNC client to localhost:5900
```

**Recommended Instance**: CX21 (2 vCPU, 4GB RAM, €5.83/month)

### AWS EC2

```bash
# Deploy EC2 from AMI
./build/deploy-from-aws-ami.py <ami-id> tenant-001-vm

# Connect via SSH
ssh -i ~/.ssh/id_ed25519_runpod aiceo@<ec2-ip>

# Connect to VNC (via SSH tunnel)
ssh -i ~/.ssh/id_ed25519_runpod -L 5900:localhost:5900 aiceo@<ec2-ip>
# Then connect VNC client to localhost:5900
```

**Recommended Instance**: t3.medium (2 vCPU, 4GB RAM, $30.37/month)

### Tenant-Specific Customization

Use cloud-init for per-tenant VM configuration:

```bash
# Generate tenant user-data
cd cloud-init
./generate-user-data.py tenant-healthcare-001 \
  --port 5900 \
  --agent-url https://releases.aiceo.com/vm-agent/v1/vm-agent-linux-amd64 \
  --coordinator https://coordinator.aiceo.com \
  --output tenant.yaml

# Deploy with cloud-init (Hetzner)
hcloud server create \
  --name tenant-001 \
  --type cx21 \
  --image <snapshot-id> \
  --ssh-key <key-id> \
  --user-data-from-file tenant.yaml

# Deploy with cloud-init (AWS)
aws ec2 run-instances \
  --image-id <ami-id> \
  --instance-type t3.medium \
  --key-name <key-name> \
  --user-data file://tenant.yaml
```

**Cloud-init configures:**
- Hostname: `ai-ceo-<tenant-id>`
- VNC port: tenant-specific (e.g., 5900, 5901, 5902...)
- VM agent: downloads, installs, configures systemd service
- Coordinator endpoint: API URL for agent coordination

## Validation

### Validate Build Scripts

```bash
# Check all build components
./build/validate-build-scripts.sh

# Output:
# ✓ All critical tests passed!
# Passed: 18  Failed: 0  Warnings: 2
```

### Validate Deployed VM

```bash
# SSH into VM
ssh aiceo@<vm-ip>

# Check Wayland session
echo $WAYLAND_DISPLAY    # Should show: wayland-0

# Check services
systemctl status sddm
systemctl status wayvnc
systemctl status ydotoold

# Test automation
ydotool type "Hello from AI CEO OS!"
grim screenshot.png

# Test Flatpak
flatpak list
flatpak run org.mozilla.firefox
```

## Versioning

Image versions follow semantic versioning: `ai-ceo-os-vMAJOR.MINOR.PATCH-YYYYMMDD`

Example: `ai-ceo-os-v1.0.0-20250115`

### Create New Version

```bash
# Set version
export VERSION=v1.1.0

# Build new images
./build.sh --all

# Images tagged with version
# Hetzner: ai-ceo-os-v1.1.0-20250115
# AWS: ai-ceo-os-v1.1.0-20250115
```

### Version Tracking

- **Hetzner**: `build/hetzner-snapshots.json`
- **AWS**: `build/aws-amis.json`
- **Git Tags**: `git tag v1.0.0`

## Troubleshooting

### Build Failures

```bash
# Check prerequisites
./build/validate-build-scripts.sh

# Test individual installation scripts
cd wayland && sudo ./install-wayland.sh
cd automation && sudo ./install-automation.sh
cd vnc && sudo ./configure-wayvnc-service.sh
cd flatpak && sudo ./install-flatpak.sh
```

### Deployment Issues

```bash
# Check cloud-init logs (on deployed VM)
sudo cat /var/log/cloud-init.log
sudo cat /var/log/cloud-init-output.log
sudo cat /var/log/ai-ceo-os-init.log

# Check service status
systemctl status wayvnc
systemctl status ydotoold
systemctl status vm-agent

# Restart services
sudo systemctl restart wayvnc
sudo systemctl restart ydotoold
```

### VNC Connection Problems

```bash
# Verify wayvnc is running
systemctl status wayvnc

# Check port binding
ss -tulpn | grep wayvnc

# Test SSH tunnel
ssh -v -L 5900:localhost:5900 aiceo@<vm-ip>

# Check Wayland session is active
echo $WAYLAND_DISPLAY
loginctl show-session $(loginctl | grep aiceo | awk '{print $1}') -p Type
```

## Security

### SSH Access

- **Key-based authentication only** (password auth disabled)
- **User**: `aiceo` (sudo access with NOPASSWD)
- **Default key**: Configure during build/deployment

### VNC Security

- **Localhost binding**: VNC server only listens on 127.0.0.1
- **SSH tunnel required**: No direct VNC access from internet
- **Port**: Configurable per tenant (default 5900)

### HIPAA Compliance (AWS Only)

- **EBS Encryption**: AES-256 at rest
- **AMI Encryption**: Snapshots encrypted
- **Security Groups**: SSH-only ingress
- **AWS BAA**: Compatible with Business Associate Agreement
- **Compliance Tagging**: All resources tagged

## Performance

### Resource Usage

| Component | CPU | RAM | Disk |
|-----------|-----|-----|------|
| Base System | <5% | ~500MB | 3GB |
| Wayland Desktop | 5-10% | ~800MB | 1GB |
| Automation Tools | <1% | ~50MB | 100MB |
| VNC Server | 2-5% | ~100MB | 50MB |
| Flatpak Runtime | <1% | ~200MB | 500MB |
| **Total (Idle)** | **10-20%** | **~1.7GB** | **~5GB** |

### Recommended Specs

- **Minimum**: 2 vCPU, 4GB RAM, 20GB disk
- **Hetzner CX21**: 2 vCPU, 4GB RAM, 40GB SSD (€5.83/month)
- **AWS t3.medium**: 2 vCPU, 4GB RAM, gp3 EBS ($ 30.37/month)

## References

### Documentation

- [Cloud-Init Configuration](cloud-init/README.md)
- [Hetzner Cloud API](https://docs.hetzner.cloud/)
- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [wayvnc Documentation](https://github.com/any1/wayvnc)
- [ydotool Documentation](https://github.com/ReimuNotMoe/ydotool)

### Story References

- **Story 1.1**: Minimal Ubuntu Base
- **Story 1.2**: KWin + Wayland Stack
- **Story 1.3**: Automation Toolchain
- **Story 1.4**: VNC Streaming
- **Story 1.5**: Flatpak Application Platform
- **Story 1.6**: VM Image Packaging (this implementation)

### Architecture Documents

- [Architecture.md](../docs/technical/EE/architecture.md) - Multi-cloud strategy (ADR-001)
- [PRD.md](../docs/technical/EE/PRD.md) - AI CEO OS requirements
- [Epic-001.md](../docs/technical/EE/epics/epic-001-ai-ceo-os.md) - Foundation epic

## License

Proprietary - AI CEO Platform

## Support

For issues or questions:
1. Check [Troubleshooting](#troubleshooting) section
2. Review validation tests: `./build/validate-build-scripts.sh`
3. Check cloud-init logs on deployed VMs
4. Review Story 1.1-1.6 documentation

## Changelog

### v1.0.0 (2025-01-15)

- Initial release
- Ubuntu 22.04 LTS base
- KWin + Wayland compositor
- Automation toolchain (ydotool, grim, slurp)
- wayvnc 0.9.1+ VNC server
- Flatpak with Flathub
- Multi-cloud support (Hetzner + AWS)
- HIPAA compliance features (AWS)
- Cloud-init tenant customization
