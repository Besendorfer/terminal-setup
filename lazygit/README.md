# lazygit Configuration

Minimal lazygit config:

- **Pager**: `delta --paging=never` for unified diffs that match the rest of this setup.
- **Theme**: Catppuccin Mocha — borders, selections, cherry-picked commits, author colors.

## Install

macOS:
```sh
mkdir -p ~/Library/Application\ Support/lazygit
ln -s "$PWD/config.yml" ~/Library/Application\ Support/lazygit/config.yml
```

Linux:
```sh
mkdir -p ~/.config/lazygit
ln -s "$PWD/config.yml" ~/.config/lazygit/config.yml
```

## Requirements

- [lazygit](https://github.com/jesseduffield/lazygit)
- [delta](https://github.com/dandavison/delta) (also wired up in `git/delta-catppuccin-mocha.gitconfig`)
