# Kiro CLI pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh"

# Load zsh configuration files
ZSHCONFIG="${HOME}/.config/zsh"

# Load environment variables
source "${ZSHCONFIG}/env.zsh"

# Load PATH configuration
source "${ZSHCONFIG}/path.zsh"

# Load prompt configuration
source "${ZSHCONFIG}/prompt.zsh"

# Load completion configuration
source "${ZSHCONFIG}/completion.zsh"

# Load aliases
source "${ZSHCONFIG}/aliases.zsh"

# Load functions
source "${ZSHCONFIG}/functions.zsh"

# Initialize version managers and tools
# pyenv
eval "$(pyenv init -)"

# goenv
eval "$(goenv init -)"
unset GOROOT

# NVM
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# GVM (Go Version Manager)
[[ -s "$HOME/.gvm/scripts/gvm" ]] && source "$HOME/.gvm/scripts/gvm"

# ghcup (Haskell)
[ -f "$HOME/.ghcup/env" ] && source "$HOME/.ghcup/env"

# Rye
source "$HOME/.rye/env"

# Wasmer
[ -s "$WASMER_DIR/wasmer.sh" ] && source "$WASMER_DIR/wasmer.sh"

# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.post.zsh" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.post.zsh"

# Starship prompt
eval "$(starship init zsh)"