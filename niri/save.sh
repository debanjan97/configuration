#!/bin/bash
# Copy the live niri config into this repo and commit it.
# Usage: ./save.sh ["commit message"]
set -e

cd "$(dirname "$0")"
SRC="$HOME/.config/niri/config.kdl"

if [ ! -f "$SRC" ]; then
    echo "No niri config found at $SRC" >&2
    exit 1
fi

if command -v niri >/dev/null && ! niri validate -c "$SRC" >/dev/null 2>&1; then
    echo "The live config has errors (run: niri validate). Not saving it." >&2
    exit 1
fi

cp "$SRC" config.kdl
echo "✓ Copied $SRC to niri/config.kdl"

git add config.kdl
if git diff --cached --quiet -- config.kdl; then
    echo "✓ No changes to commit"
    exit 0
fi

git commit -q -m "${1:-chore(niri): sync config}" -- config.kdl
echo "✓ Committed: $(git log --oneline -1)"
echo "Not pushed. Run: git push"
