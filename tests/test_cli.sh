#!/usr/bin/env bash
# Usage errors, list, snapshot, todo-lint, and missing dependencies.
# shellcheck source=helpers.sh
. "$(dirname "$0")/helpers.sh"

t_help_and_usage_errors() {
  setup_env usage
  run help
  assert_eq "$RC" 0 "help"
  assert_contains "$OUT" "Usage: agents-md"
  run install --runtime nope
  assert_eq "$RC" 2 "unknown runtime"
  run install --mode hardlink
  assert_eq "$RC" 2 "unknown mode"
  run install --only does-not-exist
  assert_eq "$RC" 2 "unknown --only"
  run install --project "$TEST_TMP/missing"
  assert_eq "$RC" 2 "missing project dir"
  run frobnicate
  assert_eq "$RC" 2 "unknown command"
  run update
  assert_eq "$RC" 1 "update without install"
  teardown_env
}

t_list_json() {
  setup_env list
  run list --json
  assert_eq "$RC" 0 "list"
  json_valid "$OUT" || fail "invalid JSON"
  assert_contains "$OUT" '"name":"planning"'
  assert_contains "$OUT" '"name":"do-todo"'
  teardown_env
}

make_repo() {
  git -C "$PROJECT" init -q -b main
  git -C "$PROJECT" config user.email test@example.com
  git -C "$PROJECT" config user.name test
  printf 'a\n' >"$PROJECT/a.txt"
  git -C "$PROJECT" add a.txt
  git -C "$PROJECT" commit -qm "init"
}

t_snapshot_reports_state() {
  setup_env snapshot
  make_repo
  printf 'b\n' >>"$PROJECT/a.txt"
  printf 'SECRET=1\n' >"$PROJECT/.env"
  printf 'X=\n' >"$PROJECT/.env.example"
  cp "$ROOT/templates/TODO.md" "$PROJECT/TODO.md"
  OUT=$(cd "$PROJECT" && "$CLI" snapshot --json 2>&1)
  RC=$?
  assert_eq "$RC" 0 "snapshot"
  json_valid "$OUT" || fail "invalid JSON: $OUT"
  assert_contains "$OUT" '"branch":"main"'
  assert_contains "$OUT" '"unstaged":1'
  assert_contains "$OUT" '"suspicious_files":[".env"]'
  assert_contains "$OUT" '"tasks":1'
  assert_contains "$OUT" '"linked_worktree":false'
  git -C "$PROJECT" worktree add -q "$PROJECT/.worktrees/w1" -b w1 2>/dev/null
  OUT=$(cd "$PROJECT/.worktrees/w1" && "$CLI" snapshot --json 2>&1)
  assert_contains "$OUT" '"linked_worktree":true'
  OUT=$(cd "$PROJECT" && "$CLI" snapshot 2>&1)
  assert_contains "$OUT" "possible secrets"
  assert_eq "$(git -C "$PROJECT" diff --cached --name-only | wc -l | tr -d ' ')" 0 "snapshot staged nothing"
  teardown_env
}

t_snapshot_outside_repo_and_without_git() {
  setup_env snapshot-errors
  OUT=$(cd "$PROJECT" && "$CLI" snapshot 2>&1)
  RC=$?
  assert_eq "$RC" 1 "outside repository"
  assert_contains "$OUT" "not inside a git repository"
  # PATH with the basic tools but no git.
  mkdir -p "$TEST_TMP/bin"
  for tool in bash sh awk sed grep cat tr cut head sort dirname basename readlink mktemp find wc date printf; do
    p=$(command -v "$tool" 2>/dev/null) && [ -x "$p" ] && ln -s "$p" "$TEST_TMP/bin/$tool"
  done
  OUT=$(cd "$PROJECT" && PATH="$TEST_TMP/bin" "$CLI" snapshot 2>&1)
  RC=$?
  assert_eq "$RC" 1 "missing git"
  assert_contains "$OUT" "git is required"
  teardown_env
}

t_todo_lint() {
  setup_env todo-lint
  run todo-lint "$ROOT/templates/TODO.md"
  assert_eq "$RC" 0 "template is valid"
  cat >"$PROJECT/TODO.md" <<'EOF'
# TODO

## Tasks

### TASK-001: First

- **Status:** Completed
- **Depends on:** TASK-009

- [ ] not done

### TASK-001: Duplicate

- **Status:** Blocked
- **Depends on:** TASK-001

### TASK-3: Bad id

- **Status:** Done

```markdown
### TASK-999: Inside a fence is ignored
```
EOF
  run todo-lint "$PROJECT/TODO.md"
  assert_eq "$RC" 1 "invalid file"
  assert_contains "$OUT" "unchecked item"
  assert_contains "$OUT" "unknown TASK-009"
  assert_contains "$OUT" "duplicate task ID"
  assert_contains "$OUT" "needs a '- **Blocker:**'"
  assert_contains "$OUT" "invalid status 'Done'"
  assert_contains "$OUT" "TASK-NNN"
  printf '%s' "$OUT" | grep -q 'TASK-999' && fail "fenced task was linted"
  run todo-lint "$PROJECT/none.md"
  assert_eq "$RC" 1 "missing file"
  teardown_env
}

t_statusline() {
  setup_env statusline
  script="$ROOT/adapters/claude/statusline/statusline.sh"
  if ! command -v jq >/dev/null 2>&1; then
    printf '  skip statusline: jq not installed\n'
    teardown_env
    return 0
  fi
  make_repo
  OUT=$(printf '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":42.4},"workspace":{"current_dir":"%s"},"cost":{"total_duration_ms":3720000},"rate_limits":{"seven_day":{"used_percentage":10}}}' "$PROJECT" | "$script")
  assert_eq "$OUT" "Opus | ctx 42% | main | project | 1h2m | 7d 10%" "status line"
  OUT=$(printf '{}' | "$script")
  assert_eq "$OUT" "?" "status line with empty input"
  teardown_env
}

for t in $(declare -F | awk '{ print $3 }' | grep '^t_'); do "$t"; done
finish
