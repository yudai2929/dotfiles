# PATH Configuration

# Homebrew
export PATH="/opt/homebrew/bin:$PATH"

# pyenv
export PATH="$PYENV_ROOT/shims:$PATH"

# Android SDK
export PATH="$PATH:$ANDROID_HOME/tools"
export PATH="$PATH:$ANDROID_HOME/tools/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

# PHP
export PATH="/opt/homebrew/opt/php@8.1/bin:$PATH"
export PATH="/opt/homebrew/opt/php@8.1/sbin:$PATH"

# Cargo (Rust)
export PATH="$HOME/.cargo/bin:$PATH"

# Wasmtime
export PATH="$WASMTIME_HOME/bin:$PATH"
export PATH="$HOME/.wasmtime:$PATH"

# Go (commented out, using goenv instead)
# export PATH="$PATH:$HOME/go/bin"

# Binutils
export PATH="/opt/homebrew/opt/binutils/bin:$PATH"

# LLVM (use symlink instead of version-specific path)
export PATH="/opt/homebrew/opt/llvm/bin:$PATH"

# Protobuf (use symlink instead of version-specific path)
export PATH="/opt/homebrew/opt/protobuf/bin:$PATH"

# ghcup (Haskell)
export PATH="$HOME/.ghcup/bin:$PATH"

# Go workspace (set after goenv init in .zshrc)
export PATH="$PATH:$GOPATH/bin"

# Rancher Desktop
export PATH="$HOME/.rd/bin:$PATH"
export PATH="/Applications/Rancher Desktop.app/Contents/Resources/resources/darwin/lima/bin:$PATH"

# Local bin
export PATH="$HOME/.local/bin:$PATH"

# XDG Config home
export XDG_CONFIG_HOME="$HOME/.config"

# Git Config Global
export GIT_CONFIG_GLOBAL="$HOME/.config/git/.gitconfig"
