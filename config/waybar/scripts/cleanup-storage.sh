#!/bin/bash

# Storage cleanup script for Arch Linux
set -e

LOCK="/tmp/waybar-cleanup.lock"
STATE_FILE="/tmp/waybar-cleanup-last"

ICON="${WAYBAR_CLEAN_ICON:-edit-clear-all}"
CLEAN_ICON="${WAYBAR_CLEAN_ICON:-/home/vini/.config/waybar/assets/mariodetetive.png}"
STOP_ICON="${WAYBAR_CLEAN_STOP_ICON:-/home/vini/.config/waybar/assets/marioStop2.png}"
SUCCESS_ICON="${WAYBAR_CLEAN_SUCCESS_ICON:-/home/vini/.config/waybar/assets/MarioOk2.png}"

[ ! -f "$SUCCESS_ICON" ] && SUCCESS_ICON="$ICON"
[ ! -f "$STOP_ICON" ] && STOP_ICON="$CLEAN_ICON"

BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
RESET='\033[0m'

log_info() { echo -e "${BOLD}${GREEN}[INFO]${RESET} $1"; }
log_warn() { echo -e "${BOLD}${YELLOW}[WARN]${RESET} $1"; }
log_error() { echo -e "${BOLD}${RED}[ERROR]${RESET} $1"; }

notify_msg() {
  local urgency="$1"
  local title="$2"
  local body="$3"
  local icon="${4:-$CLEAN_ICON}"
  notify-send -u "$urgency" "$title" "$body" -i "$icon"
}

get_bytes() {
  du -sb "$1" 2>/dev/null | awk '{print $1}' || echo "0"
}

to_human() {
  numfmt --to=iec-i --suffix=B "$1" 2>/dev/null || echo "${1}B"
}

get_size() {
  du -sh "$1" 2>/dev/null | awk '{print $1}' || echo "0B"
}

safe_remove_dir() {
  local dir="$1"

  # Never remove user config/data roots or app state directories.
  case "$dir" in
    "$HOME"|"$HOME/"|"$HOME/.config"|"$HOME/.config/"|"$HOME/.local/share"|"$HOME/.local/share/")
      log_warn "  Blocked unsafe path: $dir"
      return 1
      ;;
  esac

  if [ -d "$dir" ]; then
    local size
    size=$(get_size "$dir")
    log_info "  Removing $dir ($size)"
    rm -rf "$dir"
  fi
}

cleanup_trash() {
  if [ -d ~/.local/share/Trash ]; then
    before=$(get_size ~/.local/share/Trash)
    log_info "Cleaning Trash..."
    rm -rf ~/.local/share/Trash/*
    log_info "Freed: $before"
  fi
}

cleanup_paru() {
  if command -v paru &> /dev/null; then
    log_info "Cleaning paru cache..."
    before=$(get_size ~/.cache/paru)
    paru -Sc --noconfirm > /dev/null 2>&1 || true
    after=$(get_size ~/.cache/paru)
    log_info "Cleaned paru cache (was $before)"
  else
    log_warn "paru not found, skipping"
  fi
}

cleanup_build_caches() {
  log_info "Cleaning build caches..."
  for dir in ~/.cache/pnpm ~/.cache/pip ~/.cache/go-build ~/.cache/node-gyp ~/.cache/typescript; do
    safe_remove_dir "$dir"
  done
}

cleanup_browser_caches() {
  log_info "Cleaning browser/app caches..."
  for dir in ~/.cache/spotify ~/.cache/electron ~/.cache/electron-builder; do
    safe_remove_dir "$dir"
  done
}

cleanup_custom() {
  log_info "Cleaning custom cache/temp directories..."
  for dir in ~/.cache/discord ~/.cache/zen ~/.cache/teams-for-linux ~/.cache/Code; do
    safe_remove_dir "$dir"
  done
}

summary() {
  echo -e "\n${BOLD}=== Cleanup Summary ===${RESET}"
  echo "Current /home usage: $(get_size ~/.)"
  echo ""
}

main() {
  if [ -f "$LOCK" ]; then
    notify_msg normal "Calma irmão" "A limpeza já está rodando..." "$STOP_ICON"
    exit 0
  fi

  touch "$LOCK"
  trap 'rm -f "$LOCK"' EXIT

  before_bytes=$(get_bytes "$HOME")

  log_info "Storage Cleanup Script"
  log_warn "Running cache-focused cleanup (safe mode)."
  notify_msg low "Limpando" "Executando limpeza completa..." "$CLEAN_ICON"

  cleanup_trash
  cleanup_paru
  cleanup_build_caches
  cleanup_browser_caches
  cleanup_custom

  after_bytes=$(get_bytes "$HOME")
  freed_bytes=$((before_bytes - after_bytes))
  if [ "$freed_bytes" -lt 0 ]; then
    freed_bytes=0
  fi
  freed_human=$(to_human "$freed_bytes")
  echo "$freed_human" > "$STATE_FILE"

  summary
  notify_msg normal "Limpeza concluída" "Liberado: $freed_human" "$SUCCESS_ICON"
  pkill -SIGRTMIN+9 waybar || true
  log_info "Done"
}

main
