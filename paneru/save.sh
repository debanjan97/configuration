#!/bin/bash
# Copy the live Paneru config (and the Caps Lock login agent) into this repo and commit it.
# Usage: ./save.sh ["commit message"]
set -e

cd "$(dirname "$0")"
SRC="$HOME/.config/paneru/init.lua"
AGENT="$HOME/Library/LaunchAgents/com.debanjan.capslock-mod.plist"

if [ ! -f "$SRC" ]; then
    echo "No Paneru config found at $SRC" >&2
    exit 1
fi

cp "$SRC" init.lua
echo "✓ Copied $SRC to paneru/init.lua"

if [ -f "$AGENT" ]; then
    cp "$AGENT" capslock-mod.plist
    echo "✓ Copied $AGENT to paneru/capslock-mod.plist"
fi

git add init.lua capslock-mod.plist
if git diff --cached --quiet -- init.lua capslock-mod.plist; then
    echo "✓ No changes to commit"
    exit 0
fi

git commit -q -m "${1:-chore(paneru): sync config}" -- init.lua capslock-mod.plist
echo "✓ Committed: $(git log --oneline -1)"
echo "Not pushed. Run: git push"
