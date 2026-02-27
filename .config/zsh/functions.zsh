# Functions

# Google search
google() {
    if [ $(echo $1 | grep "^-[cfs]$") ]; then
        local opt=$1
        shift
    fi
    local url="https://google.co.jp/search?q=${*// /+}"
    local c="Google Chrome"
    local f="Firefox"
    local s="Safari"
    case $opt in
    -c) open $url -a $c ;;
    -f) open $url -a $f ;;
    -s) open $url -a $s ;;
    *) open $url ;;
    esac
}

# GitHub
github() {
    local url="https://github.com/"
    local c="Google Chrome"
    local f="Firefox"
    local s="Safari"
    case $opt in
    -c) open $url -a $c ;;
    -f) open $url -a $f ;;
    -s) open $url -a $s ;;
    *) open $url ;;
    esac
}

# Hoogle (Haskell search)
hoogle() {
    if [ $(echo $1 | grep "^-[cfs]$") ]; then
        local opt=$1
        shift
    fi
    local url="https://hoogle.haskell.org/?hoogle=${*// /+}"
    local c="Google Chrome"
    local f="Firefox"
    local s="Safari"
    case $opt in
    -c) open $url -a $c ;;
    -f) open $url -a $f ;;
    -s) open $url -a $s ;;
    *) open $url ;;
    esac
}
