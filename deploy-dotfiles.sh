#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Get the directory where this script is located
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$HOME"

echo "🚀 Starting dotfiles deployment from $DOTFILES_DIR..."

# Ensure GNU Stow is installed
if ! command -v stow &> /dev/null; then
    echo "❌ Error: GNU Stow is not installed. Install it via pacman/yay first."
    exit 1
fi

# Ensure ~/.config exists before running stow
mkdir -p "$TARGET_DIR/.config"

cd "$DOTFILES_DIR"

# Get all top-level directories except .git
configs=($(find . -maxdepth 1 -type d ! -name '.' ! -name '.git' -exec basename {} \;))

echo "📦 Found configurations: ${configs[*]}"

# Safe cleanup of conflicts to prevent Stow from breaking
for config in "${configs[@]}"; do
    # If the app folder structure uses .config/appName
    if [ -d "$DOTFILES_DIR/$config/.config/$config" ]; then
        CONF_PATH="$TARGET_DIR/.config/$config"
        
        # If it exists and is a real directory/file (not a symlink)
        if [ -e "$CONF_PATH" ] && [ ! -L "$CONF_PATH" ]; then
            echo "⚠️  Found existing config at $CONF_PATH. Backing it up..."
            mv "$CONF_PATH" "${CONF_PATH}.bak_$(date +%F_%H%M%S)"
        fi
    fi
done

echo "🔗 Linking configurations via GNU Stow..."
# Stow all directories targeting the home directory
stow -v -R -t "$TARGET_DIR" */

echo "✅ All configurations successfully deployed!"

