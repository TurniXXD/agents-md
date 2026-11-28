# Session checkpoint

Use this before compacting a long chat within the same session. To continue in another session, runtime, or machine, use the `session-handoff` skill and `templates/HANDOFF.md` instead.

```markdown
# Objective

<One sentence describing the current outcome.>

## Decisions

- <Decision and its constraint.>

## Active files

- `<path>`: <current state or responsibility>

## Verification

- Passed: <completed focused checks>
- Pending: <required final gates>
- Failed: <unresolved failure and full log path>

## Remaining work

1. <Next concrete step>

## Do not repeat

- <Resolved investigation, superseded approach, or unchanged file that does not need rereading.>
```
