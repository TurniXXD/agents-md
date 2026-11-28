# shellcheck shell=bash
# install, update, status, uninstall. Requires common.sh and targets.sh.
#
# Ownership model: a path is toolkit-managed only when it is listed in the
# manifest. Anything else is user-managed and is never replaced without
# --force, which first moves the existing path into a backup directory.

MANIFEST_HEADER='# agents-md manifest v1'
TAB=$(printf '\t')

state_dir_for() {
  if [ "$1" = project ]; then
    printf '%s/.agents-md' "$2"
  else
    printf '%s/agents-md' "${XDG_STATE_HOME:-$HOME/.local/state}"
  fi
}

manifest_meta() {
  # manifest_meta <file> <key>
  [ -f "$1" ] || return 0
  head -n 1 "$1" | tr '\t' '\n' | sed -n "s/^$2=//p"
}

manifest_lookup() {
  [ -f "$1" ] || return 0
  awk -F '\t' -v d="$2" '$1 == d { print; exit }' "$1"
}

manifest_entries() {
  [ -f "$1" ] || return 0
  grep -v '^#' "$1" | awk 'NF'
}

is_link_to() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]
}

path_exists() {
  [ -e "$1" ] || [ -L "$1" ]
}

# entry_state <dest> <mode> <src> <hash>
entry_state() {
  local dest="$1" mode="$2" src="$3" hash="$4"
  if ! path_exists "$dest"; then
    printf 'missing'
  elif [ "$mode" = link ]; then
    if ! is_link_to "$dest" "$src"; then
      printf 'foreign'
    elif [ ! -e "$src" ]; then
      printf 'broken'
    else
      printf 'ok'
    fi
  elif [ "$(content_hash "$dest")" != "$hash" ]; then
    printf 'modified'
  elif [ -e "$src" ] && [ "$(content_hash "$src")" != "$hash" ]; then
    printf 'outdated'
  else
    printf 'ok'
  fi
}

report() {
  # report <action> <path> [detail]
  if [ -n "${3:-}" ]; then
    printf '%-9s %s (%s)\n' "$1" "$(pretty_path "$2")" "$3"
  else
    printf '%-9s %s\n' "$1" "$(pretty_path "$2")"
  fi
}

backup_existing() {
  local dest="$1" target
  target="$STATE_DIR/backups/$RUN_ID${dest}"
  report backup "$dest" "to $(pretty_path "$target")"
  [ "$DRY_RUN" = 1 ] && return 0
  mkdir -p "$(dirname "$target")"
  if [ "$STATE_SCOPE" = project ] && [ ! -f "$STATE_DIR/.gitignore" ]; then
    printf 'backups/\n' >"$STATE_DIR/.gitignore"
  fi
  mv "$dest" "$target"
}

place() {
  local src="$1" dest="$2"
  [ "$DRY_RUN" = 1 ] && return 0
  mkdir -p "$(dirname "$dest")"
  if [ "$MODE" = link ]; then
    ln -s "$src" "$dest"
  elif [ -d "$src" ]; then
    cp -RL "$src" "$dest"
  else
    cp -L "$src" "$dest"
  fi
}

# Decide and apply the action for one target; appends to NEW_MANIFEST.
process_target() {
  local kind="$1" name="$2" src_rel="$3" dest="$4"
  local src="$TOOLKIT_ROOT/$src_rel" entry e_mode e_hash state shadow new_hash
  entry=$(manifest_lookup "$MANIFEST" "$dest")
  IFS="$TAB" read -r _ e_mode _ e_hash _ <<EOF
$entry
EOF
  shadow=$(claude_shadow "$kind" "$name" "$dest")

  if [ -n "$shadow" ] && [ -z "$(manifest_lookup "$MANIFEST" "$shadow")" ] && [ "$FORCE" != 1 ]; then
    report conflict "$dest" "would shadow $(pretty_path "$shadow") in Claude Code; rerun with --force to accept"
    CONFLICTS=$((CONFLICTS + 1))
    [ -n "$entry" ] && printf '%s\n' "$entry" >>"$NEW_MANIFEST"
    return 0
  fi

  if ! path_exists "$dest"; then
    report create "$dest"
    place "$src" "$dest"
  elif [ -n "$entry" ]; then
    state=$(entry_state "$dest" "$e_mode" "$src" "$e_hash")
    if [ "$e_mode" = "$MODE" ] && [ "$state" = ok ]; then
      report keep "$dest"
    elif [ "$state" = modified ] || [ "$state" = foreign ]; then
      if [ "$FORCE" != 1 ]; then
        report conflict "$dest" "changed since install; rerun with --force to back up and replace"
        CONFLICTS=$((CONFLICTS + 1))
        printf '%s\n' "$entry" >>"$NEW_MANIFEST"
        return 0
      fi
      backup_existing "$dest"
      report replace "$dest"
      place "$src" "$dest"
    else
      [ "$e_mode" = copy ] && backup_existing "$dest"
      [ "$e_mode" = link ] && [ "$DRY_RUN" != 1 ] && rm "$dest"
      report update "$dest"
      place "$src" "$dest"
    fi
  elif [ "$MODE" = link ] && is_link_to "$dest" "$src"; then
    report adopt "$dest" "already linked to this toolkit"
  elif [ "$FORCE" = 1 ]; then
    backup_existing "$dest"
    report replace "$dest"
    place "$src" "$dest"
  else
    report conflict "$dest" "exists and is not managed by agents-md; rerun with --force to back up and replace"
    CONFLICTS=$((CONFLICTS + 1))
    return 0
  fi

  new_hash=-
  if [ "$MODE" = copy ]; then
    if [ "$DRY_RUN" = 1 ]; then new_hash=$(content_hash "$src"); else new_hash=$(content_hash "$dest"); fi
  fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$dest" "$MODE" "$src" "$new_hash" "$kind:$name" >>"$NEW_MANIFEST"
}

remove_entry() {
  # remove_entry <manifest line>; returns 1 when the entry must be kept.
  local dest mode src hash state
  IFS="$TAB" read -r dest mode src hash _ <<EOF
$1
EOF
  state=$(entry_state "$dest" "$mode" "$src" "$hash")
  case "$state" in
    missing)
      report forget "$dest" "already absent"
      ;;
    modified | foreign)
      if [ "$FORCE" != 1 ]; then
        report keep "$dest" "$state since install; rerun with --force to back up and remove"
        CONFLICTS=$((CONFLICTS + 1))
        return 1
      fi
      backup_existing "$dest"
      ;;
    *)
      report remove "$dest"
      if [ "$DRY_RUN" != 1 ]; then rm -rf "$dest"; fi
      ;;
  esac
  return 0
}

write_manifest() {
  [ "$DRY_RUN" = 1 ] && return 0
  if [ ! -s "$NEW_MANIFEST" ]; then
    rm -f "$MANIFEST"
    return 0
  fi
  mkdir -p "$(dirname "$MANIFEST")"
  {
    printf '%s\truntimes=%s\tmode=%s\ttoolkit=%s\n' "$MANIFEST_HEADER" "$(printf '%s' "$RUNTIMES" | tr ' ' ',')" "$MODE" "$TOOLKIT_ROOT"
    LC_ALL=C sort "$NEW_MANIFEST"
  } >"$MANIFEST.tmp"
  mv "$MANIFEST.tmp" "$MANIFEST"
}

cmd_install() {
  local skills commands name line dest src
  CONFLICTS=0
  RUN_ID=$(date +%Y%m%d-%H%M%S)
  NEW_MANIFEST=$(mktemp "${TMPDIR:-/tmp}/agents-md.XXXXXX")
  trap 'rm -f "$NEW_MANIFEST"' EXIT

  if [ -n "$ONLY" ]; then
    skills="" commands=""
    for name in $ONLY; do
      if [ -d "$TOOLKIT_ROOT/skills/$name" ]; then
        skills="$skills $name"
      else
        commands="$commands $name"
        skills="$skills $(command_skill "$name")"
      fi
    done
    # shellcheck disable=SC2086 # intentional split of a space-separated list
    skills=$(printf '%s\n' $skills | awk 'NF && !seen[$0]++' | tr '\n' ' ')
  else
    skills=$(available_skills | tr '\n' ' ')
    commands=$(available_commands | tr '\n' ' ')
  fi

  [ "$DRY_RUN" = 1 ] && printf 'Dry run: no files will be changed.\n'
  # shellcheck disable=SC2086,SC2016 # list split; literal $skill names
  if [ "$SCOPE" = project ] && list_contains "$(printf '%s\n' $RUNTIMES)" codex && [ -n "$commands" ]; then
    printf 'note: Codex has no project-scoped prompts; Codex uses the skills ($planning, $git-activity, ...).\n'
  fi

  while IFS="$(printf '\t')" read -r kind name src dest; do
    process_target "$kind" "$name" "$src" "$dest"
  done <<EOF
$(plan_targets "$RUNTIMES" "$SCOPE" "$PROJECT_DIR" "$skills" "$commands")
EOF

  # Keep entries outside this run; prune ones whose source left the toolkit.
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    dest=$(printf '%s' "$line" | cut -f 1)
    src=$(printf '%s' "$line" | cut -f 3)
    awk -F '\t' -v d="$dest" '$1 == d { found = 1 } END { exit !found }' "$NEW_MANIFEST" && continue
    if [ -z "$ONLY" ] && [ ! -e "$src" ]; then
      remove_entry "$line" || printf '%s\n' "$line" >>"$NEW_MANIFEST"
    else
      printf '%s\n' "$line" >>"$NEW_MANIFEST"
    fi
  done <<EOF
$(manifest_entries "$MANIFEST")
EOF

  write_manifest
  if [ "$CONFLICTS" -gt 0 ]; then
    printf '%d conflict(s) skipped. Existing files were left unchanged.\n' "$CONFLICTS" >&2
    return "$EXIT_CONFLICT"
  fi
  [ "$DRY_RUN" = 1 ] || printf 'Manifest: %s\n' "$(pretty_path "$MANIFEST")"
  return 0
}

cmd_update() {
  [ -f "$MANIFEST" ] || die "no installation found at $(pretty_path "$MANIFEST"); run 'agents-md install' first"
  [ "$RUNTIMES_SET" = 1 ] || RUNTIMES=$(manifest_meta "$MANIFEST" runtimes | tr ',' ' ')
  [ "$MODE_SET" = 1 ] || MODE=$(manifest_meta "$MANIFEST" mode)
  cmd_install
}

entry_selected() {
  # entry_selected <dest> <kind:name>
  local name="${2#*:}"
  # shellcheck disable=SC2086 # intentional split of a space-separated list
  if [ -n "$ONLY" ] && ! list_contains "$(printf '%s\n' $ONLY)" "$name"; then
    return 1
  fi
  if [ "$RUNTIMES_SET" = 1 ]; then
    plan_targets "$RUNTIMES" "$SCOPE" "$PROJECT_DIR" "$name" "$name" | cut -f 4 | grep -Fxq -- "$1"
    return $?
  fi
  return 0
}

cmd_uninstall() {
  local line dest tag
  CONFLICTS=0
  RUN_ID=$(date +%Y%m%d-%H%M%S)
  [ -f "$MANIFEST" ] || { printf 'Nothing to uninstall: no manifest at %s\n' "$(pretty_path "$MANIFEST")"; return 0; }
  NEW_MANIFEST=$(mktemp "${TMPDIR:-/tmp}/agents-md.XXXXXX")
  trap 'rm -f "$NEW_MANIFEST"' EXIT
  RUNTIMES_HEADER=$(manifest_meta "$MANIFEST" runtimes | tr ',' ' ')
  [ "$DRY_RUN" = 1 ] && printf 'Dry run: no files will be changed.\n'

  while IFS= read -r line; do
    [ -n "$line" ] || continue
    dest=$(printf '%s' "$line" | cut -f 1)
    tag=$(printf '%s' "$line" | cut -f 5)
    if entry_selected "$dest" "$tag"; then
      remove_entry "$line" || printf '%s\n' "$line" >>"$NEW_MANIFEST"
    else
      printf '%s\n' "$line" >>"$NEW_MANIFEST"
    fi
  done <<EOF
$(manifest_entries "$MANIFEST")
EOF

  RUNTIMES="$RUNTIMES_HEADER"
  MODE=$(manifest_meta "$MANIFEST" mode)
  write_manifest
  if [ "$DRY_RUN" != 1 ] && [ "$SCOPE" = project ] && [ ! -f "$MANIFEST" ]; then
    rmdir "$STATE_DIR" 2>/dev/null || true
  fi
  if [ "$CONFLICTS" -gt 0 ]; then
    printf '%d modified file(s) kept.\n' "$CONFLICTS" >&2
    return "$EXIT_CONFLICT"
  fi
  return 0
}

cmd_status() {
  local line dest mode src hash tag state problems=0 first=1
  if [ ! -f "$MANIFEST" ]; then
    if [ "$JSON" = 1 ]; then
      printf '{"installed":false,"manifest":%s,"entries":[]}\n' "$(json_str "$MANIFEST")"
    else
      printf 'Not installed (%s scope). Manifest would be %s\n' "$SCOPE" "$(pretty_path "$MANIFEST")"
    fi
    return 0
  fi
  if [ "$JSON" = 1 ]; then
    printf '{"installed":true,"scope":%s,"manifest":%s,"runtimes":%s,"mode":%s,"entries":[' \
      "$(json_str "$SCOPE")" "$(json_str "$MANIFEST")" \
      "$(json_str "$(manifest_meta "$MANIFEST" runtimes)")" "$(json_str "$(manifest_meta "$MANIFEST" mode)")"
  else
    printf 'Scope: %s  Runtimes: %s  Mode: %s\n' "$SCOPE" "$(manifest_meta "$MANIFEST" runtimes)" "$(manifest_meta "$MANIFEST" mode)"
  fi
  while IFS="$(printf '\t')" read -r dest mode src hash tag; do
    [ -n "$dest" ] || continue
    state=$(entry_state "$dest" "$mode" "$src" "$hash")
    [ "$state" = ok ] || problems=$((problems + 1))
    if [ "$JSON" = 1 ]; then
      [ "$first" = 1 ] || printf ','
      first=0
      printf '{"path":%s,"name":%s,"kind":%s,"mode":%s,"state":%s}' "$(json_str "$dest")" \
        "$(json_str "${tag#*:}")" "$(json_str "${tag%%:*}")" "$(json_str "$mode")" "$(json_str "$state")"
    else
      printf '%-9s %-8s %s\n' "$state" "$mode" "$(pretty_path "$dest")"
    fi
  done <<EOF
$(manifest_entries "$MANIFEST")
EOF
  if [ "$JSON" = 1 ]; then
    printf '],"problems":%d}\n' "$problems"
  elif [ "$problems" -gt 0 ]; then
    printf '%d entr(ies) need attention. Run agents-md update, or inspect modified files.\n' "$problems"
  fi
  [ "$problems" -eq 0 ]
}
