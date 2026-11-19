# ---------- PATH additions (only directories that exist; duplicates are dropped by .zshenv) ----------
for _d in "$HOME/.cargo/bin" "$HOME/go/bin" "$HOME/.npm-global/bin"; do [[ -d $_d ]] && path=("$_d" $path); done
unset _d

# ---------- Optional tools (loaded only when installed) ----------
[[ -r $HOME/.cargo/env ]] && source "$HOME/.cargo/env"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"                       # per-project .envrc
(( $+commands[fnm] ))    && eval "$(fnm env --use-on-cd --shell zsh)"       # Node versions
if [[ -d $HOME/.pyenv ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  [[ -d $PYENV_ROOT/bin ]] && path=("$PYENV_ROOT/bin" $path)
  (( $+commands[pyenv] )) && eval "$(pyenv init - zsh)"
fi
