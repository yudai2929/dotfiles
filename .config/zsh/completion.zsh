# Completion Configuration

# Git completion
fpath=(~/.zsh $fpath)
zstyle ':completion:*:*:git:*' script ~/.zsh/git-completion.bash
autoload -Uz compinit && compinit

# Docker completion
fpath=(/Users/yudai/.docker/completions $fpath)
autoload -Uz compinit
compinit
