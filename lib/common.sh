# shellcheck shell=bash
# Shared helpers for bin/agents-md. Compatible with bash 3.2 (macOS default).

# shellcheck disable=SC2034 # used by files that source this one
EXIT_ERROR=1
EXIT_USAGE=2
EXIT_CONFLICT=3

die() {
  printf 'agents-md: %s\n' "$1" >&2
  exit "${2:-$EXIT_ERROR}"
}

usage_error() {
  printf 'agents-md: %s\n' "$1" >&2
  printf "Run 'agents-md help' for usage.\n" >&2
  exit "$EXIT_USAGE"
}

warn() {
  printf 'warning: %s\n' "$1" >&2
}

# Print a path with $HOME shortened to ~ for readability.
pretty_path() {
  case "$1" in
    "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# JSON string escaping for paths and short messages.
json_str() {
  printf '"%s"' "$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/	/\\t/g' | awk 'NR > 1 { printf "\\n" } { printf "%s", $0 }' | tr -d '\r')"
}

# Resolve a path through symlinks without relying on GNU readlink -f.
resolve_path() {
  local target="$1" dir link
  while [ -L "$target" ]; do
    dir=$(cd -P "$(dirname "$target")" && pwd)
    link=$(readlink "$target")
    case "$link" in
      /*) target="$link" ;;
      *) target="$dir/$link" ;;
    esac
  done
  dir=$(cd -P "$(dirname "$target")" && pwd)
  printf '%s/%s' "$dir" "$(basename "$target")"
}

sha256_cmd() {
  if command -v sha256sum >/dev/null 2>&1; then
    printf 'sha256sum'
  elif command -v shasum >/dev/null 2>&1; then
    printf 'shasum -a 256'
  else
    return 1
  fi
}

# Content hash of a file or directory, following symlinks.
content_hash() {
  local path="$1" tool
  tool=$(sha256_cmd) || die "copy mode needs sha256sum or shasum; install one or use --mode link"
  if [ -d "$path" ]; then
    (
      cd "$path" || exit 1
      find -L . -type f | LC_ALL=C sort | while IFS= read -r f; do
        printf '%s\n' "$f"
        cat "$f"
      done
    ) | $tool | awk '{ print $1 }'
  else
    $tool <"$path" | awk '{ print $1 }'
  fi
}

# Read a frontmatter field (single-line value) from a Markdown file.
frontmatter_field() {
  awk -v key="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 && index($0, key ":") == 1 {
      value = substr($0, length(key) + 2)
      sub(/^[ \t]+/, "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$1"
}

# Split a comma-separated list into lines.
split_list() {
  printf '%s\n' "$1" | tr ',' '\n' | sed -e 's/^ *//' -e 's/ *$//' | awk 'NF'
}

list_contains() {
  printf '%s\n' "$1" | grep -Fxq -- "$2"
}
