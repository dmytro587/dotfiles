---
name: tracking-task-progress
description: Use when the current worktree has a `./docs/task/` folder, at session start, before reading or changing `progress.md` or other files in `./docs/task/`, or when coordinating parent and child worktrees.
---

# Tracking task progress in `./docs/task/`

`./docs/task/` holds the development-time context of one task. Each fact has one home: changing status lives only in `progress.md` State; stable specs live in `spec.md` and `tasks/`.

## Layout

```text
docs/task/
  progress.md    status banner, Next action, State, Known risks, Open questions and risks, Context files
  inbox.md       live child reports in multi-worktree Coordinators (owned exclusively by the Mailbox)
  spec.md        Goal, acceptance criteria AC1..ACn, scope and non-goals, task map (no status), finish list
  decisions.md   D1..Dn: cross-task decisions
  tasks/         one file per task: design, plan, Done when, rollback (no Status paragraph)
  runs/<task>/   README.md (what ran, results) + raw/ (dumps, logs, scripts)
  side/          work outside the Goal, each file with its own state line
  backlog.md     later work, out of scope
  review/        PR review workspace (`tracking-pr-reviews`)
  code-review/   code/quality reviews, one file per round (`review`)
  spec-review/   reviews of task files (`reviewing-task-specs`)
  github/        issue and GitHub drafts (`writing-github`)
```

- Copy the shape of [templates/](templates/) and [example/progress.md](example/progress.md), not their content. Keep pre-existing layouts (no `spec.md`) until the user asks to migrate. A phase with 2+ context files gets its own folder (`research/`), linked from Context files with what it settles.

## Life cycle, lint, and GitHub drafts

- **Git:** Never stage, unstage, commit, or push `./docs/task/` unless the user explicitly asks to stage/unstage (commit and push: never).
- **Finish:** When `spec.md`'s finish list holds, offer to copy lasting decisions to durable places (PR, README) and archive `./docs/task/` with `archiving-docs-to-topics` (user starts it).
- **Lint:** After editing `./docs/task/`, run `bash ~/.agents/skills/tracking-task-progress/lint-task-docs.sh` and fix every hard finding (if a check is wrong, fix the script, not the text). Size warnings signal accumulated history: move non-current detail to its owning file; never shorten or split a record to silence a warning.
- **Labels:** Expand every ID in brackets on every mention (`AC2 (unapproved pods rejected)`, `D7 (no trust list)`), in task files too.
- **Text going to GitHub:** **REQUIRED SUB-SKILL:** load `writing-github` and its matching reference (`pr-descriptions.md`, `issues.md`, or `comments.md`) before writing or updating any draft in `./docs/task/`. Issue drafts live in `./docs/task/github/<topic>-issue-draft.md`. Keep decision IDs, finding numbers, and `./docs/task/` links out of GitHub drafts.

## Parent and child worktrees

When `spec.md` has a `## Worktrees` table (Coordinator or Sub-coordinator) or a `Parent:` line (child), or when creating a worktree for a part of the task: **REQUIRED:** load [parent-child.md](parent-child.md) at session start, before delegating or acting on a child, and before sending or acting on a report.

## Entry point and handoffs

Task files describe state; they do not authorize work.

- **Session start:** Read `progress.md`, then `spec.md`. Read other files only when linked and needed now.
- **Handoff / resume:** Use AGENTS.md reply mode 3 from State. Run the Next action test before reporting Next action; if it fails, report the blocker and corrected next action instead. Keep earlier checks apart from current evidence. A narrow follow-up ("which file?") gets only its answer.
- **Stay on Goal:** If a reply digs into unasked details, connect it to the Goal in one line or stop digging.
- **Execution scope:** While executing, take the next authorized step when prerequisites hold. Explanations, status checks, reviews, and proposals do not authorize steps. Never pick up backlog or side items to fill a turn.
- **Closing a milestone:** Before declaring a milestone done (its "Done when" holds), read the next milestone's plan and check for drift, missing prerequisites, user decisions, or open findings (cite file/line or command output; no unproven gaps). Fix in-scope gaps; put the rest in the next milestone brief. End with a milestone brief (load [reference.md](reference.md#milestone-brief) + AGENTS.md reply mode 3); small tasks get no brief.
- **Waiting:** Name the dependency, the next check, and who starts it. Call a check running or scheduled only when a tool reports it.

## `progress.md`, `spec.md`, `decisions.md`, `tasks/`

- **Status banner (5 lines):** phase, last verified result, next action and actor, what needs the user now, date. **Replace** each line with the current snapshot on every State or Next action change; never append history (older results move to State or `runs/`).
- **Next action:** one step per line with actor and check. Elsewhere, name the step itself, not its number.
- **Next action test:** Before writing or reporting Next action, check every open/unfinished item: can its result change what the step produces? If yes, that item comes first or blocks the step (record the effect). When Next action enters a new phase, re-read `progress.md` and test the first step; if a phase ends with a design/plan, offer `reviewing-task-specs`.
- **State & records:** Replace status lines; move run details to `runs/<task>/README.md` or the task file and link them. Never write "ready" or "done" while blocked. Records state conclusion first, who decided and why, in 1 to 3 sentences with a link. Record findings; do not record unconfirmed proposals.
- **Known risks, Open questions, Decisions placement:** **REQUIRED:** load [reference.md](reference.md) before adding, moving, or removing records in `decisions.md`, Known risks, or Open questions and risks.
- **`spec.md` & `decisions.md`:** `spec.md` changes only when Goal, criteria, or scope change (no status). Task "Done when" and tests cite covered criteria. `decisions.md` never reuses IDs; replaced decisions keep one line with reason.
- **Task files (`tasks/`):** Design, plan, "Done when", rollback, and task-local decisions; no `Status:` paragraph; mark unconfirmed proposals clearly. Add a before/after text diagram when a change alters routing or flow order, and mark observed vs. inferred paths in `runs/<task>/README.md`.
- **Scope gate:** Work outside the Goal goes to `side/<topic>.md` (done now) or `backlog.md` (later). It enters `progress.md` State as a one-line link only when it blocks a task or PR.
