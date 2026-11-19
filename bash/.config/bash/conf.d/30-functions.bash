up()    { local n=${1:-1} d=""; while (( n-- > 0 )); do d+="../"; done; cd "${d:-.}"; }   # up 3
cl()    { cd "$@" && ls; }                                      # cd then list
tmpd()  { cd "$(mktemp -d)"; }                                  # scratch directory
groot() { local r; r=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not a git repo"; return 1; }; cd "$r"; }

dud()   { du -h --max-depth="${1:-1}" 2>/dev/null | sort -hr | head -n "${2:-20}"; }       # biggest folders
big()   { find "${1:-.}" -type f -printf '%s %p\n' 2>/dev/null | sort -nr | head -n "${2:-20}" | numfmt --to=iec --field=1; }   # biggest files
ff()    { if command -v fd >/dev/null 2>&1; then fd -i "$1"; else find . -iname "*$1*" 2>/dev/null; fi; }   # find by name
histg() { history | grep -i -- "$@"; }

calc()    { python3 -c "from math import *; print($*)"; }       # calc "2**10 + sqrt(9)"
genpass() { LC_ALL=C tr -dc 'A-Za-z0-9_@#%+=' </dev/urandom | head -c "${1:-24}"; echo; }
venv()    { [[ -d .venv ]] || python3 -m venv .venv; source .venv/bin/activate; }          # create/activate ./.venv
note()    { mkdir -p ~/notes && ${EDITOR:-vi} ~/notes/"$(date +%F)".md; }                 # daily note
timer()   { sleep "${1:-60}"; printf '\a'; echo "timer done"; }                           # timer 300
weather() { curl -s "wttr.in/${1:-}?format=3"; }
cheat()   { curl -s "cheat.sh/$1"; }                                                       # cheat tar

# delete local branches already merged into the current one
gprune()  { git branch --merged | grep -vE '^\*|main|master|develop' | xargs -r git branch -d; }
