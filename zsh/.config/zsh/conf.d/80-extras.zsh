# More zsh features: auto virtualenv, line-editing helpers, fuzzy tools, retry/wait helpers.
# Settings (put in ~/.zshrc.local):  ZSH_AUTO_VENV=0  turns the automatic virtualenv off.

# ---------- Options ----------
setopt CDABLE_VARS PUSHD_SILENT HIST_FCNTL_LOCK NO_HIST_BEEP

# ---------- Version managers (only if installed) ----------
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# ---------- Python: activate .venv when you cd into a project, leave it when you cd out ----------
_zsh_auto_venv() {
  [[ ${ZSH_AUTO_VENV-1} == 0 ]] && return 0
  local d=$PWD
  if [[ -n ${_ZSH_AUTO_VENV-} ]]; then          # we activated one earlier: still inside its project?
    [[ $PWD == ${_ZSH_AUTO_VENV:h} || $PWD == ${_ZSH_AUTO_VENV:h}/* ]] && return 0
    (( $+functions[deactivate] )) && deactivate
    unset _ZSH_AUTO_VENV
  fi
  [[ -n ${VIRTUAL_ENV-} ]] && return 0           # you activated one yourself: leave it alone
  while [[ $d != / ]]; do
    if [[ -r $d/.venv/bin/activate ]]; then
      source "$d/.venv/bin/activate" && _ZSH_AUTO_VENV=$d/.venv
      return 0
    fi
    d=${d:h}
  done
  return 0
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _zsh_auto_venv
_zsh_auto_venv

# ---------- Keys ----------
# Ctrl-Space: accept the grey autosuggestion (falls back to End when there is none)
accept-suggestion() { if (( $+widgets[autosuggest-accept] )); then zle autosuggest-accept; else zle end-of-line; fi; }
zle -N accept-suggestion; bindkey '^@' accept-suggestion

# Ctrl-x d: insert today's date    Ctrl-x p: insert the current folder (quoted)
insert-date() { LBUFFER+=$(command date +%F); }
insert-pwd()  { LBUFFER+="${(q)PWD}"; }
zle -N insert-date; bindkey '^xd' insert-date
zle -N insert-pwd;  bindkey '^xp' insert-pwd

# Ctrl-x Ctrl-l / Ctrl-x Ctrl-g / Ctrl-x Ctrl-j: append "| less" / "| grep -i " / "| jq ."
pipe-less() { BUFFER+=' | less'; CURSOR=$#BUFFER; }
pipe-grep() { BUFFER+=' | grep -i '; CURSOR=$#BUFFER; }
pipe-jq()   { BUFFER+=' | jq .'; CURSOR=$#BUFFER; }
zle -N pipe-less; bindkey '^x^l' pipe-less
zle -N pipe-grep; bindkey '^x^g' pipe-grep
zle -N pipe-jq;   bindkey '^x^j' pipe-jq

# Ctrl-x 2: append "2>&1"
redirect-err() { BUFFER+=' 2>&1'; CURSOR=$#BUFFER; }
zle -N redirect-err; bindkey '^x2' redirect-err

# ---------- Everyday helpers ----------
showpath() { print -l -- ${(s.:.)PATH}; }                      # one PATH entry per line
sizeof()   { command du -sh -- "${@:-.}" | command sort -h; }  # sizeof [paths]   sizes, biggest last
fenv()     { env | command sort | fzf --prompt='env> '; }      # browse environment variables

retry() {        # retry [-n tries] [-d seconds] command ...   run again until it succeeds
  local n=5 d=2 i
  while [[ ${1-} == -* ]]; do
    case $1 in
      -n) n=$2; shift 2 ;;
      -d) d=$2; shift 2 ;;
      *)  break ;;
    esac
  done
  (( $# )) || { echo "usage: retry [-n tries] [-d seconds] command ..."; return 2; }
  for (( i = 1; i <= n; i++ )); do
    "$@" && return 0
    if (( i < n )); then echo "attempt $i/$n failed; retrying in ${d}s" >&2; sleep "$d"; fi
  done
  echo "failed after $n attempts" >&2
  return 1
}

waitport() {     # waitport host port [seconds]   wait until a TCP port accepts connections
  (( $+commands[nc] )) || { echo "waitport needs nc (netcat)"; return 1; }
  local h=$1 p=$2 t=${3:-60} i=0
  [[ -n $h && -n $p ]] || { echo "usage: waitport host port [seconds]"; return 2; }
  until nc -z "$h" "$p" 2>/dev/null; do
    (( ++i >= t )) && { echo "timeout: $h:$p is not open after ${t}s"; return 1; }
    sleep 1
  done
  echo "$h:$p is open"
}

# ---------- Fuzzy tools (need fzf) ----------
if (( $+commands[fzf] )); then
  fssh() {       # fssh   pick a host from ~/.ssh/config and connect
    [[ -r ~/.ssh/config ]] || { echo "no ~/.ssh/config"; return 1; }
    local h
    h=$(command awk '/^[[:space:]]*Host[[:space:]]/ { for (i = 2; i <= NF; i++) if ($i !~ /[*?!]/) print $i }' ~/.ssh/config \
        | fzf --prompt='ssh> ') || return
    [[ -n $h ]] && ssh "$h"
  }

  frg() {        # frg pattern [rg options]   search text, pick a hit, open it in $EDITOR at that line
    (( $+commands[rg] )) || { echo "frg needs ripgrep"; return 1; }
    (( $# )) || { echo "usage: frg pattern [rg options]"; return 2; }
    local sel; local -a p
    sel=$(rg --line-number --no-heading --color=never --smart-case "$@" \
          | fzf --delimiter=: --prompt='hit> ' --preview 'command sed -n "{2},\$p" {1} | head -40') || return
    [[ -n $sel ]] || return 0
    p=("${(@s.:.)sel}")
    ${EDITOR:-nvim} "+${p[2]}" "${p[1]}"
  }

  gcof() {       # gcof   pick a branch (local or remote) and switch to it
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo"; return 1; }
    local b
    b=$(git branch --all --sort=-committerdate --format='%(refname:short)' | command grep -v 'HEAD' \
        | fzf --prompt='switch> ') || return
    [[ -n $b ]] && git switch "${b#origin/}"
  }

  gbd() {        # gbd   pick local branches (Tab = several) and delete the merged ones
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo"; return 1; }
    local -a b
    b=(${(f)"$(git branch --format='%(refname:short)' | fzf -m --prompt='delete> ')"})
    (( $#b )) && git branch -d "${b[@]}"
  }
fi

gbclean() {      # gbclean   fetch, prune, and delete local branches already merged (keeps main/master/develop)
  git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo"; return 1; }
  git fetch --prune || return
  local -a merged
  merged=(${(f)"$(git branch --merged --format='%(refname:short)' | command grep -vxE 'main|master|develop')"})
  (( $#merged )) || { echo "nothing to clean"; return 0; }
  printf '  %s\n' "${merged[@]}"
  git branch -d "${merged[@]}"
}
