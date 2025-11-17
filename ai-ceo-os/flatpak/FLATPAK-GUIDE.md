# Flatpak Application Platform Guide

**AI CEO OS Component - Story 005**

This guide covers the Flatpak application delivery platform, enabling AI CEO agents to install and automate 18,000+ desktop applications on-demand.

## Table of Contents

1. [Overview](#overview)
2. [Installation](#installation)
3. [Application Management](#application-management)
4. [Automation Integration](#automation-integration)
5. [Recommended Applications](#recommended-applications)
6. [Troubleshooting](#troubleshooting)

---

## Overview

### What is Flatpak?

Flatpak is a universal application sandboxing and delivery platform that provides:

- **18,000+ applications** available through Flathub repository
- **Sandboxed execution** for security isolation
- **On-demand installation** without OS rebuilds
- **Consistent dependencies** across distributions

### AI CEO Platform Integration

The Flatpak platform enables AI CEO agents to:

- Install desktop applications on-demand (Firefox, LibreOffice, Slack, etc.)
- Automate desktop applications using ydotool and grim
- Access legacy applications via Wine/Proton Flatpak runtimes
- Expand addressable market beyond web-only automation

### Architecture

```
AI CEO OS Stack
├── Ubuntu 22.04 LTS
├── KWin + Wayland Compositor
├── Automation Toolchain (ydotool, grim)
├── Flatpak Runtime 1.15+
│   ├── Flathub Repository (18,000+ apps)
│   ├── Automation Permissions Override
│   └── KDE Plasma Integration
└── VNC Streaming (wayvnc)
```

---

## Installation

### Quick Start (All-in-One)

Run all setup scripts in order:

```bash
# 1. Install Flatpak runtime
sudo ./ai-ceo-os/flatpak/install-flatpak.sh

# 2. Configure Flathub repository
sudo ./ai-ceo-os/flatpak/flathub.sh

# 3. Install test applications (Firefox, LibreOffice, GIMP)
sudo ./ai-ceo-os/flatpak/install-apps.sh

# 4. Configure KDE integration
./ai-ceo-os/flatpak/kde-integration.sh

# 5. Enable automation permissions
sudo ./ai-ceo-os/flatpak/permissions.sh

# 6. Verify installation
./ai-ceo-os/flatpak/test-flatpak.sh
```

### Manual Installation Steps

#### Step 1: Install Flatpak Runtime

```bash
sudo apt update
sudo apt install -y flatpak
flatpak --version  # Should be 1.15+ on Ubuntu 22.04
```

#### Step 2: Add Flathub Repository

```bash
sudo flatpak remote-add --if-not-exists flathub \
  https://dl.flathub.org/repo/flathub.flatpakrepo

flatpak remotes  # Verify "flathub" appears
```

#### Step 3: Update Metadata

```bash
sudo flatpak update --appstream
```

#### Step 4: Configure Automation Permissions

```bash
# Global override (applies to all apps)
sudo flatpak override \
  --talk-name=org.a11y.Bus \
  --socket=wayland \
  --socket=x11
```

**Permissions Explained:**
- `--talk-name=org.a11y.Bus`: Accessibility API for ydotool input injection
- `--socket=wayland`: Wayland display server access
- `--socket=x11`: X11 fallback for XWayland apps

---

## Application Management

### Installing Applications

#### Using Helper Script (Recommended)

The `aiceo-app-install` helper installs apps with automation permissions:

```bash
# Install to /usr/local/bin (one-time setup)
sudo cp ai-ceo-os/scripts/aiceo-app-install /usr/local/bin/
sudo chmod +x /usr/local/bin/aiceo-app-install

# Install any application
aiceo-app-install org.mozilla.firefox
aiceo-app-install org.gimp.GIMP
aiceo-app-install com.slack.Slack
```

#### Manual Installation

```bash
# Search for apps
flatpak search <app-name>

# Install from Flathub
sudo flatpak install -y flathub <app-id>

# Apply automation permissions
sudo flatpak override <app-id> \
  --talk-name=org.a11y.Bus \
  --socket=wayland \
  --socket=x11
```

### Launching Applications

```bash
# From command line
flatpak run <app-id>

# Examples
flatpak run org.mozilla.firefox
flatpak run org.libreoffice.LibreOffice
flatpak run org.gimp.GIMP

# From Plasma Kickoff launcher
# Apps appear automatically after installation
```

### Managing Applications

```bash
# List installed apps
flatpak list --app

# Get app info
flatpak info <app-id>

# Update all apps
sudo flatpak update

# Uninstall app
sudo flatpak uninstall <app-id>

# Remove unused runtimes
sudo flatpak uninstall --unused
```

---

## Automation Integration

### Overview

Flatpak apps run in sandboxes by default, blocking automation tools. AI CEO OS configures permission overrides to enable full automation.

### ydotool Integration (Keyboard/Mouse Input)

```bash
# Launch Flatpak app
flatpak run org.mozilla.firefox &
sleep 5  # Wait for app to start

# Type text into app
ydotool type "https://example.com"

# Press Enter (key code 28)
ydotool key 28:1 28:0

# Click at coordinates
ydotool click 960 540
```

### grim Integration (Screenshot Capture)

```bash
# Capture full screen (includes Flatpak apps)
grim /tmp/screenshot.png

# Capture specific window (use slurp to select)
grim -g "$(slurp)" /tmp/window.png

# Or use helper script
aiceo-screenshot /tmp/screenshot.png --region
```

### Verifying Automation Permissions

```bash
# Check global permissions
flatpak override --show

# Check app-specific permissions
flatpak override --show <app-id>

# Should show:
# [Context]
# sockets=wayland;x11;
# [Session Bus Policy]
# org.a11y.Bus=talk
```

---

## Recommended Applications

### Web Browsers
- **Firefox**: `org.mozilla.firefox`
- **Chromium**: `org.chromium.Chromium`
- **Brave**: `com.brave.Browser`

### Office & Productivity
- **LibreOffice**: `org.libreoffice.LibreOffice`
- **OnlyOffice**: `org.onlyoffice.desktopeditors`

### Communication
- **Slack**: `com.slack.Slack`
- **Zoom**: `us.zoom.Zoom`
- **Discord**: `com.discordapp.Discord`
- **Thunderbird**: `org.mozilla.Thunderbird`

### Graphics & Media
- **GIMP**: `org.gimp.GIMP` (image editing)
- **Inkscape**: `org.inkscape.Inkscape` (vector graphics)
- **Kdenlive**: `org.kde.kdenlive` (video editing)
- **VLC**: `org.videolan.VLC` (media player)

### Development
- **VSCode**: `com.visualstudio.code`
- **Sublime Text**: `com.sublimetext.3`
- **Git**: `io.github.git`

### Business Applications
- **QuickBooks** (via Wine): Check Flathub for Wine wrappers
- **Legacy Windows Apps**: Use Wine-based Flatpak runtimes

### Find More Apps
- Browse: https://flathub.org/
- Search: `flatpak search <keyword>`

---

## Troubleshooting

### Issue 1: Flatpak Apps Show Black Screen

**Symptoms**: App window renders as black rectangle

**Causes**:
- Wayland compositor not running
- XWayland not enabled
- App incompatible with Wayland

**Solutions**:

1. Verify Wayland compositor running:
   ```bash
   echo $WAYLAND_DISPLAY  # Should output "wayland-0"
   pgrep kwin_wayland     # Should return process ID
   ```

2. Check XWayland enabled (Story 002):
   ```bash
   pgrep Xwayland  # Should return process ID
   ```

3. Force X11 backend for problematic apps:
   ```bash
   sudo flatpak override <app-id> --socket=x11
   flatpak run <app-id>  # Restart app
   ```

### Issue 2: ydotool Cannot Inject Input into Flatpak App

**Symptoms**: `ydotool type` or `ydotool click` has no effect

**Causes**:
- Flatpak sandbox blocking automation
- Permissions not applied
- App not focused

**Solutions**:

1. Verify permissions configured:
   ```bash
   flatpak override --show <app-id>
   # Should show: org.a11y.Bus=talk
   ```

2. Apply permissions if missing:
   ```bash
   sudo flatpak override <app-id> \
     --talk-name=org.a11y.Bus \
     --socket=wayland \
     --socket=x11
   ```

3. Restart app after applying permissions:
   ```bash
   killall <app-name>
   flatpak run <app-id> &
   ```

4. Ensure app window is focused:
   ```bash
   # Give app time to start and gain focus
   sleep 3
   ydotool type "test"
   ```

### Issue 3: Apps Don't Appear in Plasma Application Menu

**Symptoms**: Installed apps missing from Kickoff launcher

**Causes**:
- .desktop files not exported
- Desktop database not updated
- Plasma shell cache stale

**Solutions**:

1. Check .desktop files exported:
   ```bash
   ls ~/.local/share/applications/*.desktop
   ```

2. Update desktop database:
   ```bash
   update-desktop-database ~/.local/share/applications
   ```

3. Restart Plasma shell:
   ```bash
   kquitapp5 plasmashell && sleep 2 && kstart5 plasmashell &
   ```

4. Manual fix (if needed):
   ```bash
   # Symlink to system applications directory
   sudo ln -s ~/.local/share/applications/*.desktop \
     /usr/share/applications/
   ```

### Issue 4: Flatpak Installation Extremely Slow

**Symptoms**: `flatpak install` takes 10+ minutes

**Causes**:
- Large app size (LibreOffice is 1GB+)
- Slow network connection
- Flathub CDN congestion

**Solutions**:

1. **Accept slow installs for large apps**
   - LibreOffice, GIMP, and other large apps take time
   - Normal for first-time installation

2. **Install during image build** (Story 006):
   - Pre-install apps in VM image
   - Avoid runtime installation delays

3. **Monitor progress**:
   ```bash
   # Remove > /dev/null to see progress
   sudo flatpak install -y flathub <app-id>
   ```

4. **Use smaller alternatives** (if applicable):
   - gedit instead of LibreOffice for simple text editing
   - Smaller apps install faster

### Issue 5: Flathub Remote Unreachable

**Symptoms**: `flatpak remote-add` or `flatpak search` fails with network error

**Causes**:
- No internet connectivity
- DNS resolution failure
- Flathub CDN down (rare)

**Solutions**:

1. Verify internet connectivity:
   ```bash
   ping dl.flathub.org
   ```

2. Check DNS resolution:
   ```bash
   nslookup dl.flathub.org
   ```

3. Retry with explicit URL:
   ```bash
   sudo flatpak remote-add --if-not-exists flathub \
     https://dl.flathub.org/repo/flathub.flatpakrepo
   ```

4. Check firewall rules (if applicable):
   ```bash
   sudo ufw status
   ```

### Issue 6: Flatpak Permission Overrides Not Working

**Symptoms**: Permissions applied but automation still blocked

**Causes**:
- App-specific restrictions
- Conflicting security policies
- App needs specific permissions

**Solutions**:

1. **Check app-specific overrides**:
   ```bash
   flatpak override --show <app-id>
   ```

2. **Apply permissions to specific app** (not just globally):
   ```bash
   sudo flatpak override <app-id> \
     --talk-name=org.a11y.Bus \
     --socket=wayland \
     --socket=x11 \
     --filesystem=host  # If app needs file access
   ```

3. **Reset overrides and reapply**:
   ```bash
   sudo flatpak override --reset <app-id>
   sudo flatpak override <app-id> \
     --talk-name=org.a11y.Bus \
     --socket=wayland \
     --socket=x11
   ```

4. **Check app documentation** for specific permission requirements

---

## Security Considerations

### Sandbox Isolation vs Automation

**Default Flatpak Behavior**:
- Apps run in strict sandboxes
- Limited filesystem access
- No inter-process communication
- Security through isolation

**AI CEO OS Configuration**:
- Sandbox permissions reduced for automation
- Acceptable for dedicated agent VMs
- **NOT recommended for general desktop use**

### Permission Implications

The automation permission overrides grant:
- **Accessibility API access**: Apps can be controlled by external tools
- **Display server access**: Apps can capture screen content
- **X11 socket**: Legacy X11 apps can run (less isolated than Wayland)

### Best Practices

1. **Only use in controlled environments** (dedicated agent VMs)
2. **Don't use for personal/production desktops**
3. **Monitor app behavior** for unexpected actions
4. **Review permissions** before installing untrusted apps
5. **Keep Flatpak updated** for security patches

---

## Integration with AI CEO Components

### Story 003: Automation Toolchain
- ydotool injects keyboard/mouse input into Flatpak apps
- grim captures screenshots of Flatpak windows
- Requires permission overrides configured by Story 005

### Story 004: VNC Streaming
- Flatpak apps visible in wayvnc stream
- Full GUI automation visible remotely
- No special configuration needed

### Story 006: VM Image Packaging
- Pre-install common apps in base image
- Faster agent provisioning
- Reduces runtime installation overhead

### Epic 004: VM Orchestration
- VM agents use `aiceo-app-install` to provision apps on-demand
- LangGraph planning node determines required apps per workflow
- Backend API can trigger installations via SSH commands

---

## References

### Official Documentation
- Flatpak: https://docs.flatpak.org/
- Flathub: https://flathub.org/
- Permissions Reference: https://docs.flatpak.org/en/latest/sandbox-permissions.html

### AI CEO Project Documentation
- [PRD.md](../../PRD.md) - Epic 001 Story 005
- [architecture.md](../../architecture.md) - Flatpak platform section
- [tech-spec-epic-001.md](../epics/tech-spec-epic-001.md) - Flatpak technical details

### Related Stories
- Story 002: KWin + Wayland Desktop Stack
- Story 003: Automation Toolchain (ydotool, grim)
- Story 004: VNC Streaming Platform
- Story 006: VM Image Packaging

---

## Quick Reference

### Essential Commands

```bash
# Search for apps
flatpak search <app-name>

# Install app with automation permissions
aiceo-app-install <app-id>

# Launch app
flatpak run <app-id>

# List installed apps
flatpak list --app

# Get app info
flatpak info <app-id>

# Update all apps
sudo flatpak update

# Uninstall app
sudo flatpak uninstall <app-id>

# Check permissions
flatpak override --show <app-id>

# Verify installation
./ai-ceo-os/flatpak/test-flatpak.sh
```

### File Locations

```
ai-ceo-os/flatpak/
├── install-flatpak.sh      # Runtime installation
├── flathub.sh              # Repository configuration
├── install-apps.sh         # Test apps installation
├── kde-integration.sh      # Plasma menu integration
├── permissions.sh          # Automation permissions
└── test-flatpak.sh         # Validation script

ai-ceo-os/scripts/
└── aiceo-app-install       # Helper script for on-demand installs

/var/lib/flatpak/           # System-wide installations
~/.local/share/flatpak/     # User-specific installations
~/.local/share/applications/ # .desktop files for menu integration
```

---

**Last Updated**: Story 005 Implementation
**Version**: 1.0.0
**AI CEO OS Component**: Flatpak Application Platform
