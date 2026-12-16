export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$HOME/.pixi/bin:$HOME/.cargo/bin:$PATH"
export AWS_VAULT_BACKEND=file

unalias codexcalibur 2>/dev/null || true
codexcalibur() {
  local repo_root common_dir glass_common_dir
  if repo_root=$(git rev-parse --show-toplevel 2>/dev/null) &&
     common_dir=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) &&
     glass_common_dir=$(git -C "$repo_root/../glass_bio" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) &&
     [[ "${common_dir:A}" == "${glass_common_dir:A}" ]]; then
    aws-vault exec claude-viewer-fdr --duration=12h -- \
      codex resume --last --dangerously-bypass-approvals-and-sandbox "$@"
  else
    command codex resume --last --dangerously-bypass-approvals-and-sandbox "$@"
  fi
}

# `main`: switch this worktree to main and update all main_copy_n worktrees.
main() {
  local before output remote commits entry number title line
  local -a prs match
  before=$(git rev-parse refs/heads/main) || return 1
  output=$(_rice_sync_main 2>&1) || {
    print -ru2 -- "$output"
    return 1
  }

  remote=$(git remote get-url origin) || return 1
  remote=${remote##*github.com[/:]}
  commits=$(git log --first-parent --format='%H %s' "$before..main") || return 1
  for entry in "${(@f)commits}"; do
    if [[ $entry =~ '^[0-9a-f]+ (.+) \(#([0-9]+)\)$' ]]; then
      title=$match[1]
      number=$match[2]
    elif [[ $entry =~ '^([0-9a-f]+) Merge pull request #([0-9]+) from ' ]]; then
      number=$match[2]
      title=$(git show -s --format=%b "$match[1]") || return 1
      title=${title%%$'\n'*}
    else
      continue
    fi
    # OSC 8 makes only the title clickable.
    printf -v line '#%s - \e]8;;https://github.com/%s/pull/%s\a%s\e]8;;\a' \
      "$number" "${remote%.git}" "$number" "${title//[[:cntrl:]]/}"
    prs+=("$line")
  done

  local noun=PRs
  (( ${#prs} == 1 )) && noun=PR
  print -rl -- "${#prs} new $noun pulled" "${prs[@]}"
}

_rice_sync_main() {
  local other b occupied copy_path
  other=$(git worktree list --porcelain | awk '
    /^worktree /{p=substr($0,10)}
    /^branch refs\/heads\/main$/{print p}')
  if [[ -n "$other" && "$other" != "$(git rev-parse --show-toplevel)" ]]; then
    local -i n=1
    while true; do
      b="main_copy_$n"
      occupied=$(git worktree list --porcelain | awk -v branch="$b" '
        /^worktree /{p=substr($0,10)}
        $0 == "branch refs/heads/" branch {print p}')
      if [[ -n "$occupied" ]]; then
        (( n += 1 ))
        continue
      fi
      if git show-ref --verify --quiet "refs/heads/$b"; then
        git -C "$other" switch "$b" || return 1
      else
        git -C "$other" switch -c "$b" || return 1
      fi
      break
    done
  fi
  git switch main || return 1

  git pull --ff-only || return 1

  for b in ${(f)"$(git for-each-ref --format='%(refname:short)' 'refs/heads/main_copy_*')"}; do
    [[ "$b" =~ '^main_copy_[0-9]+$' ]] || continue
    if ! git merge-base --is-ancestor "$b" main; then
      echo "main: $b has commits outside main; cannot fast-forward." >&2
      return 1
    fi
    copy_path=$(git worktree list --porcelain | awk -v branch="$b" '
      /^worktree /{p=substr($0,10)}
      $0 == "branch refs/heads/" branch {print p}')
    if [[ -n "$copy_path" ]]; then
      git -C "$copy_path" merge --ff-only main || return 1
    else
      git branch -f "$b" main || return 1
    fi
  done
}

alias codex='codex --dangerously-bypass-approvals-and-sandbox'
alias claude='claude --dangerously-skip-permissions'
