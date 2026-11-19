#!/usr/bin/env bash
# Installs the tools these dotfiles use. Supports Homebrew, apt, dnf and pacman.
#
#   ./install-deps.sh          install everything
#   ./install-deps.sh --ble    also install ble.sh (bash autosuggestions + highlighting)
set -euo pipefail

WITH_BLE=0
for a in "$@"; do
  case $a in
    --ble)    WITH_BLE=1 ;;
    -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $a"; exit 1 ;;
  esac
done

install_starship() {
  command -v starship >/dev/null && return 0
  local a=n
  read -rp "Install starship via its official script? [y/N] " a || true
  [[ $a == [yY]* ]] && curl -sS https://starship.rs/install.sh | sh
  return 0
}

if command -v brew >/dev/null; then
  brew install stow zsh bash bash-completion@2 tmux neovim git starship zoxide fzf eza bat ripgrep fd \
               zsh-autosuggestions zsh-syntax-highlighting tree
  brew install --cask font-jetbrains-mono-nerd-font || echo "Install a Nerd Font manually."
elif command -v apt-get >/dev/null; then
  sudo apt-get update
  sudo apt-get install -y stow zsh bash-completion tmux neovim git curl unzip tree fzf ripgrep fd-find bat zoxide \
                          zsh-autosuggestions zsh-syntax-highlighting
  sudo apt-get install -y eza || echo "eza not in your repos; skipping (ls falls back to plain ls)."
  install_starship
  echo "Get a Nerd Font (e.g. JetBrainsMono) from https://www.nerdfonts.com/font-downloads"
elif command -v dnf >/dev/null; then
  sudo dnf install -y stow zsh bash-completion tmux neovim git curl unzip tree fzf ripgrep fd-find bat zoxide \
                      zsh-autosuggestions zsh-syntax-highlighting
  sudo dnf install -y eza || echo "eza not in your repos; skipping (ls falls back to plain ls)."
  install_starship
  echo "Get a Nerd Font (e.g. JetBrainsMono) from https://www.nerdfonts.com/font-downloads"
elif command -v pacman >/dev/null; then
  sudo pacman -S --needed stow zsh bash-completion tmux neovim git fzf ripgrep fd bat eza zoxide starship tree unzip \
                          zsh-autosuggestions zsh-syntax-highlighting ttf-jetbrains-mono-nerd
else
  echo "Unsupported package manager; install the tools listed in README.md manually."; exit 1
fi

# ---- sanity checks ----
if command -v nvim >/dev/null; then
  v=$(nvim --version | sed -n '1s/[^0-9]*\([0-9]*\.[0-9]*\).*/\1/p')
  if [[ -n $v ]] && [[ $(printf '%s\n0.9\n' "$v" | sort -V | head -n1) != 0.9 ]]; then
    echo "WARNING: Neovim $v is older than 0.9, so the plugins in nvim/lua/plugins.lua are skipped."
    echo "         Install a newer one: https://github.com/neovim/neovim/releases (or snap/flatpak/brew)."
  fi
fi
if command -v tmux >/dev/null; then
  v=$(tmux -V | sed 's/[^0-9.]//g')
  [[ $(printf '%s\n3.2\n' "$v" | sort -V | head -n1) == 3.2 ]] || echo "WARNING: tmux $v is older than 3.2; truecolor may not work."
fi

# ---- optional: ble.sh for bash ----
if [[ $WITH_BLE -eq 1 ]]; then
  command -v make >/dev/null && command -v gawk >/dev/null || echo "ble.sh needs make and gawk; install them first."
  tmp=$(mktemp -d)
  git clone --recursive --depth 1 --shallow-submodules https://github.com/akinomyoga/ble.sh.git "$tmp/ble.sh"
  make -C "$tmp/ble.sh" install PREFIX="$HOME/.local"
  rm -rf "$tmp"
  echo "ble.sh installed to ~/.local/share/blesh (the bash config loads it automatically)."
fi

case ${SHELL##*/} in
  zsh|bash) ;;
  *) echo "Pick a login shell: chsh -s \"$(command -v zsh)\"   (or bash)" ;;
esac
echo "Dependencies installed. Next: ./install.sh"
