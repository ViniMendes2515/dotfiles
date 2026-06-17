#!/bin/bash

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}${BOLD}[•]${RESET} $*"; }
success() { echo -e "${GREEN}${BOLD}[✓]${RESET} $*"; }
warn()    { echo -e "${YELLOW}${BOLD}[!]${RESET} $*"; }
error()   { echo -e "${RED}${BOLD}[✗]${RESET} $*" >&2; }
section() { echo -e "\n${BOLD}${CYAN}══ $* ══${RESET}\n"; }

# ── Paths ─────────────────────────────────────────────────────────────────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$DOTFILES_DIR/config"
CONFIG_DEST="$HOME/.config"
SCRIPTS_SRC="$DOTFILES_DIR/scripts"
SCRIPTS_DEST="$HOME/.local/bin"
WALLPAPERS_SRC="$DOTFILES_DIR/wallpapers"
WALLPAPERS_DEST="$HOME/Wallpapers"

# ── AUR Helper Detection / Bootstrap ─────────────────────────────────────────
detect_aur_helper() {
    if command -v paru &>/dev/null; then
        AUR_HELPER="paru"
    elif command -v yay &>/dev/null; then
        AUR_HELPER="yay"
    else
        warn "No AUR helper found. Installing paru..."
        sudo pacman -S --needed base-devel git
        local tmp
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/paru.git "$tmp/paru"
        (cd "$tmp/paru" && makepkg -si --noconfirm)
        rm -rf "$tmp"
        AUR_HELPER="paru"
        success "paru installed."
    fi
    info "Using AUR helper: ${BOLD}$AUR_HELPER${RESET}"
}

# ── Packages ──────────────────────────────────────────────────────────────────
CORE_PACKAGES=(
    hyprland hyprlock hypridle swww waybar wofi swaync
    kitty starship python-pywal16 nwg-look ttf-nerd-fonts-symbols
    qogir-icon-theme materia-gtk-theme wlogout zsh bottom
    swayosd-git hyprpicker hyprshot pyprland fd eza
)

install_packages() {
    section "Installing Packages"

    info "Installing core packages..."
    "$AUR_HELPER" -S --needed "${CORE_PACKAGES[@]}"
    success "Core packages installed."

    read -rp "$(echo -e "${CYAN}[?]${RESET} Install Bluetooth support? (y/N): ")" bt
    if [[ "${bt,,}" == "y" ]]; then
        info "Installing bluetooth..."
        "$AUR_HELPER" -S --needed blueman bluez
        sudo systemctl enable --now bluetooth
        success "Bluetooth configured."
    fi

    read -rp "$(echo -e "${CYAN}[?]${RESET} Configure audio (pipewire)? (y/N): ")" audio
    if [[ "${audio,,}" == "y" ]]; then
        info "Installing pipewire..."
        "$AUR_HELPER" -S --needed pipewire pipewire-pulse pipewire-alsa pipewire-jack pavucontrol
        success "Audio configured."
    fi
}

# ── Backup ────────────────────────────────────────────────────────────────────
backup_existing() {
    section "Backup"
    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)

    if [ -d "$CONFIG_DEST" ]; then
        local backup="$HOME/.config.bak.$timestamp"
        info "Backing up ~/.config → $backup"
        cp -a "$CONFIG_DEST" "$backup"
        success "Backup created at $backup"
    fi

    if [ -f "$HOME/.zshrc" ]; then
        cp "$HOME/.zshrc" "$HOME/.zshrc.bak.$timestamp"
        success "Backed up .zshrc → ~/.zshrc.bak.$timestamp"
    fi
}

# ── Copy Configs ──────────────────────────────────────────────────────────────
copy_configs() {
    section "Applying Configs"
    mkdir -p "$CONFIG_DEST"

    for dir in "$CONFIG_SRC"/*/; do
        local name
        name="$(basename "$dir")"
        info "  ~/.config/$name"
        cp -a "$dir" "$CONFIG_DEST/$name"
    done

    if [ -f "$CONFIG_SRC/starship.toml" ]; then
        cp "$CONFIG_SRC/starship.toml" "$CONFIG_DEST/starship.toml"
        info "  ~/.config/starship.toml"
    fi

    # Fix any residual hardcoded paths left from the original author's machine
    info "Patching hardcoded paths to match current user..."
    grep -rl "/home/vini" "$CONFIG_DEST" 2>/dev/null \
        | xargs -r sed -i "s|/home/vini|$HOME|g"
    success "Configs applied."
}

# ── Copy Scripts ──────────────────────────────────────────────────────────────
copy_scripts() {
    section "Installing Scripts"
    mkdir -p "$SCRIPTS_DEST"

    local count=0
    for script in "$SCRIPTS_SRC"/*; do
        [ -f "$script" ] || continue
        local name
        name="$(basename "$script")"
        cp "$script" "$SCRIPTS_DEST/$name"
        chmod +x "$SCRIPTS_DEST/$name"
        info "  ~/.local/bin/$name"
        (( count++ )) || true
    done

    success "$count scripts installed to ~/.local/bin/"
}

# ── Shell Config ──────────────────────────────────────────────────────────────
copy_zshrc() {
    section "Shell Config"
    cp "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
    success ".zshrc installed."
}

# ── Wallpapers ────────────────────────────────────────────────────────────────
copy_wallpapers() {
    section "Wallpapers"
    mkdir -p "$WALLPAPERS_DEST"
    cp -a "$WALLPAPERS_SRC/." "$WALLPAPERS_DEST/"
    success "Wallpapers copied to ~/Wallpapers/"
}

# ── Pywal Initial Theme ───────────────────────────────────────────────────────
apply_pywal() {
    section "Initial Color Scheme"

    local wallpaper
    wallpaper=$(find "$WALLPAPERS_DEST" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.jpeg" \) | head -1)

    if [ -z "$wallpaper" ]; then
        warn "No wallpaper found in ~/Wallpapers/, skipping pywal."
        return
    fi

    if ! command -v wal &>/dev/null; then
        warn "'wal' not found, skipping pywal theme."
        return
    fi

    info "Applying pywal theme with: $(basename "$wallpaper")"
    wal -i "$wallpaper" -n
    success "Color scheme applied."
}

# ── GTK Themes ────────────────────────────────────────────────────────────────
apply_gtk() {
    section "GTK Themes"

    if [ -f "$DOTFILES_DIR/gtk/gtk-3.0-settings.ini" ]; then
        mkdir -p "$CONFIG_DEST/gtk-3.0"
        cp "$DOTFILES_DIR/gtk/gtk-3.0-settings.ini" "$CONFIG_DEST/gtk-3.0/settings.ini"
        success "GTK 3 settings applied."
    fi

    if [ -f "$DOTFILES_DIR/gtk/gtkrc-2.0" ]; then
        cp "$DOTFILES_DIR/gtk/gtkrc-2.0" "$HOME/.gtkrc-2.0"
        success "GTK 2 settings applied."
    fi

    info "Icon: Qogir | GTK: Materia | Cursor: Bibata-Modern-Classic"
    info "Run 'nwg-look' to apply/adjust themes graphically."
}

# ── Finish ────────────────────────────────────────────────────────────────────
finish() {
    section "All Done!"
    success "Dotfiles installed successfully."
    echo ""
    echo -e "  ${BOLD}Next steps:${RESET}"
    echo -e "  1. Log out and back in, or run: ${CYAN}hyprctl reload${RESET}"
    echo -e "  2. Open wofi wallpaper picker to set your wallpaper"
    echo -e "  3. Edit ${CYAN}~/.config/hypr/hyprland.conf${RESET} for your monitor setup"
    echo -e "  4. Run ${CYAN}nwg-look${RESET} to apply GTK themes"
    echo ""
}

# ── Entry Point ───────────────────────────────────────────────────────────────
main() {
    section "Dotfiles Installer"
    echo -e "  ${BOLD}github.com/<your-username>/dotfiles${RESET}"
    echo ""

    detect_aur_helper
    install_packages
    backup_existing
    copy_configs
    copy_scripts
    copy_zshrc
    copy_wallpapers
    apply_pywal
    apply_gtk
    finish
}

main
