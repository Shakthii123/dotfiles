# Changelog

## Fixed
- **bash/.bashrc**: removed pasted-in `git clone ble.sh` / `make` / `source ble.sh` lines that ran
  (and failed offline) on every shell start; removed the `command 0v batcat` typo, the unconditional
  `alias cat='bat'` / `alias less='bat'` (broke `cat`/`less` when bat is not installed), the
  `lta='tree'` override and the repeated `..`, `autocd` and readline bindings.
- **install.sh**: removed a stray block at the end that ran `sudo apt-get install make` and exited
  with an error on Homebrew/pacman systems. Packages are now linked with `--no-folding` so files you
  add under `~/.config/...` stay out of the repo. Added `-h` and `-l`.
- **zsh/.config/zsh/extra.zsh.bak**: stray backup file inside the stow package (it was being
  symlinked into `~/.config/zsh/`). Deleted; `*.bak*` is now git-ignored.
- **README**: troubleshooting referred to `rebuild-completions`, `ZSH_PROFILE` and `compinit -C`,
  which did not exist; they are implemented now. Fixed the zsh alias list (`tree` -> `lta`).
- **ripgrep**: `--glob=!.git/*` only skipped the top-level `.git`; now `!**/.git/*`.
- **.zshenv**: PATH no longer accumulates duplicates in nested shells.
- **install-deps.sh**: added dnf, Intel-mac plugin paths, Neovim/tmux version warnings, `--ble`.
- **uninstall.sh**: `--help` output and cache purge list.

## Added
- **zsh/conf.d/80-extras.zsh**: auto `.venv`, mise hook, Ctrl-Space accept, line helpers, `fssh`, `frg`, `gcof`, `gbd`, `gbclean`, `retry`, `waitport`, `sizeof`, `showpath`, `fenv`; `zkeys` lists them.
- **Amazon Linux 2023 support** in `install-deps.sh` (x86_64 and Graviton): dnf packages with
  `strict=0`, then GitHub-release downloads (fzf, ripgrep, fd, bat, eza, zoxide, Neovim) into
  `~/.local`, Stow built from source, Starship into `~/.local/bin`, zsh plugins cloned into
  `~/.local/share/zsh/plugins`. Amazon Linux 2 stops with a clear message. `--extras` flag.
- `update` alias runs `sudo dnf upgrade` when dnf exists; `.zshrc` also looks for plugins under
  `~/.local/share/zsh/plugins`.
- `install.sh`, `install-deps.sh`, `uninstall.sh` are executable again.
- zsh: five new drop-ins `40-keys`, `45-completion`, `55-navigation`, `60-devops`, `70-utils`:
  `Alt-s` sudo toggle, `Alt-Up/Down` cd, fzf git pickers (`Ctrl-x g b/h/f/s/t`), `zkeys` cheat sheet,
  URL-safe paste, lazy completions for kubectl/helm/terraform/aws and other DevOps tools, optional
  fzf-tab and zsh-completions, remembered directory stack, bookmarks (`mark`/`jump`), git/kubectl/Docker/
  Terraform/AWS/Ansible/systemd shortcuts with fzf pickers, history filter, `zmv`, global and suffix
  aliases, long-command bell, network and encoding helpers. `.zshrc` puts zsh-completions on `fpath`;
  `uninstall.sh --purge` also removes `~/.cache/zsh` and `~/.local/state/zsh`.
- zsh `conf.d/` drop-ins (options, aliases, functions, tools, WSL) matching the bash package,
  cached daily `compinit`, richer completion styling, more keys, autosuggestion tuning.
- git: more aliases and sane defaults, `includeIf` for a work identity, more global ignores.
- tmux: pane zoom, session picker, config edit key, quieter activity, longer autosave options.
- Neovim: more options and keymaps, which-key, autopairs, surround, Comment, indent guides,
  color preview, git hunk keys, more Telescope pickers, autocommands.
- Starship: jobs, sudo, java, conda, nix, git state, time (right prompt), vim-mode symbol.
- Alacritty / kitty: Option-as-Alt, OSC52, search/hint colors, split and cwd-aware key bindings.
- bat syntax mappings, ripgrep colors and file types.
