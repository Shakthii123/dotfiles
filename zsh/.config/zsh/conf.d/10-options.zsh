# ---------- Shell options ----------
setopt PUSHD_SILENT              # no directory stack spam after cd
setopt LONG_LIST_JOBS            # job list shows PIDs
setopt NOTIFY                    # report background job status immediately
setopt NO_HUP NO_CHECK_JOBS      # closing the shell does not kill/ask about jobs
setopt RM_STAR_WAIT              # 10s pause before `rm *` runs
setopt HIST_FIND_NO_DUPS HIST_SAVE_NO_DUPS

# ---------- Keys ----------
bindkey '^[[1;3C' forward-word   # Alt-Right
bindkey '^[[1;3D' backward-word  # Alt-Left
bindkey '^[.' insert-last-word   # Alt-.  paste last argument of previous command
bindkey '^s' history-incremental-search-forward   # Ctrl-S (flow control is off)
# Ctrl-z on an empty prompt brings the suspended job back
fancy-ctrl-z() {
  if [[ -z $BUFFER ]]; then BUFFER='fg'; zle accept-line
  else zle push-input; zle clear-screen; fi
}
zle -N fancy-ctrl-z; bindkey '^z' fancy-ctrl-z

# ---------- Colors and pagers ----------
_bat=${commands[bat]:-${commands[batcat]}}
if [[ -n $_bat ]]; then
  export MANPAGER="sh -c 'col -bx | $_bat -l man -p'"   # syntax-highlighted man pages
  export MANROFFOPT="-c"
else
  export LESS_TERMCAP_mb=$'\e[1;31m' LESS_TERMCAP_md=$'\e[1;34m' LESS_TERMCAP_me=$'\e[0m'
  export LESS_TERMCAP_so=$'\e[1;33;44m' LESS_TERMCAP_se=$'\e[0m'
  export LESS_TERMCAP_us=$'\e[1;4;32m' LESS_TERMCAP_ue=$'\e[0m'
fi
unset _bat
[[ -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"
export CLICOLOR=1
export GPG_TTY=$(tty 2>/dev/null)

# ---------- Terminal title: user@host: ~/dir ----------
if [[ $TERM != dumb ]]; then
  autoload -Uz add-zsh-hook
  _set_title() { print -Pn '\e]0;%n@%m: %~\a'; }
  add-zsh-hook precmd _set_title
fi
