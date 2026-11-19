# Loaded for every zsh invocation
if command -v nvim >/dev/null; then export EDITOR="nvim"
elif command -v vim >/dev/null; then export EDITOR="vim"
else export EDITOR="vi"; fi
export VISUAL="$EDITOR"
export PAGER="less"
export LESS="-FRX"
typeset -U path PATH            # no duplicate PATH entries in nested shells
path=("$HOME/.local/bin" "$HOME/bin" $path)
export PATH
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/ripgreprc"
export BAT_THEME="ansi"
