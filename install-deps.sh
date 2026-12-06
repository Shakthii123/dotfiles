#!/usr/bin/env bash
# Installs the tools these dotfiles use. Supports Homebrew, apt, dnf, pacman and Amazon Linux 2023.
#
#   ./install-deps.sh          install everything
#   ./install-deps.sh --ble    also install ble.sh (bash autosuggestions + highlighting)
#   ./install-deps.sh --extras also install the optional zsh plugins fzf-tab and zsh-completions
set -euo pipefail

WITH_BLE=0
WITH_EXTRAS=0
for a in "$@"; do
  case $a in
    --ble)    WITH_BLE=1 ;;
    --extras) WITH_EXTRAS=1 ;;
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $a"; exit 1 ;;
  esac
done

install_starship() {       # install_starship [bin-dir]   (default: the script's own choice, needs sudo)
  command -v starship >/dev/null && return 0
  local a=n
  read -rp "Install starship via its official script? [y/N] " a || true
  if [[ $a == [yY]* ]]; then
    if [[ -n ${1:-} ]]; then curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$1"
    else curl -sS https://starship.rs/install.sh | sh; fi
  fi
  return 0
}

# git-clone a zsh plugin into ~/.local/share/zsh/plugins (updates it when already there)
clone_plugin() {           # clone_plugin <name> <git-url>
  local dest="$HOME/.local/share/zsh/plugins/$1"
  if [[ -d $dest/.git ]]; then git -C "$dest" pull -q --ff-only || true; return 0; fi
  mkdir -p "${dest%/*}"
  git clone -q --depth 1 "$2" "$dest" && echo "  cloned $1" || echo "  could not clone $1"
}

# ---------- Amazon Linux 2023 ----------
# AL2023 has no EPEL and lacks several tools (bat, fd, eza, often stow and a recent Neovim), and a single
# missing name makes `dnf install` abort. So: install what dnf has, then fetch the rest from each
# project's latest GitHub release into ~/.local/bin (x86_64 and Graviton/aarch64).
OS_RELEASE=${OS_RELEASE:-/etc/os-release}
os_field() { [[ -r $OS_RELEASE ]] && ( . "$OS_RELEASE"; printf '%s' "${!1:-}" ); return 0; }
is_amazon_linux() { [[ $(os_field ID) == amzn ]]; }

gh_urls() {                # every file of the latest release of <owner/repo>
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" \
    | grep -o '"browser_download_url": *"[^"]*"' | sed 's/.*"\(https[^"]*\)"$/\1/'
}

gh_pick() {                # gh_pick <owner/repo> [regex]   best Linux .tar.gz for this CPU (musl builds first)
  local repo=$1 re=${2:-} urls linux
  urls=$(gh_urls "$repo") || return 1
  if [[ -n $re ]]; then
    printf '%s\n' "$urls" | grep -E "$re" | sed -n 1p || true
  else
    linux=$(printf '%s\n' "$urls" | grep -iE 'linux' | grep -E "$ARCH_RE" | grep -E '\.tar\.gz$' | grep -viE 'no_libgit' || true)
    { printf '%s\n' "$linux" | grep -i musl || true; printf '%s\n' "$linux"; } | sed -n 1p
  fi
}

gh_install_bin() {         # gh_install_bin <command> <owner/repo>   skipped when the command already exists
  local bin=$1 repo=$2 url tmp f
  command -v "$bin" >/dev/null && return 0
  url=$(gh_pick "$repo") || url=""
  if [[ -z $url ]]; then echo "  no Linux $ARCH download found for $bin; install it by hand."; return 0; fi
  tmp=$(mktemp -d)
  if curl -fsSL "$url" -o "$tmp/pkg.tar.gz" && tar -xzf "$tmp/pkg.tar.gz" -C "$tmp"; then
    f=$(find "$tmp" -type f -name "$bin" -print -quit)
    if [[ -n $f ]]; then install -m 0755 "$f" "$HOME/.local/bin/$bin" && echo "  installed $bin"
    else echo "  $bin was not inside the download"; fi
  else
    echo "  download of $bin failed"
  fi
  rm -rf "$tmp"
}

nvim_ok() {                # a Neovim of at least 0.9 is on PATH
  command -v nvim >/dev/null || return 1
  local v; v=$(nvim --version | sed -n '1s/[^0-9]*\([0-9]*\.[0-9]*\).*/\1/p')
  [[ -n $v && $(printf '%s\n0.9\n' "$v" | sort -V | sed -n 1p) == 0.9 ]]
}

install_nvim() {           # official tarball into ~/.local/share, linked as ~/.local/bin/nvim
  nvim_ok && return 0
  local url tmp top
  url=$(gh_pick neovim/neovim "$NVIM_RE") || url=""
  if [[ -z $url ]]; then echo "  no Neovim download found; get it from https://github.com/neovim/neovim/releases"; return 0; fi
  tmp=$(mktemp -d)
  if curl -fsSL "$url" -o "$tmp/nvim.tar.gz"; then
    top=$(tar -tzf "$tmp/nvim.tar.gz" | sed -n 's|^\(\./\)\{0,1\}\(nvim[^/]*\)/.*|\2|p' | sed -n 1p)
    if [[ $top == nvim* ]]; then
      rm -rf "$HOME/.local/share/$top"
      tar -xzf "$tmp/nvim.tar.gz" -C "$HOME/.local/share"
      ln -sfn "$HOME/.local/share/$top/bin/nvim" "$HOME/.local/bin/nvim"
      echo "  installed Neovim ($top)"
    else
      echo "  unexpected Neovim archive layout; install it by hand."
    fi
  else
    echo "  download of Neovim failed"
  fi
  rm -rf "$tmp"
}

install_stow() {           # GNU Stow is a Perl script: build it from the official source into ~/.local
  command -v stow >/dev/null && return 0
  local tmp file
  tmp=$(mktemp -d)
  file=$(curl -fsSL https://ftp.gnu.org/gnu/stow/ | grep -o 'stow-[0-9][0-9.]*\.tar\.gz' | sort -uV | tail -n 1 || true)
  if [[ -n $file ]] && curl -fsSL "https://ftp.gnu.org/gnu/stow/$file" | tar -xz -C "$tmp"; then
    if ( cd "$tmp"/stow-*/ && ./configure --prefix="$HOME/.local" >/dev/null && make install >/dev/null ); then
      echo "  built stow from $file"
    else
      echo "  building stow failed (needs perl and make)."
    fi
  else
    echo "  could not download stow from ftp.gnu.org."
  fi
  rm -rf "$tmp"
}

install_amazon_linux() {
  local ver arch SUDO=sudo
  ver=$(os_field VERSION_ID)
  if [[ $ver != 2023* ]]; then
    echo "Amazon Linux $ver is not supported. Amazon Linux 2 reached end of support on 2026-06-30 and its old"
    echo "glibc cannot run current Neovim and other tools. Please use Amazon Linux 2023."
    exit 1
  fi
  (( EUID == 0 )) && SUDO=""
  if [[ -n $SUDO ]] && ! command -v sudo >/dev/null; then echo "sudo is needed (or run this as root)."; exit 1; fi

  arch=$(uname -m)
  case $arch in
    x86_64)  ARCH=x86_64;  ARCH_RE='(x86_64|amd64)';   NVIM_RE='nvim-linux(-x86_64|64)\.tar\.gz$' ;;
    aarch64) ARCH=aarch64; ARCH_RE='(aarch64|arm64)';  NVIM_RE='nvim-linux-(arm64|aarch64)\.tar\.gz$' ;;
    *) echo "Unsupported CPU: $arch"; exit 1 ;;
  esac
  mkdir -p "$HOME/.local/bin" "$HOME/.local/share"
  export PATH="$HOME/.local/bin:$PATH"

  echo "==> dnf packages (anything AL2023 does not have is skipped and fetched below)"
  # strict=0: skip unknown names instead of aborting. curl is left alone (AL2023 ships curl-minimal).
  $SUDO dnf install -y --setopt=strict=0 zsh git tmux tree unzip tar gzip findutils which bash-completion \
        util-linux-user perl make bzip2 perl-Test-Output perl-IO-stringy \
        stow neovim fzf ripgrep zoxide bat fd-find eza zsh-autosuggestions zsh-syntax-highlighting || true
  command -v curl >/dev/null || $SUDO dnf install -y curl-minimal || true

  echo "==> tools missing from the AL2023 repositories (GitHub releases, $ARCH)"
  gh_install_bin fzf     junegunn/fzf
  gh_install_bin rg      BurntSushi/ripgrep
  gh_install_bin fd      sharkdp/fd
  gh_install_bin bat     sharkdp/bat
  gh_install_bin eza     eza-community/eza
  gh_install_bin zoxide  ajeetdsouza/zoxide
  install_nvim
  install_stow
  install_starship "$HOME/.local/bin"

  echo "==> zsh plugins"
  [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] \
    || clone_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions
  [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] \
    || clone_plugin zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting

  local missing=() c
  for c in zsh git stow tmux nvim; do command -v "$c" >/dev/null || missing+=("$c"); done
  if (( ${#missing[@]} )); then echo "Still missing: ${missing[*]}"; fi
  for c in zsh git stow; do
    command -v "$c" >/dev/null || { echo "Cannot continue without $c."; exit 1; }
  done
  echo "No Nerd Font is needed on the server: install JetBrainsMono Nerd Font on the computer you connect FROM."
}

if command -v brew >/dev/null; then
  brew install stow zsh bash bash-completion@2 tmux neovim git starship zoxide fzf eza bat ripgrep fd \
               zsh-autosuggestions zsh-syntax-highlighting tree
  brew install --cask font-jetbrains-mono-nerd-font || echo "Install a Nerd Font manually."
elif is_amazon_linux; then
  install_amazon_linux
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

if [[ $WITH_EXTRAS -eq 1 ]]; then
  echo "==> optional zsh plugins"
  clone_plugin fzf-tab https://github.com/Aloxaf/fzf-tab
  clone_plugin zsh-completions https://github.com/zsh-users/zsh-completions
  echo "  run \`rebuild-completions\` once in zsh."
fi

if is_amazon_linux; then
  echo "Amazon Linux: tools live in ~/.local/bin (open a new shell, or run: export PATH=\"\$HOME/.local/bin:\$PATH\")."
  echo "To make zsh your login shell:  sudo chsh -s \"$(command -v zsh)\" \"${USER:-$(id -un)}\"   (then log out and back in; bash works too)."
else
  case ${SHELL##*/} in
    zsh|bash) ;;
    *) echo "Pick a login shell: chsh -s \"$(command -v zsh)\"   (or bash)" ;;
  esac
fi
echo "Dependencies installed. Next: ./install.sh"
