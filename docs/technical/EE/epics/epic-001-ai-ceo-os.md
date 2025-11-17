# Epic 001: AI CEO OS Foundation

## Epic Overview

**Epic ID:** Epic-001
**Epic Name:** AI CEO OS Foundation
**Priority:** CRITICAL - BLOCKING FOR ALL OTHER WORK
**Estimated Duration:** 5 days (Days 1-5)
**Status:** Not Started

## Business Value

AI CEO OS is the **CRITICAL FOUNDATION** that enables all agent automation capabilities. Without this custom Linux operating system, no agents can execute desktop automation, no VNC streaming is possible, and the entire platform cannot function.

**Why This Matters:**
- **Competitive Moat:** Custom OS provides total control - no browser limitations, no CAPTCHAs, no rate limits
- **Universal Coverage:** Automates ANY application (web via Firefox + desktop via Flatpak + legacy via terminals)
- **Trust Building:** VNC streaming allows users to watch agents work in real-time
- **Multi-Cloud Ready:** Single OS image deploys to both Hetzner (90% margins) and AWS (HIPAA compliance)

**Without Epic-001:**
- ❌ Cannot run agents (no execution environment)
- ❌ Cannot automate desktop apps (no ydotool, grim, Wayland)
- ❌ Cannot show users agent activity (no VNC streaming)
- ❌ Cannot deploy to production (no VM images)

## Epic Scope

This epic delivers a **complete, production-ready custom Linux OS** with full desktop automation capabilities and multi-cloud deployment packages.

### In Scope

**Core OS Components:**
1. Minimal Ubuntu 22.04 LTS base (bootable, networked, SSH-accessible, cloud-init)
2. KWin + Wayland desktop environment (compositor, window manager)
3. Wayland automation stack (ydotool, grim, slurp, wl-clipboard)
4. VNC streaming infrastructure (wayvnc server + SSH tunneling)
5. Flatpak application delivery (18,000+ apps on-demand)
6. Multi-cloud VM images (Hetzner snapshot + AWS AMI)

**Deliverables:**
- Bootable AI CEO OS (UEFI, systemd, auto-login)
- Working automation toolchain (keyboard/mouse injection, screenshots)
- Live desktop streaming capability (browser-based VNC viewing)
- Application platform (Firefox, LibreOffice, Slack, etc. via Flatpak)
- Cloud-ready images (Hetzner Cloud + AWS EC2 deployable)
- Installation documentation and validation tests

### Out of Scope

**Deferred to Future Epics:**
- VM Agent software (Week 2 - runs ON this OS)
- LangGraph orchestration (Week 2 - coordinates VM agents)
- Backend API integration (Week 3+)
- Dashboard/Frontend (Week 3+)
- Pinecone semantic memory (Week 2+)
- Actual agent logic (collections, AR, support, etc.)

**Not Included in OS:**
- Python libraries for agents (installed by VM Agent installer)
- Model inference code (runs on separate GPU servers via Modal)
- Business logic or orchestration (handled by LangGraph service)

## Epic Dependencies

### Prerequisite: Build Environment (Must Have Before Starting)

**You Need ONE of the Following:**

**Option A: Local Development Machine**
- Physical computer or VM with internet connection
- Ubuntu 22.04 LTS Server ISO downloaded from https://ubuntu.com/download/server
- Boot from USB/ISO, follow Ubuntu installation guide
- Use for testing and OS development

**Option B: Hetzner Cloud Instance (Recommended for Production)**
- Hetzner Cloud account with API access (hcloud CLI installed)
- Command to create build server:
  ```bash
  hcloud server create --name aiceo-build --type cx21 --image ubuntu-22.04 --ssh-key <your-key-name>
  ```
- SSH into server, run installation scripts
- Snapshot result for production deployment

**Option C: AWS EC2 Instance (HIPAA Production)**
- AWS account with EC2 access
- Search Community AMIs for "Ubuntu 22.04 LTS" in your region
- Launch t3.medium instance (2 vCPU, 4GB RAM minimum)
- Configure security group (allow SSH port 22)
- SSH into instance, run installation scripts
- Create AMI from completed instance

**Critical Tools Required on Host:**
- `debootstrap` - Install Ubuntu base system (if needed)
- `chroot` - Enter the new system for configuration
- `parted` or `fdisk` - Partition disks
- Internet connection - Download packages via apt

### Blocking Dependencies

**NONE - This is the foundation everything else depends on**

### Architecture References

- [PRD.md](../PRD.md) - Section "Epic Breakdown Required" → Epic-001 definition
- [architecture.md](../architecture.md) - Section "Setup Sequence" → Days 1-5 detailed breakdown
- [architecture.md](../architecture.md) - Section "AI CEO OS Stack" → Technical components

## Stories Breakdown

### Story 001: Minimal Ubuntu 22.04 LTS Base
**Effort:** 1.5 days (Day 1 afternoon - Day 2 morning)
**Status:** Not Started
**Priority:** CRITICAL - Blocks all other stories

**Deliverables:**
- Bootable Ubuntu 22.04 LTS system with UEFI boot
- Disk partitioned: /boot (512MB EFI), / (remaining space)
- Base packages: ubuntu-minimal, linux-generic, linux-firmware, grub-efi, openssh-server, sudo, netplan.io, cloud-init
- SSH access with key-based authentication only
- User 'aiceo' created with sudo privileges (passwordless)
- Network connectivity via DHCP (netplan)
- Time synchronization (systemd-timesyncd)
- systemd service management enabled

**Acceptance Criteria:**
- System boots to login prompt within 30 seconds
- SSH access works with ed25519 key (no password auth)
- Network reachable (ping 8.8.8.8 succeeds)
- User 'aiceo' can run sudo commands without password
- All systemd services start successfully

### Story 002: KWin + Wayland Stack
**Effort:** 1 day (Day 2 afternoon - Day 3 morning)
**Status:** Not Started
**Priority:** CRITICAL - Blocks Stories 003, 004, 005
**Depends On:** Story 001 (needs base system)

**Deliverables:**
- Plasma Desktop (minimal configuration)
- KWin Wayland compositor running at boot
- SDDM display manager with auto-login for user 'aiceo'
- XWayland support for legacy X11 applications
- Desktop resolution set to 1920x1080
- Screensaver and power management disabled (prevents automation interruption)
- Wayland session accessible via $WAYLAND_DISPLAY environment variable

**Acceptance Criteria:**
- System boots directly into Plasma Desktop (no password prompt)
- Wayland compositor running (ps aux | grep kwin_wayland succeeds)
- Test GUI app (konsole) launches and renders correctly
- XWayland process running for legacy app support
- No screensaver timeout or screen blanking

### Story 003: Automation Toolchain
**Effort:** 0.5 days (Day 3 afternoon)
**Status:** Not Started
**Priority:** CRITICAL - Required for agent automation
**Depends On:** Story 002 (needs Wayland session)

**Deliverables:**
- ydotool daemon running as systemd service (input injection)
- grim screenshot tool installed and working (Wayland screenshots)
- slurp region selection tool (capture specific windows)
- wl-clipboard (programmatic copy/paste)
- Helper scripts: screenshot.sh, input-helper.sh, test-automation.sh
- Automation tools accessible to 'aiceo' user without sudo

**Acceptance Criteria:**
- ydotoold daemon running on boot (systemctl status ydotool succeeds)
- Can inject keyboard input (ydotool type "test" works)
- Can inject mouse clicks (ydotool click 960 540 works)
- Can capture screenshots (grim /tmp/test.png creates file >10KB)
- Can copy/paste text (echo "test" | wl-copy && wl-paste works)
- All tools work without X11 dependencies (pure Wayland)

### Story 004: VNC Streaming
**Effort:** 0.5 days (Day 4 morning)
**Status:** Not Started
**Priority:** HIGH - Critical for demo trust-building
**Depends On:** Story 002 (needs Wayland compositor)

**Deliverables:**
- wayvnc server running as systemd service
- VNC server listens on localhost:5900 (not exposed to internet)
- SSH tunnel helper script (tunnel-vnc.sh)
- VNC stream accessible via VNC client (TigerVNC or RealVNC)
- Desktop stream includes all visible windows and cursor
- Stream quality: minimum 30 FPS, <200ms latency

**Acceptance Criteria:**
- wayvnc process running on boot (systemctl status wayvnc succeeds)
- VNC port 5900 listening on localhost (ss -tln | grep 5900 succeeds)
- Can connect via SSH tunnel (tunnel-vnc.sh creates working connection)
- Desktop visible in VNC client with readable text
- Mouse cursor visible in stream
- Stream latency acceptable for demo (<200ms)

### Story 005: Flatpak Application Platform
**Effort:** 0.5 days (Day 4 afternoon)
**Status:** Not Started
**Priority:** HIGH - Core value proposition (universal app access)
**Depends On:** Story 002 (needs desktop), Story 003 (automation needs apps)

**Deliverables:**
- Flatpak installed and configured
- Flathub repository added (18,000+ apps available)
- Flatpak runtimes: Freedesktop, GNOME, KDE
- Test applications installed: Firefox, LibreOffice, GIMP
- App permissions configured for automation compatibility
- Helper scripts: app-launcher.sh, app-installer.sh, test-apps.sh

**Acceptance Criteria:**
- Flatpak installed (flatpak --version succeeds)
- Flathub repository configured (flatpak remotes shows flathub)
- At least 3 test apps installed (flatpak list --app shows 3+)
- Apps launch successfully (flatpak run org.mozilla.firefox works)
- Apps appear in Plasma application menu
- Apps work with ydotool automation (can inject input into Flatpak apps)

### Story 006: VM Image Packaging
**Effort:** 1 day (Day 5)
**Status:** Not Started
**Priority:** CRITICAL - Required for production deployment
**Depends On:** Stories 001-005 (needs complete OS stack)

**Deliverables:**
- Hetzner Cloud snapshot (for regular customers, 90% margins)
- AWS AMI (for healthcare customers, HIPAA-compliant)
- Cloud-init configuration (dynamic networking, SSH keys)
- Cleanup script (removes sensitive data before imaging)
- Validation script (validates boot on fresh deployment)
- Deployment helper scripts (deploy-hetzner.sh, validate-boot.sh)

**Acceptance Criteria:**
- Hetzner snapshot created successfully (hcloud image list shows snapshot)
- AWS AMI created successfully (aws ec2 describe-images shows AMI)
- Both images boot without manual intervention
- All services start automatically (ydotool, wayvnc, sddm)
- VNC streaming available within 60 seconds of boot
- Automation tools functional immediately after boot
- SSH access working with key-based auth
- Image size optimized (<10GB Hetzner, <8GB AWS)

## Technical Specifications

### Technology Stack

**Base System:**
- Ubuntu 22.04 LTS (5-year support, stable enterprise base)
- Linux kernel 5.15 LTS (latest LTS from Ubuntu repos)
- systemd (init system and service management)
- GRUB bootloader (UEFI mode)

**Desktop Environment:**
- Wayland display protocol (modern, secure)
- KWin window manager (KDE's Wayland compositor)
- Plasma Desktop (minimal configuration)
- SDDM display manager (auto-login)

**Automation Stack:**
- ydotool 1.0+ (Wayland input injection)
- grim 1.4+ (Wayland screenshot capture)
- slurp 1.4+ (region selection)
- wl-clipboard (clipboard operations)
- wayvnc 0.9+ (Wayland VNC server)

**Application Platform:**
- Flatpak 1.15+ (sandboxed app delivery)
- Flathub repository (18,000+ applications)

**Cloud Providers:**
- Hetzner Cloud (CX21: 2 vCPU, 4GB RAM, €5.83/month)
- AWS EC2 (t3.medium: 2 vCPU, 4GB RAM, $30.37/month)

### Architecture Patterns

**Multi-Cloud Strategy (ADR-001):**
- Single OS codebase deploys to both clouds
- Hetzner for regular customers (90% profit margins)
- AWS for healthcare customers (HIPAA BAA compliance)
- Cloud-init handles provider-specific configuration

**Security Architecture:**
- SSH key-based authentication only (no passwords)
- VNC server listens only on localhost (SSH tunnel required)
- Wayland provides better security than X11 (no shared memory)
- Each tenant gets isolated VM (no multi-tenancy within OS)

**Performance Targets:**
- Boot time: <30 seconds to login prompt
- VNC latency: <200ms for responsive demo experience
- Screenshot capture: <100ms via grim
- Input injection: <50ms via ydotool

## Success Criteria

### Definition of Done (Epic Level)

**All Stories Completed:**
- ✅ All 6 stories have "Status: Completed"
- ✅ All story acceptance criteria verified and checked
- ✅ All story Definition of Done items completed

**Functional Requirements:**
- ✅ OS boots successfully on both Hetzner and AWS
- ✅ All automation tools working (ydotool, grim, wayvnc)
- ✅ VNC streaming accessible from browser (via SSH tunnel)
- ✅ Flatpak apps install and launch successfully
- ✅ Desktop automation functional (can control apps)

**Production Readiness:**
- ✅ Hetzner snapshot created and validated
- ✅ AWS AMI created and validated
- ✅ Deployment scripts tested on fresh VMs
- ✅ Boot validation script passes on both clouds
- ✅ Documentation complete (installation guide, troubleshooting)

**Quality Gates:**
- ✅ All validation tests pass (per-story test scripts)
- ✅ No critical bugs or blockers
- ✅ Performance targets met (boot <30s, VNC <200ms latency)
- ✅ Security requirements met (SSH only, localhost VNC)

### Validation Method

**Story-Level Validation:**
Each story includes validation tests that must pass:
- Story 001: test-boot.sh (system boot, SSH, networking)
- Story 002: test-wayland.sh (compositor, auto-login, GUI)
- Story 003: test-automation.sh (ydotool, grim, clipboard)
- Story 004: test-vnc.sh (wayvnc, stream quality, latency)
- Story 005: test-apps.sh (Flatpak, app launch, automation)
- Story 006: validate-boot.sh (full system validation on fresh VM)

**Epic-Level Validation:**
Run comprehensive validation on BOTH clouds:
```bash
# Deploy from Hetzner snapshot
./deploy-hetzner.sh <snapshot-id> aiceo-test-hetzner
ssh aiceo@<hetzner-ip> 'bash -s' < validate-boot.sh

# Deploy from AWS AMI
./deploy-aws.sh <ami-id> aiceo-test-aws
ssh aiceo@<aws-ip> 'bash -s' < validate-boot.sh
```

Both validations must pass all checks:
- ✅ Wayland compositor running
- ✅ VNC server running
- ✅ ydotool daemon running
- ✅ Flatpak configured
- ✅ Network connectivity
- ✅ SSH service active
- ✅ Screenshot capability working
- ✅ VNC port listening

## Risks & Mitigation

### Risk 1: Cloud Provider Differences
**Risk:** Ubuntu 22.04 LTS behaves differently on Hetzner vs AWS (networking, hardware, drivers)
**Impact:** HIGH - Could block AWS HIPAA deployment
**Mitigation:**
- Test on BOTH clouds during Story 001 (base installation)
- Document cloud-specific quirks in troubleshooting guide
- Use cloud-init to abstract provider differences (Ubuntu has excellent cloud-init support)
- Budget extra time for AWS-specific issues (Day 5 buffer)

### Risk 2: Wayland Compatibility Issues
**Risk:** Some apps don't work with Wayland (need XWayland fallback)
**Impact:** MEDIUM - Could limit app coverage
**Mitigation:**
- Enable XWayland in Story 002 (legacy app support)
- Test critical apps (Firefox, LibreOffice) explicitly
- Document Wayland-native vs X11 fallback behavior
- Flatpak permissions grant both Wayland and X11 socket access

### Risk 3: VNC Performance
**Risk:** VNC streaming laggy or high-latency (poor demo experience)
**Impact:** MEDIUM - Hurts trust-building value prop
**Mitigation:**
- Use wayvnc (optimized for Wayland, better than x11vnc)
- Test latency explicitly in Story 004 acceptance criteria
- Tune VNC settings (30 FPS minimum, quality vs bandwidth)
- Provide SSH tunnel helper (reduces latency vs direct VNC)

### Risk 4: Image Size Too Large
**Risk:** VM images exceed cloud provider limits or are too expensive to store
**Impact:** LOW - Increases deployment costs
**Mitigation:**
- Run cleanup script in Story 006 (removes cache, logs, temp files)
- Use minimal Plasma installation (not full KDE desktop)
- Target <10GB Hetzner, <8GB AWS (plenty of headroom)
- Compress images before upload

## Acceptance Criteria (Epic Level)

### Must Have
- [ ] **AC-001:** OS boots successfully on Hetzner CX21 VM from snapshot
- [ ] **AC-002:** OS boots successfully on AWS t3.medium EC2 instance from AMI
- [ ] **AC-003:** Wayland desktop environment starts automatically (no manual intervention)
- [ ] **AC-004:** VNC stream accessible within 60 seconds of boot
- [ ] **AC-005:** Automation tools functional immediately (ydotool, grim, wayvnc)
- [ ] **AC-006:** Flatpak apps install and launch successfully
- [ ] **AC-007:** All validation scripts pass on both clouds
- [ ] **AC-008:** Documentation complete (README, installation guide, troubleshooting)

### Should Have
- [ ] **AC-009:** Boot time under 30 seconds (target: 25 seconds)
- [ ] **AC-010:** VNC latency under 200ms (target: 100-150ms)
- [ ] **AC-011:** Image size under 10GB Hetzner, 8GB AWS
- [ ] **AC-012:** All systemd services start without errors (zero failed units)

### Nice to Have
- [ ] **AC-013:** Performance benchmarking (boot time, VNC FPS, automation latency)
- [ ] **AC-014:** Automated testing pipeline (CI/CD for OS changes)
- [ ] **AC-015:** Comparison with alternative approaches (X11, Ubuntu base, etc.)

## Notes & Assumptions

### Assumptions
1. Development happens on Ubuntu 22.04 LTS Server ISO OR cloud instance (not Windows/Mac host)
2. Internet connection available during installation (downloads packages via apt)
3. Cloud accounts provisioned (Hetzner + AWS) before Story 006
4. Basic Linux command-line knowledge (bash, systemd, ssh)

### Key Decisions
- **Ubuntu 22.04 LTS chosen:** Enterprise stability, 5-year LTS support, excellent cloud-init, mature ecosystem
- **Wayland chosen over X11:** Modern, secure, better screenshot support, future-proof
- **KWin chosen over other compositors:** Mature, well-documented, KDE ecosystem
- **Flatpak chosen over Snap:** Better desktop app coverage, no Ubuntu-specific dependencies
- **VNC chosen over RDP:** Simpler, works with Wayland (wayvnc), browser-compatible (noVNC)

### Architecture References
- [architecture.md](../architecture.md) Section "AI CEO OS Stack" - Full technical details
- [architecture.md](../architecture.md) Section "Novel Architectural Patterns" - Multi-cloud strategy (ADR-001)
- [architecture.md](../architecture.md) Section "Setup Sequence" - Dependency order and critical path

## Related Epics

### Depends On
**NONE** - This is the foundation

### Blocks
- Epic-002: VM Agent Deployment (needs AI CEO OS to run ON)
- Epic-003: LangGraph Orchestration (needs VM Agent to coordinate)
- Epic-004: Backend API (needs LangGraph service)
- Epic-005: Dashboard Frontend (needs Backend API)
- ALL future epics (everything depends on this foundation)

### Related (No Direct Dependency)
- Epic-010: Pinecone Semantic Memory (can be set up in parallel, Week 2+)
- Epic-020: Multi-Model Vision Orchestration (runs on Modal, not in OS)

---

**Epic Status:** 🔴 NOT STARTED - CRITICAL BLOCKER
**Next Action:** Run `/bmad:bmm:workflows:create-story` to generate Story 001
**Owner:** Platform Engineering Team
**Last Updated:** 2025-11-12

**Generated by BMM (BMAD Method Manager) v6.0**
**Epic Template Version:** 2.0 (Aligned with PRD v3.0 + Architecture v2.0)
