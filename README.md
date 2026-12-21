# dotfiles

## Setup

### First run

```sh
cd "$HOME/dotfiles"
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise trust
MISE_CONFIG_DIR="$PWD/.config/mise" mise bootstrap --locked --prompt-vars
```

Bootstrap prompts for the Git author name and email and creates `~/.gitconfig.local` if it is missing. Edit that file to change your Git identity later.

### Reapply

Run from your home directory.

```sh
mise bootstrap --locked
```

## Update lockfile

```sh
mise lock --global --bump
```

## Formatting and linting

```sh
mise run fmt
mise run lint
mise run lint:workflows
```
