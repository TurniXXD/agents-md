# shellcheck shell=bash disable=SC2034
# Variables set here (OUT, RC, CURRENT) are read by the test files.
# Minimal assertion helpers for the shell test suite. No dependencies.

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CLI="$ROOT/bin/agents-md"
FAILURES=0
CURRENT=""

fail() {
  FAILURES=$((FAILURES + 1))
  printf '  FAIL %s: %s\n' "$CURRENT" "$1"
}

assert_eq() {
  [ "$1" = "$2" ] || fail "${3:-values differ}: expected '$2', got '$1'"
}

assert_file() { [ -f "$1" ] || fail "expected file $1"; }
assert_link() { [ -L "$1" ] || fail "expected symlink $1"; }
assert_missing() { { [ -e "$1" ] || [ -L "$1" ]; } && fail "expected $1 to be absent"; return 0; }
assert_contains() {
  printf '%s' "$1" | grep -Fq -- "$2" || fail "${3:-output} does not contain '$2'"
}

# Fresh isolated HOME and project for each test; runtime overrides cleared.
setup_env() {
  CURRENT="$1"
  TEST_TMP=$(mktemp -d "${TMPDIR:-/tmp}/agents-md-test.XXXXXX")
  export HOME="$TEST_TMP/home"
  mkdir -p "$HOME"
  unset XDG_STATE_HOME CLAUDE_CONFIG_DIR CODEX_HOME PI_CODING_AGENT_DIR
  PROJECT="$TEST_TMP/project"
  mkdir -p "$PROJECT"
}

teardown_env() {
  rm -rf "$TEST_TMP"
}

# run <args...>: sets OUT (stdout+stderr) and RC.
run() {
  OUT=$("$CLI" "$@" 2>&1)
  RC=$?
}

finish() {
  if [ "$FAILURES" -gt 0 ]; then
    printf '%s: %d failure(s)\n' "$(basename "$0")" "$FAILURES"
    exit 1
  fi
  printf '%s: ok\n' "$(basename "$0")"
}

json_valid() {
  if command -v python3 >/dev/null 2>&1; then
    printf '%s' "$1" | python3 -c 'import json,sys; json.load(sys.stdin)' 2>/dev/null
  elif command -v jq >/dev/null 2>&1; then
    printf '%s' "$1" | jq -e . >/dev/null 2>&1
  else
    return 0
  fi
}
