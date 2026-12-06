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
command -v eza >/dev/null 2>&1 && alias lt='eza --tree --level=2 --icons'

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

# ---------- Package manager / Docker (only if installed) ----------
command -v apt-get >/dev/null 2>&1 && alias update='sudo apt-get update && sudo apt-get upgrade'
command -v dnf >/dev/null 2>&1 && alias update='sudo dnf upgrade'
if command -v docker >/dev/null 2>&1; then
  alias d='docker'
  alias dc='docker compose'
  alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
fi

# Completion for the `g` alias
if ! declare -F __git_complete >/dev/null 2>&1 && [[ -r /usr/share/bash-completion/completions/git ]]; then
  source /usr/share/bash-completion/completions/git
fi
declare -F __git_complete >/dev/null 2>&1 && __git_complete g __git_main
