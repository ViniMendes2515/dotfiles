#!/bin/bash

# Pulls current ~/.config state back into the dotfiles repo.
# Run this on your main machine before pushing to git.

set -euo pipefail

CYAN='\033[0;36m'; BOLD='\033[1m'; GREEN='\033[0;32m'; RESET='\033[0m'
info()    { echo -e "${CYAN}${BOLD}[•]${RESET} $*"; }
success() { echo -e "${GREEN}${BOLD}[✓]${RESET} $*"; }

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DEST="$DOTFILES_DIR/config"

# Directories to sync from ~/.config
CONFIG_DIRS=(hypr waybar wofi swaync kitty bottom wal)

for dir in "${CONFIG_DIRS[@]}"; do
    src="$HOME/.config/$dir"
    dst="$CONFIG_DEST/$dir"
    if [ -d "$src" ]; then
        info "Syncing ~/.config/$dir"
        rm -rf "$dst"
        cp -a "$src" "$dst"
    fi
done

# starship.toml
if [ -f "$HOME/.config/starship.toml" ]; then
    info "Syncing starship.toml"
    cp "$HOME/.config/starship.toml" "$CONFIG_DEST/starship.toml"
fi

# .zshrc
if [ -f "$HOME/.zshrc" ]; then
    info "Syncing .zshrc"
    cp "$HOME/.zshrc" "$DOTFILES_DIR/.zshrc"
fi

# scripts from ~/.local/bin (only repo-owned ones, not system tools)
SCRIPT_NAMES=(wallpaper.sh wofi-wallpaper wofi-waybar)
mkdir -p "$DOTFILES_DIR/scripts"
for s in "${SCRIPT_NAMES[@]}"; do
    src="$HOME/.local/bin/$s"
    if [ -f "$src" ]; then
        info "Syncing script: $s"
        cp "$src" "$DOTFILES_DIR/scripts/$s"
    fi
done

success "Sync done. Review with 'git diff' and commit."
