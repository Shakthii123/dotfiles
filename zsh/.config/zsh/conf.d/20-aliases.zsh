# ---------- Safer file operations ----------
alias mkdir='mkdir -pv'
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -I'            # asks once when deleting more than 3 files or recursively
alias ln='ln -i'

# ---------- Navigation ----------
alias ....='cd ../../..'
alias -- -='cd -'
alias la='ls -A'
alias d='dirs -v'           # directory stack; then `cd ~N`
(( $+commands[eza] )) && alias lt='eza --tree --level=2 --icons' && alias lm='eza -la --sort=modified --reverse --icons'

# ---------- Short commands ----------
alias sudo='sudo '          # trailing space lets aliases work after sudo
alias h='history'
alias j='jobs -l'
alias c='clear'
alias q='exit'
alias e='${EDITOR:-vi}'
alias py='python3'
alias diff='diff --color=auto'
alias ip='ip -c'
alias free='free -h'
alias now='date +"%F %T"'
alias week='date +%V'
alias psg='ps aux | grep -v grep | grep -i'
alias myip='curl -s https://ifconfig.me; echo'

# ---------- Git ----------
alias gb='git branch'
alias gco='git checkout'
alias gsw='git switch'
alias gf='git fetch --prune'
alias gcl='git clone'
alias gss='git stash'
alias gpf='git push --force-with-lease'

# ---------- Global alias (usable anywhere on the line) ----------
alias -g NE='2>/dev/null'   # e.g.  find / -name x NE

# ---------- Package manager / Docker (only if installed) ----------
(( $+commands[apt-get] )) && alias update='sudo apt-get update && sudo apt-get upgrade'
(( $+commands[dnf] )) && alias update='sudo dnf upgrade'
(( $+commands[brew] ))    && alias update='brew update && brew upgrade'
if (( $+commands[docker] )); then
  alias dk='docker'
  alias dc='docker compose'
  alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
fi
