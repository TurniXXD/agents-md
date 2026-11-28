#!/usr/bin/env bash
# Installation, idempotence, conflicts, backups, update, and uninstall.
# shellcheck source=helpers.sh
. "$(dirname "$0")/helpers.sh"

t_dry_run_changes_nothing() {
  setup_env dry-run
  run install --dry-run
  assert_eq "$RC" 0 "exit code"
  assert_contains "$OUT" "Dry run"
  assert_eq "$(find "$HOME" -mindepth 1 | wc -l | tr -d ' ')" 0 "files created by dry run"
  teardown_env
}

t_global_link_install_is_idempotent() {
  setup_env idempotent
  run install
  assert_eq "$RC" 0 "first install"
  assert_link "$HOME/.claude/skills/planning"
  assert_link "$HOME/.agents/skills/planning"
  assert_link "$HOME/.claude/commands/plan.md"
  assert_link "$HOME/.codex/prompts/plan.md"
  assert_link "$HOME/.pi/agent/prompts/plan.md"
  assert_file "$HOME/.claude/skills/planning/templates/PLAN.md"
  run install
  assert_eq "$RC" 0 "second install"
  assert_eq "$(printf '%s\n' "$OUT" | grep -cvE '^(keep|Manifest:)')" 0 "non-keep actions on reinstall"
  teardown_env
}

t_runtime_selection_and_env_overrides() {
  setup_env runtime-selection
  export CODEX_HOME="$TEST_TMP/codex"
  run install --runtime codex
  assert_eq "$RC" 0 "codex install"
  assert_link "$TEST_TMP/codex/prompts/plan.md"
  assert_link "$HOME/.agents/skills/planning"
  assert_missing "$HOME/.claude"
  assert_missing "$HOME/.pi"
  teardown_env
}

t_only_pulls_in_command_skill() {
  setup_env only
  run install --runtime claude --only do-todo
  assert_eq "$RC" 0 "install --only"
  assert_link "$HOME/.claude/commands/do-todo.md"
  assert_link "$HOME/.claude/skills/planning"
  assert_missing "$HOME/.claude/skills/deployment"
  teardown_env
}

t_unmanaged_file_is_a_conflict() {
  setup_env conflict
  mkdir -p "$HOME/.claude/commands"
  printf 'mine\n' >"$HOME/.claude/commands/plan.md"
  run install --runtime claude
  assert_eq "$RC" 3 "exit code with conflict"
  assert_contains "$OUT" "conflict"
  assert_eq "$(cat "$HOME/.claude/commands/plan.md")" "mine" "user file content"
  run install --runtime claude --force
  assert_eq "$RC" 0 "force install"
  assert_link "$HOME/.claude/commands/plan.md"
  backup=$(find "$HOME/.local/state/agents-md/backups" -name plan.md -type f | head -n 1)
  [ -n "$backup" ] || fail "backup missing"
  [ -n "$backup" ] && assert_eq "$(cat "$backup")" "mine" "backup content"
  teardown_env
}

t_claude_shadow_is_detected() {
  setup_env shadow
  mkdir -p "$HOME/.claude/commands"
  printf 'user command\n' >"$HOME/.claude/commands/code-review.md"
  run install --runtime claude --only code-review
  assert_eq "$RC" 3 "exit code"
  assert_contains "$OUT" "would shadow"
  assert_missing "$HOME/.claude/skills/code-review"
  teardown_env
}

t_project_copy_mode_detects_modifications() {
  setup_env project-copy
  run install --project "$PROJECT" --runtime claude,pi
  assert_eq "$RC" 0 "project install"
  [ -L "$PROJECT/.claude/skills/planning" ] && fail "project default should copy, not link"
  assert_file "$PROJECT/.claude/skills/planning/SKILL.md"
  [ -L "$PROJECT/.claude/skills/planning/templates/PLAN.md" ] && fail "copied template should be dereferenced"
  assert_file "$PROJECT/.pi/prompts/plan.md"
  assert_file "$PROJECT/.agents-md/manifest.tsv"
  run status --project "$PROJECT"
  assert_eq "$RC" 0 "status clean"
  printf 'local edit\n' >>"$PROJECT/.claude/skills/planning/SKILL.md"
  run status --project "$PROJECT"
  assert_eq "$RC" 1 "status with drift"
  assert_contains "$OUT" "modified"
  run update --project "$PROJECT"
  assert_eq "$RC" 3 "update keeps modified file"
  assert_contains "$(cat "$PROJECT/.claude/skills/planning/SKILL.md")" "local edit"
  run uninstall --project "$PROJECT"
  assert_eq "$RC" 3 "uninstall keeps modified file"
  assert_file "$PROJECT/.claude/skills/planning/SKILL.md"
  assert_missing "$PROJECT/.claude/skills/deployment"
  teardown_env
}

t_codex_project_has_no_prompts() {
  setup_env codex-project
  run install --project "$PROJECT" --runtime codex
  assert_eq "$RC" 0 "install"
  assert_contains "$OUT" "no project-scoped prompts"
  assert_file "$PROJECT/.agents/skills/planning/SKILL.md"
  teardown_env
}

t_existing_project_skills_are_preserved() {
  setup_env preserve
  mkdir -p "$PROJECT/.agents/skills/third-party"
  printf -- '---\nname: third-party\ndescription: x\n---\n' >"$PROJECT/.agents/skills/third-party/SKILL.md"
  run install --project "$PROJECT" --runtime codex
  run uninstall --project "$PROJECT"
  assert_eq "$RC" 0 "uninstall"
  assert_file "$PROJECT/.agents/skills/third-party/SKILL.md"
  assert_missing "$PROJECT/.agents/skills/planning"
  assert_missing "$PROJECT/.agents-md/manifest.tsv"
  teardown_env
}

t_uninstall_by_runtime_keeps_others() {
  setup_env uninstall-runtime
  run install
  run uninstall --runtime codex
  assert_eq "$RC" 0 "uninstall codex"
  assert_missing "$HOME/.codex/prompts/plan.md"
  assert_link "$HOME/.claude/commands/plan.md"
  assert_link "$HOME/.pi/agent/prompts/plan.md"
  run uninstall
  assert_eq "$RC" 0 "uninstall all"
  assert_missing "$HOME/.claude/skills/planning"
  assert_missing "$HOME/.local/state/agents-md/manifest.tsv"
  teardown_env
}

t_update_prunes_removed_sources() {
  setup_env prune
  # Install from a private toolkit copy so a skill can be removed safely.
  cp -R "$ROOT" "$TEST_TMP/toolkit"
  rm -rf "$TEST_TMP/toolkit/.git"
  "$TEST_TMP/toolkit/bin/agents-md" install --runtime claude >/dev/null 2>&1
  rm -rf "$TEST_TMP/toolkit/skills/repository-audit"
  OUT=$("$TEST_TMP/toolkit/bin/agents-md" update 2>&1)
  RC=$?
  assert_eq "$RC" 0 "update"
  assert_contains "$OUT" "remove"
  assert_missing "$HOME/.claude/skills/repository-audit"
  assert_link "$HOME/.claude/skills/planning"
  teardown_env
}

t_status_json_is_valid() {
  setup_env status-json
  run status --json
  assert_eq "$RC" 0 "status before install"
  json_valid "$OUT" || fail "invalid JSON before install"
  run install --runtime pi
  run status --json
  json_valid "$OUT" || fail "invalid JSON after install"
  assert_contains "$OUT" '"problems":0'
  teardown_env
}

for t in $(declare -F | awk '{ print $3 }' | grep '^t_'); do "$t"; done
finish
