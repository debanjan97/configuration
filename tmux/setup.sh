#!/bin/bash
set -e

echo "Setting up tmux configuration..."

# Copy config file
cp .tmux.conf ~/.tmux.conf
echo "✓ Copied .tmux.conf to ~/.tmux.conf"

# Install TPM (Tmux Plugin Manager) if not present
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
    echo "Installing TPM..."
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
    echo "✓ TPM installed"
else
    echo "✓ TPM already installed"
fi

# Install Catppuccin theme if not present
CATPPUCCIN_DIR="$HOME/.config/tmux/plugins/catppuccin/tmux"
if [ ! -d "$CATPPUCCIN_DIR" ]; then
    echo "Installing Catppuccin theme..."
    mkdir -p "$HOME/.config/tmux/plugins/catppuccin"
    git clone https://github.com/catppuccin/tmux.git "$CATPPUCCIN_DIR"
    echo "✓ Catppuccin theme installed"
else
    echo "✓ Catppuccin theme already installed"
fi

# Install TPM plugins
# install_plugins needs a tmux server that has sourced ~/.tmux.conf
# (that's what sets TMUX_PLUGIN_MANAGER_PATH), so make sure one has.
echo "Installing TPM plugins..."
TEMP_SESSION=""
if ! tmux has-session 2>/dev/null; then
    TEMP_SESSION="tpm-setup-$$"
    tmux new-session -d -s "$TEMP_SESSION"
fi
tmux source-file ~/.tmux.conf
"$TPM_DIR/bin/install_plugins"
if [ -n "$TEMP_SESSION" ]; then
    tmux kill-session -t "$TEMP_SESSION"
fi
echo "✓ TPM plugins installed"

echo ""
echo "Setup complete! Restart tmux or run: tmux source ~/.tmux.conf"
