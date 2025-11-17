# AI CEO OS - Cloud-Init Configuration

This directory contains cloud-init templates for tenant-specific VM customization on both Hetzner Cloud and AWS EC2.

## Overview

Cloud-init allows automatic configuration of AI CEO OS VMs at boot time with tenant-specific settings:
- Unique hostname based on tenant ID
- Custom VNC port assignment
- VM agent installation and auto-start
- Coordinator endpoint configuration

## Files

- `user-data.template.yaml` - Cloud-init template with variable placeholders
- `generate-user-data.py` - Script to generate tenant-specific user-data

## Usage

### Generate User-Data for a Tenant

```bash
./generate-user-data.py tenant-abc-123 \
  --port 5900 \
  --agent-url https://storage.example.com/vm-agent \
  --coordinator https://api.aiceo.example.com \
  --output tenant-abc-123.yaml
```

### Deploy with Hetzner Cloud

```bash
# Generate user-data
./generate-user-data.py tenant-xyz-456 --port 5901 -o tenant.yaml

# Create server with user-data
hcloud server create \
  --name tenant-xyz-456-vm \
  --type cx21 \
  --image <snapshot-id> \
  --ssh-key <key-id> \
  --user-data-from-file tenant.yaml
```

### Deploy with AWS EC2

```bash
# Generate user-data
./generate-user-data.py tenant-def-789 --port 5902 -o tenant.yaml

# Launch instance with user-data
aws ec2 run-instances \
  --image-id <ami-id> \
  --instance-type t3.medium \
  --key-name <key-name> \
  --user-data file://tenant.yaml
```

## Variables

The template supports the following variables:

| Variable | Description | Example |
|----------|-------------|---------|
| `{{TENANT_ID}}` | Unique tenant identifier | `tenant-abc-123` |
| `{{WAYVNC_PORT}}` | VNC server port | `5900` |
| `{{VM_AGENT_URL}}` | VM agent download URL | `https://storage.example.com/vm-agent` |
| `{{COORDINATOR_ENDPOINT}}` | Coordinator API endpoint | `https://api.aiceo.example.com` |

## What Cloud-Init Does

When a VM boots with this user-data:

1. **Sets Hostname**: VM hostname becomes `ai-ceo-<tenant-id>`
2. **Configures VNC Port**: wayvnc service uses tenant-specific port
3. **Installs VM Agent**: Downloads and configures VM agent as systemd service
4. **Creates Config Files**: Writes tenant configuration to `/etc/ai-ceo-os/`
5. **Starts Services**: Enables and starts wayvnc and vm-agent services

## Multi-Cloud Support

The template works with both cloud providers:

- **Hetzner Cloud**: Uses Hetzner metadata service
- **AWS EC2**: Uses EC2 metadata service (IMDSv2 compatible)

Both clouds support the standard cloud-init `#cloud-config` format, ensuring portability.

## Testing

Test cloud-init configuration:

```bash
# Validate syntax
cloud-init schema --config-file tenant.yaml

# Dry-run (requires cloud-init installed locally)
cloud-init devel schema -c tenant.yaml
```

## Security Notes

- VNC server binds to `127.0.0.1` (localhost only) - access requires SSH tunnel
- VM agent service runs as user `aiceo` (not root)
- Systemd services configured with `Restart=always` for reliability
- HIPAA-compliant when deployed on AWS with encrypted EBS volumes

## Example: Full Deployment

```bash
# Step 1: Generate user-data
./generate-user-data.py customer-healthcare-001 \
  --port 5900 \
  --agent-url https://releases.aiceo.com/vm-agent/latest/vm-agent-linux-amd64 \
  --coordinator https://coordinator.aiceo.com \
  --output healthcare-001.yaml

# Step 2: Deploy to AWS (HIPAA-compliant)
aws ec2 run-instances \
  --image-id ami-xxxxxxxxx \
  --instance-type t3.medium \
  --key-name my-key \
  --security-group-ids sg-xxxxxx \
  --user-data file://healthcare-001.yaml \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Tenant,Value=healthcare-001}]'

# Step 3: Verify tenant configuration
ssh -i ~/.ssh/my-key.pem aiceo@<instance-ip>
cat /etc/ai-ceo-os/tenant.conf
systemctl status wayvnc
systemctl status vm-agent
```

## Troubleshooting

### Check cloud-init logs

```bash
# SSH into VM
ssh aiceo@<vm-ip>

# View cloud-init logs
sudo cat /var/log/cloud-init.log
sudo cat /var/log/cloud-init-output.log
sudo cat /var/log/ai-ceo-os-init.log

# Check cloud-init status
cloud-init status
```

### Verify services

```bash
# Check wayvnc is using correct port
sudo systemctl cat wayvnc.service | grep ExecStart

# Check VM agent status
sudo systemctl status vm-agent

# Test VNC connection
ssh -L 5900:localhost:5900 aiceo@<vm-ip>
# Then connect VNC client to localhost:5900
```

## References

- [Cloud-Init Documentation](https://cloudinit.readthedocs.io/)
- [Hetzner Cloud-Init Support](https://docs.hetzner.com/cloud/servers/cloud-init/)
- [AWS EC2 User Data](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/user-data.html)
