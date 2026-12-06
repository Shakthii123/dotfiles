# Profile startup:  ZSH_PROFILE=1 zsh -ic exit
[[ -n ${ZSH_PROFILE-} ]] && zmodload zsh/zprof

# ---------- History ----------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE HIST_VERIFY EXTENDED_HISTORY SHARE_HISTORY

# ---------- Shell options ----------
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS INTERACTIVE_COMMENTS NO_BEEP NO_FLOW_CONTROL COMPLETE_IN_WORD
WORDCHARS='*?_-.[]~&;!#$%^(){}<>'   # Ctrl-W / Alt-Backspace stop at / and =
bindkey -e

# Up/Down search history by what you've already typed
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search;  bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search; bindkey '^[OB' down-line-or-beginning-search
# Ctrl-Left/Right word jumps, Ctrl-x Ctrl-e edits the line in $EDITOR
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
autoload -Uz edit-command-line; zle -N edit-command-line
bindkey '^x^e' edit-command-line
bindkey '^[[H' beginning-of-line;  bindkey '^[[F' end-of-line       # Home / End
bindkey '^[[3~' delete-char;       bindkey '^[[3;5~' kill-word      # Delete / Ctrl-Delete
bindkey '^[[Z' reverse-menu-complete                                 # Shift-Tab

# ---------- Completion ----------
# Optional extra completions (the zsh-completions package); must be on fpath before compinit.
for _d in ~/.local/share/zsh/plugins/zsh-completions/src /usr/share/zsh-completions \
          /usr/share/zsh/plugins/zsh-completions /opt/homebrew/share/zsh-completions \
          /usr/local/share/zsh-completions; do
  [[ -d $_d ]] && fpath=("$_d" $fpath)
done
unset _d
# compinit is slow, so the dump file is only rebuilt once a day (or by `rebuild-completions`).
mkdir -p ~/.cache
_zsh_compinit() {
  setopt local_options extended_glob
  autoload -Uz compinit
  local dump=~/.cache/zcompdump
  if [[ -n ${dump}(#qN.mh+24) || ! -s $dump ]]; then compinit -d $dump; else compinit -C -d $dump; fi
}
_zsh_compinit; unfunction _zsh_compinit
rebuild-completions() { rm -f ~/.cache/zcompdump*; autoload -Uz compinit && compinit -d ~/.cache/zcompdump && echo "completions rebuilt"; }
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#cba6f7}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{#f38ba8}no matches%f'
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path ~/.cache/zsh-compcache
zstyle ':completion:*' special-dirs true
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:kill:*' force-list always
if (( $+commands[dircolors] )); then eval "$(dircolors -b)"; fi
[[ -n ${LS_COLORS-} ]] && zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# Share command history across all open terminal tabs/windows instantly
setopt share_history
setopt hist_ignore_all_dups  # Don't save duplicate commands

# ---------- Aliases ----------
if command -v eza >/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -lah --icons --git --group-directories-first'
  alias lt='eza --tree --icons'
  alias lta='eza --tree --icons=always --color=always'

else
  alias ls='ls --color=auto'
  alias ll='ls -lah'
fi
# Debian/Ubuntu ship bat as 'batcat'
# Set up cat alias if either binary is available
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
elif command -v batcat >/dev/null 2>&1; then
    alias cat='batcat --paging=never'
fi
export GLOW_PAGER='less -R'

# Set up less alias if either binary is available
if command -v batcat >/dev/null 2>&1; then
    alias less='batcat'
elif command -v bat >/dev/null 2>&1; then
    alias less='bat'
fi
alias md="glow -c | less -R"

alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias g='git'
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -20'
alias v='nvim'
alias reload='exec zsh'

# ---------- Optional tools (loaded only if installed) ----------
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
if command -v fzf >/dev/null; then
  # fzf >= 0.48 has built-in integration; older distro packages ship files
  if fzf --zsh >/dev/null 2>&1; then source <(fzf --zsh)
  else
    for f in /usr/share/doc/fzf/examples/key-bindings.zsh /usr/share/fzf/key-bindings.zsh; do
      [[ -r $f ]] && source $f
    done
  fi
fi

# ---------- Extra functions, fzf config, more aliases ----------
[[ -r ~/.config/zsh/extra.zsh ]] && source ~/.config/zsh/extra.zsh

# ---------- Drop-in files: ~/.config/zsh/conf.d/*.zsh (loaded in name order) ----------
for _f in ~/.config/zsh/conf.d/*.zsh(N); do [[ -r $_f ]] && source "$_f"; done
unset _f

# ---------- Plugins (apt / brew / pacman / dnf paths, or cloned into ~/.local/share/zsh/plugins) ----------
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'
for f in \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
  ~/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [[ -r $f ]] && source $f && break
done
for f in \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  ~/.local/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -r $f ]] && source $f && break
done

# ---------- Machine-local overrides (not tracked) ----------
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

[[ -n ${ZSH_PROFILE-} ]] && zprof
cd devops/
