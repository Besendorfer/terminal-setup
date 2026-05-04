#!/usr/bin/env bash
#
# Remove the symlinks created by install.sh.  If a `.bak.<timestamp>` of the
# original config exists alongside, restore the most recent one.
#
#   ./uninstall.sh         interactive
#   ./uninstall.sh -y      auto-confirm
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSUME_YES=0

case "${1:-}" in
  -y|--yes) ASSUME_YES=1 ;;
  -h|--help)
    cat <<'EOF'
Remove the symlinks created by install.sh.  If a backup exists, restore the
most recent one.

Usage:
  ./uninstall.sh         interactive
  ./uninstall.sh -y      auto-confirm
EOF
    exit 0
    ;;
  "") ;;
  *)
    echo "unknown option: $1" >&2
    exit 2
    ;;
esac

c_bold=$'\033[1m'; c_dim=$'\033[2m'; c_green=$'\033[32m'; c_yellow=$'\033[33m'; c_reset=$'\033[0m'
say()  { printf "%s==>%s %s\n"  "$c_bold"   "$c_reset" "$*"; }
info() { printf "%s   %s%s\n"   "$c_dim"    "$*" "$c_reset"; }
ok()   { printf "%s   ✓%s %s\n" "$c_green"  "$c_reset" "$*"; }
warn() { printf "%s   ⚠%s %s\n" "$c_yellow" "$c_reset" "$*"; }

confirm() {
  local prompt="$1"
  if [[ "$ASSUME_YES" == 1 ]]; then return 0; fi
  read -r -p "   ${prompt} [Y/n] " reply
  [[ -z "$reply" || "$reply" =~ ^[Yy] ]]
}

unlink_target() {
  local src="$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    rm "$dst"
    ok "removed symlink $dst"
    # Find the most recent backup and offer to restore.
    local latest_backup
    latest_backup="$(ls -1d "${dst}".bak.* 2>/dev/null | sort -r | head -n1 || true)"
    if [[ -n "$latest_backup" ]]; then
      if confirm "restore backup $latest_backup → $dst?"; then
        mv "$latest_backup" "$dst"
        ok "restored $dst"
      else
        info "left backup at $latest_backup"
      fi
    fi
  elif [[ -L "$dst" ]]; then
    warn "$dst is a symlink, but not to this repo — leaving alone"
  elif [[ -e "$dst" ]]; then
    warn "$dst exists but isn't a symlink we created — leaving alone"
  else
    info "$dst not present"
  fi
}

case "$(uname -s)" in
  Darwin) LAZYGIT="$HOME/Library/Application Support/lazygit/config.yml" ;;
  *)      LAZYGIT="${XDG_CONFIG_HOME:-$HOME/.config}/lazygit/config.yml" ;;
esac

say "Removing symlinks"
unlink_target "$SCRIPT_DIR/wezterm"           "$HOME/.config/wezterm"
unlink_target "$SCRIPT_DIR/nvim"              "$HOME/.config/nvim"
unlink_target "$SCRIPT_DIR/lazygit/config.yml" "$LAZYGIT"

say "Done."
info "Note: this script does NOT uninstall Homebrew packages or the Catppuccin bat theme."
