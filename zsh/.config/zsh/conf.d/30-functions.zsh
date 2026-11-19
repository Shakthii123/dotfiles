up()    { local n=${1:-1} d=""; while (( n-- > 0 )); do d+="../"; done; cd "${d:-.}"; }   # up 3
cl()    { cd "$@" && ls; }                                      # cd then list
tmpd()  { cd "$(mktemp -d)"; }                                  # scratch directory
groot() { local r; r=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not a git repo"; return 1; }; cd "$r"; }

dud()   { du -h --max-depth="${1:-1}" 2>/dev/null | sort -hr | head -n "${2:-20}"; }     # biggest folders
big()   { find "${1:-.}" -type f -exec du -k {} + 2>/dev/null | sort -nr | head -n "${2:-20}"; }   # biggest files (KB)
ff()    { if (( $+commands[fd] )); then fd -i "$1"; else find . -iname "*$1*" 2>/dev/null; fi; }  # find by name
histg() { history 0 | grep -i -- "$@"; }

calc()    { python3 -c "from math import *; print($*)"; }       # calc "2**10 + sqrt(9)"
genpass() { LC_ALL=C tr -dc 'A-Za-z0-9_@#%+=' </dev/urandom | head -c "${1:-24}"; echo; }
venv()    { [[ -d .venv ]] || python3 -m venv .venv; source .venv/bin/activate; }          # create/activate ./.venv
note()    { mkdir -p ~/notes && ${EDITOR:-vi} ~/notes/"$(date +%F)".md; }                  # daily note
timer()   { sleep "${1:-60}"; printf '\a'; echo "timer done"; }                            # timer 300
weather() { curl -s "wttr.in/${1:-}?format=3"; }
cheat()   { curl -s "cheat.sh/$1"; }                                                       # cheat tar

# delete local branches already merged into the current one
gprune()  { git branch --merged | grep -vE '^\*|main|master|develop' | xargs -r git branch -d; }

# clipboard: pipe anything into the system clipboard
copy() {
  if   (( $+commands[pbcopy] ));  then pbcopy
  elif (( $+commands[wl-copy] )); then wl-copy
  elif (( $+commands[xclip] ));   then xclip -selection clipboard
  elif (( $+commands[xsel] ));    then xsel --clipboard --input
  else printf '\e]52;c;%s\a' "$(base64 | tr -d '\n')"      # OSC52: works over SSH in most terminals
  fi
}
copylast() { fc -ln -1 | sed 's/^ *//' | copy; }
