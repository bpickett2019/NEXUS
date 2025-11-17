# AI CEO OS - Automation Toolchain Guide

## Overview

This guide documents the Wayland-native automation toolchain for AI CEO OS. All tools operate without X11 dependencies, using Wayland protocols exclusively.

**Components:**
- **ydotool** - Keyboard and mouse input injection
- **grim + slurp** - Screenshot capture and region selection
- **wl-clipboard** - Clipboard operations (copy/paste)

## Installation

### Quick Start
```bash
cd ai-ceo-os/automation
sudo ./install-automation.sh
sudo ./configure-ydotool-service.sh
sudo ./create-helper-scripts.sh
```

### Manual Installation
See individual installation scripts for detailed steps.

## Usage

### Screenshot Capture (grim)

**Full Screen Screenshot:**
```bash
grim /tmp/screenshot.png
```

**Region Selection (interactive):**
```bash
grim -g "$(slurp)" /tmp/region.png
```

**Window Screenshot:**
```bash
grim -g "$(slurp -p)" /tmp/window.png
```

**Helper Script:**
```bash
aiceo-screenshot /tmp/screenshot.png           # Full screen
aiceo-screenshot /tmp/region.png --region      # Interactive region
aiceo-screenshot /tmp/window.png --window      # Window selection
```

### Keyboard Input (ydotool)

**Type Text:**
```bash
ydotool type "Hello World"
```

**Special Keys:**
```bash
ydotool key Enter
ydotool key Ctrl+C
ydotool key Alt+Tab
```

**Key Sequences:**
```bash
# Open terminal (Ctrl+Alt+T)
ydotool key Ctrl+Alt+T

# Save file (Ctrl+S)
ydotool key Ctrl+S
```

**Helper Script:**
```bash
aiceo-input-helper type "Hello World"
```

### Mouse Control (ydotool)

**Left Click:**
```bash
ydotool click 960 540
```

**Right Click:**
```bash
ydotool click --button=3 500 300
```

**Middle Click:**
```bash
ydotool click --button=2 640 480
```

**Helper Script:**
```bash
aiceo-input-helper click 960 540        # Left click
aiceo-input-helper rightclick 500 300   # Right click
```

### Clipboard Operations (wl-clipboard)

**Copy to Clipboard:**
```bash
echo "Hello World" | wl-copy
cat file.txt | wl-copy
```

**Paste from Clipboard:**
```bash
wl-paste
wl-paste > output.txt
```

**Copy File Contents:**
```bash
wl-copy < file.txt
```

## System Integration

### ydotool Daemon Service

The ydotoold daemon runs as a systemd service to provide persistent input injection capabilities.

**Service Management:**
```bash
# Check status
systemctl status ydotool

# Restart service
sudo systemctl restart ydotool

# View logs
journalctl -u ydotool -f
```

**Socket Location:**
```
/run/user/1000/ydotool.sock
```

The daemon must run as user 'aiceo' (UID 1000) to match the Wayland session.

## Troubleshooting

### ydotool: "Connection refused"

**Problem:** Cannot connect to ydotool socket.

**Solutions:**
1. Check daemon is running: `systemctl status ydotool`
2. Verify socket exists: `ls -la /run/user/1000/ydotool.sock`
3. Restart daemon: `sudo systemctl restart ydotool`
4. Check journal for errors: `journalctl -u ydotool -n 50`

### grim: Black or Empty Screenshots

**Problem:** Screenshots are blank or corrupted.

**Solutions:**
1. Verify Wayland session is active: `echo $WAYLAND_DISPLAY`
2. Check compositor is running: `pgrep kwin_wayland`
3. Test with specific output: `grim -o DP-1 /tmp/test.png`
4. List available outputs: `grim -l`

### wl-copy: "No Wayland display"

**Problem:** Clipboard tools cannot find Wayland display.

**Solutions:**
1. Ensure `$WAYLAND_DISPLAY` is set: `echo $WAYLAND_DISPLAY`
2. Run from within Wayland session (not SSH)
3. Check compositor supports wlr-data-control protocol

### Permission Denied Errors

**Problem:** Tools fail with permission errors.

**Solutions:**
1. Verify user is 'aiceo': `whoami`
2. Check uinput access: `ls -la /dev/uinput`
3. Add user to input group: `sudo usermod -aG input aiceo`
4. Reboot after group changes

## Testing and Validation

### Run Full Test Suite
```bash
cd ai-ceo-os/automation
./test-automation.sh
```

### Manual Testing Checklist

- [ ] ydotool daemon running: `systemctl is-active ydotool`
- [ ] Socket exists: `test -S /run/user/1000/ydotool.sock`
- [ ] Can type text: `ydotool type "test"`
- [ ] Can click: `ydotool click 960 540`
- [ ] Can capture screenshot: `grim /tmp/test.png && test -f /tmp/test.png`
- [ ] Can select region: `grim -g "$(slurp)" /tmp/region.png` (interactive)
- [ ] Can copy/paste: `echo test | wl-copy && wl-paste`
- [ ] No X11 dependencies: `ldd $(which ydotool grim wl-copy) | grep -i x11` (should be empty)

## Architecture Notes

### Why Wayland Instead of X11?

**Security:**
- X11 allows any application to read/inject input globally (security risk)
- Wayland provides per-app isolation and compositor-mediated access

**Modern Stack:**
- X11 is deprecated and no longer actively developed
- Wayland is the future of Linux graphics

**Screenshot Quality:**
- grim uses wlr-screencopy protocol for direct framebuffer access
- X11's xwd has color depth and performance limitations

### Protocol Dependencies

**ydotool:**
- Uses `/dev/uinput` kernel interface (not Wayland-specific)
- Works with Wayland, X11, or console
- Requires daemon for socket-based communication

**grim:**
- Requires `wlr-screencopy-unstable-v1` protocol
- Supported by: KWin, Sway, Hyprland, GNOME Shell 41+

**wl-clipboard:**
- Requires `wlr-data-control-unstable-v1` protocol
- Supported by most modern Wayland compositors

### Performance Characteristics

**Screenshot Capture:**
- Target latency: <100ms for full screen (1920x1080)
- Actual: ~30-50ms on modern hardware

**Input Injection:**
- Target latency: <50ms from command to compositor event
- Actual: ~10-20ms typical

**Clipboard Operations:**
- Target latency: <20ms
- Actual: ~5-10ms typical

## Advanced Usage

### Automation Scripts Example

```bash
#!/bin/bash
# Example: Automated application testing

# Open application launcher
aiceo-input-helper type "konsole"
sleep 0.5
ydotool key Enter
sleep 1

# Type command in terminal
aiceo-input-helper type "echo 'Hello from automation'"
ydotool key Enter
sleep 0.5

# Capture screenshot
aiceo-screenshot /tmp/automation-test.png

# Verify result
if [ -f /tmp/automation-test.png ]; then
    echo "Test completed successfully"
else
    echo "Test failed"
    exit 1
fi
```

### Integration with VM Agents

The automation toolchain is designed for AI agent control over desktop environments:

1. **Vision Input:** Use grim to capture screen state for vision models
2. **Action Output:** Use ydotool to execute agent actions (clicks, typing)
3. **State Transfer:** Use wl-clipboard for copy/paste operations

See Story 004 (VNC) for remote access integration.

## References

- **ydotool GitHub:** https://github.com/ReimuNotMoe/ydotool
- **grim Documentation:** https://sr.ht/~emersion/grim/
- **slurp Documentation:** https://github.com/emersion/slurp
- **wl-clipboard:** https://github.com/bugaevc/wl-clipboard
- **Wayland Protocols:** https://wayland.freedesktop.org/

## Related Stories

- **Story 001:** Base OS Setup (user 'aiceo' creation)
- **Story 002:** Wayland + KWin (compositor dependency)
- **Story 004:** VNC Server (remote access to automation)
- **Story 005:** Flatpak (automation testing target)
