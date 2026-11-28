#!/usr/bin/env bash
# Optional Claude Code status line. Reads only the documented JSON that Claude
# Code pipes on stdin plus local git state. No credentials, no network.
# Requires jq. Not installed automatically; see adapters/claude/README.md.

command -v jq >/dev/null 2>&1 || { printf 'statusline: jq not found'; exit 0; }

input=$(cat)
field() { printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null; }

model=$(field '.model.display_name')
effort=$(field '.effort.level')
ctx=$(field '.context_window.used_percentage')
dir=$(field '.workspace.current_dir')
worktree=$(field '.worktree.name')
[ -n "$worktree" ] || worktree=$(field '.workspace.git_worktree')
duration_ms=$(field '.cost.total_duration_ms')
five=$(field '.rate_limits.five_hour.used_percentage')
week=$(field '.rate_limits.seven_day.used_percentage')
agent=$(field '.agent.name')

parts=""
add() { [ -n "$1" ] && parts="${parts:+$parts | }$1"; }

add "${model:-?}${effort:+ ($effort)}"
[ -n "$agent" ] && add "agent $agent"
[ -n "$ctx" ] && add "ctx $(printf '%.0f' "$ctx")%"

if [ -n "$dir" ] && git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$dir" --no-optional-locks symbolic-ref --short -q HEAD || git -C "$dir" rev-parse --short HEAD)
  dirty=$(git -C "$dir" --no-optional-locks status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  if [ "$dirty" -gt 0 ]; then add "$branch *$dirty"; else add "$branch"; fi
fi
[ -n "$worktree" ] && add "wt $worktree"
[ -n "$dir" ] && add "$(basename "$dir")"

if [ -n "$duration_ms" ]; then
  mins=$((${duration_ms%.*} / 60000))
  add "$((mins / 60))h$((mins % 60))m"
fi
[ -n "$five" ] && add "5h $(printf '%.0f' "$five")%"
[ -n "$week" ] && add "7d $(printf '%.0f' "$week")%"

printf '%s' "$parts"
