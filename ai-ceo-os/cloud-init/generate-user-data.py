#!/usr/bin/env python3
"""
AI CEO OS - Cloud-Init User-Data Generator
Story 1.6 Task 3: Generate tenant-specific cloud-init configuration

This script generates cloud-init user-data from the template with tenant-specific variables.
"""

import sys
import argparse
from pathlib import Path

def generate_user_data(
    tenant_id,
    wayvnc_port=5900,
    vm_agent_url="",
    coordinator_endpoint="https://api.aiceo.example.com",
    output_file=None
):
    """Generate cloud-init user-data from template"""

    # Get template path
    script_dir = Path(__file__).parent
    template_file = script_dir / "user-data.template.yaml"

    if not template_file.exists():
        print(f"ERROR: Template file not found: {template_file}", file=sys.stderr)
        sys.exit(1)

    # Read template
    with open(template_file, 'r') as f:
        template_content = f.read()

    # Replace variables
    user_data = template_content.replace('{{TENANT_ID}}', tenant_id)
    user_data = user_data.replace('{{WAYVNC_PORT}}', str(wayvnc_port))
    user_data = user_data.replace('{{VM_AGENT_URL}}', vm_agent_url)
    user_data = user_data.replace('{{COORDINATOR_ENDPOINT}}', coordinator_endpoint)

    # Output
    if output_file:
        with open(output_file, 'w') as f:
            f.write(user_data)
        print(f"✓ User-data generated: {output_file}")
    else:
        print(user_data)

    return user_data

def main():
    parser = argparse.ArgumentParser(
        description='Generate cloud-init user-data for AI CEO OS tenant VMs'
    )
    parser.add_argument(
        'tenant_id',
        help='Unique tenant identifier (e.g., tenant-abc-123)'
    )
    parser.add_argument(
        '--port',
        type=int,
        default=5900,
        help='VNC port for this tenant (default: 5900)'
    )
    parser.add_argument(
        '--agent-url',
        default='',
        help='URL to download VM agent binary (optional)'
    )
    parser.add_argument(
        '--coordinator',
        default='https://api.aiceo.example.com',
        help='Coordinator API endpoint (default: https://api.aiceo.example.com)'
    )
    parser.add_argument(
        '--output',
        '-o',
        help='Output file path (default: print to stdout)'
    )

    args = parser.parse_args()

    generate_user_data(
        tenant_id=args.tenant_id,
        wayvnc_port=args.port,
        vm_agent_url=args.agent_url,
        coordinator_endpoint=args.coordinator,
        output_file=args.output
    )

if __name__ == '__main__':
    main()
