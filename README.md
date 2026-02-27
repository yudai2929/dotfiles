# dotfiles

Personal dotfiles managed with symbolic links.

## Setup

```bash
git clone <repository-url> ~/dotfiles
cd ~/dotfiles
./.bin/symlink.sh
```

## What it does

Creates symbolic links from `~/dotfiles` to your home directory:

- `~/.zshrc` → `~/dotfiles/.zshrc`
- `~/.config/wezterm/` → `~/dotfiles/.config/wezterm/`
- `~/.config/zsh/` → `~/dotfiles/.config/zsh/`
- `~/.config/starship.toml` → `~/dotfiles/.config/starship.toml`

Any changes to files in `~/dotfiles/` are immediately reflected.
