export PATH="$HOME/.local/bin:$PATH"
export EDITOR=nano
export HISTCONTROL=ignoreboth:erasedups
export HISTSIZE=5000 HISTFILESIZE=10000
export HISTTIMEFORMAT='%F %T '
shopt -s histappend
alias ll='ls -alF --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph'
alias fd='fdfind'
alias bat='batcat'
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
if command -v starship >/dev/null; then eval "$(starship init bash)"; fi
