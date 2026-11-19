# ---------- fd on Debian/Ubuntu is 'fdfind' ----------
if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then alias fd=fdfind; fi

# ---------- fzf: sources, previews, Catppuccin Mocha colors ----------
_fd=$(command -v fd || command -v fdfind)
if [[ -n $_fd ]]; then
  export FZF_DEFAULT_COMMAND="$_fd --type f --hidden --follow --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fd --type d --hidden --follow --exclude .git"
fi
_bat=$(command -v bat || command -v batcat || echo cat)
if [[ $_bat == cat ]]; then _FZF_PREVIEW='cat {}'
else _FZF_PREVIEW="$_bat --color=always --style=numbers --line-range=:200 {}"; fi
if command -v eza >/dev/null 2>&1; then _FZF_DIRPREVIEW='eza --tree --level=2 --icons --color=always {}'
else _FZF_DIRPREVIEW='ls -1 {}'; fi
export FZF_CTRL_T_OPTS="--preview '$_FZF_PREVIEW'"
export FZF_ALT_C_OPTS="--preview '$_FZF_DIRPREVIEW'"
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --border=rounded --info=inline \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"
unset _fd _bat _FZF_DIRPREVIEW

# ---------- More aliases ----------
alias ga='git add'
alias gd='git diff'
alias gds='git diff --staged'
alias gc='git commit'
alias gca='git commit --amend'
alias gp='git push'
alias gpl='git pull'
alias path='echo "$PATH" | tr ":" "\n"'
alias df='df -h'
alias du='du -h'
alias please='sudo $(fc -ln -1)'

# ---------- Functions ----------
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

bak() { cp -- "$1" "$1.bak.$(date +%Y%m%d-%H%M%S)"; }

serve() { python3 -m http.server "${1:-8000}"; }

ports() { ss -tulpn 2>/dev/null || lsof -iTCP -sTCP:LISTEN -P; }

extract() {
  [[ -f $1 ]] || { echo "usage: extract <archive>"; return 1; }
  case "$1" in
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.xz)         tar xJf "$1" ;;
    *.tar)            tar xf  "$1" ;;
    *.zip)            unzip "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.7z)             7z x "$1" ;;
    *) echo "extract: unknown format: $1"; return 1 ;;
  esac
}

# tmux: attach or create a named session (works inside tmux too)
tm() {
  local name=${1:-main}
  if [[ -n $TMUX ]]; then
    tmux switch-client -t "$name" 2>/dev/null || { tmux new-session -d -s "$name" && tmux switch-client -t "$name"; }
  else
    tmux new-session -A -s "$name"
  fi
}

# fzf: cd into a directory
fcd() {
  command -v fzf >/dev/null 2>&1 || { echo "fzf not installed"; return 1; }
  local dir
  if [[ -n $FZF_ALT_C_COMMAND ]]; then dir=$(eval "$FZF_ALT_C_COMMAND" | fzf +m)
  else dir=$(find . -type d -not -path '*/.git/*' 2>/dev/null | fzf +m); fi
  [[ -n $dir ]] && cd -- "$dir"
}

# fzf: open files in $EDITOR
fe() {
  command -v fzf >/dev/null 2>&1 || { echo "fzf not installed"; return 1; }
  local f; local -a files=()
  while IFS= read -r f; do files+=("$f"); done < <(fzf --multi)
  (( ${#files[@]} )) && ${EDITOR:-vi} "${files[@]}"
}

# fzf: switch git branch
fgb() {
  git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo"; return 1; }
  local b
  b=$(git branch --all --sort=-committerdate --format='%(refname:short)' | grep -v HEAD \
      | fzf --preview 'git log --oneline --color=always -15 {}')
  [[ -n $b ]] && git switch "${b#origin/}"
}

# fzf: kill processes (optional signal, default 15)
fkill() {
  local pids
  pids=$(ps -eo pid,user,%cpu,%mem,comm | sed 1d | fzf -m | awk '{print $1}')
  [[ -n $pids ]] && echo "$pids" | xargs kill -"${1:-15}"
}

# ---------- Clipboard ----------
# copy: pipe anything into the system clipboard
copy() {
  if   command -v pbcopy  >/dev/null 2>&1; then pbcopy
  elif command -v wl-copy >/dev/null 2>&1; then wl-copy
  elif command -v xclip   >/dev/null 2>&1; then xclip -selection clipboard
  elif command -v xsel    >/dev/null 2>&1; then xsel --clipboard --input
  else printf '\e]52;c;%s\a' "$(base64 | tr -d '\n')"   # OSC52: works over SSH in most terminals
  fi
}
copylast() { fc -ln -1 | sed 's/^ *//' | copy; }

# Ctrl-x Ctrl-y: copy the current command line (bash 4+)
if (( BASH_VERSINFO[0] >= 4 )); then
  _copy_line() { printf '%s' "$READLINE_LINE" | copy; }
  bind -x '"\C-x\C-y": _copy_line'
fi
