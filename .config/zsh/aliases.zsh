# Aliases

# ls
alias ll='ls -lGF'
alias ls='ls -GF'

# Git
alias g='git'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push origin'
alias gpl='git pull origin'

# Docker
alias dkc='docker-compose'

# Python
alias python='python3'
alias py='python3'
alias pip='pip3'

# Terraform
alias tf='terraform'

# Editor
alias cu='cursor'

# Directory navigation
alias ..='cd ..'
alias ...='cd ../..'

# Go module init
alias goinit='go mod init github.com/yudai2929/$(basename $(pwd)) && touch main.go'
