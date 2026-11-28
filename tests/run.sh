#!/usr/bin/env bash
# Run every tests/test_*.sh file; exit 1 when any fails.
cd "$(dirname "$0")" || exit 1
status=0
for t in test_*.sh; do
  bash "$t" || status=1
done
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck -x -s bash ../bin/agents-md ../lib/*.sh ../adapters/claude/statusline/statusline.sh ./*.sh; then
    printf 'shellcheck: ok\n'
  else
    status=1
  fi
else
  printf 'shellcheck: skipped (not installed)\n'
fi
exit "$status"
