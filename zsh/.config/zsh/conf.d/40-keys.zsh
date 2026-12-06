# More keys and widgets. Type `zkeys` for the cheat sheet.
# (Keys from .zshrc and 10-options.zsh are not repeated here.)

KEYTIMEOUT=20                      # wait 0.2 s (default 0.4 s) after Esc before treating it as a key

# ---------- Pasting ----------
zle_highlight=('paste:none')       # do not highlight pasted text
autoload -Uz bracketed-paste-url-magic
zle -N bracketed-paste bracketed-paste-url-magic   # pasted URLs are quoted, so ? & # do not break them

# ---------- History ----------
bindkey '^p' up-line-or-beginning-search           # Ctrl-p / Ctrl-n behave like Up / Down
bindkey '^n' down-line-or-beginning-search
bindkey ' '  magic-space                           # space after !! or !$ expands it in place

# ---------- Alt-s: put sudo in front (again: take it off); empty line = previous command ----------
sudo-toggle() {
  [[ -z $BUFFER ]] && LBUFFER="${history[$((HISTCMD - 1))]}"
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER="${BUFFER#sudo }"
    (( CURSOR = CURSOR > 5 ? CURSOR - 5 : 0 ))
  else
    BUFFER="sudo $BUFFER"
    (( CURSOR += 5 ))
  fi
}
zle -N sudo-toggle; bindkey '^[s' sudo-toggle

# ---------- Alt-Up / Alt-Down: cd .. / cd - (what you had typed is kept for the next prompt) ----------
cd-up()   { zle push-line; BUFFER=' cd ..'; zle accept-line; }
cd-back() { zle push-line; BUFFER=' cd -';  zle accept-line; }
zle -N cd-up;   bindkey '^[[1;3A' cd-up
zle -N cd-back; bindkey '^[[1;3B' cd-back

# ---------- Ctrl-x shortcuts ----------
# Ctrl-x a: expand the alias under the cursor (see what it really runs)
zle -C alias-expansion complete-word _generic
zstyle ':completion:alias-expansion:*' completer _expand_alias
bindkey '^xa' alias-expansion

# Ctrl-x Ctrl-y: copy the command line to the clipboard (uses `copy` from 30-functions.zsh)
copy-command-line() { print -rn -- "$BUFFER" | copy; zle -M "command line copied to the clipboard"; }
zle -N copy-command-line; bindkey '^x^y' copy-command-line

# Ctrl-x l: list the current folder without losing the line you are typing
list-here() { zle -I; print; ls; zle reset-prompt; }
zle -N list-here; bindkey '^xl' list-here

# Ctrl-x r: restart zsh to pick up config changes
reload-zsh() { BUFFER=' exec zsh'; zle accept-line; }
zle -N reload-zsh; bindkey '^xr' reload-zsh

# ---------- Ctrl-x g <letter>: fuzzy git pickers that insert the result on the command line ----------
#   b branches   h commits   f changed files   s stashes   t tags      (Tab = multi-select)
if (( $+commands[fzf] )); then
  _fzf_git_guard() { git rev-parse --git-dir >/dev/null 2>&1 || { zle -M "not inside a git repository"; return 1; }; }
  _fzf_git_hash='[a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9]*'

  fzf-git-branches() {
    _fzf_git_guard || return
    local item out=""; local -a sel
    sel=(${(f)"$(git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/heads refs/remotes \
      | grep -v '/HEAD$' \
      | fzf --multi --prompt='branch> ' --preview 'git log --oneline --graph --color=always -20 {}')"})
    for item in "${sel[@]}"; do out+="${(q)item} "; done
    LBUFFER+=$out; zle reset-prompt
  }

  fzf-git-hashes() {
    _fzf_git_guard || return
    local line out=""; local -a sel
    sel=(${(f)"$(git log --graph --color=always --format='%C(auto)%h%d %s %C(black)%C(bold)%cr' -300 \
      | fzf --ansi --no-sort --multi --prompt='commit> ' \
            --preview "git show --color=always \$(printf '%s\n' {} | grep -o '$_fzf_git_hash' | head -1)")"})
    for line in "${sel[@]}"; do
      [[ $line =~ '[a-f0-9]{7,}' ]] && out+="$MATCH "
    done
    LBUFFER+=$out; zle reset-prompt
  }

  fzf-git-files() {
    _fzf_git_guard || return
    local line out=""; local -a sel
    sel=(${(f)"$(git -c core.quotePath=false status --short \
      | fzf --multi --prompt='file> ' \
            --preview '(git diff --color=always -- {2..}; git diff --cached --color=always -- {2..}) 2>/dev/null | head -200')"})
    for line in "${sel[@]}"; do
      line=${line:3}                              # drop the two status letters and the space
      [[ $line == *' -> '* ]] && line=${line##* -> }   # renames: keep the new name
      out+="${(q)line} "
    done
    LBUFFER+=$out; zle reset-prompt
  }

  fzf-git-stashes() {
    _fzf_git_guard || return
    local line out=""; local -a sel
    sel=(${(f)"$(git stash list \
      | fzf --multi --prompt='stash> ' --delimiter=: --preview 'git stash show -p --color=always {1}')"})
    for line in "${sel[@]}"; do out+="${(q)${line%%:*}} "; done
    LBUFFER+=$out; zle reset-prompt
  }

  fzf-git-tags() {
    _fzf_git_guard || return
    local item out=""; local -a sel
    sel=(${(f)"$(git tag --sort=-creatordate \
      | fzf --multi --prompt='tag> ' --preview 'git show --color=always {} | head -60')"})
    for item in "${sel[@]}"; do out+="${(q)item} "; done
    LBUFFER+=$out; zle reset-prompt
  }

  zle -N fzf-git-branches; bindkey '^xgb' fzf-git-branches
  zle -N fzf-git-hashes;   bindkey '^xgh' fzf-git-hashes
  zle -N fzf-git-files;    bindkey '^xgf' fzf-git-files
  zle -N fzf-git-stashes;  bindkey '^xgs' fzf-git-stashes
  zle -N fzf-git-tags;     bindkey '^xgt' fzf-git-tags
fi

# ---------- zkeys: cheat sheet of every shortcut ----------
zkeys() {
  command cat <<'EOF'
MOVE / EDIT
  Up / Down, Ctrl-p / Ctrl-n   history search for what you typed
  Ctrl-Left/Right, Alt-Left/Right   jump by word
  Alt-.                  paste the last argument of the previous command
  Alt-h                  open the man page of the command on the line (also: help git commit)
  Ctrl-x Ctrl-e          edit the line in $EDITOR
  Ctrl-x Ctrl-y          copy the line to the clipboard
  Ctrl-x a               expand the alias under the cursor
  Ctrl-x l               list this folder, keep the line
  Alt-s                  toggle `sudo` in front (empty line = previous command)
  Space after !! or !$   expands it in place
  Ctrl-z                 on an empty prompt: bring the suspended job back
  Tab / Shift-Tab        complete forward / backward

DIRECTORIES
  Alt-Up / Alt-Down      cd .. / cd -
  Alt-c                  fuzzy cd (fzf)             z name / zi   frecent dirs (zoxide)
  mark [name]            bookmark this folder       jump [name]   go to a bookmark (cd ~name)
  marks / unmark name    list / remove bookmarks    d             directory stack (cd -N)

FUZZY (fzf)
  Ctrl-r                 history       Ctrl-t   files with preview
  Ctrl-x g b             git branches  Ctrl-x g h   commits     Ctrl-x g f   changed files
  Ctrl-x g s             stashes       Ctrl-x g t   tags        (Tab = select several)

MORE (80-extras.zsh)
  Ctrl-Space             accept the grey autosuggestion
  Ctrl-x d / Ctrl-x p    insert today's date / the current folder
  Ctrl-x Ctrl-l/g/j      append  | less  /  | grep -i  /  | jq .
  Ctrl-x 2               append  2>&1
  fssh   frg pat   gcof   gbd   gbclean   retry cmd   waitport host port   sizeof   showpath   fenv

SHELL
  Ctrl-x r               restart zsh   (also: reload)
  zedit [name]           edit a zsh config file     dots   cd to the dotfiles repo
  ztime [n]              average startup time       autols   toggle ls after every cd
EOF
}
