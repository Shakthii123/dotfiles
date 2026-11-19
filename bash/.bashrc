# ~/.bashrc  (managed by dotfiles; bash equivalent of the zsh package)

# ---------- Environment (every bash, interactive or not) ----------
_path_prepend() { case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH" ;; esac; }
_path_prepend "$HOME/bin"
_path_prepend "$HOME/.local/bin"
unset -f _path_prepend
export PATH

if   command -v nvim >/dev/null 2>&1; then EDITOR=nvim
elif command -v vim  >/dev/null 2>&1; then EDITOR=vim
else EDITOR=vi; fi
export EDITOR VISUAL="$EDITOR" PAGER=less LESS="-FRX"
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/ripgreprc"
export BAT_THEME="ansi"

# Everything below is for interactive shells only
case $- in *i*) ;; *) return ;; esac

# Optional: ble.sh gives bash autosuggestions + syntax highlighting (see README)
[[ -r ~/.local/share/blesh/ble.sh ]] && source ~/.local/share/blesh/ble.sh --noattach

# ---------- History ----------
HISTSIZE=50000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend cmdhist
PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# ---------- Shell options (some need bash 4+; failures are ignored) ----------
shopt -s checkwinsize autocd cdspell dirspell globstar nocaseglob 2>/dev/null

# ---------- Readline ----------
bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'
bind 'set colored-stats on'
bind 'set colored-completion-prefix on'
bind 'set mark-symlinked-directories on'
bind 'set bell-style none'
# Up/Down search history by what you've already typed
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
bind '"\eOA": history-search-backward'
bind '"\eOB": history-search-forward'
# Ctrl-Left/Right word jumps (Ctrl-x Ctrl-e already edits the line in $EDITOR)
bind '"\e[1;5C": forward-word'
bind '"\e[1;5D": backward-word'

# ---------- Programmable completion ----------
if ! shopt -oq posix; then
  for f in /usr/share/bash-completion/bash_completion /etc/bash_completion \
           /opt/homebrew/etc/profile.d/bash_completion.sh \
           /usr/local/etc/profile.d/bash_completion.sh; do
    [[ -r $f ]] && { source "$f"; break; }
  done
fi

# ---------- Aliases ----------
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -lah --icons --git --group-directories-first'
  alias lta='eza --tree --icons'
  alias lm='eza -la --sort=modified --reverse --icons'
else
  alias ls='ls --color=auto'
  alias ll='ls -lah'
fi
# Debian/Ubuntu ship bat as 'batcat'
if   command -v bat    >/dev/null 2>&1; then alias cat='bat --paging=never'
elif command -v batcat >/dev/null 2>&1; then alias bat='batcat'; alias cat='batcat --paging=never'; fi
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias g='git'
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -20'
alias v='nvim'
alias reload='exec bash'

# ---------- Extra functions, fzf config, more aliases ----------
[[ -r ~/.config/bash/extra.bash ]] && source ~/.config/bash/extra.bash

# ---------- Drop-in files: ~/.config/bash/conf.d/*.bash (loaded in name order) ----------
for _f in ~/.config/bash/conf.d/*.bash; do [[ -r $_f ]] && source "$_f"; done
unset _f

# ---------- fzf (Ctrl-r history, Ctrl-t files, Alt-c directories) ----------
if command -v fzf >/dev/null 2>&1; then
  if fzf --bash >/dev/null 2>&1; then
    eval "$(fzf --bash)"
  else   # older distro packages ship files instead
    for f in /usr/share/doc/fzf/examples/key-bindings.bash /usr/share/fzf/key-bindings.bash \
             /usr/share/doc/fzf/examples/completion.bash   /usr/share/fzf/completion.bash; do
      [[ -r $f ]] && source "$f"
    done
  fi
fi

# ---------- Prompt and directory jumping (keep these last) ----------
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
command -v zoxide   >/dev/null 2>&1 && eval "$(zoxide init bash)"

# ---------- Machine-local overrides (not tracked) ----------
[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local

# ble.sh must attach last
[[ ${BLE_VERSION-} ]] && ble-attach

# Don't let the last [[ ... ]] && ... leave a non-zero exit status for the first prompt
true
