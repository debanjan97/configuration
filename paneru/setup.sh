#!/bin/bash
# Install the Paneru config from this repo onto this Mac, and make Caps Lock the Mod key.
set -e

cd "$(dirname "$0")"
DEST_DIR="$HOME/.config/paneru"
DEST="$DEST_DIR/init.lua"
AGENT_LABEL="com.debanjan.capslock-mod"
AGENT="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"

if [ "$(uname)" != Darwin ]; then
    echo "Paneru is a macOS window manager; nothing to do here." >&2
    exit 1
fi

MISSING=0
echo "Checking programs the config uses..."
if command -v paneru >/dev/null 2>&1; then
    echo "  ✓ paneru"
else
    echo "  ✗ paneru is missing. Run: brew install paneru && paneru install && paneru start"
    MISSING=$((MISSING + 1))
fi
if [ -d /Applications/Ghostty.app ]; then
    echo "  ✓ Ghostty"
else
    echo "  - Ghostty is missing (optional): terminal on Mod+T"
fi
echo ""

echo "Setting up Paneru configuration..."
mkdir -p "$DEST_DIR"

# Keep the existing config, if it differs
if [ -f "$DEST" ] && ! cmp -s init.lua "$DEST"; then
    BACKUP="$DEST.backup-$(date +%Y%m%d-%H%M%S)"
    cp "$DEST" "$BACKUP"
    echo "✓ Backed up existing config to $BACKUP"
fi
cp init.lua "$DEST"
echo "✓ Copied init.lua to $DEST"

# Caps Lock -> Right Control at every login, which the config uses as Mod.
mkdir -p "$HOME/Library/LaunchAgents"
cp capslock-mod.plist "$AGENT"
launchctl bootout "gui/$(id -u)/$AGENT_LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT"
echo "✓ Installed login agent $AGENT_LABEL (Caps Lock is now Mod)"

echo ""
if [ "$MISSING" -gt 0 ]; then
    echo "Config installed, but paneru itself is missing (see above)."
    exit 2
fi
echo "Setup complete! Paneru reloads the config on its own."
echo "Mod+Q asks for permission to control System Events the first time."
