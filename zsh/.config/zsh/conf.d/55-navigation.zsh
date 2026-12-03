# Moving around: remembered directory stack, bookmarks, config shortcuts.
autoload -Uz add-zsh-hook

_zsh_state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/zsh
[[ -d $_zsh_state_dir ]] || command mkdir -p "$_zsh_state_dir"

# ---------- Directory stack that survives closing the terminal ----------
# `d` lists it, `cd -2` / `cd ~2` jump into it (AUTO_PUSHD is set in .zshrc).
DIRSTACKSIZE=20
_zsh_dirs_file=$_zsh_state_dir/dirs
if [[ -r $_zsh_dirs_file ]]; then
  for _d in ${(f)"$(<$_zsh_dirs_file)"}; do
    [[ -d $_d && $_d != $PWD ]] && dirstack+=("$_d")
  done
  unset _d
fi
_zsh_save_dirstack() { print -lr -- "$PWD" "${dirstack[@]}" >| "$_zsh_dirs_file"; }
add-zsh-hook chpwd _zsh_save_dirstack

# ---------- Bookmarks: mark, jump, marks, unmark ----------
# A bookmark is a zsh named directory, so `cd ~name`, `ls ~name/src` and Tab all work.
# They are stored in ~/.config/zsh/marks.local (not tracked by git).
ZSH_MARKS_FILE=${ZSH_MARKS_FILE:-$HOME/.config/zsh/marks.local}

if [[ -r $ZSH_MARKS_FILE ]]; then
  while IFS='=' read -r _n _p; do
    [[ -n $_n && -d $_p ]] && hash -d -- "$_n=$_p"
  done < "$ZSH_MARKS_FILE"
  unset _n _p
fi

mark() {           # mark [name]   bookmark the current folder (default name: the folder's name)
  local name=${1:-${PWD:t}} l
  local -a lines kept
  [[ $name =~ '^[A-Za-z0-9_.-]+$' ]] || { echo "mark: use letters, digits, _ . - in the name"; return 1; }
  command mkdir -p -- "${ZSH_MARKS_FILE:h}"
  [[ -r $ZSH_MARKS_FILE ]] && lines=("${(@f)$(<$ZSH_MARKS_FILE)}")
  for l in "${lines[@]}"; do
    [[ -n $l && $l != "$name="* ]] && kept+=("$l")
  done
  kept+=("$name=$PWD")
  print -lr -- "${kept[@]}" >| "$ZSH_MARKS_FILE"
  hash -d -- "$name=$PWD"
  echo "mark: ~$name -> $PWD"
}

unmark() {         # unmark <name>   remove a bookmark
  local name=$1 l
  local -a lines kept
  [[ -n $name ]] || { echo "usage: unmark <name>"; return 1; }
  [[ -r $ZSH_MARKS_FILE ]] && lines=("${(@f)$(<$ZSH_MARKS_FILE)}")
  for l in "${lines[@]}"; do
    [[ -n $l && $l != "$name="* ]] && kept+=("$l")
  done
  print -lr -- "${kept[@]}" >| "$ZSH_MARKS_FILE"
  unhash -d -- "$name" 2>/dev/null
  echo "unmark: removed $name"
}

marks() {          # marks   list the bookmarks
  if [[ -s $ZSH_MARKS_FILE ]]; then sed 's/=/  ->  /' "$ZSH_MARKS_FILE"
  else echo "no bookmarks yet (go to a folder and run: mark [name])"; fi
}

jump() {           # jump [name]   cd to a bookmark; without a name, pick one with fzf
  local name=$1
  if [[ -z $name ]]; then
    (( $+commands[fzf] )) && [[ -s $ZSH_MARKS_FILE ]] || { marks; return 1; }
    name=$(sed 's/=/  /' "$ZSH_MARKS_FILE" | fzf --prompt='jump> ' | awk '{print $1}')
    [[ -n $name ]] || return 0
  fi
  local dir=${nameddirs[$name]}
  [[ -n $dir ]] || { echo "jump: no bookmark named '$name'"; return 1; }
  cd -- "$dir"
}

_zsh_mark_names() { compadd -- ${(k)nameddirs}; }
(( $+functions[compdef] )) && compdef _zsh_mark_names jump unmark

# ---------- ls after every cd (off by default: add `ZSH_AUTO_LS=1` to ~/.zshrc.local, or run `autols`) ----------
_zsh_auto_ls() { [[ -o interactive ]] && ls; }
[[ -n ${ZSH_AUTO_LS-} ]] && add-zsh-hook chpwd _zsh_auto_ls
autols() {         # autols   switch "ls after every cd" on or off
  if (( ${chpwd_functions[(Ie)_zsh_auto_ls]} )); then
    add-zsh-hook -d chpwd _zsh_auto_ls; echo "auto-ls: off"
  else
    add-zsh-hook chpwd _zsh_auto_ls; echo "auto-ls: on"
  fi
}

# ---------- The dotfiles themselves ----------
dots() {           # dots   cd to the dotfiles repo (found through the ~/.zshrc symlink)
  [[ -L ~/.zshrc ]] || { echo "dots: ~/.zshrc is not a symlink, so the repo cannot be found"; return 1; }
  local f=~/.zshrc
  f=${f:A}                       # resolve the link: <repo>/zsh/.zshrc
  cd -- "${f:h:h}"
}

zedit() {          # zedit [name]   edit .zshrc, .zshenv, extra.zsh or a conf.d file (no name: pick with fzf)
  local pat=$1 f
  local -a files hit
  files=(~/.zshenv ~/.zshrc ~/.config/zsh/extra.zsh ~/.config/zsh/conf.d/*.zsh(N))
  if [[ -n $pat ]]; then
    hit=(${(M)files:#*${pat}*})
    f=$hit[1]
  elif (( $+commands[fzf] )); then
    f=$(print -lr -- $files | fzf --prompt='edit> ')
  else
    print -lr -- $files; return 0
  fi
  [[ -n $f ]] && ${EDITOR:-vi} -- "$f"
}

ztime() {          # ztime [n]   average start-up time of an interactive zsh (default 5 runs)
  zmodload zsh/datetime 2>/dev/null
  local n=${1:-5} i t0=$EPOCHREALTIME
  for (( i = 0; i < n; i++ )); do command zsh -i -c exit >/dev/null 2>&1; done
  printf 'average start-up: %.0f ms over %d runs\n' $(( (EPOCHREALTIME - t0) * 1000 / n )) $n
}
