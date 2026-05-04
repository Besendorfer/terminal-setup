#!/usr/bin/env bash
#
# Bootstrap the terminal-setup configs onto this machine.
#
#   ./install.sh              interactive
#   ./install.sh -y           auto-confirm everything
#   ./install.sh --help       show options
#
# What it does, in order:
#   1. Backs up any existing real configs to <path>.bak.<timestamp>.
#   2. Symlinks wezterm / nvim / lazygit configs from this repo.
#   3. On macOS: optionally runs `brew bundle` to install dependencies.
#   4. Optionally installs the Catppuccin Mocha syntax theme for bat/delta.
#   5. Prints final instructions for the git delta-theme include.
#

set -euo pipefail

# ── Setup ─────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASSUME_YES=0
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

case "${1:-}" in
  -y|--yes) ASSUME_YES=1 ;;
  -h|--help)
    cat <<'EOF'
Bootstrap the terminal-setup configs onto this machine.

Usage:
  ./install.sh           interactive: prompt before each step
  ./install.sh -y        auto-confirm every prompt
  ./install.sh --help    show this message

What it does, in order:
  1. Backs up any existing real configs to <path>.bak.<timestamp>.
  2. Symlinks wezterm / nvim / lazygit configs from this repo.
  3. On macOS: optionally runs `brew bundle` to install dependencies.
  4. Optionally installs the Catppuccin Mocha syntax theme for bat/delta.
  5. Prints final instructions for the git delta-theme include.
EOF
    exit 0
    ;;
  "") ;;
  *)
    echo "unknown option: $1" >&2
    echo "try: $0 --help" >&2
    exit 2
    ;;
esac

# ── Helpers ───────────────────────────────────────────────────────
c_bold=$'\033[1m'; c_dim=$'\033[2m'; c_green=$'\033[32m'; c_yellow=$'\033[33m'; c_red=$'\033[31m'; c_reset=$'\033[0m'
say()  { printf "%s==>%s %s\n"   "$c_bold"   "$c_reset" "$*"; }
info() { printf "%s   %s%s\n"    "$c_dim"    "$*" "$c_reset"; }
ok()   { printf "%s   ✓%s %s\n"  "$c_green"  "$c_reset" "$*"; }
warn() { printf "%s   ⚠%s %s\n"  "$c_yellow" "$c_reset" "$*"; }
err()  { printf "%s   ✗%s %s\n"  "$c_red"    "$c_reset" "$*" >&2; }

confirm() {
  local prompt="$1"
  if [[ "$ASSUME_YES" == 1 ]]; then return 0; fi
  read -r -p "   ${prompt} [Y/n] " reply
  [[ -z "$reply" || "$reply" =~ ^[Yy] ]]
}

# Symlink $1 → $2.  If $2 already exists as a real file/dir, back it up.
# If $2 is already the right symlink, no-op.
link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    ok "$dst → $src (already linked)"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    local backup="${dst}.bak.${TIMESTAMP}"
    mv "$dst" "$backup"
    info "backed up existing $dst → $backup"
  fi
  ln -s "$src" "$dst"
  ok "$dst → $src"
}

# ── 1. Detect platform ────────────────────────────────────────────
case "$(uname -s)" in
  Darwin) OS=macos ;;
  Linux)  OS=linux ;;
  *) err "unsupported OS: $(uname -s)"; exit 1 ;;
esac
say "Detected OS: $OS"

# ── 2. Symlink configs ────────────────────────────────────────────
say "Symlinking configs from $SCRIPT_DIR"

link "$SCRIPT_DIR/wezterm" "$HOME/.config/wezterm"
link "$SCRIPT_DIR/nvim"    "$HOME/.config/nvim"

if [[ "$OS" == "macos" ]]; then
  LAZYGIT_DIR="$HOME/Library/Application Support/lazygit"
else
  LAZYGIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/lazygit"
fi
link "$SCRIPT_DIR/lazygit/config.yml" "$LAZYGIT_DIR/config.yml"

# ── 3. Install dependencies (macOS only) ──────────────────────────
if [[ "$OS" == "macos" ]]; then
  say "macOS dependencies"
  if ! command -v brew >/dev/null 2>&1; then
    warn "Homebrew not found.  Install from https://brew.sh, then re-run this script."
  elif confirm "Run \`brew bundle\` to install all dependencies from Brewfile?"; then
    brew bundle --file="$SCRIPT_DIR/Brewfile"
    ok "brew bundle complete"
  else
    info "skipped — install manually with: brew bundle --file=$SCRIPT_DIR/Brewfile"
  fi
else
  say "Linux dependencies"
  cat <<EOF
   Install these with your distro's package manager:

     wezterm neovim lazygit git-delta bat
     ripgrep fd-find tree-sitter-cli stylua
     gcc make unzip

   Plus a Nerd Font (e.g. JetBrainsMono Nerd Font and Symbols Nerd Font).
   See https://www.nerdfonts.com/font-downloads
EOF
fi

# ── 4. Catppuccin syntax theme for delta/bat ──────────────────────
say "Catppuccin Mocha syntax theme for bat/delta"
if ! command -v bat >/dev/null 2>&1; then
  warn "bat not installed — skipping theme install."
elif confirm "Install the Catppuccin Mocha syntax theme into bat's themes dir?"; then
  BAT_THEMES_DIR="$(bat --config-dir)/themes"
  mkdir -p "$BAT_THEMES_DIR"
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  if git clone --depth=1 https://github.com/catppuccin/bat.git "$TMP/cpp-bat" >/dev/null 2>&1; then
    cp "$TMP"/cpp-bat/themes/*.tmTheme "$BAT_THEMES_DIR/"
    bat cache --build >/dev/null
    ok "installed Catppuccin themes into $BAT_THEMES_DIR and rebuilt bat cache"
  else
    err "couldn't clone catppuccin/bat — install manually from https://github.com/catppuccin/bat"
  fi
else
  info "skipped"
fi

# ── 5. delta gitconfig include ────────────────────────────────────
say "Final step: enable the delta theme in git"
DELTA_CONFIG="$SCRIPT_DIR/git/delta-catppuccin-mocha.gitconfig"
cat <<EOF

   To wire up delta as your git pager with the matching Catppuccin theme,
   add this block to your ~/.gitconfig:

       [include]
           path = $DELTA_CONFIG

   (Or copy/paste the file's contents directly.)

EOF

# ── Done ──────────────────────────────────────────────────────────
say "All done."
cat <<EOF

   Open WezTerm and run \`nvim\` — lazy.nvim will install plugins on first launch.
   If icons look like tofu boxes, your Nerd Font isn't picked up by the OS yet
   (try logging out / back in, or set \`vim.g.have_nerd_font = false\` in nvim/init.lua).

EOF
