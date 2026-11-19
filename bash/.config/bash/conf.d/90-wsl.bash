# Windows Subsystem for Linux helpers (does nothing on other systems)
if [[ -n ${WSL_DISTRO_NAME-} ]] || grep -qi microsoft /proc/version 2>/dev/null; then
  [[ $(umask) == 0000 ]] && umask 022          # some WSL setups start with an unsafe umask

  alias open='explorer.exe'                    # open .  /  open file.pdf
  alias explorer='explorer.exe .'
  winhome() { local p; p=$(cd /mnt/c && cmd.exe /c "echo %USERPROFILE%" 2>/dev/null | tr -d '\r') && cd "$(wslpath "$p")"; }

  # Clipboard through Windows (clip.exe is reliable for plain ASCII/UTF-8 text)
  command -v clip.exe >/dev/null 2>&1 && copy() { clip.exe; }
  pbcopy()  { clip.exe; }
  pbpaste() { powershell.exe -NoProfile -Command Get-Clipboard | tr -d '\r'; }

  command -v wslview >/dev/null 2>&1 && export BROWSER=wslview
  # Tip: a long Windows PATH slows command lookup/Tab completion. In /etc/wsl.conf set:
  #   [interop]
  #   appendWindowsPath = false
fi
