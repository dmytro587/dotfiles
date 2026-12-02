# Spec: <task name> (<issue or PR> (<its meaning>))

Issue: <link>

## Goal

<The outcome in the words of the issue or the user. Then one or two sentences "In short: ..." for a reader with no context.>

```text
task 1 (<name>) ──► task 2 (<name>)
task 3 (<name>)   (outside the PR, per D2 (<meaning>))
```

## Acceptance criteria

| ID | Criterion | Evidence | Tasks |
|---|---|---|---|
| AC1 | <criterion> | <the test or the check that proves it> | 1 (<name>) |
| AC2 | <criterion> | <the test or the check that proves it> | 2 (<name>), 3 (<name>) |

In chat and in other files, write an ID with its short meaning: AC1 (<short meaning>), AC2 (<short meaning>).

## Scope and non-goals

- In scope: <what the PR or the change holds>.
- Not covered: <what stays open, per Dn (<meaning>)>; in the [backlog](backlog.md).

## Tasks

| Task | File | Covers | Ships as |
|---|---|---|---|
| 1 (<name>) | [t1-<name>.md](tasks/t1-<name>.md) | AC1 (<meaning>) | <PR, live change> |

## When this folder is finished

- <Each task meets its "Done when", where>.
- <The PR is merged; GitHub writes by the user>.
- The agent has offered to copy the decisions that must last into durable places, and to archive this folder with the `archiving-docs-to-topics` skill.
