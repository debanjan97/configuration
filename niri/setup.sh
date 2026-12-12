#!/bin/bash
# Install the niri config from this repo onto this machine.
set -e

cd "$(dirname "$0")"
DEST_DIR="$HOME/.config/niri"
DEST="$DEST_DIR/config.kdl"

MIN_NIRI="25.11"
MISSING_REQUIRED=0
MISSING_OPTIONAL=0

# check <command> <required|optional> <what it is for>
check() {
    if command -v "$1" >/dev/null 2>&1; then
        echo "  ✓ $1"
    elif [ "$2" = required ]; then
        echo "  ✗ $1 is missing: $3"
        MISSING_REQUIRED=$((MISSING_REQUIRED + 1))
    else
        echo "  - $1 is missing (optional): $3"
        MISSING_OPTIONAL=$((MISSING_OPTIONAL + 1))
    fi
}

echo "Checking programs the config uses..."
check niri required "the window manager itself (version $MIN_NIRI or newer)"
check dms required "DankMaterialShell: bar, launcher, notifications, lock screen"
check ghostty required "terminal on Mod+T"
check fuzzel optional "fallback launcher on Mod+D"
check xwayland-satellite optional "needed to run X11 apps"
check wpctl optional "volume keys (part of WirePlumber/PipeWire)"
check playerctl optional "media play/pause/next keys"
check brightnessctl optional "brightness keys"

# The config needs a recent niri (include, mod-key, newer actions).
if command -v niri >/dev/null 2>&1; then
    NIRI_VERSION="$(niri --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)"
    if [ -z "$NIRI_VERSION" ]; then
        echo "  - could not read the niri version; the config needs $MIN_NIRI or newer"
    elif [ "$(printf '%s\n%s\n' "$MIN_NIRI" "$NIRI_VERSION" | sort -V | head -1)" != "$MIN_NIRI" ]; then
        echo "  ✗ niri $NIRI_VERSION is too old: the config needs $MIN_NIRI or newer"
        MISSING_REQUIRED=$((MISSING_REQUIRED + 1))
    fi
fi

# DMS is started by a systemd user service hooked to niri, not by the config.
if command -v dms >/dev/null 2>&1 && command -v systemctl >/dev/null 2>&1; then
    if systemctl --user show niri.service -p Wants 2>/dev/null | grep -q 'dms\.service'; then
        echo "  ✓ dms starts with niri"
    else
        echo "  ✗ dms is not set to start with niri. Run: systemctl --user add-wants niri.service dms"
        MISSING_REQUIRED=$((MISSING_REQUIRED + 1))
    fi
fi
echo ""

echo "Setting up niri configuration..."
mkdir -p "$DEST_DIR/dms"

# Keep the existing config, if it differs
if [ -f "$DEST" ] && ! cmp -s config.kdl "$DEST"; then
    BACKUP="$DEST.backup-$(date +%Y%m%d-%H%M%S)"
    cp "$DEST" "$BACKUP"
    echo "✓ Backed up existing config to $BACKUP"
fi

cp config.kdl "$DEST"
echo "✓ Copied config.kdl to $DEST"

# The config includes dms/outputs.kdl, which DankMaterialShell generates per
# machine. Create an empty one so niri loads before DMS has written it.
if [ ! -f "$DEST_DIR/dms/outputs.kdl" ]; then
    touch "$DEST_DIR/dms/outputs.kdl"
    echo "✓ Created empty dms/outputs.kdl"
fi

if command -v niri >/dev/null; then
    if niri validate -c "$DEST" >/dev/null 2>&1; then
        echo "✓ Config is valid"
    else
        echo "✗ niri reports errors in the config. Run: niri validate" >&2
        exit 1
    fi
fi

echo ""
if [ "$MISSING_REQUIRED" -gt 0 ]; then
    echo "Config installed, but $MISSING_REQUIRED required item(s) above (marked ✗) need fixing before the session works properly."
    exit 2
fi
echo "Setup complete! niri reloads the config on its own."
if [ "$MISSING_OPTIONAL" -gt 0 ]; then
    echo "$MISSING_OPTIONAL optional program(s) are missing; the shortcuts that use them will do nothing."
fi
