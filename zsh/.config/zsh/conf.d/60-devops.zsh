# DevOps shortcuts. Every block loads only when its tool is installed.
# (Already defined elsewhere: g gs gl ga gd gds gc gca gp gpl gpf gb gco gsw gf gcl gss, dk dc dps)

# ---------- git: more aliases ----------
alias gst='git status'
alias gaa='git add --all'
alias gap='git add --patch'
alias gcm='git commit -m'
alias gswc='git switch -c'
alias grs='git restore'
alias grss='git restore --staged'
alias grb='git rebase'
alias grbi='git rebase -i'
alias grbc='git rebase --continue'
alias grba='git rebase --abort'
alias gmg='git merge'
alias gchp='git cherry-pick'
alias gsp='git stash pop'
alias gsl='git stash list'
alias gsh='git show'
alias gdw='git diff --word-diff'
alias gla='git log --oneline --graph --decorate --all -30'
alias gundo='git reset --soft HEAD~1'      # undo the last commit, keep the changes staged
alias gwt='git worktree'

gwip()   { git add -A && git commit -m "--wip-- [skip ci]"; }            # quick save point
gunwip() { [[ $(git log -1 --format=%s) == --wip--* ]] && git reset HEAD~1 || echo "last commit is not a wip commit"; }
gmain()  {                                                              # switch to main / master
  local b; b=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null) && b=${b#origin/} || b=main
  git switch "$b"
}

if (( $+commands[fzf] )); then
  fga() {          # fga   fuzzy-pick changed files to stage
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo"; return 1; }
    local -a f
    f=(${(f)"$(git status --short | fzf -m --prompt='stage> ' | cut -c4-)"})
    (( $#f )) && git add -- "${f[@]}"
  }
  fgl() {          # fgl   browse the log with a diff preview on the right
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo"; return 1; }
    local h='grep -o "[a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9]*" | head -1'
    git log --oneline --graph --color=always | fzf --ansi --no-sort --reverse \
      --preview "git show --color=always \$(printf '%s\n' {} | $h)"
  }
fi

# ---------- kubectl ----------
if (( $+commands[kubectl] )); then
  alias k='kubectl'
  alias kg='kubectl get'
  alias kgp='kubectl get pods'
  alias kgpw='kubectl get pods -o wide'
  alias kgpa='kubectl get pods -A'
  alias kgs='kubectl get svc'
  alias kgd='kubectl get deploy'
  alias kgn='kubectl get nodes -o wide'
  alias kgi='kubectl get ingress'
  alias kga='kubectl get all'
  alias kge='kubectl get events --sort-by=.lastTimestamp'
  alias kd='kubectl describe'
  alias kl='kubectl logs'
  alias klf='kubectl logs -f --tail=100'
  alias kex='kubectl exec -it'
  alias kaf='kubectl apply -f'
  alias kak='kubectl apply -k'
  alias kdf='kubectl delete -f'
  alias kpf='kubectl port-forward'
  alias kro='kubectl rollout status'
  alias krr='kubectl rollout restart'
  alias ktp='kubectl top pods'
  alias ktn='kubectl top nodes'
  alias kcc='kubectl config current-context'
  alias kgcm='kubectl get configmaps'
  alias kgsec='kubectl get secrets'
  alias kgns='kubectl get namespaces'
  alias kdel='kubectl delete'
  (( $+commands[jq] )) && ksecret() { kubectl get secret "$@" -o json | jq '.data | map_values(@base64d)'; }   # ksecret name [-n ns]: decoded values

  # kctx / kns: switch context / namespace (skipped when the kubectx / kubens tools exist)
  if (( ! $+commands[kubectx] )); then
    kctx() {       # kctx [context]   show or switch the context (no argument: pick with fzf)
      if [[ -n $1 ]]; then kubectl config use-context "$1"
      elif (( $+commands[fzf] )); then
        local c
        c=$(kubectl config get-contexts -o name | fzf --prompt='context> ' --header="current: $(kubectl config current-context 2>/dev/null)") \
          && [[ -n $c ]] && kubectl config use-context "$c"
      else kubectl config get-contexts
      fi
    }
  fi
  if (( ! $+commands[kubens] )); then
    kns() {        # kns [namespace]   show or switch the namespace (no argument: pick with fzf)
      local ns=$1
      if [[ -z $ns ]]; then
        (( $+commands[fzf] )) || { kubectl config view --minify --output 'jsonpath={..namespace}'; echo; return; }
        ns=$(kubectl get namespaces -o name | sed 's|^namespace/||' | fzf --prompt='namespace> ') || return
        [[ -n $ns ]] || return 0
      fi
      kubectl config set-context --current --namespace="$ns"
    }
  fi

  if (( $+commands[fzf] )); then
    kpod()   { kubectl get pods "$@" --no-headers | fzf --prompt='pod> ' | awk '{print $1}'; }      # prints the chosen pod
    klogs()  { local p; p=$(kpod "$@") && [[ -n $p ]] && kubectl logs -f --tail=200 "$p" "$@"; }    # klogs [-n ns]
    kshell() {     # kshell [-n ns]   pick a pod and open bash (or sh) in it
      local p rc; p=$(kpod "$@") && [[ -n $p ]] || return
      kubectl exec -it "$p" "$@" -- bash; rc=$?
      (( rc == 126 || rc == 127 )) && kubectl exec -it "$p" "$@" -- sh
    }
  fi
fi

# ---------- Docker / Compose ----------
if (( $+commands[docker] )); then
  alias dpa='docker ps -a'
  alias dim='docker images'
  alias dex='docker exec -it'
  alias dlg='docker logs -f --tail=100'
  alias dstats='docker stats --no-stream'
  alias dprune='docker system prune'          # asks before deleting
  alias dcu='docker compose up -d'
  alias dcd='docker compose down'
  alias dcr='docker compose restart'
  alias dcl='docker compose logs -f --tail=100'
  alias dcp='docker compose ps'
  alias dcb='docker compose build'
  alias dcx='docker compose exec'

  if (( $+commands[fzf] )); then
    _docker_pick() { docker ps "$@" --format '{{.Names}}\t{{.Image}}\t{{.Status}}' | fzf --prompt='container> ' | cut -f1; }
    dsh() {        # dsh   pick a running container and open bash (or sh) in it
      local c rc; c=$(_docker_pick) && [[ -n $c ]] || return
      docker exec -it "$c" bash; rc=$?
      (( rc == 126 || rc == 127 )) && docker exec -it "$c" sh
    }
    dlogs() { local c; c=$(_docker_pick -a) && [[ -n $c ]] && docker logs -f --tail=200 "$c"; }     # follow a container's logs
    drm() {        # drm   pick containers (Tab = several) and remove them
      local -a c
      c=(${(f)"$(docker ps -a --format '{{.Names}}\t{{.Image}}\t{{.Status}}' | fzf -m --prompt='remove> ' | cut -f1)"})
      (( $#c )) && docker rm "${c[@]}"
    }
  fi
fi

# ---------- Terraform ----------
if (( $+commands[terraform] )); then
  alias tf='terraform'
  alias tfi='terraform init'
  alias tfiu='terraform init -upgrade'
  alias tfv='terraform validate'
  alias tff='terraform fmt -recursive'
  alias tfp='terraform plan'
  alias tfpo='terraform plan -out=tfplan'      # save the plan ...
  alias tfaa='terraform apply tfplan'          # ... and apply exactly that plan
  alias tfa='terraform apply'
  alias tfd='terraform destroy'
  alias tfo='terraform output'
  alias tfsl='terraform state list'
  alias tfsh='terraform state show'
  alias tfw='terraform workspace'
  if (( $+commands[fzf] )); then
    tfws() {       # tfws   pick a Terraform workspace
      local w
      w=$(terraform workspace list | sed 's/^[* ]*//' | grep -v '^$' | fzf --prompt='workspace> ') \
        && [[ -n $w ]] && terraform workspace select "$w"
    }
  fi
fi

# ---------- AWS ----------
if (( $+commands[aws] )); then
  alias awswho='aws sts get-caller-identity'
  awsp() {         # awsp [profile | -]   set AWS_PROFILE (no argument: pick with fzf, `-` unsets it)
    local p=$1
    if [[ $p == - ]]; then unset AWS_PROFILE; echo "AWS_PROFILE unset"; return; fi
    if [[ -z $p ]]; then
      (( $+commands[fzf] )) || { aws configure list-profiles; return; }
      p=$(aws configure list-profiles | fzf --prompt='aws profile> ' --header="current: ${AWS_PROFILE:-default}") || return
      [[ -n $p ]] || return 0
    fi
    export AWS_PROFILE=$p
    echo "AWS_PROFILE=$p"
  }
  awsr() {         # awsr [region]   set (or show) the default region
    if [[ -n $1 ]]; then export AWS_REGION=$1 AWS_DEFAULT_REGION=$1; fi
    echo "AWS_REGION=${AWS_REGION:-unset}"
  }
  awsec2() {       # awsec2   table of EC2 instances in the current region
    aws ec2 describe-instances --output table \
      --query 'Reservations[].Instances[].[InstanceId,State.Name,InstanceType,PrivateIpAddress,PublicIpAddress,Tags[?Key==`Name`]|[0].Value]'
  }
fi

# ---------- Ansible ----------
if (( $+commands[ansible-playbook] )); then
  alias ap='ansible-playbook'
  alias apc='ansible-playbook --check --diff'
  alias av='ansible-vault'
  alias agi='ansible-galaxy install -r requirements.yml'
fi

# ---------- Helm ----------
if (( $+commands[helm] )); then
  alias hls='helm list -A'
  alias hup='helm upgrade --install'
  alias hun='helm uninstall'
  alias hrepo='helm repo update'
  alias htpl='helm template'
  alias hlint='helm lint'
fi

# ---------- GitHub CLI ----------
if (( $+commands[gh] )); then
  alias ghpc='gh pr create --fill'
  alias ghpl='gh pr list'
  alias ghpw='gh pr view --web'
  alias ghrw='gh repo view --web'
  alias ghrun='gh run list'
  alias ghwatch='gh run watch'
fi

# ---------- systemd ----------
if (( $+commands[systemctl] )); then
  alias sc='sudo systemctl'
  alias scs='systemctl status'
  alias scr='sudo systemctl restart'
  alias jctl='sudo journalctl -xeu'            # jctl nginx
  alias jctlf='sudo journalctl -f'
fi
