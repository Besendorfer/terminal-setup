# terminal-setup

Personal terminal setup — WezTerm, Neovim (kickstart.nvim), and lazygit, themed with Catppuccin Mocha.

```
┌────────────────────────────────────────────────────────────────┐
│  WezTerm  · tmux-style leader, project workspaces              │
│  Neovim   · kickstart.nvim + lazygit integration               │
│  lazygit  · matching Catppuccin theme, delta as pager          │
│  delta    · git pager with matching Catppuccin theme           │
└────────────────────────────────────────────────────────────────┘
```

## Quickstart

```sh
git clone https://github.com/Besendorfer/terminal-setup.git
cd terminal-setup
./install.sh
```

That's it.  The installer will:

1. Symlink `wezterm/`, `nvim/`, and `lazygit/config.yml` into your home directory (backing up any existing real configs to `.bak.<timestamp>`).
2. On macOS, offer to run `brew bundle` to install every dependency (WezTerm, neovim, lazygit, delta, ripgrep, fd, tree-sitter, stylua, JetBrains Mono, Symbols Nerd Font).
3. Offer to install the Catppuccin Mocha syntax theme into `bat`'s themes dir (so delta colours look right).
4. Print one final manual step: how to wire the delta theme into your `~/.gitconfig`.

Run `./install.sh -y` to skip every prompt, or `./install.sh --help` for options.

When you're done with it: `./uninstall.sh` removes the symlinks and offers to restore the latest backup.

## What gets installed where

| Source in repo                            | Symlinked to                                            |
|-------------------------------------------|---------------------------------------------------------|
| `wezterm/`                                | `~/.config/wezterm`                                     |
| `nvim/`                                   | `~/.config/nvim`                                        |
| `lazygit/config.yml`                      | macOS: `~/Library/Application Support/lazygit/config.yml` |
|                                           | Linux: `~/.config/lazygit/config.yml`                   |
| `git/delta-catppuccin-mocha.gitconfig`    | manually included from `~/.gitconfig` (script prints how) |

The installer never touches your `~/.gitconfig` — it just prints the include line for you to paste.

## Layout

```
terminal-setup/
├── install.sh              one-command bootstrap
├── uninstall.sh            symmetric — removes symlinks, restores latest backup
├── Brewfile                macOS dependencies (used by install.sh)
├── wezterm/                WezTerm config (modular Lua)
├── nvim/                   Neovim config (forked kickstart.nvim)
├── lazygit/                lazygit theme + delta pager
└── git/                    git-delta Catppuccin theme snippet
```

Each subdirectory has its own README with details and keybindings.

## Manual install (skip the script)

If you'd rather do it by hand:

```sh
ln -s "$PWD/wezterm" ~/.config/wezterm
ln -s "$PWD/nvim"    ~/.config/nvim

# macOS:
mkdir -p ~/Library/Application\ Support/lazygit
ln -s "$PWD/lazygit/config.yml" ~/Library/Application\ Support/lazygit/config.yml

# Linux:
mkdir -p ~/.config/lazygit
ln -s "$PWD/lazygit/config.yml" ~/.config/lazygit/config.yml
```

Then install dependencies with `brew bundle` (macOS) or your distro's package manager:

> wezterm, neovim, lazygit, git-delta, bat, ripgrep, fd, tree-sitter, stylua, gcc, make, unzip, plus a Nerd Font.

Optional: append `git/delta-catppuccin-mocha.gitconfig` to `~/.gitconfig`, or include it:

```ini
[include]
    path = /absolute/path/to/git/delta-catppuccin-mocha.gitconfig
```

For the Catppuccin syntax theme used by delta, see [`catppuccin/bat`](https://github.com/catppuccin/bat) (clone, copy `themes/*.tmTheme` into `$(bat --config-dir)/themes/`, run `bat cache --build`).

## Troubleshooting

- **Icons render as `□` boxes.**  Your Nerd Font isn't picked up by the OS yet.  Log out / back in, or set `vim.g.have_nerd_font = false` in `nvim/init.lua` to disable icon use.
- **`delta` colours look off.**  Install the Catppuccin syntax theme — the installer offers to do this, or see [`catppuccin/bat`](https://github.com/catppuccin/bat).
- **`brew bundle` fails on a font cask.**  Make sure your Homebrew is up to date (`brew update`).  Fonts now live directly in `homebrew/cask`; no extra tap is required.
- **Mason wants to install `rust_analyzer`.**  That requires a Rust toolchain (`brew install rustup-init && rustup-init`).  If you don't write Rust, remove `rust_analyzer` from the `servers` table in `nvim/init.lua`.
- **WezTerm complains it can't find `JetBrains Mono`.**  Run `brew bundle` (which installs `font-jetbrains-mono`), or install the font manually from JetBrains.

## Credits

- WezTerm config based on [`mpurdon/wezterm-config`](https://github.com/mpurdon/wezterm-config) (MIT), with local modifications to colors, events, tabs, and project workspaces.
- Neovim config forked from [`nvim-lua/kickstart.nvim`](https://github.com/nvim-lua/kickstart.nvim) (MIT), with custom LSP server list and a lazygit integration plugin.
- Catppuccin color palette: [catppuccin/catppuccin](https://github.com/catppuccin/catppuccin).

## License

[MIT](LICENSE).
