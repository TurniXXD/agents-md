# Validate TODO.md against skills/planning/references/todo-format.md.
# Usage: awk -v mode=lint|summary -f todo-lint.awk TODO.md
# lint: prints "file:line: message" per problem; exit 1 when any.
# summary: prints "<status>\t<count>" lines and "tasks\t<n>".

function finish_task() {
  if (id == "") return
  if (status_count == 0) problem(task_line, id ": missing '- **Status:**' line")
  if (status_count > 1) problem(task_line, id ": more than one Status line")
  if (cur_status == "Blocked" && !has_blocker) problem(task_line, id ": Blocked task needs a '- **Blocker:**' line")
  if (cur_status == "Completed" && unchecked > 0) problem(task_line, id ": Completed but " unchecked " unchecked item(s) remain")
  if (cur_status != "") counts[cur_status]++
  id = ""
}

function problem(line, msg) {
  errors++
  if (mode != "summary") printf "%s:%d: %s\n", FILENAME, line, msg
}

BEGIN {
  valid["Pending"] = 1; valid["In progress"] = 1; valid["Blocked"] = 1; valid["Completed"] = 1
  in_comment = 0; in_fence = 0; id = ""; tasks = 0
}

{
  line = $0
  if (in_comment) { if (index(line, "-->")) in_comment = 0; next }
  if (line ~ /^[ \t]*<!--/ && !index(line, "-->")) { in_comment = 1; next }
  if (line ~ /^[ \t]*(```|~~~)/) { in_fence = !in_fence; next }
  if (in_fence) next

  if (line ~ /^## /) { finish_task(); next }

  if (line ~ /^### TASK-/) {
    finish_task()
    if (match(line, /^### TASK-[0-9][0-9][0-9]+: [^ ]/)) {
      id = line; sub(/^### /, "", id); sub(/:.*/, "", id)
    } else {
      problem(NR, "task heading must be '### TASK-NNN: Title'")
      id = line; sub(/^### /, "", id); sub(/[: ].*/, "", id)
    }
    if (id in seen) problem(NR, id ": duplicate task ID (first at line " seen[id] ")")
    else seen[id] = NR
    tasks++; order[tasks] = id
    task_line = NR; cur_status = ""; has_blocker = 0; unchecked = 0; status_count = 0
    next
  }

  if (id == "") next

  if (line ~ /^- \*\*Status:\*\*/) {
    status_count++
    s = line; sub(/^- \*\*Status:\*\*[ \t]*/, "", s); sub(/[ \t]+$/, "", s)
    if (!(s in valid)) problem(NR, id ": invalid status '" s "' (use Pending, In progress, Blocked, Completed)")
    cur_status = s
  } else if (line ~ /^- \*\*Blocker:\*\*/) {
    b = line; sub(/^- \*\*Blocker:\*\*[ \t]*/, "", b)
    if (b != "") has_blocker = 1
  } else if (line ~ /^- \*\*Depends on:\*\*/) {
    d = line; sub(/^- \*\*Depends on:\*\*[ \t]*/, "", d)
    deps[tasks] = d; deps_line[tasks] = NR
  } else if (line ~ /^[ \t]*- \[ \]/) {
    unchecked++
  }
}

END {
  finish_task()
  for (i = 1; i <= tasks; i++) {
    t = order[i]
    if (!(i in deps)) continue
    d = deps[i]
    if (d == "none" || d == "") continue
    n = split(d, parts, /[ ,]+/)
    for (j = 1; j <= n; j++) {
      p = parts[j]
      gsub(/[^A-Za-z0-9-]/, "", p)
      if (p == "") continue
      if (p !~ /^TASK-[0-9]+$/) continue
      if (p == t) problem(deps_line[i], t ": depends on itself")
      else if (!(p in seen)) problem(deps_line[i], t ": depends on unknown " p)
    }
  }
  if (mode == "summary") {
    printf "tasks\t%d\n", tasks
    printf "Pending\t%d\nIn progress\t%d\nBlocked\t%d\nCompleted\t%d\n", counts["Pending"], counts["In progress"], counts["Blocked"], counts["Completed"]
    printf "errors\t%d\n", errors
    exit 0
  }
  if (tasks == 0) { printf "%s: no '### TASK-NNN:' tasks found\n", FILENAME; exit 1 }
  if (errors > 0) exit 1
  exit 0
}
