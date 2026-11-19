# ---------- Terminal title: user@host: ~/dir ----------
__set_title() {
  local p=$PWD
  [[ $p == "$HOME"* ]] && p="~${p#"$HOME"}"
  printf '\e]0;%s@%s: %s\a' "${USER:-$(id -un)}" "${HOSTNAME%%.*}" "$p"
}
[[ $TERM != dumb ]] && PROMPT_COMMAND="__set_title${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# ---------- Fallback prompt (only used when starship is not installed) ----------
if ! command -v starship >/dev/null 2>&1; then
  PROMPT_DIRTRIM=3
  __prompt() {
    local rc=$? who="" git="" st="" arrow='\[\e[32m\]' b
    [[ -n ${SSH_CONNECTION-} ]] && who='\[\e[33m\]\u@\h\[\e[0m\] '
    b=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) \
      && git=" \[\e[35m\]($b)\[\e[0m\]"
    if (( rc )); then st="\[\e[31m\]✘ $rc\[\e[0m\] "; arrow='\[\e[31m\]'; fi
    PS1="\n${who}${st}\[\e[1;36m\]\w\[\e[0m\]${git}\n${arrow}❯\[\e[0m\] "
  }
  PROMPT_COMMAND="__prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"   # first, so $? is still the last command's
fi
