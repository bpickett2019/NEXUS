# Epic Technical Specification: AI CEO OS Foundation

Date: 2025-11-12
Author: Bailey
Epic ID: 001
Status: Draft

---

## Overview

AI CEO OS Foundation is the **critical infrastructure foundation** that enables all desktop automation capabilities for the AI CEO platform. This epic delivers a production-ready custom Ubuntu 22.04 LTS operating system with a complete Wayland automation stack, packaged as multi-cloud VM images ready for deployment on both Hetzner Cloud (regular customers) and AWS EC2 (HIPAA-compliant healthcare customers).

The OS provides total control over desktop environments - eliminating browser limitations, CAPTCHAs, and rate limits that plague web-only automation solutions. It enables universal application coverage through Flatpak (18,000+ apps), live VNC streaming for trust-building, and a complete automation toolchain (ydotool for input injection, grim for screenshots, wayvnc for remote viewing). This 5-day foundation (Days 1-5) is a **blocking dependency** for all other platform work - no agents can execute, no VNC streaming is possible, and the entire platform cannot function without this custom OS.

## Objectives and Scope

**In Scope:**
- Minimal bootable Ubuntu 22.04 LTS base system (UEFI boot, systemd, SSH access, cloud-init, networking via netplan)
- KWin + Wayland desktop environment (compositor, auto-login, Plasma Desktop minimal)
- Complete automation toolchain (ydotool input injection, grim screenshots, wayvnc VNC server)
- VNC streaming infrastructure (browser-based desktop viewing via SSH tunnels)
- Flatpak application delivery platform (Flathub repository, 18,000+ apps on-demand)
- Multi-cloud VM image packaging (Hetzner Cloud snapshot + AWS AMI with cloud-init)
- Installation scripts, validation tests, and deployment documentation

**Out of Scope (Deferred to Future Epics):**
- VM Agent software (Python execution agent - Week 2, runs ON this OS)
- LangGraph orchestration service (Week 2 - coordinates VM agents)
- Backend API integration (Week 3+)
- Dashboard/Frontend (Week 3+)
- Pinecone semantic memory (Week 2+)
- Actual agent business logic (collections, AR, customer support agents)
- Model inference code (runs on separate GPU servers via Modal)

## System Architecture Alignment

This epic implements the **AI CEO OS Stack** components defined in architecture.md (lines 345-365):

**Base System (architecture.md: Setup Sequence, lines 26-79):**
- Ubuntu 22.04 LTS minimal installation → Story 001
- KWin + Wayland compositor → Story 002
- Plasma Desktop minimal configuration → Story 002

**Automation Stack:**
- **ydotool** (input injection) → Story 003 - Wayland-compatible keyboard/mouse automation
- **grim + slurp** (screenshots) → Story 003 - Per-window capture for vision models
- **wl-clipboard** → Story 003 - Programmatic copy/paste operations
- **wayvnc** (VNC server) → Story 004 - Streams desktop to noVNC web clients

**Application Platform:**
- **Flatpak** → Story 005 - 18,000+ apps (Firefox, LibreOffice, Slack, etc.)
- Sandboxed app execution with automation-compatible permissions

**Multi-Cloud Strategy (ADR-001, lines 1263-1276):**
- Hetzner Cloud deployment → Story 006 - CX21 instances (€5.83/month, 90% margins)
- AWS EC2 deployment → Story 006 - t3.medium instances (HIPAA BAA-compliant)
- Single OS codebase, cloud-init handles provider-specific configuration

**Dependencies Satisfied:**
- Blocks: VM Agent (Week 2), LangGraph (Week 2), Backend (Week 3+), Frontend (Week 3+)
- Critical Path: AI CEO OS → VM Agent → LangGraph → Backend → Frontend (architecture.md line 77)
- Security: SSH key-only auth, VNC localhost-only (SSH tunnel required), Wayland isolation

## Detailed Design

### Services and Modules

| Module/Component | Responsibility | Inputs | Outputs | Owner |
|------------------|---------------|---------|---------|-------|
| **Ubuntu Base System** | Bootable Linux foundation with networking, SSH, systemd, cloud-init | Ubuntu 22.04 LTS Server ISO or cloud image | Running system with SSH access, netplan networking | Story 001 |
| **KWin/Wayland Compositor** | Window management, display protocol, desktop rendering | Wayland session config, SDDM auto-login | Graphical desktop session, $WAYLAND_DISPLAY env | Story 002 |
| **Plasma Desktop** | Desktop environment (minimal config) | KWin compositor, systemd services | GUI shell, application launcher, system tray | Story 002 |
| **ydotool Daemon** | Input injection (keyboard/mouse) | Command-line tool calls, systemd service | Injected keyboard/mouse events to Wayland apps | Story 003 |
| **grim + slurp** | Screenshot capture and region selection | Window/region coordinates | PNG screenshot files | Story 003 |
| **wayvnc Server** | VNC streaming for Wayland sessions | Wayland compositor output | RFB protocol stream on localhost:5900 | Story 004 |
| **Flatpak Runtime** | Application sandbox and delivery platform | Flathub repository, app install requests | Isolated app execution environments | Story 005 |
| **Cloud-init** | VM provisioning automation | Cloud metadata (Hetzner/AWS) | Configured networking, SSH keys, hostname | Story 006 |
| **Image Builder** | OS image packaging for multi-cloud | Complete OS installation, cleanup script | Hetzner snapshot, AWS AMI | Story 006 |

### Data Models and Contracts

**System Configuration Data:**

```yaml
# /etc/aiceo/config.yaml (VM-specific configuration)
vm_id: "vm-abc123"
tenant_id: "tenant-xyz789"
cloud_provider: "hetzner" | "aws"
compliance_tier: "standard" | "hipaa"
vnc_port: 5900
ssh_tunnel_port: 5901
```

**User Account Model:**
```bash
# User: aiceo
# UID: 1000
# Groups: wheel (sudo access)
# Home: /home/aiceo
# Shell: /bin/bash
# Sudo: NOPASSWD for all commands
```

**Systemd Service Contracts:**

```ini
# /etc/systemd/system/ydotool.service
[Unit]
Description=ydotool input automation daemon
After=graphical.target

[Service]
Type=simple
User=aiceo
ExecStart=/usr/bin/ydotoold
Restart=always

[Install]
WantedBy=graphical.target
```

```ini
# /etc/systemd/system/wayvnc.service
[Unit]
Description=Wayland VNC server
After=graphical.target
Requires=graphical.target

[Service]
Type=simple
User=aiceo
Environment=WAYLAND_DISPLAY=wayland-0
ExecStart=/usr/bin/wayvnc 127.0.0.1 5900
Restart=always

[Install]
WantedBy=graphical.target
```

**Flatpak App Metadata:**
```bash
# Installed apps tracked in: /var/lib/flatpak/app/
# Runtime: org.freedesktop.Platform/x86_64/23.08
# Example apps:
#   - org.mozilla.firefox
#   - org.libreoffice.LibreOffice
#   - org.gimp.GIMP
```

### APIs and Interfaces

**Bash Script Interfaces (Helper Scripts):**

```bash
# /usr/local/bin/aiceo-screenshot
# Purpose: Capture screenshot of active window or full screen
# Usage: aiceo-screenshot [output-path] [--region|--window]
# Returns: 0 on success, 1 on error
# Output: PNG file at specified path

# /usr/local/bin/aiceo-vnc-tunnel
# Purpose: Create SSH tunnel for VNC access
# Usage: aiceo-vnc-tunnel <local-port> <remote-host>
# Returns: 0 on success, 1 on error
# Output: SSH tunnel on localhost:<local-port> → remote:5900

# /usr/local/bin/aiceo-app-install
# Purpose: Install Flatpak application
# Usage: aiceo-app-install <app-id>
# Returns: 0 on success, 1 on error
# Output: Installed app in /var/lib/flatpak/app/
```

**Cloud-init User Data Interface:**

```yaml
#cloud-config
# Cloud provider metadata interface (Hetzner & AWS)
# Injected at VM boot time

users:
  - name: aiceo
    ssh_authorized_keys:
      - "ssh-ed25519 AAAA...public-key..."
    sudo: ALL=(ALL) NOPASSWD:ALL

hostname: "aiceo-vm-{{ tenant_id }}"

runcmd:
  - systemctl start ydotool
  - systemctl start wayvnc
  - systemctl start sddm
```

**SSH Access Interface:**
```bash
# Connection: ssh -i ~/.ssh/aiceo_key aiceo@<vm-ip>
# Port: 22 (default)
# Authentication: Ed25519 key-based only (no passwords)
# Allowed operations: sudo (all commands), systemctl, file operations
```

### Workflows and Sequencing

**OS Installation Workflow (Story 001):**
```
1. Boot from Arch ISO or cloud image
2. Partition disk: /boot (512MB EFI), / (remaining)
3. Format partitions: FAT32 (boot), ext4 (root)
4. Mount filesystems: /mnt (root), /mnt/boot (EFI)
5. Install base packages via pacstrap
6. Generate fstab (UUIDs)
7. Chroot into new system
8. Configure timezone (UTC), locale (en_US.UTF-8)
9. Set hostname ("aiceo-vm")
10. Install bootloader (GRUB, UEFI mode)
11. Create user 'aiceo' with sudo access
12. Enable services: NetworkManager, sshd, systemd-timesyncd
13. Reboot into new system
14. Validate: SSH access, network connectivity
```

**Desktop Session Startup Sequence (Story 002):**
```
1. systemd starts graphical.target
2. SDDM display manager launches
3. Auto-login triggers for user 'aiceo'
4. KWin Wayland compositor starts
5. Plasma Desktop loads (minimal configuration)
6. $WAYLAND_DISPLAY environment variable set
7. XWayland starts for legacy X11 app support
8. Desktop ready for automation
```

**Automation Tool Initialization (Story 003):**
```
1. ydotoold daemon starts (systemd service)
2. Creates socket: /run/user/1000/ydotool.sock
3. grim, slurp, wl-clipboard available in $PATH
4. Test automation: ydotool type "test"
5. Test screenshot: grim /tmp/test.png
6. Validate: All tools functional without X11 dependencies
```

**VNC Streaming Activation (Story 004):**
```
1. wayvnc service starts (systemd)
2. Connects to Wayland compositor
3. Listens on 127.0.0.1:5900 (localhost only)
4. User creates SSH tunnel: ssh -L 5901:localhost:5900 aiceo@<vm-ip>
5. VNC client connects to localhost:5901
6. Desktop stream visible with <200ms latency
```

**VM Image Build & Deploy (Story 006):**
```
Hetzner Workflow:
1. Complete Stories 001-005 on build VM
2. Run cleanup script (remove logs, cache, SSH keys)
3. Shutdown VM
4. Create snapshot via hcloud CLI
5. Test deployment: hcloud server create --image <snapshot-id>
6. Validate boot, services, automation tools

AWS Workflow:
1. Complete Stories 001-005 on EC2 build instance
2. Run cleanup script
3. Shutdown instance
4. Create AMI via AWS Console or CLI
5. Test deployment: aws ec2 run-instances --image-id <ami-id>
6. Validate boot, services, automation tools, HIPAA encryption
```

## Non-Functional Requirements

### Performance

**Boot Time:**
- Target: <30 seconds from power-on to SSH accessible
- Measured at: systemd-analyze (kernel + userspace)
- Critical path: GRUB → kernel load → systemd init → NetworkManager → sshd

**Desktop Session Startup:**
- Target: <15 seconds from boot complete to Wayland desktop ready
- Measured at: time from ssdm.service start to KWin compositor running
- Critical services: SDDM → auto-login → KWin → Plasma Desktop

**VNC Stream Latency:**
- Target: <200ms end-to-end (VM → SSH tunnel → VNC client)
- p95 target: <150ms for responsive demo experience
- Frame rate: minimum 30 FPS for smooth viewing
- Measured: wayvnc internal metrics + client-side latency

**Automation Tool Performance:**
- Screenshot capture (grim): <100ms for full screen PNG
- Input injection (ydotool): <50ms from command to event delivery
- Clipboard operations: <20ms for text copy/paste

**Image Size:**
- Hetzner Cloud snapshot: <10GB (target: 6-8GB after cleanup)
- AWS AMI: <8GB (compressed, HIPAA-encrypted)
- Storage cost optimization: Remove package cache, logs, temp files

### Security

**Authentication & Access Control:**
- SSH key-based authentication ONLY (Ed25519 keys required)
- NO password authentication permitted (/etc/ssh/sshd_config: PasswordAuthentication no)
- User 'aiceo' has NOPASSWD sudo access (required for automation)
- VNC server listens ONLY on localhost:5900 (not exposed to internet)
- SSH tunneling required for VNC access (encrypted transport)

**Network Security:**
- Firewall: only port 22 (SSH) exposed externally
- VNC port 5900 bound to 127.0.0.1 (localhost only)
- No unnecessary services exposed (minimal attack surface)

**Wayland Security Model:**
- Wayland provides better isolation than X11 (no shared memory attacks)
- Per-app screenshot permissions (grim captures specific windows)
- No X11 DISPLAY environment variable leakage

**HIPAA Compliance (AWS Deployments):**
- EBS volumes encrypted at rest (AES-256)
- AWS BAA signed (via AWS Artifact)
- Audit logging: journalctl logs retained for 90 days minimum
- No PHI stored on OS (agent data goes to Backend API)

**Cloud-init Security:**
- SSH keys injected via cloud metadata (secure channel)
- No hardcoded credentials in image
- Cloud-init disabled after first boot (prevents re-injection attacks)

### Reliability/Availability

**System Stability:**
- All critical services configured with Restart=always (systemd)
- Automatic service recovery on failure: ydotoold, wayvnc, sddm
- watchdog timer: systemd monitors service health

**Boot Reliability:**
- GRUB fallback menu (5 second timeout, auto-boot default kernel)
- Kernel panic recovery: reboot after 10 seconds
- fstab uses UUIDs (resilient to device renaming)

**Network Resilience:**
- NetworkManager handles DHCP lease renewal automatically
- systemd-timesyncd syncs time on network recovery
- SSH connection keepalive (ClientAliveInterval 60)

**Degraded Operation:**
- System usable even if VNC fails (SSH access always available)
- Automation tools functional even if Plasma Desktop crashes (ydotool uses Wayland directly)

**Maintenance Windows:**
- No planned downtime (VMs are ephemeral, replaced not patched)
- Rolling updates: new image built, old VMs replaced
- Zero-downtime strategy: new VM provisioned before old VM terminated

### Observability

**Logging:**
- systemd journal: all service logs centralized (journalctl)
- Persistent journald storage: /var/log/journal/ (retained across reboots)
- Log rotation: weekly, compress old logs, keep 4 weeks
- Key events logged: SSH logins, service starts/stops, automation tool usage

**Critical Log Signals:**
- SSH authentication attempts (success/failure) → /var/log/auth.log
- Service failures → journalctl -u <service> --since today
- ydotool operations → journalctl -u ydotool (input injection events)
- wayvnc connections → journalctl -u wayvnc (VNC client connects)

**Metrics Collection:**
- Boot time: systemd-analyze (kernel + userspace breakdown)
- Service status: systemctl status (all services health)
- Disk usage: df -h (monitor image size growth)
- Network connectivity: ping 8.8.8.8 (validate internet access)

**Health Checks (for production monitoring):**
- SSH responsive: `ssh aiceo@<vm-ip> echo "alive"` returns 0
- Wayland compositor running: `pgrep kwin_wayland` returns PID
- VNC server listening: `ss -tln | grep 5900` shows LISTEN
- Automation tools available: `command -v ydotool grim wayvnc` returns paths

**Debugging Tools Included:**
- strace (syscall tracing)
- lsof (open files/network connections)
- htop (process monitoring)
- journalctl (log analysis)
- systemctl (service inspection)

## Dependencies and Integrations

**System Package Dependencies (Ubuntu 22.04 LTS apt):**

| Package | Version | Purpose | Story | Source |
|---------|---------|---------|-------|--------|
| ubuntu-minimal | latest | Core Ubuntu system (bash, coreutils, systemd) | 001 | Ubuntu repos |
| linux-generic | latest | Linux kernel | 001 | Ubuntu repos |
| linux-firmware | latest | Hardware firmware | 001 | Ubuntu repos |
| grub-efi | latest | Bootloader (UEFI) | 001 | Ubuntu repos |
| efibootmgr | latest | UEFI boot entry management | 001 | Ubuntu repos |
| openssh-server | latest | SSH server and client | 001 | Ubuntu repos |
| sudo | latest | Privilege escalation | 001 | Ubuntu repos |
| netplan.io | latest | Network configuration (declarative YAML) | 001 | Ubuntu repos |
| vim | latest | Text editor | 001 | Ubuntu repos |
| curl, wget, git | latest | Network utilities | 001 | Ubuntu repos |
| **plasma-desktop** | latest | KDE Plasma desktop environment | 002 | Ubuntu repos |
| **kwin** | latest | KDE window manager + Wayland compositor | 002 | Ubuntu repos |
| **sddm** | latest | Display manager (auto-login) | 002 | Ubuntu repos |
| **xwayland** | latest | X11 compatibility layer for Wayland | 002 | Ubuntu repos |
| **ydotool** | 1.0+ | Wayland input injection tool | 003 | Ubuntu repos / build from source |
| **grim** | 1.4+ | Wayland screenshot utility | 003 | Ubuntu repos |
| **slurp** | 1.4+ | Region selection tool for Wayland | 003 | Ubuntu repos |
| **wl-clipboard** | latest | Wayland clipboard utilities | 003 | Ubuntu repos |
| **wayvnc** | 0.9+ | Wayland VNC server | 004 | Ubuntu repos / PPA |
| **flatpak** | 1.15+ | Application sandboxing platform | 005 | Ubuntu repos |
| **packer** (optional) | latest | VM image builder (for automation) | 006 | External tool |
| **cloud-init** | latest | Cloud VM provisioning | 006 | Ubuntu repos (pre-installed) |

**External Service Dependencies:**

| Service | Purpose | Required For | Configuration |
|---------|---------|--------------|---------------|
| **Ubuntu Package Repos** | Package downloads | All stories | Default mirrors in /etc/apt/sources.list |
| **Ubuntu Universe Repo** | Additional packages (grim, slurp, wl-clipboard) | Story 003 | Enabled by default in Ubuntu 22.04 LTS |
| **Flathub** | Flatpak application repository | Story 005 | flatpak remote-add flathub https://dl.flathub.org/repo/flathub.flatpakrepo |
| **Hetzner Cloud API** | VM provisioning and snapshot | Story 006 | hcloud CLI with API token |
| **AWS EC2 API** | AMI creation and instance launch | Story 006 | AWS CLI with credentials |

**Integration Points:**

**Cloud Provider Integration (Story 006):**
- **Hetzner Cloud:** Create snapshot via `hcloud image create` (requires server shutdown)
- **AWS EC2:** Create AMI via `aws ec2 create-image` (can create from running or stopped instance)
- **cloud-init:** Both clouds inject metadata (SSH keys, hostname) via datasource

**Future Integration Points (Post-Epic-001):**
- **VM Agent (Week 2):** Python application will run ON this OS, uses automation tools
- **Backend API (Week 3+):** Will SSH into VMs to deploy agents, monitor status
- **VNC Relay (Week 3+):** Backend will proxy VNC streams to dashboard via WebSockets
- **No dependencies on external services:** OS is self-contained, no internet required after installation (except Flatpak app installs)

**Build-Time vs Runtime Dependencies:**
- **Build-time only:** packer (optional, for automated image builds), cloud-init (configuration only)
- **Runtime:** All other packages must be installed and configured in final image

## Acceptance Criteria (Authoritative)

**Epic-Level Acceptance Criteria (from epic-001-ai-ceo-os.md):**

1. **AC-001:** OS boots successfully on Hetzner CX21 VM from snapshot
2. **AC-002:** OS boots successfully on AWS t3.medium EC2 instance from AMI
3. **AC-003:** Wayland desktop environment starts automatically (no manual intervention)
4. **AC-004:** VNC stream accessible within 60 seconds of boot
5. **AC-005:** Automation tools functional immediately (ydotool, grim, wayvnc)
6. **AC-006:** Flatpak apps install and launch successfully
7. **AC-007:** All validation scripts pass on both clouds
8. **AC-008:** Documentation complete (README, installation guide, troubleshooting)
9. **AC-009:** Boot time under 30 seconds (target: 25 seconds)
10. **AC-010:** VNC latency under 200ms (target: 100-150ms)
11. **AC-011:** Image size under 10GB Hetzner, 8GB AWS
12. **AC-012:** All systemd services start without errors (zero failed units)

**Story-Level Acceptance Criteria:**

**Story 001 (Arch Base):**
- AC-001-01: System boots to login prompt within 30 seconds
- AC-001-02: SSH access configured with key-based authentication only
- AC-001-03: Base packages installed (base, linux, grub, openssh, sudo, networkmanager)
- AC-001-04: System uses systemd for service management
- AC-001-05: Network connectivity via DHCP on primary interface
- AC-001-06: Disk partitioned correctly (/boot 512MB EFI, / remaining space)
- AC-001-07: Time synchronization configured via systemd-timesyncd
- AC-001-08: User 'aiceo' created with sudo privileges

**Story 002 (KWin/Wayland):**
- AC-002-01: Wayland compositor running (ps aux | grep kwin_wayland succeeds)
- AC-002-02: System boots directly into Plasma Desktop (no password prompt)
- AC-002-03: Test GUI app (konsole) launches and renders correctly
- AC-002-04: XWayland process running for legacy app support
- AC-002-05: No screensaver timeout or screen blanking

**Story 003 (Automation Tools):**
- AC-003-01: ydotoold daemon running on boot (systemctl status ydotool succeeds)
- AC-003-02: Can inject keyboard input (ydotool type "test" works)
- AC-003-03: Can inject mouse clicks (ydotool click 960 540 works)
- AC-003-04: Can capture screenshots (grim /tmp/test.png creates file >10KB)
- AC-003-05: Can copy/paste text (echo "test" | wl-copy && wl-paste works)
- AC-003-06: All tools work without X11 dependencies (pure Wayland)

**Story 004 (VNC Streaming):**
- AC-004-01: wayvnc process running on boot (systemctl status wayvnc succeeds)
- AC-004-02: VNC port 5900 listening on localhost (ss -tln | grep 5900 succeeds)
- AC-004-03: Can connect via SSH tunnel (tunnel-vnc.sh creates working connection)
- AC-004-04: Desktop visible in VNC client with readable text
- AC-004-05: Mouse cursor visible in stream
- AC-004-06: Stream latency acceptable for demo (<200ms)

**Story 005 (Flatpak):**
- AC-005-01: Flatpak installed (flatpak --version succeeds)
- AC-005-02: Flathub repository configured (flatpak remotes shows flathub)
- AC-005-03: At least 3 test apps installed (flatpak list --app shows 3+)
- AC-005-04: Apps launch successfully (flatpak run org.mozilla.firefox works)
- AC-005-05: Apps appear in Plasma application menu
- AC-005-06: Apps work with ydotool automation (can inject input into Flatpak apps)

**Story 006 (VM Images):**
- AC-006-01: Hetzner snapshot created successfully (hcloud image list shows snapshot)
- AC-006-02: AWS AMI created successfully (aws ec2 describe-images shows AMI)
- AC-006-03: Both images boot without manual intervention
- AC-006-04: All services start automatically (ydotool, wayvnc, sddm)
- AC-006-05: VNC streaming available within 60 seconds of boot
- AC-006-06: Automation tools functional immediately after boot
- AC-006-07: SSH access working with key-based auth
- AC-006-08: Image size optimized (<10GB Hetzner, <8GB AWS)

## Traceability Mapping

| AC ID | Requirement Source | Spec Section | Component/API | Test Idea |
|-------|-------------------|--------------|---------------|-----------|
| AC-001 | PRD: Epic-001, Architecture: ADR-001 | Services & Modules: Arch Base System | Story 001: install.sh, GRUB bootloader | Boot test on Hetzner CX21, validate boot time <30s |
| AC-002 | PRD: Epic-001, Architecture: ADR-001 | Services & Modules: Arch Base System | Story 001: install.sh, cloud-init | Boot test on AWS t3.medium, validate HIPAA encryption |
| AC-003 | Architecture: Setup Sequence (Story 002) | Services & Modules: KWin/Wayland Compositor | Story 002: SDDM auto-login, KWin systemd service | Validate systemctl status sddm, pgrep kwin_wayland |
| AC-004 | Architecture: VNC Streaming Pattern | Services & Modules: wayvnc Server | Story 004: wayvnc systemd service | Measure boot → VNC stream latency, target 60s |
| AC-005 | Architecture: Automation Stack | Services & Modules: ydotool Daemon, grim + slurp | Story 003: ydotool, grim, wl-clipboard | Test ydotool type, ydotool click, grim screenshot |
| AC-006 | PRD: Universal Platform Support | Services & Modules: Flatpak Runtime | Story 005: Flatpak, Flathub repository | Install test apps (Firefox, LibreOffice, GIMP), launch each |
| AC-007 | Architecture: Multi-Cloud Strategy | Dependencies: Hetzner Cloud API, AWS EC2 API | Story 006: validate-boot.sh script | Run validation on both clouds, all checks pass |
| AC-008 | Architecture: Project Structure | N/A (Documentation) | Story 001-006: README, troubleshooting guide | Manual review of documentation completeness |
| AC-009 | NFR: Performance (Boot Time) | NFR: Performance section | All systemd services | systemd-analyze, target <30s (25s ideal) |
| AC-010 | NFR: Performance (VNC Latency) | NFR: Performance section | Story 004: wayvnc Server | Measure VNC stream latency, target <200ms (150ms ideal) |
| AC-011 | NFR: Performance (Image Size) | NFR: Performance section | Story 006: cleanup script | Check image size post-cleanup, target <10GB/<8GB |
| AC-012 | NFR: Reliability (System Stability) | NFR: Reliability section | All systemd services | systemctl --failed, zero failed units |

## Risks, Assumptions, Open Questions

**RISKS:**

**Risk #1: Cloud Provider Differences (HIGH)**
- **Description:** Ubuntu 22.04 LTS may behave differently on Hetzner vs AWS (networking, hardware drivers, cloud-init)
- **Impact:** Could block AWS HIPAA deployment (healthcare customers blocked)
- **Mitigation:** Test on BOTH clouds during Story 001 (base installation), document cloud-specific quirks early, use cloud-init to abstract differences
- **Owner:** Story 001, Story 006

**Risk #2: Wayland Compatibility Issues (MEDIUM)**
- **Description:** Some apps don't work with Wayland (need XWayland fallback)
- **Impact:** Could limit app coverage, hurt universal platform value prop
- **Mitigation:** Enable XWayland in Story 002, test critical apps (Firefox, LibreOffice) explicitly, document Wayland-native vs X11 fallback behavior
- **Owner:** Story 002, Story 005

**Risk #3: VNC Performance (MEDIUM)**
- **Description:** VNC streaming laggy or high-latency (poor demo experience)
- **Impact:** Hurts trust-building value prop (users can't see agents working smoothly)
- **Mitigation:** Use wayvnc (optimized for Wayland, better than x11vnc), test latency explicitly in Story 004 AC, tune VNC settings (30 FPS minimum, quality vs bandwidth)
- **Owner:** Story 004

**Risk #4: Image Size Too Large (LOW)**
- **Description:** VM images exceed cloud provider limits or too expensive to store
- **Impact:** Increases deployment costs, slower boot times
- **Mitigation:** Run cleanup script in Story 006, use minimal Plasma installation, target <10GB Hetzner/<8GB AWS, compress images before upload
- **Owner:** Story 006

**Risk #5: ydotool Package Availability (LOW)**
- **Description:** ydotool may not be in Ubuntu repos, might need to build from source
- **Impact:** Automation stack setup more complex if ydotool requires manual build
- **Mitigation:** Test ydotool installation in Story 003, have build script ready, consider alternative tools if unavailable
- **Owner:** Story 003

**ASSUMPTIONS:**

1. **Development environment:** Assume Ubuntu 22.04 LTS Server ISO OR cloud instance available (Hetzner/AWS)
2. **Internet connectivity:** Assume internet available during installation (downloads packages via apt)
3. **Cloud accounts:** Assume Hetzner + AWS accounts provisioned before Story 006
4. **Linux knowledge:** Assume basic command-line knowledge (bash, systemd, ssh)
5. **Build time:** Assume 5 days is realistic for one engineer (based on Architecture sequence)

**OPEN QUESTIONS:**

1. **Q: Should we support multiple Linux distros (Fedora, Debian) or Ubuntu only?**
   - Current decision: Ubuntu 22.04 LTS only (enterprise stability, 5-year LTS support, excellent cloud-init)
   - Revisit if: Customer demand for other distros or Ubuntu proves incompatible

2. **Q: How do we handle Ubuntu LTS updates in production?**
   - Current decision: VMs are ephemeral, replaced not patched (build new image, replace VMs)
   - Open: When/how often to rebuild images (monthly security updates? quarterly? on-demand?)

3. **Q: Do we need GPU passthrough for vision models?**
   - Current decision: No, vision models run on Modal (separate GPU servers)
   - Revisit if: Performance requires local GPU inference

4. **Q: What's the rollback strategy if image build fails?**
   - Open: Do we keep previous image versions? How many? Automatic rollback logic?

## Test Strategy Summary

**Test Levels:**

**1. Unit Tests (Story-Level Validation)**
- Each story includes validation scripts (test-boot.sh, test-wayland.sh, test-automation.sh, etc.)
- Run on build VM after completing each story
- Validates individual components in isolation
- Pass criteria: All story acceptance criteria met

**2. Integration Tests (Epic-Level Validation)**
- Cross-story validation: ydotool works with Flatpak apps, VNC streams Plasma Desktop, etc.
- Run validate-boot.sh on fresh VM (Story 006)
- Validates end-to-end workflows: boot → desktop → automation → VNC
- Pass criteria: All epic acceptance criteria met

**3. Multi-Cloud Tests (Production Readiness)**
- Deploy to BOTH Hetzner and AWS
- Run identical validation suite on both clouds
- Validates cloud-specific differences handled correctly
- Pass criteria: Both clouds pass all tests

**Testing Frameworks:**
- **Bash scripts:** Primary testing tool (native to Ubuntu/Linux)
- **systemd-analyze:** Boot time measurement
- **systemctl:** Service health validation
- **Manual validation:** VNC stream quality (latency, FPS, visual inspection)

**Coverage of Acceptance Criteria:**
- **Story ACs:** 100% coverage (each story has validation script)
- **Epic ACs:** 100% coverage (validate-boot.sh checks all epic-level criteria)
- **Edge cases:** Cloud provider failures (retry logic), service crashes (systemd Restart=always), network loss (DHCP renewal)

**Test Execution:**
- **Per-story:** Run validation after completing each story (catch issues early)
- **Pre-image:** Run full validation before creating Hetzner snapshot / AWS AMI
- **Post-deploy:** Run validation on fresh VM from image (validate deployment works)
- **CI/CD (future):** Automate image build + test pipeline (GitHub Actions)
