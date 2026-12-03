# Utilities: options, history filter, zsh tools, suffix and global aliases, long-command bell, helpers.
autoload -Uz add-zsh-hook

# ---------- Options ----------
setopt HIST_NO_STORE HIST_NO_FUNCTIONS    # do not save `history` itself or function definitions
setopt NUMERIC_GLOB_SORT                  # file2 sorts before file10

# ---------- History: keep boring one-word commands out of the history file ----------
# They stay available with Up for this session; only the saved file is kept clean.
_zsh_history_filter() {
  local line=${1%$'\n'}
  case $line in
    ls|ll|la|lt|lta|lm|cd|pwd|clear|c|q|exit|h|history|reload|fg|bg|jobs|j|d|marks|zkeys) return 2 ;;
  esac
  return 0
}
add-zsh-hook zshaddhistory _zsh_history_filter

# ---------- Built-in zsh tools ----------
autoload -Uz zmv zcalc zargs
alias zmv='noglob zmv -W'                 # zmv *.JPG *.jpg        (rename in bulk, patterns not expanded early)
alias zcp='noglob zmv -C -W'              # zcp *.conf *.conf.bak
alias zln='noglob zmv -L -W'
(( $+aliases[run-help] )) && unalias run-help
autoload -Uz run-help run-help-git run-help-ip run-help-sudo
alias help=run-help                       # `help git commit` opens the man page; Alt-h does it for the line

# ---------- Global aliases (expand anywhere on the line; doubled letters so they never clash) ----------
alias -g NUL='>/dev/null 2>&1'            # cmd NUL
alias -g GG='| grep -i'                   # ps aux GG nginx
alias -g LL='| command less -R'           # long-output-command LL
alias -g HH='| head'
alias -g TT='| tail'
alias -g WC='| wc -l'
alias -g SRT='| sort'
alias -g XA='| xargs'
alias -g JQ='| jq'                        # curl -s api JQ
alias -g CP='| copy'                      # cmd CP   (to the clipboard)

# ---------- Suffix aliases: type a file name and it opens ----------
for _e in yml yaml json toml ini conf cfg txt tf tfvars hcl lua; do alias -s $_e='${EDITOR:-vi}'; done
if (( $+commands[glow] )); then alias -s md=glow; else alias -s md='${EDITOR:-vi}'; fi
alias -s log='command less +F'            # follow a log file
for _e in tar tgz tbz2 zip 7z gz bz2 xz; do alias -s $_e=extract; done    # note: a plain .gz is unpacked with gunzip
unset _e

# ---------- "command not found": suggest the package that provides it ----------
for _f in /etc/zsh_command_not_found /usr/share/doc/pkgfile/command-not-found.zsh; do
  [[ -r $_f ]] && { source "$_f"; break; }
done
unset _f

# ---------- Bell when a long command finishes ----------
# Rings the terminal bell if a command ran longer than ZSH_NOTIFY_AFTER seconds (0 = off),
# so you can switch windows while a build or apply runs. Interactive programs are skipped.
zmodload zsh/datetime 2>/dev/null
: ${ZSH_NOTIFY_AFTER:=30}
typeset -ga ZSH_NOTIFY_IGNORE=(nvim vim vi nano less man bat ssh mosh tmux screen top htop btop watch tail journalctl fzf lazygit k9s psql mysql python python3 node)
_zsh_notify_start() { _zsh_cmd_start=$EPOCHSECONDS; _zsh_cmd_name=${1%%[[:space:]]*}; }
_zsh_notify_end() {
  (( ZSH_NOTIFY_AFTER > 0 && ${_zsh_cmd_start:-0} > 0 )) || { _zsh_cmd_start=0; return 0; }
  local elapsed=$(( EPOCHSECONDS - _zsh_cmd_start ))
  _zsh_cmd_start=0
  (( elapsed >= ZSH_NOTIFY_AFTER )) || return 0
  (( ${ZSH_NOTIFY_IGNORE[(Ie)$_zsh_cmd_name]} )) && return 0
  printf '\a'
}
add-zsh-hook preexec _zsh_notify_start
add-zsh-hook precmd  _zsh_notify_end

# ---------- Helpers ----------
topcmds()  { history 0 | awk '{print $2}' | sort | uniq -c | sort -rn | head -n "${1:-15}"; }   # most used commands
topmem()   { ps -eo pid,user,%mem,%cpu,comm | sort -k3 -nr | head -n "${1:-10}"; }
topcpu()   { ps -eo pid,user,%mem,%cpu,comm | sort -k4 -nr | head -n "${1:-10}"; }
jl()       { jq -C . "$@" | command less -R; }                       # curl -s api | jl      or   jl file.json

urlencode() { python3 -c 'import sys, urllib.parse as u; print(u.quote(" ".join(sys.argv[1:]), safe=""))' "$@"; }
urldecode() { python3 -c 'import sys, urllib.parse as u; print(u.unquote(" ".join(sys.argv[1:])))' "$@"; }
b64e()     { printf %s "$*" | base64 | tr -d '\n'; echo; }           # b64e text
b64d()     { printf %s "$*" | base64 -d 2>/dev/null || printf %s "$*" | base64 -D; echo; }
epoch()    { if [[ -z $1 ]]; then date +%s; else date -d "@$1" 2>/dev/null || date -r "$1"; fi; }   # epoch [seconds]
uuid()     { if (( $+commands[uuidgen] )); then uuidgen | tr 'A-Z' 'a-z'; else python3 -c 'import uuid; print(uuid.uuid4())'; fi; }

sslexp()   {       # sslexp <host> [port]   who issued the certificate and when it expires
  [[ -n $1 ]] || { echo "usage: sslexp <host> [port]"; return 1; }
  echo | openssl s_client -connect "$1:${2:-443}" -servername "$1" 2>/dev/null | openssl x509 -noout -subject -issuer -dates
}
httpcode() { curl -s -o /dev/null -w '%{http_code}\n' "$@"; }        # httpcode https://example.com
curltime() { curl -s -o /dev/null -w 'dns %{time_namelookup}s  connect %{time_connect}s  tls %{time_appconnect}s  first byte %{time_starttransfer}s  total %{time_total}s\n' "$@"; }
whoport()  { lsof -nP -iTCP:"$1" -sTCP:LISTEN 2>/dev/null || ss -ltnp "sport = :$1"; }   # who listens on a port
killport() {       # killport <port> [signal]   stop whatever listens on a port (default signal: TERM)
  [[ -n $1 ]] || { echo "usage: killport <port> [signal]"; return 1; }
  local pids; pids=$(lsof -ti tcp:"$1" -sTCP:LISTEN 2>/dev/null)
  [[ -n $pids ]] || { echo "nothing is listening on port $1"; return 1; }
  kill -"${2:-15}" -- ${(f)pids}
}
localip()  { if (( $+commands[ip] )); then command ip -4 -o addr show scope global | awk '{print $2": "$4}'; else ipconfig getifaddr en0; fi; }

if (( $+commands[fzf] )); then
  fman() {         # fman   search man pages with a preview
    local p; p=$(man -k . 2>/dev/null | fzf --prompt='man> ' --preview 'man {1}' | awk '{print $1}')
    [[ -n $p ]] && man "$p"
  }
fi
