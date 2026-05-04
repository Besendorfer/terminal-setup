# Neovim Configuration

A fork of [`nvim-lua/kickstart.nvim`](https://github.com/nvim-lua/kickstart.nvim) (MIT — see `LICENSE.md`), with two small local additions:

1. **Enabled LSP servers** in `init.lua` — `rust_analyzer`, `ts_ls`, `taplo`, `jsonls`, `cssls`, plus `stylua` and `lua_ls`.  Mason auto-installs all of them.
2. **Custom plugins enabled** via `lua/custom/plugins/` — currently just one:
   - **lazygit** ([`kdheepak/lazygit.nvim`](https://github.com/kdheepak/lazygit.nvim)) bound to `<leader>gg` for an in-editor git UI.

Everything else is upstream kickstart.nvim — telescope, mason, blink.cmp, conform, treesitter, mini.nvim, tokyonight, todo-comments, which-key, gitsigns.

## Install

```sh
ln -s "$PWD" ~/.config/nvim
nvim
```

`lazy.nvim` will install all plugins on first run (`:Lazy` to view status).

## External requirements

- Neovim ≥ 0.10 ([install guide](https://github.com/neovim/neovim/blob/master/INSTALL.md))
- `git`, `make`, `unzip`, a C compiler (`gcc`)
- [`ripgrep`](https://github.com/BurntSushi/ripgrep), [`fd`](https://github.com/sharkdp/fd)
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli)
- A clipboard tool (built-in on macOS; `xclip`/`xsel`/`win32yank` on Linux/Windows)
- A [Nerd Font](https://www.nerdfonts.com/) — set `vim.g.have_nerd_font = true` in `init.lua` once you have one
- [`lazygit`](https://github.com/jesseduffield/lazygit) for the `<leader>gg` mapping

For per-platform install commands see the kickstart-style recipes in this repository's history or upstream kickstart's README.

## Customising further

Add new plugins to `lua/custom/plugins/` — each `.lua` file there is auto-required.  See the kickstart `lua/kickstart/plugins/` directory for opt-in examples (debug, lint, autopairs, neo-tree, indent_line, gitsigns) — uncomment the matching `require 'kickstart.plugins.X'` line in `init.lua` to enable any of them.

## Why fork instead of vendor a patch?

kickstart.nvim is explicitly designed to be forked and modified directly — see the upstream README's "Recommended Step".  Forking gives a working clone-and-go starting point; the modifications above are small enough to spot in `git log` against upstream `nvim-lua/kickstart.nvim`.
