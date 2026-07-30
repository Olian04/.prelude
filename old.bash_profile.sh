export LANG=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8

# Get the aliases and functions
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

eval "$(/opt/homebrew/bin/brew shellenv)"
. "$HOME/.cargo/env"

# opam configuration
test -r /Users/oliver/.opam/opam-init/init.sh && . /Users/oliver/.opam/opam-init/init.sh > /dev/null 2> /$

brew_etc="$(brew --prefix)/etc" && [[ -r "${brew_etc}/profile.d/bash_completion.sh" ]] && . "${brew_etc}/$
source <(kubectl completion bash)
complete -o default -F __start_kubectl k

# Added by OrbStack: command-line tools and integration
source ~/.orbstack/shell/init.bash 2>/dev/null || :

# >>> coursier install directory >>>
export PATH="$PATH:/Users/oliver/Library/Application Support/Coursier/bin"
# <<< coursier install directory <<<

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/oliver/.lmstudio/bin"
# End of LM Studio CLI section