#!/bin/env bash

PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u\[\033[00m\]: \[\033[01;34m\]\w\n??\[\033[00m\] '

alias alias-edit='micro ~/.bashrc'
alias alias-reload='. ~/.bashrc'

alias k='kubectl'
alias code='cursor'
alias ai='cursor-agent'

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

alias lc="clear && ls"
alias la="ls -A"
alias ff="fzf --query=$1 | xargs micro"

alias proj="cd ~/Documents/repos && lc";
alias tmp="cd ~/Documents/repos/tmp && lc";
alias priv="cd ~/Documents/private-repos && lc";

alias upgrade="brew update && brew upgrade -y"


# TCAD = TeliaID
#TCAD=kqc103
#function bengzhan-ssh() {
#  ssh -t ${TCAD}@appadmin@${1}@tspam-jump.ddc.teliasonera.net
#}
#function bengzhan-copy-file() {
#  scp -O ${TCAD}@appadmin@${1}@tspam-jump.ddc.teliasonera.net:$2 $3
#}

# Telia Bengzhan / Eva
#alias bengzhan-dev-f="bengzhan-copy-file bz601besedvcl01"
#alias bengzhan-prod-f="bengzhan-copy-file bz602beseprcl01"
#alias bengzhan-mgmt-f="bengzhan-copy-file bz602besemgm01"
#alias bengzhan-route-prod-f="bengzhan-copy-file bz602beseprrn01"
#alias bengzhan-dev="bengzhan-ssh bz601besedvcl01"
#alias bengzhan-prod="bengzhan-ssh bz602beseprcl01"
#alias bengzhan-no-dev="bengzhan-ssh bz701benodvcl01"
#alias bengzhan-no-prod="bengzhan-ssh bz702benoprcl01"
#alias bengzhan-mgmt="bengzhan-ssh bz602besemgm01"
#alias bengzhan-route-prod="bengzhan-ssh bz602beseprrn01"


# Lolo k8s Klusters Teleprecense (no longer use training wheels, just use k9s port forward)
#alias k8-quit="kubectl config use-context orbstack && telepresence quit"
#alias k8-lolo-eu-1="kubectl config use-context lolo-prod && telepresence quit && telepresence connect"
#alias k8-pvpc-dev="kubectl config use-context pvpc-dev && telepresence quit && telepresence connect"
#alias k8-pvpc-prod="kubectl config use-context pvpc-prod && telepresence quit && telepresence connect"
#alias k8-us-1="kubectl config use-context us-1 && telepresence quit"

# Enable "open shell on node" feature flag in k9s
export K9S_FEATURE_GATE_NODE_SHELL=true

# Graphically Open Directory. OS independent way to open a directory in the GUI
function god {
  if [[ $OS_IS_MACOS == true ]]; then
  if [[ $1 == "" ]]
    then open /System/Library/CoreServices/Finder.app . &>/dev/null
    else open /System/Library/CoreServices/Finder.app "$1" &>/dev/null
    fi
  elif [[ $OS_IS_LINUX == true ]]; then
    if [[ $1 == "" ]]
    then nautilus . &>/dev/null
    else nautilus "$1" &>/dev/null
    fi
  fi
}

if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi
if command -v ngrok &>/dev/null; then
  eval "$(ngrok completion)"
fi
if command -v talosctl &>/dev/null; then
  eval "$(talosctl completion bash)"
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi

export PYENV_ROOT="$HOME/.pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"


# defaults write .GlobalPreferences com.apple.mouse.scaling -1

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH=$BUN_INSTALL/bin:$PATH

# Deno
export DENO_INSTALL="/Users/oliver/.deno"
export PATH="$DENO_INSTALL/bin:$PATH"

# Go
export PATH="$HOME/go/bin:$PATH"

# Android
export PATH="$HOME/platform-tools:$PATH"

#[ -f "/Users/oliver/.completions/bun.completions.bash" ] && source "/Users/oliver/.completions/bun.completions.bash" # ghcup-env

[ -f "/Users/oliver/.ghcup/env" ] && source "/Users/oliver/.ghcup/env" # ghcup-env

[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# eval "$(zellij setup --generate-auto-start bash)"
export PATH="$HOME/.local/bin:$PATH"

_nvmrc_hook() {
  if [[ $PWD == $PREV_PWD ]]; then
    return
  fi
  
  PREV_PWD=$PWD
  if [[ -f ".nvmrc" ]]; then
      nvm use
      NVM_DIRTY=true
  elif [[ $NVM_DIRTY = true ]]; then
      nvm use default
      NVM_DIRTY=false
  fi
}

#if ! [[ "${PROMPT_COMMAND:-}" =~ _nvmrc_hook ]]; then
#  PROMPT_COMMAND="_nvmrc_hook${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
#fi

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/oliver/.lmstudio/bin"
# End of LM Studio CLI section
