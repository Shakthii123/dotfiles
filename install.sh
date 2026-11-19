#!/usr/bin/env bash
# Usage: ./install.sh [package ...]   (default: all packages)
#
# Before stowing, anything in the way is dealt with so Stow never aborts:
#   * a real file                           -> moved to <file>.bak
#   * a link left by another copy of this repo (old folder, folded dir link)
#                                           -> removed
#   * any other symlink (file or directory) -> moved to <name>.bak (the link itself)
# Nothing is ever moved or changed *through* a symlink, so other folders stay intact.
#
#   ./install.sh -l            list packages
#   ./install.sh -h            this help
# Packages are linked file by file (stow --no-folding), so files you add later under
# ~/.config/... stay in $HOME instead of landing inside this repo.
set -euo pipefail
cd "$(dirname "$0")"

ALL=(zsh bash starship tmux git bat ripgrep nvim alacritty kitty)
case "${1-}" in
  -h|--help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  -l|--list) printf '%s\n' "${ALL[@]}"; exit 0 ;;
esac
command -v stow >/dev/null || { echo "Install GNU stow first."; exit 1; }
mkdir -p ~/.config/git ~/.cache
pkgs=("$@")
[[ ${#pkgs[@]} -eq 0 ]] && pkgs=("${ALL[@]}")

backup() {   # move $1 aside without overwriting an existing .bak
  local dest="$1.bak"
  if [[ -e $dest || -L $dest ]]; then dest="$1.bak.$(date +%Y%m%d%H%M%S)"; fi
  echo "Backing up $1 -> $dest"
  mv "$1" "$dest"
}

for p in "${pkgs[@]}"; do
  [[ -d $p ]] || { echo "No such package: $p"; exit 1; }
  while IFS= read -r -d '' f; do
    rel="${f#"$p"/}"
    IFS=/ read -ra parts <<<"$rel"
    n=${#parts[@]}; i=0; acc=""
    for part in "${parts[@]}"; do
      i=$((i+1))
      acc="${acc:+$acc/}$part"
      target="$HOME/$acc"
      if [[ -L $target ]]; then
        # already a link into this very repo? then nothing to do
        [[ "$(readlink -f "$target")" == "$(readlink -f "$p/$acc")" ]] && break
        raw="$(readlink "$target")"
        if [[ $raw == */"$p/$acc" ]]; then
          echo "Removing stale link $target -> $raw"
          rm "$target"
        else
          backup "$target"
        fi
        break
      elif [[ -e $target && $i -eq $n ]]; then
        backup "$target"      # real file in the way
      fi
    done
  done < <(find "$p" \( -type f -o -type l \) -print0)
  echo "Stowing $p"
  stow -v --restow --no-folding --target="$HOME" "$p"
done

echo
echo "Done. Next steps:"
echo "  1. Put your git name/email in ~/.config/git/config.local (see README step 5)"
echo "  2. Open a new terminal (or run: exec \$SHELL -l)"
[[ " ${pkgs[*]} " == *" tmux "* ]] && echo "  3. First tmux start installs plugins; if not, press prefix + I"
true
