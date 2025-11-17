# AI CEO OS - Automation Toolchain

**Story 003:** Wayland Automation Stack Installation and Configuration

## Quick Start

Run these commands in order to set up the complete automation toolchain:

```bash
cd ai-ceo-os/automation

# 1. Install all automation tools (grim, slurp, wl-clipboard, ydotool)
sudo ./install-automation.sh

# 2. Configure ydotool systemd service (daemon for input injection)
sudo ./configure-ydotool-service.sh

# 3. Install helper scripts to /usr/local/bin
sudo ./create-helper-scripts.sh

# 4. Run validation tests
./test-automation.sh
```

## Components

### Installation Scripts

- **install-automation.sh** - Installs grim, slurp, wl-clipboard, and ydotool
- **configure-ydotool-service.sh** - Sets up ydotool systemd service
- **create-helper-scripts.sh** - Installs helper scripts to `/usr/local/bin`

### Helper Scripts

- **aiceo-screenshot** - Simplified screenshot capture wrapper
- **aiceo-input-helper** - Input injection wrapper (keyboard/mouse)

### Validation

- **test-automation.sh** - Comprehensive test suite validating all 6 acceptance criteria

### Documentation

- **AUTOMATION-GUIDE.md** - Complete usage guide with examples and troubleshooting

## File Structure

```
automation/
├── README.md                        # This file
├── AUTOMATION-GUIDE.md              # Complete usage guide
├── install-automation.sh            # Task 1: Install packages
├── configure-ydotool-service.sh     # Task 2: Configure systemd service
├── create-helper-scripts.sh         # Task 3: Install helper scripts
├── aiceo-screenshot                 # Helper: Screenshot capture
├── aiceo-input-helper               # Helper: Input injection
└── test-automation.sh               # Task 4: Validation tests
```

## Requirements

- **Ubuntu-based OS** (AI CEO OS)
- **Wayland compositor** (KWin from Story 002)
- **User 'aiceo'** (UID 1000, from Story 001)
- **Root access** for installation

## Acceptance Criteria

This implementation satisfies all 6 acceptance criteria:

1. **AC-1:** ydotoold daemon running on boot via systemd service
2. **AC-2:** Keyboard input injection functional
3. **AC-3:** Mouse click injection functional
4. **AC-4:** Screenshot capture functional
5. **AC-5:** Clipboard operations functional
6. **AC-6:** All tools work without X11 dependencies

Run `./test-automation.sh` to validate all criteria automatically.

## Troubleshooting

See [AUTOMATION-GUIDE.md](AUTOMATION-GUIDE.md#troubleshooting) for detailed troubleshooting steps.

**Common Issues:**
- ydotool socket not found → Check daemon status: `systemctl status ydotool`
- Black screenshots → Verify Wayland session: `echo $WAYLAND_DISPLAY`
- Permission errors → Ensure running as user 'aiceo'

## Integration

This automation stack integrates with:

- **Story 001:** Base OS (user setup)
- **Story 002:** Wayland + KWin (compositor)
- **Story 004:** VNC Server (remote automation)
- **Story 005:** Flatpak (application automation)

## References

- **Epic:** [epic-001-ai-ceo-os.md](../../../docs/technical/EE/epics/epic-001-ai-ceo-os.md)
- **Story:** [003-automation-toolchain.md](../../../docs/technical/EE/stories/003-automation-toolchain.md)
- **Context:** [003-automation-toolchain.context.xml](../../../docs/technical/EE/stories/003-automation-toolchain.context.xml)
