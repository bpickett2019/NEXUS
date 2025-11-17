# VNC Streaming Guide - AI CEO OS

**Story 004: VNC Streaming**

This guide explains how to set up and use VNC streaming to watch AI CEO agents work in real-time. VNC provides visual transparency that builds trust in autonomous operations.

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Installation](#installation)
- [Usage](#usage)
- [Supported VNC Clients](#supported-vnc-clients)
- [Latency Optimization Tips](#latency-optimization-tips)
- [Troubleshooting](#troubleshooting)

---

## Overview

The AI CEO OS VNC streaming infrastructure provides secure, low-latency desktop streaming for watching AI agents work in real-time.

**Key Features:**
- **Wayland-native:** Uses wayvnc (optimized for Wayland compositors like KWin)
- **Secure by default:** VNC server bound to localhost only, SSH tunnel required for access
- **Low latency:** Target <200ms end-to-end latency for responsive viewing
- **High frame rate:** ≥30 FPS for smooth desktop streaming
- **Browser-compatible:** Works with noVNC browser clients (future integration)

**Use Cases:**
- **Trust-building:** Customers watch AI CEO agents work in real-time
- **Debugging:** Developers observe agent behavior during testing
- **Demos:** Live streaming during product demonstrations

---

## Architecture

### Components

```
┌─────────────────────────────────────────────────────────────┐
│  Your Local Machine                                         │
│  ┌───────────────┐         SSH Tunnel (encrypted)          │
│  │  VNC Client   │ ←───────────────────────────────────┐   │
│  │ (TigerVNC/    │                                      │   │
│  │  RealVNC/     │                                      │   │
│  │  noVNC)       │                                      │   │
│  └───────────────┘                                      │   │
│         ↑                                                │   │
│         │ localhost:5901                                │   │
└─────────┼────────────────────────────────────────────────┼───┘
          │                                                │
          └────────────────────────────────────────────────┘
                                                           │
┌──────────────────────────────────────────────────────────┼───┐
│  AI CEO OS VM                                            ↓   │
│  ┌──────────────────┐         ┌──────────────────┐          │
│  │  wayvnc service  │←────────│ KWin Compositor  │          │
│  │  (VNC Server)    │         │ (Wayland)        │          │
│  │                  │         └──────────────────┘          │
│  │ 127.0.0.1:5900   │                                       │
│  └──────────────────┘                                       │
└──────────────────────────────────────────────────────────────┘
```

### Security Model

- **VNC server binds to localhost only** (127.0.0.1:5900)
- **SSH tunnel provides encrypted transport** (no VNC password needed)
- **SSH key authentication** (standard SSH security practices apply)
- **Port 5900 never exposed to internet** (prevents unauthorized access)

---

## Installation

The VNC streaming infrastructure is installed as part of AI CEO OS Story 004.

### Prerequisites

1. **Wayland compositor running** (KWin from Story 002)
2. **User 'aiceo' exists** (created during Story 001)
3. **SSH access to VM** (SSH server configured)

### Installation Scripts

Run these scripts on the AI CEO OS VM (in order):

```bash
# 1. Install wayvnc package
cd ai-ceo-os/vnc
sudo ./wayvnc.sh

# 2. Configure systemd service
sudo ./configure-wayvnc-service.sh

# 3. Install SSH tunnel helper (on local machine)
sudo ./install-vnc-tunnel-helper.sh
```

### Verify Installation

```bash
# Check service status
sudo systemctl status wayvnc

# Verify VNC port listening
ss -tln | grep 5900

# Run validation tests
cd ai-ceo-os/vnc
sudo ./test-vnc.sh
```

---

## Usage

### Quick Start

**Step 1: Create SSH Tunnel** (on your local machine)

```bash
aiceo-vnc-tunnel 5901 <vm-ip-address>
```

Example:
```bash
aiceo-vnc-tunnel 5901 192.168.1.100
```

**Step 2: Connect VNC Client**

Connect your VNC client to:
```
localhost:5901
```

**Step 3: Watch Your AI CEO Agent Work**

The desktop stream will show:
- KWin Wayland desktop (1920x1080 resolution)
- All open windows and applications
- Real-time mouse cursor position
- Agent automation activities (ydotool actions)
- Flatpak applications (Story 005)

### SSH Tunnel Helper Script

The `aiceo-vnc-tunnel` helper script simplifies SSH tunnel creation.

**Syntax:**
```bash
aiceo-vnc-tunnel <local-port> <remote-host>
```

**Arguments:**
- `<local-port>`: Local port to bind tunnel (e.g., 5901, 5902)
- `<remote-host>`: VM hostname or IP address

**Features:**
- **Automatic keepalive:** Sends keepalive packets every 30 seconds
- **Port validation:** Checks if local port is already in use
- **Error handling:** Provides helpful error messages for common issues
- **Cleanup on exit:** Closes tunnel cleanly when you press Ctrl+C

**Examples:**

Connect to VM at specific IP:
```bash
aiceo-vnc-tunnel 5901 192.168.1.100
```

Connect using hostname:
```bash
aiceo-vnc-tunnel 5902 aiceo-vm.example.com
```

Use different local port (if 5901 is busy):
```bash
aiceo-vnc-tunnel 5903 192.168.1.100
```

**Manual SSH Tunnel (Alternative)**

If you prefer manual control:
```bash
ssh -L 5901:localhost:5900 \
    -N \
    -o ServerAliveInterval=30 \
    -o ServerAliveCountMax=3 \
    -o ExitOnForwardFailure=yes \
    aiceo@<vm-ip>
```

### Service Management

**Start/Stop/Restart Service:**
```bash
sudo systemctl start wayvnc    # Start service
sudo systemctl stop wayvnc     # Stop service
sudo systemctl restart wayvnc  # Restart service
```

**View Logs:**
```bash
# Real-time logs
sudo journalctl -u wayvnc -f

# Last 50 lines
sudo journalctl -u wayvnc -n 50

# Check for errors
sudo journalctl -u wayvnc | grep -i error
```

**Check Service Status:**
```bash
sudo systemctl status wayvnc
```

---

## Supported VNC Clients

### TigerVNC Viewer (Recommended for Linux/macOS)

**Installation:**
```bash
# Ubuntu/Debian
sudo apt install tigervnc-viewer

# macOS (Homebrew)
brew install --cask tigervnc-viewer
```

**Connect:**
```bash
vncviewer localhost:5901
```

**Advantages:**
- Fast, lightweight, low latency
- Cross-platform (Linux, macOS, Windows)
- Good compression options

### RealVNC Viewer (Recommended for Windows)

**Installation:**
- Download from https://www.realvnc.com/download/viewer/

**Connect:**
1. Open RealVNC Viewer
2. Enter: `localhost:5901`
3. Click Connect

**Advantages:**
- Professional-grade client
- Excellent Windows integration
- Advanced features (file transfer, chat)

### noVNC (Browser-Based)

**Status:** Planned for Week 3+ (Dashboard integration)

**Future Architecture:**
```
Browser → noVNC Component → Backend VNC Proxy → SSH Tunnel → wayvnc
```

**Advantages:**
- No client installation required
- Works in any modern browser
- Integrated into AI CEO dashboard

---

## Latency Optimization Tips

### Network Optimization

**1. Use SSH Compression**

Enable SSH compression for bandwidth-limited connections:
```bash
ssh -C -L 5901:localhost:5900 aiceo@<vm-ip>
```

**2. Increase SSH KeepAlive Frequency**

For unstable networks, increase keepalive frequency:
```bash
ssh -L 5901:localhost:5900 \
    -o ServerAliveInterval=15 \
    -o ServerAliveCountMax=5 \
    aiceo@<vm-ip>
```

**3. Use Local Network**

When possible, connect to VM via local network (not over internet):
```bash
# Fast: Local network (192.168.x.x)
aiceo-vnc-tunnel 5901 192.168.1.100

# Slower: Over internet (public IP)
aiceo-vnc-tunnel 5901 203.0.113.50
```

### VNC Client Settings

**TigerVNC Compression:**
```bash
vncviewer -CompressLevel=9 -Quality=9 localhost:5901
```

**RealVNC Quality Settings:**
1. Connect to VNC server
2. Properties → Expert → ColorLevel
3. Set to "Full" for best quality
4. Adjust down for slower connections

### Resolution Optimization

**Lower Resolution for Slow Networks:**

If experiencing high latency (>500ms), consider reducing VM resolution:

```bash
# On VM: Set resolution to 1280x720 (instead of 1920x1080)
kscreen-doctor output.1.mode.1280x720@60
```

**Trade-off:**
- **Lower resolution** = Lower bandwidth = Lower latency
- **Higher resolution** = Better visibility = Higher latency

### Bandwidth Requirements

| Resolution | Quality | Bandwidth | Latency  |
|-----------|---------|-----------|----------|
| 1920x1080 | High    | 5-10 Mbps | 100-150ms |
| 1920x1080 | Medium  | 2-5 Mbps  | 150-200ms |
| 1280x720  | High    | 2-4 Mbps  | 50-100ms  |
| 1280x720  | Medium  | 1-2 Mbps  | 100-150ms |

**Test Bandwidth:**
```bash
# Install iperf3 on both machines
sudo apt install iperf3

# On VM:
iperf3 -s

# On local machine:
iperf3 -c <vm-ip>
```

### Frame Rate Optimization

**wayvnc Configuration:**

Edit `/home/aiceo/.config/wayvnc/config` to adjust frame rate:

```yaml
# Increase frame rate (higher bandwidth)
max_fps: 60

# Decrease frame rate (lower bandwidth)
max_fps: 30
```

After editing, restart service:
```bash
sudo systemctl restart wayvnc
```

---

## Troubleshooting

### Connection Issues

#### Issue: "Connection refused" when connecting VNC client

**Symptoms:**
- VNC client shows "Connection refused"
- Cannot connect to localhost:5901

**Diagnosis:**
```bash
# Check if SSH tunnel is running
ps aux | grep "ssh.*5901"

# Check if local port is listening
ss -tln | grep 5901
```

**Solutions:**

1. **SSH tunnel not running:**
   ```bash
   aiceo-vnc-tunnel 5901 <vm-ip>
   ```

2. **SSH tunnel failed to start:**
   - Check VM is reachable: `ping <vm-ip>`
   - Verify SSH access: `ssh aiceo@<vm-ip>`
   - Check SSH logs: `aiceo-vnc-tunnel 5901 <vm-ip>` (watch for errors)

3. **Local port already in use:**
   ```bash
   # Try different port
   aiceo-vnc-tunnel 5902 <vm-ip>
   ```

#### Issue: "Cannot connect to host" in SSH tunnel

**Symptoms:**
- `aiceo-vnc-tunnel` script fails immediately
- Error: "Cannot connect to host"

**Solutions:**

1. **Check network connectivity:**
   ```bash
   ping <vm-ip>
   traceroute <vm-ip>
   ```

2. **Verify SSH server running on VM:**
   ```bash
   ssh aiceo@<vm-ip>
   ```

3. **Check firewall rules:**
   ```bash
   # On VM
   sudo ufw status
   sudo ufw allow 22/tcp
   ```

### Black Screen Issues

#### Issue: VNC client connects but shows black screen

**Symptoms:**
- VNC client connects successfully
- Screen is completely black
- No desktop visible

**Diagnosis:**
```bash
# On VM: Check wayvnc logs
sudo journalctl -u wayvnc -n 50

# Check if KWin compositor is running
pgrep kwin_wayland

# Check WAYLAND_DISPLAY variable
systemctl show wayvnc.service -p Environment
```

**Solutions:**

1. **Wayland compositor not running:**
   ```bash
   # Start SDDM display manager
   sudo systemctl start sddm

   # Restart wayvnc after compositor starts
   sudo systemctl restart wayvnc
   ```

2. **WAYLAND_DISPLAY not set correctly:**
   ```bash
   # Edit service file
   sudo systemctl edit --full wayvnc.service

   # Verify Environment line:
   # Environment=WAYLAND_DISPLAY=wayland-0

   # Reload and restart
   sudo systemctl daemon-reload
   sudo systemctl restart wayvnc
   ```

3. **wayvnc not capturing compositor:**
   ```bash
   # Check compositor protocols support
   wayland-info | grep -E "wlr-export-dmabuf|wlr-screencopy"

   # If protocols not found, KWin may not support capture
   # (This should not happen - KWin supports both protocols)
   ```

### High Latency Issues

#### Issue: VNC stream has significant lag (>500ms)

**Symptoms:**
- Mouse cursor lags behind movements
- Desktop updates are slow
- Frame rate feels choppy

**Diagnosis:**
```bash
# Test network bandwidth
iperf3 -c <vm-ip>

# Check SSH tunnel is using compression
ps aux | grep "ssh.*5901" | grep -- "-C"
```

**Solutions:**

1. **Enable SSH compression:**
   ```bash
   # Manually create tunnel with compression
   ssh -C -L 5901:localhost:5900 aiceo@<vm-ip>
   ```

2. **Reduce VNC quality (RealVNC):**
   - Properties → Expert → ColorLevel → "Medium"

3. **Reduce VNC compression level (TigerVNC):**
   ```bash
   vncviewer -CompressLevel=9 -Quality=6 localhost:5901
   ```

4. **Reduce VM resolution:**
   ```bash
   # On VM: Switch to 1280x720
   kscreen-doctor output.1.mode.1280x720@60
   ```

5. **Check network latency:**
   ```bash
   # Measure ping latency
   ping <vm-ip>

   # If latency >50ms, network may be limiting factor
   # Use local network instead of internet connection
   ```

### Service Issues

#### Issue: wayvnc service won't start

**Symptoms:**
- `sudo systemctl start wayvnc` fails immediately
- Service status shows "failed" or "inactive (dead)"

**Diagnosis:**
```bash
# Check detailed error logs
sudo journalctl -u wayvnc -xe

# Verify service file syntax
sudo systemctl cat wayvnc

# Test manual start
sudo -u aiceo WAYLAND_DISPLAY=wayland-0 wayvnc 127.0.0.1 5900
```

**Solutions:**

1. **KWin compositor not running:**
   ```bash
   # Start compositor first
   sudo systemctl start sddm

   # Wait for graphical session to start
   sleep 5

   # Then start wayvnc
   sudo systemctl start wayvnc
   ```

2. **User 'aiceo' doesn't exist:**
   ```bash
   # Verify user exists
   id aiceo

   # If not, create user (should be done in Story 001)
   sudo useradd -m -s /bin/bash aiceo
   ```

3. **wayvnc binary not found:**
   ```bash
   # Check if wayvnc installed
   which wayvnc

   # If not found, reinstall
   cd ai-ceo-os/vnc
   sudo ./wayvnc.sh
   ```

4. **Port 5900 already in use:**
   ```bash
   # Check what's using port 5900
   sudo ss -tlnp | grep 5900

   # Kill conflicting process
   sudo systemctl stop <other-vnc-service>
   ```

#### Issue: wayvnc service crashes after starting

**Symptoms:**
- Service starts but exits after a few seconds
- Logs show errors or crashes

**Diagnosis:**
```bash
# Check crash logs
sudo journalctl -u wayvnc -n 100

# Look for segmentation faults or assertion failures
sudo journalctl -u wayvnc | grep -E "segfault|assertion|fatal"
```

**Solutions:**

1. **wayvnc version incompatibility:**
   ```bash
   # Check wayvnc version
   wayvnc --version

   # If version <0.9.1, reinstall from source
   cd ai-ceo-os/vnc
   sudo ./wayvnc.sh  # Will compile from source if needed
   ```

2. **Compositor protocol incompatibility:**
   ```bash
   # Verify KWin supports required protocols
   wayland-info | grep -E "wlr-export-dmabuf|wlr-screencopy"

   # If missing, check KWin version (should be from Story 002)
   kwin_wayland --version
   ```

### Performance Issues

#### Issue: Frame rate below 30 FPS

**Diagnosis:**
```bash
# Check VNC client FPS counter (if available)
# TigerVNC: View → Statistics

# Check wayvnc logs for performance warnings
sudo journalctl -u wayvnc -n 50 | grep -i "performance\|fps\|frame"
```

**Solutions:**

1. **Increase wayvnc frame rate:**
   ```bash
   # Edit config
   nano /home/aiceo/.config/wayvnc/config

   # Add or modify:
   # max_fps: 60

   # Restart service
   sudo systemctl restart wayvnc
   ```

2. **Reduce network bottleneck:**
   - Use local network instead of internet
   - Enable SSH compression: `ssh -C`
   - Reduce VNC quality settings

3. **Check VM CPU usage:**
   ```bash
   # High CPU usage may slow encoding
   top

   # If KWin or wayvnc using >80% CPU, VM may be underpowered
   ```

---

## Performance Targets

### Acceptance Criteria Metrics

Based on Story 004 acceptance criteria:

| Metric | Target | Acceptable Range |
|--------|--------|------------------|
| **End-to-end latency** | 100-150ms | <200ms (max) |
| **Frame rate** | 30 FPS | ≥30 FPS (min) |
| **Resolution** | 1920x1080 | 1280x720 - 1920x1080 |
| **Cursor latency** | 100ms | <200ms (max) |

### Measuring Performance

**Latency Test:**
```bash
# Terminal 1 (on VM): Generate screen flash with timestamp
while true; do
  echo $(date +%s%3N) > /tmp/flash.txt
  grim /tmp/flash.png
  sleep 0.1
done

# Terminal 2 (local): Record VNC screen with timestamps
# Compare VM timestamp vs VNC display timestamp
# Difference = end-to-end latency
```

**Frame Rate Test:**
- Use VNC client built-in FPS counter
- TigerVNC: View → Statistics
- RealVNC: Connection → Properties → Statistics

---

## Additional Resources

### Related Documentation

- **Story 002 - Wayland:** [ai-ceo-os/wayland/README.md](../wayland/README.md)
- **Story 003 - Automation:** [ai-ceo-os/automation/AUTOMATION-GUIDE.md](../automation/AUTOMATION-GUIDE.md)
- **Epic 001 Technical Spec:** [docs/technical/EE/epics/tech-spec-epic-001.md](../../../docs/technical/EE/epics/tech-spec-epic-001.md)

### External Resources

- **wayvnc GitHub:** https://github.com/any1/wayvnc
- **libneatvnc (VNC library):** https://github.com/any1/neatvnc
- **noVNC browser client:** https://github.com/novnc/noVNC
- **Wayland protocols:** https://wayland.freedesktop.org/docs/html/
- **SSH tunneling guide:** https://www.ssh.com/academy/ssh/tunneling

### Testing and Validation

**Run Validation Tests:**
```bash
cd ai-ceo-os/vnc
sudo ./test-vnc.sh
```

**Manual Testing Checklist:**
- [ ] SSH tunnel creates successfully
- [ ] VNC client connects to localhost:5901
- [ ] Desktop stream visible (1920x1080 resolution)
- [ ] All windows and desktop elements appear
- [ ] Mouse cursor visible and responsive
- [ ] Cursor latency <200ms
- [ ] Frame rate ≥30 FPS
- [ ] No significant lag during desktop operations

---

## Support

For issues not covered in this guide:

1. **Check wayvnc logs:** `sudo journalctl -u wayvnc -n 50`
2. **Check SSH logs:** Watch `aiceo-vnc-tunnel` output for errors
3. **Run validation tests:** `sudo ai-ceo-os/vnc/test-vnc.sh`
4. **Review Story 004:** [1-4-vnc-streaming.md](../../../docs/technical/EE/stories/1-4-vnc-streaming.md)

---

**Last Updated:** 2025-11-15
**Story:** 1.4 - VNC Streaming
**Author:** AI CEO Development Team
