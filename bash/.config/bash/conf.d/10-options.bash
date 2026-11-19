# ---------- History ----------
HISTTIMEFORMAT='%F %T  '                       # timestamps in `history`
HISTIGNORE='ls:ll:la:cd:pwd:exit:clear:history:bg:fg'   # don't record trivial commands

# ---------- Shell options ----------
# histverify: !! and !$ are shown for editing instead of running immediately
# lithist: keep multi-line commands as written; extglob: !(pattern), +(a|b) globs
shopt -s histverify lithist extglob no_empty_cmd_completion 2>/dev/null

# ---------- Keys ----------
# Free Ctrl-S from terminal flow control and use it for forward history search
stty -ixon 2>/dev/null
bind '"\C-s": forward-search-history'
bind '"\e[3;5~": kill-word'                    # Ctrl-Delete

# Tab cycles through matches, Shift-Tab goes back (comment these out for classic Tab behaviour)
bind 'TAB:menu-complete'
bind '"\e[Z": menu-complete-backward'
bind 'set menu-complete-display-prefix on'

# More readline behaviour
bind 'set completion-map-case on'              # treat - and _ as the same when completing
bind 'set visible-stats on'                    # show / * @ after names in completion lists
bind 'set mark-directories on'
bind 'set skip-completed-text on'
bind 'set revert-all-at-newline on'
bind 'set echo-control-characters off'

# ---------- Colors and pagers ----------
[[ -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"   # less/bat can read archives, PDFs...
if command -v dircolors >/dev/null 2>&1; then
  if [[ -r ~/.dircolors ]]; then eval "$(dircolors -b ~/.dircolors)"; else eval "$(dircolors -b)"; fi
fi
_bat=$(command -v bat || command -v batcat)
if [[ -n $_bat ]]; then
  export MANPAGER="sh -c 'col -bx | $_bat -l man -p'"            # syntax-highlighted man pages
  export MANROFFOPT="-c"
else
  export LESS_TERMCAP_mb=$'\e[1;31m' LESS_TERMCAP_md=$'\e[1;34m' LESS_TERMCAP_me=$'\e[0m'
  export LESS_TERMCAP_so=$'\e[1;33;44m' LESS_TERMCAP_se=$'\e[0m'
  export LESS_TERMCAP_us=$'\e[1;4;32m' LESS_TERMCAP_ue=$'\e[0m'
fi
unset _bat

# ---------- Misc environment ----------
export GPG_TTY=$(tty 2>/dev/null)              # lets gpg ask for the passphrase (signed commits)
export CLICOLOR=1
