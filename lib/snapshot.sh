# shellcheck shell=bash
# Read-only repository and workflow snapshot for handoffs and log-session.
# Never touches the index, the worktree, or the network.

SECRET_PATTERN='(^|/)(\.env($|\.)|id_rsa|id_ed25519|.*\.pem$|.*\.key$|.*\.p12$|.*\.pfx$|credentials(\.json)?$|\.npmrc$|\.netrc$|.*secret.*)'

snapshot_collect() {
  ROOT=$(git rev-parse --show-toplevel)
  BRANCH=$(git symbolic-ref --short -q HEAD || printf '')
  HEAD_SHA=$(git rev-parse --short HEAD 2>/dev/null || printf '')
  HEAD_SUBJECT=$(git log -1 --format=%s 2>/dev/null || printf '')
  UPSTREAM=$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || printf '')
  AHEAD=0 BEHIND=0
  if [ -n "$UPSTREAM" ]; then
    read -r AHEAD BEHIND <<EOF
$(git rev-list --left-right --count "HEAD...$UPSTREAM" 2>/dev/null || printf '0 0')
EOF
  fi
  GIT_DIR_ABS=$(cd "$(git rev-parse --git-dir)" && pwd -P)
  COMMON_DIR_ABS=$(cd "$(git rev-parse --git-common-dir)" && pwd -P)
  LINKED_WORKTREE=false
  [ "$GIT_DIR_ABS" != "$COMMON_DIR_ABS" ] && LINKED_WORKTREE=true
  WORKTREES=$(git worktree list --porcelain 2>/dev/null | grep -c '^worktree ' || true)

  PORCELAIN=$(git status --porcelain=v1 --untracked-files=all)
  STAGED=$(printf '%s\n' "$PORCELAIN" | awk 'length($0) > 2 && substr($0,1,1) !~ /[ ?!]/' | wc -l | tr -d ' ')
  UNSTAGED=$(printf '%s\n' "$PORCELAIN" | awk 'length($0) > 2 && substr($0,2,1) !~ /[ ?!]/' | wc -l | tr -d ' ')
  UNTRACKED=$(printf '%s\n' "$PORCELAIN" | grep -c '^??' || true)
  CONFLICTED=$(printf '%s\n' "$PORCELAIN" | grep -cE '^(DD|AU|UD|UA|DU|AA|UU)' || true)
  STASHES=$(git stash list 2>/dev/null | wc -l | tr -d ' ')
  SUSPICIOUS=$(printf '%s\n' "$PORCELAIN" | awk 'length($0) > 3 { p = substr($0, 4); sub(/.* -> /, "", p); print p }' \
    | grep -E "$SECRET_PATTERN" | grep -vE '\.example$|\.sample$|\.template$' || true)

  TODO_FILE="$ROOT/TODO.md"
  TODO_SUMMARY=""
  [ -f "$TODO_FILE" ] && TODO_SUMMARY=$(awk -v mode=summary -f "$TOOLKIT_ROOT/lib/todo-lint.awk" "$TODO_FILE")
}

todo_count() {
  printf '%s\n' "$TODO_SUMMARY" | awk -F '\t' -v k="$1" '$1 == k { print $2; found = 1 } END { if (!found) print 0 }'
}

file_flag() {
  if [ -f "$ROOT/$1" ]; then printf true; else printf false; fi
}

cmd_snapshot() {
  command -v git >/dev/null 2>&1 || die "git is required for snapshot"
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not inside a git repository"
  snapshot_collect
  local f first
  if [ "$JSON" = 1 ]; then
    printf '{"root":%s,"branch":%s,"head":{"sha":%s,"subject":%s},' \
      "$(json_str "$ROOT")" "$(json_str "$BRANCH")" "$(json_str "$HEAD_SHA")" "$(json_str "$HEAD_SUBJECT")"
    printf '"upstream":%s,"ahead":%d,"behind":%d,"linked_worktree":%s,"worktrees":%d,' \
      "$(json_str "$UPSTREAM")" "$AHEAD" "$BEHIND" "$LINKED_WORKTREE" "$WORKTREES"
    printf '"changes":{"staged":%d,"unstaged":%d,"untracked":%d,"conflicted":%d},"stashes":%d,' \
      "$STAGED" "$UNSTAGED" "$UNTRACKED" "$CONFLICTED" "$STASHES"
    printf '"suspicious_files":['
    first=1
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      [ "$first" = 1 ] || printf ','
      first=0
      printf '%s' "$(json_str "$f")"
    done <<EOF
$SUSPICIOUS
EOF
    printf '],"workflow":{"plan":%s,"handoff":%s,"deploy":%s,"todo":' "$(file_flag PLAN.md)" "$(file_flag HANDOFF.md)" "$(file_flag DEPLOY.md)"
    if [ -f "$TODO_FILE" ]; then
      printf '{"tasks":%d,"pending":%d,"in_progress":%d,"blocked":%d,"completed":%d,"lint_errors":%d}' \
        "$(todo_count tasks)" "$(todo_count Pending)" "$(todo_count 'In progress')" "$(todo_count Blocked)" \
        "$(todo_count Completed)" "$(todo_count errors)"
    else
      printf 'null'
    fi
    printf '}}\n'
    return 0
  fi

  printf '%s\n' "$ROOT"
  printf 'branch:    %s @ %s %s\n' "${BRANCH:-(detached)}" "${HEAD_SHA:-(no commits)}" "$HEAD_SUBJECT"
  if [ -n "$UPSTREAM" ]; then
    printf 'upstream:  %s (ahead %s, behind %s)\n' "$UPSTREAM" "$AHEAD" "$BEHIND"
  else
    printf 'upstream:  none\n'
  fi
  printf 'worktree:  %s (%s total)\n' "$([ "$LINKED_WORKTREE" = true ] && printf linked || printf main)" "$WORKTREES"
  printf 'changes:   %s staged, %s unstaged, %s untracked, %s conflicted; %s stash(es)\n' \
    "$STAGED" "$UNSTAGED" "$UNTRACKED" "$CONFLICTED" "$STASHES"
  if [ -n "$SUSPICIOUS" ]; then
    printf 'review before staging (possible secrets or local config):\n'
    printf '%s\n' "$SUSPICIOUS" | sed 's/^/  - /'
  fi
  printf 'workflow:  PLAN.md=%s HANDOFF.md=%s DEPLOY.md=%s\n' "$(file_flag PLAN.md)" "$(file_flag HANDOFF.md)" "$(file_flag DEPLOY.md)"
  if [ -f "$TODO_FILE" ]; then
    printf 'todo:      %s tasks (%s pending, %s in progress, %s blocked, %s completed), %s lint error(s)\n' \
      "$(todo_count tasks)" "$(todo_count Pending)" "$(todo_count 'In progress')" "$(todo_count Blocked)" \
      "$(todo_count Completed)" "$(todo_count errors)"
  fi
  return 0
}
