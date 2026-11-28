# shellcheck shell=bash
# Runtime discovery locations. Each line printed by plan_targets is:
#   <kind>\t<name>\t<source-relative-to-toolkit>\t<destination>
# Destinations shared by several runtimes (Codex and Pi both read
# .agents/skills) are printed once.

claude_home() { printf '%s' "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; }
codex_home() { printf '%s' "${CODEX_HOME:-$HOME/.codex}"; }
pi_home() { printf '%s' "${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"; }

# skill_dir <runtime> <scope> <project-dir>
skill_dir() {
  case "$1:$2" in
    claude:global) printf '%s/skills' "$(claude_home)" ;;
    claude:project) printf '%s/.claude/skills' "$3" ;;
    codex:global | pi:global) printf '%s/.agents/skills' "$HOME" ;;
    codex:project | pi:project) printf '%s/.agents/skills' "$3" ;;
  esac
}

# command_dir <runtime> <scope> <project-dir>; empty when unsupported.
command_dir() {
  case "$1:$2" in
    claude:global) printf '%s/commands' "$(claude_home)" ;;
    claude:project) printf '%s/.claude/commands' "$3" ;;
    codex:global) printf '%s/prompts' "$(codex_home)" ;;
    codex:project) ;;
    pi:global) printf '%s/prompts' "$(pi_home)" ;;
    pi:project) printf '%s/.pi/prompts' "$3" ;;
  esac
}

available_skills() {
  local d
  for d in "$TOOLKIT_ROOT"/skills/*/; do
    [ -f "$d/SKILL.md" ] && basename "$d"
  done
}

available_commands() {
  local f
  for f in "$TOOLKIT_ROOT"/commands/*.md; do
    [ -f "$f" ] && basename "$f" .md
  done
}

# Skill a command delegates to, from its "Load and follow the `x` skill" line.
command_skill() {
  # shellcheck disable=SC2016 # backticks are literal Markdown
  sed -n 's/^Load and follow the `\([a-z0-9-]*\)` skill.*/\1/p' "$TOOLKIT_ROOT/commands/$1.md" | head -n 1
}

# plan_targets <runtimes> <scope> <project-dir> <skills> <commands>
plan_targets() {
  local runtimes="$1" scope="$2" project="$3" skills="$4" commands="$5"
  local rt name dir
  {
    for rt in $runtimes; do
      dir=$(skill_dir "$rt" "$scope" "$project")
      for name in $skills; do
        printf 'skill\t%s\tskills/%s\t%s/%s\n' "$name" "$name" "$dir" "$name"
      done
      dir=$(command_dir "$rt" "$scope" "$project")
      [ -n "$dir" ] || continue
      for name in $commands; do
        printf 'command\t%s\tcommands/%s.md\t%s/%s.md\n' "$name" "$name" "$dir" "$name"
      done
    done
  } | awk -F '\t' '!seen[$4]++'
}

# Claude resolves a skill and a command with the same name to the skill, so
# installing one can silently shadow the other. Prints the shadowed path.
claude_shadow() {
  local kind="$1" name="$2" dest="$3" base
  case "$dest" in
    */skills/"$name")
      base=$(dirname "$(dirname "$dest")")
      [ "$kind" = skill ] && [ -e "$base/commands/$name.md" ] && printf '%s' "$base/commands/$name.md"
      ;;
    */commands/"$name".md)
      base=$(dirname "$(dirname "$dest")")
      [ "$kind" = command ] && [ -e "$base/skills/$name" ] && printf '%s' "$base/skills/$name"
      ;;
  esac
  return 0
}
