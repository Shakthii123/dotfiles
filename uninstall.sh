#!/usr/bin/env bash
# Remove everything this repo installed into $HOME.
#
#   ./uninstall.sh              show what will be removed, ask, then remove the links
#   ./uninstall.sh -n           dry run: only show what would happen
#   ./uninstall.sh -y           no questions
#   ./uninstall.sh --restore    also move <file>.bak backups back into place
#   ./uninstall.sh --purge      also delete tool data (tmux/nvim plugins, caches)
#
# Only symlinks that point into this repo are removed (found directly, so it also works
# when `stow -D` fails or the repo was moved). Real files, your shell history and the
# repo itself are never deleted.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$REPO"
DRY=0; YES=0; RESTORE=0; PURGE=0
for a in "$@"; do
  case $a in
    -n|--dry-run) DRY=1 ;;
    -y|--yes)     YES=1 ;;
    --restore)    RESTORE=1 ;;
    --purge)      PURGE=1 ;;
    -h|--help)    sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $a (try --help)"; exit 1 ;;
  esac
done

resolve() {
  readlink -f "$1" 2>/dev/null || realpath -m "$1" 2>/dev/null ||
    python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$1"
}
confirm() { [[ $YES -eq 1 ]] && return 0; local a; read -rp "$1 [y/N] " a; [[ $a == [yY]* ]]; }
run() { if [[ $DRY -eq 1 ]]; then echo "  would run: $*"; else "$@"; fi; }

# A link is "ours" if it resolves into this repo, or (repo moved/renamed) if its
# target text ends in <package>/<path>, the layout Stow creates.
is_ours() {
  [[ -L $1 ]] || return 1
  local raw res
  raw=$(readlink "$1"); res=$(resolve "$1")
  [[ $res == "$REPO"/* ]] && return 0
  [[ $raw == */"$2" ]] && return 0
  return 1
}

LINKS=()
add_link() {
  local x
  for x in ${LINKS[@]+"${LINKS[@]}"}; do [[ $x == "$1" ]] && return 0; done
  LINKS+=("$1")
}

# ---- 1. find our symlinks (handles folded directory links like ~/.config/nvim) ----
for p in */; do
  p=${p%/}
  while IFS= read -r -d '' f; do
    rel=${f#"$p"/}
    acc=""
    IFS=/ read -ra parts <<<"$rel"
    for part in "${parts[@]}"; do
      acc="${acc:+$acc/}$part"
      if is_ours "$HOME/$acc" "$p/$acc"; then add_link "$HOME/$acc"; break; fi
    done
  done < <(find "$p" \( -type f -o -type l \) -print0)
done

echo "Repo: $REPO"
if [[ ${#LINKS[@]} -eq 0 ]]; then
  echo "No links into this repo were found."
else
  echo "Links to remove:"
  for l in "${LINKS[@]}"; do echo "  $l -> $(readlink "$l")"; done
  if [[ $DRY -eq 1 ]] || confirm "Remove these ${#LINKS[@]} links?"; then
    for l in "${LINKS[@]}"; do run rm "$l"; done
  else
    echo "Skipped removing links."
  fi
fi

# ---- 2. restore .bak backups made by install.sh ----
BAKS=()
for p in */; do
  p=${p%/}
  while IFS= read -r -d '' f; do
    t="$HOME/${f#"$p"/}"
    if { [[ -e $t.bak ]] || [[ -L $t.bak ]]; } && [[ ! -e $t && ! -L $t ]]; then BAKS+=("$t"); fi
  done < <(find "$p" \( -type f -o -type l \) -print0)
done
if [[ ${#BAKS[@]} -gt 0 ]]; then
  echo "Backups that can be restored:"
  for t in "${BAKS[@]}"; do echo "  $t.bak -> $t"; done
  # restore with --restore, or when asked interactively (never silently with -y)
  if [[ $RESTORE -eq 1 ]] || { [[ $DRY -eq 0 && $YES -eq 0 ]] && confirm "Restore them?"; }; then
    for t in "${BAKS[@]}"; do run mv "$t.bak" "$t"; done
  else
    echo "  (not restored: use --restore to put them back)"
  fi
fi

# ---- 3. optional: tool data and caches ----
if [[ $PURGE -eq 1 ]]; then
  PURGE_PATHS=("$HOME/.tmux/plugins" "$HOME/.local/share/tmux" "$HOME/.local/share/nvim"
               "$HOME/.local/state/nvim" "$HOME/.cache/nvim" "$HOME/.cache/zsh-compcache"
               "$HOME/.cache/zsh" "$HOME/.local/state/zsh"
               "$HOME"/.cache/zcompdump*)
  FOUND=()
  for d in "${PURGE_PATHS[@]}"; do [[ -e $d ]] && FOUND+=("$d"); done
  if [[ ${#FOUND[@]} -eq 0 ]]; then
    echo "No plugin data or caches to purge."
  else
    echo "Tool data to delete:"; printf '  %s\n' "${FOUND[@]}"
    if [[ $DRY -eq 1 ]] || confirm "Delete these?"; then
      for d in "${FOUND[@]}"; do run rm -rf "$d"; done
    fi
  fi
fi

echo
[[ $DRY -eq 1 ]] && echo "Dry run finished: nothing was changed." || echo "Done."
echo "Open a new terminal. If zsh shows its first-run menu, press q."
echo "Left alone: this repo, ~/.zsh_history, ~/.zshrc.local, ~/.config/git/config.local."
echo "Reinstall any time with ./install.sh"
