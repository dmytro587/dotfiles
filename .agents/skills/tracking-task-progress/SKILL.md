---
name: tracking-task-progress
description: Use when the current worktree has a `./docs/task/` folder, at session start, and before you read or change `progress.md` or other files in `./docs/task/`.
---

# Tracking task progress in `./docs/task/`

`./docs/task/` is the development-time context of one task. It keeps the stable spec apart from the changing state, so that each fact has one home: status lives only in the State section of `progress.md`.

## Layout

```text
docs/task/
  progress.md    status banner, Next action, State, Known risks, Open questions and risks, Context files
  inbox.md       live child reports in multi-worktree parents (owned exclusively by the Mailbox agent)
  spec.md        Goal, acceptance criteria AC1..ACn, scope and non-goals, task map (no status), finish list
  decisions.md   D1..Dn: the decisions that govern more than one task
  tasks/         one file per task: design, plan, Done when, rollback
  runs/<task>/   README.md (what ran, the results) + raw/ (dumps, logs, scripts)
  side/          work outside the Goal, each file with its own short state
  backlog.md     later work, out of scope
  review/        PR review workspace (tracking-pr-reviews)
  code-review/   code and quality reviews, one file per round (review)
  spec-review/   reviews of the task files (reviewing-task-specs)
  github/        issue drafts and other GitHub drafts (writing-github)
```

- Copy the shape of [templates/](templates/) and the [example](example/progress.md), not their content.
- A folder made before this layout (no `spec.md`) keeps its layout until the user asks to move it; then give every old record a home and run the lint.
- A phase with 2 or more context files gets its own folder (`research/`). Link each context file from Context files with what it settles.

## Life cycle and lint

- The user may stage `./docs/task/` to see in `git diff` what you add. Do not stage or unstage it unless the user asks. Commit and push: never.
- When the finish list in `spec.md` holds, offer to copy the decisions that must last into durable places (the PR description, a README), and to archive the folder with the `archiving-docs-to-topics` skill (the user starts it).
- After you edit the folder, run `bash ~/.agents/skills/tracking-task-progress/lint-task-docs.sh` and fix every finding; the Stop hook also runs it. When a finding is wrong, fix the script, not the text.
- A size warning is a question, not a failure: move what is no longer current state to the file that owns it, and never shorten or split a record to make the warning go away.
- Labels follow the label rule of AGENTS.md, in files too. Task file IDs: AC (acceptance criterion), D (decision), and review finding IDs, for example "AC2 (unapproved pods are rejected)", "D7 (no trust list)".

## Text that goes to GitHub

A draft in `./docs/task/` that will be posted on GitHub (a PR description, an issue body, an issue or PR comment, a reply, a review text): **REQUIRED SUB-SKILL:** use `writing-github` and load its matching reference (`pr-descriptions.md`, `issues.md`, or `comments.md`) before you write or update it, and check the whole draft against it after each edit. Issue drafts live in `./docs/task/github/<topic>-issue-draft.md`. Decision IDs, finding numbers and links to `./docs/task/` stay in the task files, not in the draft.

## Entry point and handoffs

Task files describe state; they do not authorize work. Apply these rules to the task the user asks about now, not to unrelated pending items.

- **Entry point.** At session start, read `progress.md`, then `spec.md`. Read other files only when they are linked and the current work needs them.
- **Orient at a handoff.** When the user asks for status, resumes the task, or you stop with requested work unfinished, use the state list of AGENTS.md (reply mode 3), from the State section. Before you report the next action, apply the Next action test; if it fails, report the item that blocks it and the corrected next action, not the recorded line. Keep an earlier check apart from current evidence. A follow-up such as "which file?" gets only its answer. On a status or orientation check, verify only live facts that can change the next action or a recorded claim (for example PR state, mergeability, or whether a referenced change shipped). Do not re-read source code or logs to re-verify risks already recorded in `progress.md` unless a newer commit changed the files behind that risk; keep the existing record and report only what changed.
- **Check the reply against the Goal.** Compare the final reply with the Goal that the hook repeats. If the reply goes deep into details the user did not ask about, say in one line how they move the Goal, or stop digging. A direct answer to the user's own question needs no Goal line.
- **Continue execution, not every pending task.** While the user asks you to execute, take the next step when its prerequisites are met and the authorization covers it; one recorded step is not a reason to stop. A request for an explanation, status, review or proposal does not authorize steps. Do not start backlog or side items to avoid ending a turn.
- **Check the next milestone before you report one done.** A milestone is done when its "Done when" holds. Before you say so, read the plan of the next milestone and compare it with what the finished work changed: wrong text on the branch or in the task files, a missing prerequisite, a decision for the user, an open review finding. Fix what the current request covers; put the rest in the brief, each item with its evidence (a file and line, or a command output). A gap you cannot show is not a gap. A step inside a milestone needs only its own check.
- **Make waiting explicit.** When work waits for time, input or a tool, name the dependency, the next check and who starts it. Call a check running or scheduled only when a tool reports it.
- **Finish the request.** Report the outcome and the limits, then stop. After a finished milestone, end with the brief of the next one; after a small task (one answer, one edit, one step), no brief.

## Parent and child worktrees

When `spec.md` has a Worktrees table (this folder is a Coordinator or Sub-coordinator) or a `Parent:` line (this folder is a child), or when you create a worktree for a part of the task: **REQUIRED:** load [parent-child.md](parent-child.md) at session start, before delegating or acting on a child, and before sending or acting on a report. In short: Coordinators write no product code and own a Worktrees table, board, and Mailbox; Leaves own 1 PR each and report to their nearest Coordinator's Mailbox (`docs/task/.mailbox-handle` -> `docs/task/inbox.md`); Coordinators never edit child files or child PRs directly (they spawn a scoped child worker for approved mechanical actions) and run [check-children.sh](check-children.sh) (`--active --summary` at session start, full before writing GitHub text about the whole task).

## Milestone brief

AGENTS.md (reply mode 3) gives the questions and their order. Take each answer from the task files, and do not invent what they do not record:

1. The unit and why it is next: Next action in `progress.md` and the task map in `spec.md`.
2. Done when, with the criteria it covers: the task file.
3. Scope, risk, cost and rollback: the task file. Mark an estimate as an estimate and an untested rollback as untested.
4. On "go": your steps with a link to the plan, and each stop point (a failed check, another person, a command the user runs). A gap you can fix yourself is a step here; for an open choice with a safe default, name your recommendation at the step.
5. Needs you: each thing "go" cannot give, with evidence, your recommendation and the step it blocks, or "nothing". A recorded decision is not a gap unless new evidence changes it.
6. Work that can run at the same time.
7. Last line: the words the user says and your first step. When "Needs you" blocks that step, ask with the ask-user tool after the brief, with your recommendation preselected.

A finding outside the milestone gets one line after the brief, and only if it changes what the user does next.

## `progress.md`: the current state

- **Status banner:** 5 lines (phase, last verified result, next action and actor, what needs the user now, date). Replace each line with the current snapshot on every change of State or Next action; never append history to it (older verified results move to State or `runs/`).
- **Next action:** one step per line, each with its actor and its check. Other places name the step itself, not its number (the lint checks it).
- **State:** one status line per phase, plan steps nested under it. Replace a status; what ran goes to `runs/<task>/README.md` or the task file, and State links it. Do not write "ready" or "done" while a blocker applies.
- **Records:** the conclusion first, then who decided and why, in 1 to 3 sentences, with a link to the detail. A record that will not matter next week does not belong. A finding that changes the outcome or the verification keeps the behavior, the trigger, the observed result and the evidence in its task file.
- **When to update:** the user confirms a decision, a step changes state, the next action changes, or you find a risk, blocker, dependency or plan gap. Findings are not proposals: record them; do not record unconfirmed proposals.
- **Next action test.** Next action names a step whose inputs are settled. Before you write it or report it, read every item that is not done or open and ask: can its result change what the step produces (code, a plan, a configuration, a decision)?
  - Yes: the item comes first, or the step waits for it. Name it in Next action with its actor, and write the effect into its record ("not done; can change the task 4 (API NetworkPolicy) allow-list").
  - No: it does not block, even when it is open and needed later. Judge the effect of the result, not the deadline in the record.
  - When Next action moves to a new phase, read all of `progress.md` again and test the first step of that phase. When a phase ends with a design or plan file, offer a review with `reviewing-task-specs`.
- **Known risks, Open questions and risks, and where a decision lives:** load [reference.md](reference.md) before you edit them.

## `spec.md`, `decisions.md`, `tasks/`

- `spec.md` changes only when the user changes the Goal, a criterion or the scope, and holds no status. Each task's "Done when" and each test name the criteria they cover ("covers AC2 (unapproved pods are rejected)"). When the Goal can be read wider than the task, state the limit in the scope, or ask.
- `decisions.md`: one decision per record, cited by its ID elsewhere ("per D7 (no trust list)"). A replaced decision keeps one line with its reason (format in the [template](templates/decisions.md)), so that nobody opens it again. Never reuse an ID.
- A task file holds the task's design, plan, "Done when", rollback and its own decisions, with no status paragraph. A file with proposals says so first and marks each unconfirmed part.
- When a change alters which part reaches which other part, or the order of a flow, the task file holds a before/after text diagram, and `runs/<task>/README.md` adds the observed result next to each path a check covered (a path with no check is marked inferred). Contrast: routing through a new proxy gets a diagram; a new timeout of that proxy does not.

## Scope gate: `side/` and `backlog.md`

Work that does not serve the Goal stays out of the main State and Decisions: done now at the user's request, it goes to `side/<topic>.md` with its own state line; for later, to `backlog.md`. It enters `progress.md` State only when it blocks a task or the PR, as one line that links the side file. Contrast: a fix on the branch that is outside the issue blocks a clean PR; a repair of an unrelated service does not.
