# ---------- PATH additions (only directories that exist) ----------
_path_add() { [[ -d $1 ]] && case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH" ;; esac; }
for _d in "$HOME/.cargo/bin" "$HOME/go/bin" "$HOME/.npm-global/bin" "$HOME/.local/bin"; do _path_add "$_d"; done
unset _d
unset -f _path_add
export PATH

# ---------- Optional tools (loaded only when installed) ----------
[[ -r $HOME/.cargo/env ]] && source "$HOME/.cargo/env"
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook bash)"      # per-project .envrc
command -v fnm    >/dev/null 2>&1 && eval "$(fnm env --use-on-cd --shell bash)"   # Node versions
if [[ -d $HOME/.pyenv ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  [[ -d $PYENV_ROOT/bin ]] && PATH="$PYENV_ROOT/bin:$PATH"
  command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - bash)"
fi
