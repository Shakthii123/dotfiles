# dotfiles

Terminal setup managed with [GNU Stow](https://www.gnu.org/software/stow/): zsh **or** bash,
Starship prompt, tmux, git, bat, ripgrep, Neovim, Alacritty and kitty, all themed with
**Catppuccin Mocha**.

Each top-level folder is a Stow *package* that mirrors your home directory. Stow creates
symlinks, so `~/.zshrc` points into this repo and editing either one edits the same file.

| package   | installs to                                                         |
|-----------|---------------------------------------------------------------------|
| zsh       | `~/.zshrc`, `~/.zshenv`, `~/.config/zsh/extra.zsh`, `~/.config/zsh/conf.d/*.zsh` |
| bash      | `~/.bashrc`, `~/.bash_profile`, `~/.config/bash/extra.bash`, `~/.config/bash/conf.d/*.bash` |
| starship  | `~/.config/starship.toml`                                           |
| tmux      | `~/.tmux.conf` (plugin manager installs itself)                     |
| git       | `~/.config/git/config`, `~/.config/git/ignore`                      |
| bat       | `~/.config/bat/config`                                              |
| ripgrep   | `~/.config/ripgrep/ripgreprc`                                       |
| nvim      | `~/.config/nvim/init.lua`, `lua/plugins.lua`                        |
| alacritty | `~/.config/alacritty/alacritty.toml` (Alacritty 0.13+)              |
| kitty     | `~/.config/kitty/kitty.conf`                                        |

Scripts: `install-deps.sh` (programs), `install.sh` (links), `uninstall.sh` (undo).

**In a hurry?**

    git clone <your-repo-url> ~/dotfiles && cd ~/dotfiles
    ./install-deps.sh && ./install.sh
    # then: set your git identity (step 5), set a Nerd Font in your terminal, open a new terminal

---

## 1. Install, step by step

### Step 0: before you start
- You need a terminal, `git`, `curl` and a package manager: **Homebrew** (macOS/Linux),
  **apt** (Debian/Ubuntu/WSL), **dnf** (Fedora, **Amazon Linux 2023**) or **pacman** (Arch). Other
  systems: install the tools listed in `install-deps.sh` by hand.
- **Amazon Linux:** Amazon Linux 2023 is supported on x86_64 and Graviton (aarch64). Amazon Linux 2
  is not (end of support was 2026-06-30; its glibc is too old for current Neovim): the installer
  stops with a message. On AL2023 the tools missing from its repos (bat, fd, eza, ...) are
  downloaded from GitHub into `~/.local/bin`, so the machine needs internet access to github.com.
- On Linux/WSL you need `sudo` rights. Nothing in this repo needs root otherwise.
- The repo can live anywhere, but `~/dotfiles` is the convention and is used in the examples.

### Step 1: get the repo
    git clone <your-repo-url> ~/dotfiles     # or unzip the archive to ~/dotfiles
    cd ~/dotfiles
    ls                                       # you should see install.sh, zsh/, bash/, nvim/ ...

### Step 2: install the programs
    ./install-deps.sh
It installs stow, zsh, tmux, Neovim, git, fzf, ripgrep, fd, bat, eza, zoxide, starship and the zsh
plugins (autosuggestions, syntax highlighting). It asks before running the Starship installer
and warns if Neovim is older than 0.9 or tmux older than 3.2.
Optional: `./install-deps.sh --ble` also installs ble.sh (bash autosuggestions);
`./install-deps.sh --extras` also clones `fzf-tab` and `zsh-completions` into `~/.local/share/zsh/plugins`.
On Amazon Linux 2023 the script finishes by printing the `chsh` command that makes zsh your login
shell (needs `util-linux-user`, which it installs). Skip Step 3 on a server: the Nerd Font belongs
on the computer you connect *from*.
Check it worked: `stow --version && nvim --version | head -1 && fzf --version`.

#### Installing only GNU Stow by hand
`install-deps.sh` does this for you; use these if you want just Stow.

    # Debian / Ubuntu / WSL
    sudo apt update && sudo apt install -y stow
    # Fedora / RHEL / Rocky / Alma
    sudo dnf install -y stow
    # Arch
    sudo pacman -S --needed stow
    # macOS or Linuxbrew
    brew install stow
    # openSUSE
    sudo zypper install -y stow
    # Alpine
    sudo apk add stow

    # Amazon Linux 2023 (no stow package: build it, needs perl and make)
    sudo dnf install -y perl make bzip2 perl-Test-Output perl-IO-stringy curl tar
    cd "$(mktemp -d)"
    curl -fsSLO https://ftp.gnu.org/gnu/stow/stow-2.4.1.tar.gz
    tar xzf stow-2.4.1.tar.gz && cd stow-2.4.1
    ./configure --prefix="$HOME/.local" && make && make install
    export PATH="$HOME/.local/bin:$PATH"     # add this line to ~/.zshrc.local too

    stow --version        # check

Then link a package: `cd ~/dotfiles && stow --no-folding -t ~ zsh` (or just `./install.sh`).

### Step 3: install a Nerd Font
`install-deps.sh` tries (Homebrew and pacman). Otherwise download *JetBrainsMono Nerd Font* from
https://www.nerdfonts.com/font-downloads, install it, then **select it in your terminal's
settings** (Alacritty and kitty configs already name it). Without it you see boxes instead of icons.

### Step 4: link the configs
    ./install.sh                 # every package
    ./install.sh zsh tmux nvim   # or only the ones you want (./install.sh -l lists them)
Files already in the way (for example an old `~/.zshrc`) are moved to `<name>.bak`, never
deleted. Check: `ls -l ~/.zshrc` should show an arrow `-> .../dotfiles/zsh/.zshrc`.

### Step 5: set your git identity (not tracked by git)
    cat > ~/.config/git/config.local <<'EOT'
    [user]
        name  = Your Name
        email = you@example.com
    EOT
Different identity for work? Put those repos under `~/work/` and create
`~/.config/git/config.work` with another `[user]` block; it is picked up automatically.

### Step 6: choose your login shell
    chsh -s "$(command -v zsh)"      # zsh, or:
    chsh -s "$(command -v bash)"     # bash
Log out and back in. Use **one** of the `zsh` / `bash` packages (installing both is fine).
On macOS zsh is already the default; on WSL run `chsh` then restart the distro (`wsl --shutdown`).

### Step 7: first launch
Open a new terminal. Then:
1. Run `tmux`. The first start downloads its plugins (a few seconds, needs internet).
   If nothing happened, press `Ctrl-a` then `I`.
2. Run `nvim`. It bootstraps its plugin manager and installs plugins; wait for the
   progress window to finish, then restart nvim.
3. Check the prompt shows icons and your git branch inside a repo.

### Step 8: verify
| try this                     | expected                                              |
|------------------------------|-------------------------------------------------------|
| `ll`                         | colored listing with icons (eza)                      |
| `Ctrl-r`                     | fuzzy history search (fzf)                            |
| `z` + part of a folder name  | jumps to it after you have visited it once (zoxide)   |
| `git st` inside a repo       | short status                                          |
| `rg TODO`                    | colored search results                                |
| `time zsh -i -c exit`        | well under 0.3s                                       |

### Updating, unlinking, uninstalling
- **After editing or adding files:** `./install.sh zsh` (or `stow -R zsh`) re-links the package.
- **Pull changes from another machine:** `cd ~/dotfiles && git pull && ./install.sh`.
- **Unlink one package:** `stow -D zsh` (from the repo folder).
- **Remove everything:** `./uninstall.sh` (asks first). Useful flags: `-n` dry run, `-y` no
  questions, `--restore` put your old `.bak` files back, `--purge` also delete plugin data/caches.

### Using bash instead of zsh

Everything except the `zsh` package is shell-independent (Starship, tmux, git, bat, ripgrep,
Neovim and the terminal emulators work the same in bash). The `bash` package is the
equivalent of `zsh`, so use one of them, or install both and switch with `chsh`:

    ./install.sh bash starship tmux git bat ripgrep nvim alacritty kitty
    chsh -s "$(command -v bash)"        # log out and back in

What is the same in bash: history size and sharing, Up/Down history search by prefix,
Ctrl-Left/Right word jumps, `Ctrl-x Ctrl-e` (built in), all aliases (`reload` runs
`exec bash`), every function (`mkcd`, `extract`, `bak`, `serve`, `ports`, `tm`, `fcd`, `fe`,
`fgb`, `fkill`, `copy`, `copylast`), fzf keys and colors, zoxide, and the Starship prompt.
Per-machine tweaks go in `~/.bashrc.local`.

**Extra bash customizations** live in drop-in files, `~/.config/bash/conf.d/*.bash`, loaded in
name order (add your own, e.g. `60-work.bash`; delete a file to switch that part off):

| file | what it adds |
|------|--------------|
| `10-options.bash` | history timestamps and ignore list, `histverify`, `extglob`, Ctrl-S forward search (flow control off), Tab/Shift-Tab menu completion, more readline options, colored `man` pages (via bat), `lesspipe`, `dircolors`, `GPG_TTY` |
| `20-aliases.bash` | safer `cp`/`mv`/`rm`/`ln`, `mkdir -p`, `....`, `-` (cd back), `lt` (tree), `h` `j` `c` `q` `e` `py`, colored `diff`/`ip`, `psg`, `myip`, more git aliases (`gb gco gsw gf gpf`), `update` (apt), Docker shortcuts, completion for the `g` alias |
| `30-functions.bash` | `up N`, `cl`, `tmpd`, `groot` (cd to git root), `dud`/`big` (largest dirs/files), `ff` (find by name), `histg`, `calc`, `genpass`, `venv`, `note` (daily note), `timer`, `weather`, `cheat`, `gprune` (delete merged branches) |
| `40-prompt.bash` | terminal title (`user@host: ~/dir`) and a built-in two-line prompt with git branch and exit status, used only when starship is not installed |
| `50-tools.bash` | adds `~/.cargo/bin`, `~/go/bin`, `~/.npm-global/bin` to `PATH` if they exist; loads direnv, fnm and pyenv if installed |
| `90-wsl.bash` | WSL only: `open`, `explorer`, `winhome`, `copy`/`pbcopy`/`pbpaste` through Windows' clipboard, `umask` fix, `wslview` as browser |

After pulling these files into an existing setup, run `./install.sh bash` once (it re-links the folder).

What differs: bash has no built-in autosuggestions or syntax highlighting. For those, install
the optional [ble.sh](https://github.com/akinomyoga/ble.sh) (the config loads it automatically
when it is present):

    git clone --recursive --depth 1 https://github.com/akinomyoga/ble.sh.git /tmp/ble.sh
    make -C /tmp/ble.sh install PREFIX=~/.local

The default macOS bash is version 3.2 and lacks some features (`autocd`, `globstar`,
`Ctrl-x Ctrl-y`); `brew install bash` gives you a current one. Login shells read
`~/.bash_profile`, which hands over to `~/.bashrc`, so the setup works in both.

---

## 2. How to use the customizations

### Shell keys (zsh and bash)
| you type / press         | what happens                                                    |
|--------------------------|-----------------------------------------------------------------|
| `Up` / `Down`            | search history for commands starting with what you typed       |
| `Ctrl-Left` / `Ctrl-Right` | jump by word                                                  |
| `Ctrl-x Ctrl-e`          | edit the current command line in `$EDITOR`                      |
| `Ctrl-r`                 | fuzzy history search (fzf)                                      |
| `Ctrl-t`                 | fuzzy file picker with preview (fzf)                            |
| `Alt-c`                  | fuzzy cd into a subdirectory (fzf)                              |
| `z name`, `zi`           | jump to a frequently used directory / pick one (zoxide)        |
| `Right arrow`            | accept the grey autosuggestion (zsh)                            |
| `Tab` / `Shift-Tab`      | complete; cycle matches forward / backward                      |
| `Ctrl-s`                 | search history forward (terminal flow control is switched off)  |
| `Alt-.`                  | insert the last argument of the previous command (zsh)          |
| `Ctrl-z` on empty prompt | bring the suspended job back (zsh)                              |
| `Ctrl-x Ctrl-y`          | copy the current command line to the clipboard                  |
| `Alt-s`                  | put `sudo` in front of the line (again: remove it); empty line = last command (zsh) |
| `Alt-Up` / `Alt-Down`    | `cd ..` / `cd -`, keeping what you had typed (zsh)              |
| `Ctrl-p` / `Ctrl-n`      | same as Up / Down: search history by what you typed (zsh)       |
| `Space` after `!!` / `!$`| expands it in place so you can check it (zsh)                   |
| `Ctrl-x a`               | expand the alias under the cursor (zsh)                         |
| `Ctrl-x l`               | list the current folder without losing the line (zsh)           |
| `Ctrl-x r`               | restart zsh to apply config changes (zsh)                       |
| `Ctrl-x g b` `h` `f` `s` `t` | fuzzy-pick git **b**ranches, commits (**h**ashes), changed **f**iles, **s**tashes, **t**ags and insert them; Tab selects several (zsh, needs fzf) |
| paste a URL              | `? & #` are escaped for you, so it does not break the command (zsh) |
| `zkeys`                  | print this cheat sheet in the terminal (zsh)                    |

### Aliases
- **Listing and viewing:** `ls` `ll` `la` `lt` `lta` `lm` (newest first) use eza; `cat` uses bat.
- **Navigation:** `..` `...` `....`, `-` (previous directory), `d` (zsh: directory stack).
- **Safety:** `cp -i`, `mv -i`, `rm -I` (asks once for many files), `mkdir -p`.
- **Git:** `g` `gs` `gl` `ga` `gd` `gds` `gc` `gca` `gp` `gpl` `gpf` (force-with-lease) `gb` `gco`
  `gsw` `gf` `gcl` `gss`; **editor:** `v` (nvim), `e` ($EDITOR); **misc:** `path`, `reload`,
  `please` (rerun the last command with sudo), `update` (apt or brew upgrade), `myip`, `now`.
- **Docker** (only if installed): `dk`/`d`, `dc`, `dps`.
- **zsh only:** global alias `NE` = `2>/dev/null` (e.g. `find / -name x NE`).
- **More git** (`60-devops.zsh`): `gst` `gaa` `gap` (patch) `gcm` (commit -m) `gswc` (switch -c) `grs` `grss`
  `grb` `grbi` `grbc` `grba` `gmg` (merge) `gchp` (cherry-pick) `gsp` `gsl` `gsh` `gdw` `gla` `gwt`,
  `gundo` (undo last commit, keep changes), `gwip` / `gunwip`, `gmain` (switch to main/master).
- **kubectl** (if installed): `k` `kg` `kgp` `kgpw` `kgpa` `kgs` `kgd` `kgn` `kgi` `kga` `kge` `kd` `kl` `klf`
  `kex` `kaf` `kak` `kdf` `kpf` `kro` `krr` `ktp` `ktn` `kcc` `kgcm` `kgsec` `kgns` `kdel`, and `ksecret name` (decoded secret values, needs jq).
- **Docker** (if installed): `dpa` `dim` `dex` `dlg` `dstats` `dprune` and Compose: `dcu` (up -d) `dcd` `dcr` `dcl` `dcp` `dcb` `dcx` (exec).
- **Terraform** (if installed): `tf` `tfi` `tfiu` `tfv` `tff` `tfp` `tfpo` (plan -out) `tfaa` (apply that plan) `tfa` `tfd` `tfo` `tfsl` `tfsh` `tfw`.
- **Helm / GitHub CLI** (if installed): `hls` `hup` `hun` `hrepo` `htpl` `hlint`; `ghpc` (PR create) `ghpl` `ghpw` `ghrw` `ghrun` `ghwatch`.
- **AWS / Ansible / systemd** (if installed): `awswho`; `ap` `apc` `av` `agi`; `sc` `scs` `scr` `jctl` `jctlf`.
- **Global aliases** (zsh, written anywhere on the line): `NUL` (`>/dev/null 2>&1`), `GG` (`| grep -i`),
  `LL` (`| less -R`), `HH`, `TT`, `WC` (`| wc -l`), `SRT`, `XA` (`| xargs`), `JQ`, `CP` (`| copy`), and `NE`.
  Example: `ps aux GG nginx`, `kubectl get pods -o json JQ CP`.
- **Suffix aliases** (zsh): type just a file name. `main.tf`, `*.yml`, `*.json`, `*.toml`, `*.conf`, `*.txt`
  open in `$EDITOR`; `*.md` opens in glow; `*.log` follows with `less +F`; `*.tar.gz` `*.zip` `*.7z` unpack with `extract`.

### Functions
| command            | does                                                        |
|--------------------|-------------------------------------------------------------|
| `mkcd dir`         | make a directory and enter it                               |
| `up 3`             | go up three directories                                     |
| `cl dir`           | cd then list                                                |
| `groot`            | cd to the root of the current git repo                      |
| `tmpd`             | cd into a fresh temporary directory                         |
| `extract file`     | unpack tar/zip/gz/bz2/xz/7z by extension                    |
| `bak file`         | copy to `file.bak.<timestamp>`                              |
| `serve [port]`     | serve the current folder over HTTP (default 8000)           |
| `ports`            | show listening ports                                        |
| `tm [name]`        | attach to or create a tmux session (default `main`)         |
| `fcd` / `fe`       | fuzzy-pick a directory to enter / files to edit             |
| `fgb`              | fuzzy-pick a git branch and switch to it                    |
| `fkill [signal]`   | fuzzy-pick processes and kill them                          |
| `dud`, `big`       | biggest folders / biggest files                             |
| `ff name`          | find files by name (fd if present)                          |
| `histg word`       | search history                                              |
| `calc "2**10"`     | quick math (Python)                                         |
| `genpass [len]`    | random password                                             |
| `venv`             | create and activate `./.venv`                               |
| `note`             | open today's note in `~/notes/YYYY-MM-DD.md`                |
| `timer 300`        | beep after 300 seconds                                      |
| `weather [city]`, `cheat cmd` | wttr.in forecast / cheat.sh examples             |
| `gprune`           | delete local branches already merged                        |
| `copy`, `copylast` | pipe into the clipboard (`ls \| copy`) / copy the last command |
| `rebuild-completions` | zsh: rebuild the completion cache                        |
| `mark [name]`      | bookmark this folder; then `cd ~name` or `jump name` anywhere  |
| `jump [name]`, `marks`, `unmark name` | go to / list / remove bookmarks (`jump` alone: fzf picker) |
| `dots`, `zedit [name]` | cd to this repo / edit a zsh config file (no name: fzf picker) |
| `ztime [n]`        | average start-up time of an interactive zsh                  |
| `autols`           | switch "list files after every `cd`" on or off               |
| `kctx`, `kns`      | switch kubectl context / namespace (fzf picker without an argument) |
| `kpod`, `klogs`, `kshell` | pick a pod with fzf: print its name / follow its logs / open a shell (pass `-n ns`) |
| `dsh`, `dlogs`, `drm` | pick a Docker container: open a shell / follow logs / remove (Tab = several) |
| `tfws`             | pick a Terraform workspace                                   |
| `awsp [profile]`, `awsr [region]`, `awsec2` | set `AWS_PROFILE` (`awsp -` unsets) / region / list EC2 instances |
| `fga`, `fgl`       | fuzzy-stage changed files / browse the git log with diffs    |
| `topcmds`, `topmem`, `topcpu` | most used commands / top memory / top CPU processes |
| `sslexp host`, `httpcode url`, `curltime url` | certificate expiry / HTTP status / request timing |
| `whoport 8080`, `killport 8080 [signal]` | who listens on a port / stop it                |
| `localip`, `epoch [secs]`, `uuid`, `b64e` `b64d`, `urlencode` `urldecode`, `jl` | small converters; `jl` = pretty JSON in a pager |
| `fman`             | search man pages with a preview                              |
| `zmv`, `zcp`, `zln`, `zcalc` | bulk rename/copy/link (`zmv *.JPG *.jpg`), calculator    |

Both shells load extra files from `conf.d/` in name order: `~/.config/zsh/conf.d/*.zsh` and
`~/.config/bash/conf.d/*.bash`. Add your own (for example `60-work.zsh`) and it is sourced on the
next shell; name it `60-work.local.zsh` to keep it out of git. Delete a file to switch that part off.

### More zsh features (the `40`-`70` drop-ins)
| file                | adds                                                                    |
|---------------------|-------------------------------------------------------------------------|
| `40-keys.zsh`       | the extra keys above, fzf git pickers, `zkeys`, faster `Esc`, URL-safe paste |
| `45-completion.zsh` | extra completion styles; completions for kubectl, helm, kustomize, kind, minikube, eksctl, argocd, flux, k9s, gh, istioctl, trivy, cosign, just, uv, ruff, plus terraform, vault, packer, nomad, consul, aws (generated once into `~/.cache/zsh/comp` and loaded only when you press Tab); optional fzf-tab |
| `55-navigation.zsh` | directory stack that survives closing the terminal, bookmarks, `dots`, `zedit`, `ztime`, `autols` |
| `60-devops.zsh`     | the git, kubectl, Docker, Terraform, AWS, Ansible and systemd shortcuts above |
| `70-utils.zsh`      | history filter, `zmv`, global and suffix aliases, "command not found" hints, bell after long commands, helpers |
| `80-extras.zsh`     | `.venv` activates when you `cd` into a project (off with `ZSH_AUTO_VENV=0`), mise hook, Ctrl-Space accepts the suggestion, Ctrl-x d/p/2 and Ctrl-x Ctrl-l/g/j line helpers, `fssh`, `frg`, `gcof`, `gbd`, `gbclean`, `retry`, `waitport`, `sizeof`, `showpath`, `fenv` |

Settings you can put in `~/.zshrc.local`:

    ZSH_NOTIFY_AFTER=60     # ring the terminal bell when a command ran longer than 60 s (default 30, 0 = off)
    ZSH_AUTO_LS=1           # list files after every cd (or toggle at any time with `autols`)

Optional plugins (nothing breaks if they are missing). After installing, run `rebuild-completions` once:

    git clone https://github.com/Aloxaf/fzf-tab ~/.local/share/zsh/plugins/fzf-tab                # Tab opens an fzf list with previews
    git clone https://github.com/zsh-users/zsh-completions ~/.local/share/zsh/plugins/zsh-completions   # completions for many more tools

### tmux (prefix is `Ctrl-a`)
| keys                    | action                                              |
|-------------------------|-----------------------------------------------------|
| `prefix` `\|` / `-`     | split right / split down (keeps current directory)  |
| `prefix` `c`            | new window in current directory                     |
| `prefix` `h j k l`      | move between panes                                  |
| `prefix` `H J K L`      | resize panes (repeatable)                           |
| `prefix` `m`            | zoom / unzoom the current pane                      |
| `prefix` `Tab`          | jump to last window                                 |
| `prefix` `<` / `>`      | move window left / right                            |
| `prefix` `S` / `N`      | session picker / new named session                  |
| `prefix` `[`            | copy mode (vi keys: `v` select, `y` copy, `H`/`L` line start/end, `q` quit) |
| `prefix` `P`            | paste                                               |
| `prefix` `e`            | edit `~/.tmux.conf` in a new window                 |
| `prefix` `r`            | reload `~/.tmux.conf`                               |
| `prefix` `I` / `U`      | install / update plugins                            |
| `prefix` `Ctrl-s` / `Ctrl-r` | save / restore sessions (resurrect); continuum autosaves every 15 min |

The mouse works for selecting panes, scrolling and resizing. The status bar shows `PREFIX`
while the prefix key is active. Closing a session jumps to another one instead of quitting tmux.

### Neovim (leader = `Space`; press it and wait, which-key lists every mapping)
| keys                         | action                                        |
|------------------------------|-----------------------------------------------|
| `<leader>w` / `<leader>q`    | save / quit                                   |
| `<leader>e`                  | file explorer                                 |
| `<leader>ff` `fg` `fb` `fh`  | Telescope: files / grep / buffers / help (grep needs `ripgrep`) |
| `<leader>fr` `fw` `fk`       | recent files / grep word under cursor / keymaps |
| `<leader>fc` `fs`            | git commits / git status                      |
| `<leader>/`                  | search inside the current buffer              |
| `Ctrl-h j k l`               | move between splits                           |
| `Ctrl-arrows`                | resize splits                                 |
| `<leader>sv` `sh` `sx` `so`  | split right / below / close split / keep only this one |
| `Shift-h` / `Shift-l`        | previous / next buffer; `<leader>bd` closes one |
| `J` / `K` in visual mode     | move selected lines down / up                 |
| `<leader>p` in visual mode   | paste without overwriting the register        |
| `<leader>y`                  | yank to the system clipboard                  |
| `<leader>rs`                 | replace the word under the cursor everywhere in the file |
| `<leader>t`                  | terminal split (`Esc Esc` leaves terminal mode) |
| `gcc` / `gc` + motion        | comment line / selection (Comment.nvim)       |
| `ys` `ds` `cs`               | surround: add / delete / change (`ysiw"`, `ds"`, `cs"'`) |
| `]h` / `[h`, `<leader>hp` `hs` `hr` `hb` | git hunks: next/prev, preview, stage, reset, blame |
| `q` in help/quickfix         | close that window                             |
| `Esc`                        | clear search highlight                        |

Also: trailing whitespace is trimmed on save (not for Markdown), the cursor returns to where
you left it, yanks flash briefly, files changed outside nvim are reloaded, spell check is on
for Markdown and commit messages, and `#hex` colors are previewed. Manage plugins with `:Lazy`.
Language servers and Treesitter are not included on purpose (they need per-language setup);
add them to `lua/plugins.lua` when you want them.

### Git
Aliases: `st` (short status), `co`, `sw`, `br`, `ci`, `lg` / `lga` (graph log, all branches),
`last`, `amend` (amend without editing the message), `undo` (undo last commit, keep changes
staged), `unstage`, `wip`, `ds` (staged diff), `root`, `pushf` (force-with-lease), `fixup`,
`bd`, `cleanup` (delete merged branches), `contributors`, `stash-all`, `aliases` (list them).
Behavior: pulls rebase, pushes auto-create the upstream and push tags, fetch prunes, `rerere`
remembers conflict resolutions, branches list newest-first, tags sort by version, commit shows
the diff in the editor, typos in commands are autocorrected after one second. A global ignore
file covers `.DS_Store`, swap files, `.venv`, `node_modules`, `.env`, caches and similar.

### Search and viewing
`rg pattern` is smart-case, searches hidden files (but not `.git` or `node_modules`) and uses
Catppuccin colors. `rg -t web foo` and `rg -t conf foo` search web or config file types.
`cat file` uses `bat` for syntax highlighting; `man` pages are highlighted too.

### Terminals
- **Alacritty:** `Ctrl+Shift+N` new window, `Alt+Enter` fullscreen, `Ctrl +/-/0` font size,
  Option works as Alt on macOS, config reloads on save, OSC52 clipboard works over SSH.
- **kitty:** `Ctrl+Shift+Enter` / `T` new window / tab in the same directory, `Ctrl+Shift+\` and
  `Ctrl+Shift+'` vertical / horizontal split, `Ctrl+Alt+h/j/k/l` move between splits,
  `Ctrl+Shift+Z` zoom a split, `Ctrl+Shift+F5` reload config.

---

## 3. How to customize

### The basic workflow
1. Edit the file **in this repo** (or through its symlink in `$HOME`, same thing).
2. Reload the program (see the table below).
3. Commit it: `git add -A && git commit -m "tweak prompt"`.

| program   | reload with                                                            |
|-----------|------------------------------------------------------------------------|
| zsh / bash | `reload` (or open a new terminal)                                     |
| starship  | takes effect on the next prompt                                        |
| tmux      | `prefix r`                                                             |
| nvim      | `:source %` for `init.lua`, or restart nvim                            |
| alacritty | live-reloads on save                                                   |
| kitty     | `Ctrl+Shift+F5`, or restart                                            |
| git, bat, ripgrep | next time the command runs                                    |

### Machine-specific changes (do not commit these)
`.gitignore` already excludes `*.local`, `*.local.*` and `*.bak*`.
- `~/.zshrc.local` / `~/.bashrc.local`: sourced at the end of the rc file; put work aliases,
  API-key exports, extra `PATH` entries here.
- `~/.config/git/config.local`: your `[user]` block, signing keys. `config.work`: identity for
  repos under `~/work/`.
- `~/.config/zsh/conf.d/NN-name.local.zsh` or `~/.config/bash/conf.d/NN-name.local.bash`.

### Common tweaks
- **Add an alias:** add `alias name='command'` to `conf.d/20-aliases.*` (or your `.local` file).
- **Add a function:** add it to `conf.d/30-functions.*`, then `reload`.
- **Change the editor:** edit the `EDITOR` block in `zsh/.zshenv` (zsh) or `bash/.bashrc` (bash);
  also `editor = nvim` in `git/.config/git/config`.
- **Add a directory to PATH:** edit the `path=(...)` line in `zsh/.zshenv`, or the PATH block in `bash/.bashrc`.
- **Change the tmux prefix:** in `tmux/.tmux.conf` replace both `C-a` occurrences
  (`set -g prefix` and `bind ... send-prefix`).
- **Add a tmux plugin:** add `set -g @plugin 'author/name'` above the `run '~/.tmux/plugins/tpm/tpm'`
  line, reload, press `prefix I`.
- **Add a Neovim plugin:** add a `{ "author/name", opts = {} }` entry to the list in
  `nvim/.config/nvim/lua/plugins.lua`, restart nvim (it installs automatically).
- **Add a Starship module:** add its name to the `format = """..."""` string in
  `starship/.config/starship.toml` and add a `[module]` section if you want to style it.
  Module list: https://starship.rs/config/
- **Change the font:** set the family and size in `alacritty.toml` (`[font]`) and
  `kitty.conf` (`font_family`, `font_size`).
- **Switch theme (e.g. to Latte or Tokyo Night):** the colors are hex codes, so replace them
  in these places: `starship.toml` (`[palettes...]`), `tmux/.tmux.conf` (Theme section),
  `zsh/.config/zsh/extra.zsh` and `bash/.config/bash/extra.bash` (`FZF_DEFAULT_OPTS`),
  `zsh/.zshrc` (completion and autosuggestion colors), `ripgreprc` (`--colors`),
  `alacritty.toml` (`[colors.*]`), `kitty.conf` (color block) and `nvim/.../plugins.lua`
  (`flavour = "mocha"`). Palettes: https://catppuccin.com/palette
- **Add a whole new tool's config:** create a package folder that mirrors `$HOME`, for example
  `mkdir -p lazygit/.config/lazygit`, put `config.yml` inside, then
  `./install.sh lazygit` and add `lazygit` to the `ALL=(...)` list in `install.sh`.
- **Stop using something:** `stow -D name`, and remove it from `ALL` in `install.sh`.

---

## 4. What can be customized (reference)

### zsh: `zsh/.zshrc`, `zsh/.zshenv`, `zsh/.config/zsh/extra.zsh`, `zsh/.config/zsh/conf.d/*.zsh`
- History: size (`HISTSIZE`, `SAVEHIST`), dedupe and sharing options
- Shell options (`setopt`): `AUTO_CD`, `AUTO_PUSHD`, etc.
- Key bindings (`bindkey` lines)
- Completion style (`zstyle` lines: menu, case sensitivity)
- Aliases and functions
- Environment: `EDITOR`, `VISUAL`, `PAGER`, `LESS`, `PATH`, `RIPGREP_CONFIG_PATH`, `BAT_THEME`
- fzf: default commands, preview commands, colors, height and layout (`FZF_*` variables)
- Which plugins and tools load (each is a guarded block: remove it to disable)
- Completions generated for DevOps tools: the list of `_zsh_tool_completion ...` lines in `conf.d/45-completion.zsh`
- Long-command bell: `ZSH_NOTIFY_AFTER` (seconds) and `ZSH_NOTIFY_IGNORE` (programs that never ring it) in `conf.d/70-utils.zsh`
- Commands kept out of the history file: the `case` list in `_zsh_history_filter` in `conf.d/70-utils.zsh`
- Bookmarks file: `ZSH_MARKS_FILE` (default `~/.config/zsh/marks.local`, not tracked by git)

### bash: `bash/.bashrc`, `bash/.bash_profile`, `bash/.config/bash/extra.bash`
- Same areas as zsh: history (`HISTSIZE`, `HISTCONTROL`), `shopt` options, `bind` key bindings
  and readline settings, aliases, functions, `EDITOR`/`PATH`/`PAGER` and fzf variables
- Which tools load (guarded blocks) and the optional ble.sh line

### Starship: `starship/.config/starship.toml`
- Prompt layout (`format`), blank line between prompts (`add_newline`), slow-command timeout
- Colors (`[palettes.*]`) and per-module `style`
- Symbols and text format of every module (`symbol`, `format`)
- Directory depth (`truncation_length`), duration threshold (`min_time`)
- Which modules appear: git, Python, Node, Rust, Go, Docker, exit status, user/host (SSH only)

### tmux: `tmux/.tmux.conf`
- Prefix key, mouse, scrollback size, window/pane numbering, escape delay
- All key bindings (splits, navigation, resize, copy mode)
- Status bar position, content (left/right), colors, window labels, pane borders
- Plugins and their options (`@continuum-restore`, `@resurrect-capture-pane-contents`)

### git: `git/.config/git/config`, `ignore`
- Default branch, pull/push/fetch/rebase/merge behavior, diff algorithm
- Aliases
- Global ignore patterns
- Identity and signing (in `config.local`)

### bat / ripgrep
- `bat/.config/bat/config`: theme, line numbers and decorations, pager
- `ripgrep/.config/ripgrep/ripgreprc`: smart-case, hidden files, ignored globs, line width

### Neovim: `nvim/.config/nvim/init.lua`, `lua/plugins.lua`
- Options: line numbers, indentation, wrapping, search, scroll margins, splits, undo, clipboard
- Key mappings and leader key
- Autocommands: yank highlight, whitespace trimming, cursor restore, per-filetype indentation
- Plugins, their options and keys; colorscheme and flavour

### Alacritty / kitty
- Font family and size, window padding and opacity
- Scrollback, cursor shape and blinking, copy-on-select behavior
- Full color scheme (16 ANSI colors, foreground, background, cursor, selection)
- kitty extras: tab bar style, bell, shell integration

---

## 5. Troubleshooting

- **`./install-deps.sh: Permission denied`**: the executable bit was lost (zip/tar tools do that).
  Run `bash install-deps.sh`, or `chmod +x install.sh install-deps.sh uninstall.sh`.
- **Amazon Linux: `command not found: bat/eza/fd`**: they live in `~/.local/bin`; open a new shell
  or add `export PATH="$HOME/.local/bin:$PATH"`. `dnf install` of a missing package is skipped
  on purpose; the GitHub download is the fallback.

- **`stow` says "existing target is not owned by stow"**: a real file or foreign symlink is in
  the way. Use `./install.sh` (backs it up automatically) or move the file yourself.
- **zsh starts slowly, hangs, or asks about "insecure directories"**:
  1. Measure: `time zsh -i -c exit` (under ~0.2s is good).
  2. See what is slow: `ZSH_PROFILE=1 zsh -ic exit` prints a per-function profile.
  3. Completion cache: `.zshrc` rebuilds it once a day and otherwise uses `compinit -C`; after
     installing new tools run `rebuild-completions`. If the insecure-directories prompt appears, fix the permissions with
     `compaudit | xargs chmod g-w` (or answer `y` once).
  4. Bisect: `zsh -f` starts with no config (if that is fast, the problem is in a config file);
     then comment out blocks of `.zshrc` / `extra.zsh` (starship, zoxide, fzf, plugins) one at a time.
  5. Slow only inside big git repos: that is the prompt's git status; raise `command_timeout`
     or remove `$git_status` from `format` in `starship.toml`.
  6. Terminal window slow to appear (not the shell): try `zsh -f` as the terminal's shell; if it is
     still slow, the cause is the terminal app or font (see the next item).
- **Boxes or missing icons**: install a Nerd Font and select it in your terminal's settings.
- **Colors look wrong in tmux or Neovim**: use a truecolor terminal (Alacritty, kitty, iTerm2,
  recent GNOME Terminal) and run tmux 3.2+.
- **tmux plugins did not install**: run `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`,
  start tmux and press `prefix I`.
- **Neovim shows a plugins warning**: needs Neovim 0.9+ and git; run `:Lazy sync`, check `:checkhealth`.
- **bash: `autocd`/`globstar` errors or `Ctrl-x Ctrl-y` missing**: you are on bash 3.2 (macOS default); `brew install bash`.
- **`Ctrl-r`, `Ctrl-t` or `Alt-c` do nothing**: fzf is not installed or is too old; run
  `./install-deps.sh`. On macOS terminals, set Option to act as Meta for `Alt-c`.
- **`ls` has no icons or `cat` is not colored**: `eza` or `bat` is not installed (the aliases
  fall back to plain `ls` and `cat`).
- **Changed a file but nothing happens**: check the reload table above, and confirm the file is
  a symlink: `ls -l ~/.zshrc`.
- **A command I added to `conf.d` is not found / not loaded**: the file must end in `.zsh`
  (zsh) or `.bash` (bash) and live in `~/.config/{zsh,bash}/conf.d/`; run `reload`.
- **`rm`, `cp` or `mv` ask for confirmation**: that is the safety aliases in `20-aliases.*`.
  Bypass once with `\rm file` or `command rm file`, or delete the alias.
- **Alt shortcuts do nothing on macOS**: Alacritty and kitty are configured for Option-as-Alt;
  in Terminal.app/iTerm2 enable "Use Option as Meta key".
- **Neovim says a plugin failed**: `:Lazy sync`; for `Telescope` live grep install ripgrep.
- **New zsh files are not loaded after `git pull`**: link them with `./install.sh zsh`, then `reload`.
- **zsh prints an error when it starts**: find the file with `for f in ~/.config/zsh/conf.d/*.zsh; do zsh -n "$f" || echo "$f"; done`
  (`zsh -n` only checks syntax; a file with an error does not stop the other files from loading).
- **`Alt-Up`, `Alt-Down` or `Alt-s` do nothing**: your terminal sends other codes. Run `cat -v`, press the key and
  copy what it prints into a `bindkey '<that text>' cd-up` line in `~/.zshrc.local` (see `40-keys.zsh`).
- **Tab completion for kubectl, helm, ... is missing**: the tool must be on `PATH`; run `rebuild-tool-completions`
  and `rebuild-completions`, then open a new shell.
- **The terminal beeps after long commands**: that is the long-command bell; set `ZSH_NOTIFY_AFTER=0` in `~/.zshrc.local`.
- **`mark` names are gone**: they live in `~/.config/zsh/marks.local`; the file is per machine and not in git.
- **tmux `prefix r` says no such file**: `~/.tmux.conf` is not linked; run `./install.sh tmux`.

## 6. There are two ways, depending on whether you want to go back for now or for good.

Temporarily (just this terminal window)

Start a plain shell with no config:

```bash
exec bash --noprofile --norc     # plain bash
exec zsh -f                      # plain zsh
```
Close the window and the next terminal is customized again. Only the prompt and shell are affected; tmux and Neovim keep their settings.

Permanently (remove the dotfiles)

From the repo folder:

```bash
cd ~/dotfiles
./uninstall.sh -n                # dry run: shows what would be removed
./uninstall.sh --restore         # removes the links and puts your old .bak files back
```
It asks before doing anything. Your history, the repo itself, and ~/.zshrc.local are left alone. Add --purge if you also want the tmux and Neovim plugin data and caches deleted.

Then open a new terminal. If zsh shows a first-run setup menu, press q.

If you changed your login shell

Switch back to what you had before, then log out and back in:

```bash
chsh -s /bin/bash
```
Just one tool

To drop a single package, for example Starship or tmux:

```bash
cd ~/dotfiles && stow -D starship
```
