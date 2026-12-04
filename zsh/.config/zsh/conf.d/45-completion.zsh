# Completion extras: more styles, lazily loaded completions for DevOps tools, optional fzf-tab.
# (compinit and the base styles are set up in .zshrc, which runs before this file.)

# ---------- More styles ----------
zstyle ':completion:*' squeeze-slashes true                 # foo//bar/<Tab> works like foo/bar/
zstyle ':completion:*' list-dirs-first true                 # folders before files in listings
zstyle ':completion:*:*:docker:*'   option-stacking yes     # docker run -it<Tab>
zstyle ':completion:*:*:docker-*:*' option-stacking yes
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:*:-command-:*:*' group-order aliases builtins functions commands
zstyle ':completion:*:manuals' separate-sections true

# ---------- Completions for tools that generate their own (only if the tool is installed) ----------
# The script is created once into ~/.cache/zsh/comp/_<tool> (and again when the tool is updated),
# and zsh only reads it the first time you press Tab after the tool name. Startup stays fast.
_zsh_comp_dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/comp
[[ -d $_zsh_comp_dir ]] || command mkdir -p "$_zsh_comp_dir"
fpath=("$_zsh_comp_dir" $fpath)

_zsh_tool_completion() {           # _zsh_tool_completion <tool> <command that prints the zsh script>
  local tool=$1; shift
  (( $+commands[$tool] )) || return 0
  local file=$_zsh_comp_dir/_$tool
  if [[ ! -s $file || ${commands[$tool]} -nt $file ]]; then
    "$@" >| "$file.tmp" 2>/dev/null && command mv -f "$file.tmp" "$file" || command rm -f "$file.tmp"
  fi
  if [[ -s $file ]]; then
    autoload -Uz "_$tool"
    (( $+functions[compdef] )) && compdef "_$tool" "$tool"
  fi
  return 0
}

_zsh_tool_completion kubectl   kubectl completion zsh
_zsh_tool_completion helm      helm completion zsh
_zsh_tool_completion kustomize kustomize completion zsh
_zsh_tool_completion kind      kind completion zsh
_zsh_tool_completion minikube  minikube completion zsh
_zsh_tool_completion eksctl    eksctl completion zsh
_zsh_tool_completion argocd    argocd completion zsh
_zsh_tool_completion flux      flux completion zsh
_zsh_tool_completion k9s       k9s completion zsh
_zsh_tool_completion gh        gh completion -s zsh
_zsh_tool_completion istioctl  istioctl completion zsh
_zsh_tool_completion trivy     trivy completion zsh
_zsh_tool_completion cosign    cosign completion zsh
_zsh_tool_completion just      just --completions zsh
_zsh_tool_completion uv        uv generate-shell-completion zsh
_zsh_tool_completion ruff      ruff generate-shell-completion zsh

unfunction _zsh_tool_completion

# Short names complete like the real command
(( $+functions[_kubectl] && $+functions[compdef] )) && compdef _kubectl k

# HashiCorp tools and aws only offer bash-style completion
_zsh_bash_tools=()
for _t in terraform vault packer nomad consul; do (( $+commands[$_t] )) && _zsh_bash_tools+=($_t); done
if (( $#_zsh_bash_tools || $+commands[aws_completer] )); then
  autoload -Uz bashcompinit && bashcompinit
  for _t in $_zsh_bash_tools; do complete -o nospace -C "$commands[$_t]" $_t; done
  (( $+commands[terraform] ))     && complete -o nospace -C "$commands[terraform]" tf
  (( $+commands[aws_completer] )) && complete -C "$commands[aws_completer]" aws
fi
unset _t _zsh_bash_tools

# Forget the cached scripts (they are rebuilt the next time you start a shell)
rebuild-tool-completions() { command rm -rf "$_zsh_comp_dir" && echo "removed $_zsh_comp_dir; open a new shell"; }

# ---------- fzf-tab: Tab opens an fzf list with previews (optional plugin) ----------
#   git clone https://github.com/Aloxaf/fzf-tab ~/.local/share/zsh/plugins/fzf-tab
if (( $+commands[fzf] )); then
  for _f in \
    ~/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh \
    /usr/share/zsh/plugins/fzf-tab-git/fzf-tab.plugin.zsh \
    /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh \
    /opt/homebrew/share/fzf-tab/fzf-tab.plugin.zsh \
    /usr/local/share/fzf-tab/fzf-tab.plugin.zsh; do
    if [[ -r $_f ]]; then
      source "$_f"
      zstyle ':completion:*' menu no                     # fzf-tab replaces the menu
      zstyle ':fzf-tab:*' switch-group '<' '>'           # < and > switch between groups
      if (( $+commands[eza] )); then
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons $realpath'
      else
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 $realpath'
      fi
      zstyle ':fzf-tab:complete:kill:argument-rest' fzf-preview 'ps --pid=$word -o cmd --no-headers -w -w 2>/dev/null'
      break
    fi
  done
  unset _f
fi
