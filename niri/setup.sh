#!/bin/bash
# Install the niri config from this repo onto this machine.
set -e

cd "$(dirname "$0")"
DEST_DIR="$HOME/.config/niri"
DEST="$DEST_DIR/config.kdl"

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
echo "Setup complete! niri reloads the config on its own."
echo "The keybindings expect: ghostty, fuzzel, and DankMaterialShell (dms)."
