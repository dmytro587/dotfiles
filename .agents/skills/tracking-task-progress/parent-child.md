# Parent and child task folders

A task can span one worktree or a tree of worktrees. The model separates **worktree roles** from **agent roles**, so the same rules scale from a 1-PR task to a 30-PR program:

- **Worktree roles (structural, in `docs/task/spec.md`):**
  - **Leaf worktree (1 PR):** no `## Worktrees` table. Owns one branch, its code, measurements, `PR_DESCRIPTION.md`, and 1 PR. An ordinary 1-PR task is just a single Leaf worktree with no parent-child overhead.
  - **Coordinator worktree (multi-PR):** has a `## Worktrees` table, a Worktrees board in `progress.md`, and a disposable Mailbox (`docs/task/.mailbox-handle` -> `docs/task/inbox.md`). Writes no product code; delegates each PR (or multi-PR sub-program) to a child worktree.
  - **Sub-coordinator (a Coordinator that is itself a child):** has both a `Parent:` line and its own `## Worktrees` table. Use a Sub-coordinator only when a sub-area has **3 or more related PRs** with shared design, waves, or dependencies (keep 1 or 2 stacked PRs as flat stacked leaves; cap trees at 3 levels: `Top Coordinator -> Sub-coordinator -> Leaf`). A Sub-coordinator writes no product code, runs its own Worktrees board and Mailbox, and rolls up only milestone results, PR outcomes, and changed numbers to its parent Coordinator.
  - **Promoting a Leaf:** a 1-PR Leaf that grows into multiple PRs promotes into a Coordinator by adding `## Worktrees` to `spec.md`, moving PR code into child worktrees, and stopping product-code edits in itself.
- **Agent roles inside any worktree (operational):**
  - **Lead (`workshop`):** the human-facing session where you discuss design, tradeoffs, and review results.
  - **Worker (`worker`):** a scoped, short-lived agent spawned by the Lead for one clear job (code, tests, code review, PR description) that returns `worker_done`.
  - **Mailbox (Coordinators only):** ingests child reports into `docs/task/inbox.md` without interrupting the Lead.

**Unified reporting rule:** every child worktree has a `Parent:` line naming its **nearest Coordinator** (the nearest ancestor with a `## Worktrees` table) and always reports to that Coordinator's Mailbox. A **stacked leaf** (branched off another Leaf that has no `## Worktrees` table) names the Coordinator above both in `Parent:`, and tells the middle Leaf only when an event changes that Leaf's branch or plan. Give a `Parent:` line to every worktree created for the task or from a finding of it, including work outside the Goal.

The **record of a part** in its owning Coordinator is its row in the Worktrees board and its State line in `progress.md` (or, for an `outside-goal` child, its one-line entry in `backlog.md` or `side/`).

## Ownership

- **Parent owns:** the Goal, scope, cross-worktree decisions, target numbers, the Worktrees table, the Worktrees board and unified `Needs you` list in `progress.md`, and every GitHub text about the whole task.
- **Child owns:** its code and branch, its own decisions, measurements, `PR_DESCRIPTION.md`, and PR (body, comments, and review threads on GitHub).
- **Strict boundary:** The parent never reads child source code or mutates anything a child owns (child files, branch, `PR_DESCRIPTION.md`, or child PRs on GitHub). Every mutation inside a child's ownership is performed by an agent running inside that child worktree. Contrast: updating a GitHub issue about the whole task belongs to the parent; updating a child PR description or replying to its review threads belongs to the child.
- Link to the owner's file instead of duplicating prose. Once a child has its own `docs/task/progress.md`, the parent tracks it only through its Worktrees board row and a link (plus any cross-worktree blocker in `Next action`), never by copying multi-paragraph child implementation history into parent `State`. A local copy (for example a number in a calculation) names its source file and date; GitHub drafts take facts from the record of the part with no local paths. When the owner changes a fact, it reports the change and the reader replaces every copy in the same turn.

## Child modes and lanes

Every child runs in its own child worktree and declares a **mode** and a **lane** in its `Parent:` line. The **parent coordinator owns mode selection and guides the user**: when new work appears, evaluate scope clarity, recommend both placement and mode, and walk the user into the next step.

| Mode | When to recommend | How it runs |
| --- | --- | --- |
| `worker` | Scope and approach are clear (benchmark, approved fix, tests, PR description) | User stays in parent chat. Parent spawns via `orca orchestration worker-start`, answers routine `ask`s from task docs, surfaces only real decisions, and reviews `worker_done`. |
| `workshop` | Scope, root cause, or tradeoffs are unclear and need direct iteration | Parent wires up the child worktree (`spec.md` + `Parent:` line) and tells the user to open it with the starting question. On wrap-up, the child writes its files and reports to the parent Mailbox. |

- **`consumer_fenced` fallback:** Only the parent chat that started a `worker` can send it follow-ups. If that parent chat ends before `worker_done`, the child degrades to `workshop` — its files and `check-children.sh` take over.
- **Proactive mode switching:** If a `worker` hits unexpected ambiguity, recommend switching it to `workshop`. Once a `workshop` locks a plan and syncs back, offer to run implementation as a `worker`.
- **Keep review/investigation workers warm (`--keep-open`):** Start PR-review or investigation `worker`s with `--keep-open` (or call `orca orchestration worker-keep-open` as soon as a single-worktree tradeoff appears) so Orca does not close the terminal on `worker_done` and wipe its context before the user can step in. Once the user continues in that terminal after `worker_done`, it operates as a `workshop` and must send Mailbox reports (`docs/task/.mailbox-handle` -> `docs/task/inbox.md`) for every later reportable event (such as PR opened, PR merged, or new measurements).
- **Multi-step work in one child worktree:** Prefer sequential parent-supervised workers in the same child worktree (for example, a docs/spec worker finishes before an implementation worker starts). If a lead worker must spawn an inner worker inside the same worktree, start the lead worker with `--keep-open` and require it to record the inner worker's handle and status in the child's `progress.md`, so parent visibility survives `consumer_fenced`.

### Decision triage (where discussions happen)

Never flatten a real tradeoff into a blind A/B/C form, and never pull single-worktree code debates into the parent chat:

| Decision type | Examples | Where it belongs | Coordinator action |
| --- | --- | --- | --- |
| **Mechanical / binary gate** | Commit, push, update child PR description, post clear PR replies, approve worktree placement | **Parent chat** | Batch and ask for quick approval in parent; on "yes", dispatch a scoped child `worker` to execute (never run child git or GitHub writes from the parent). |
| **Single-worktree tradeoff** | PR review questioning one child's config, code, or local design | **Child `workshop`** (`--keep-open`) | Keep the child's warm session open; hand off to the user to discuss directly in that child (do not read child code to debate it in parent). |
| **Cross-worktree / whole-picture debate** | Binding parent decisions (`D#`), Goal scope, priorities, or tradeoffs spanning multiple worktrees | **Parent chat** | Discuss in parent with full weighting and tradeoffs (never a bare A/B/C menu). |

Workers tag blockers in their report as **mechanical approval** vs **needs workshop** (single-worktree tradeoff) vs **needs parent discussion** (cross-worktree/whole-picture).

| Lane | Meaning | Rules |
| --- | --- | --- |
| `critical-path` | Blocks the next milestone | At most 3 active at once. |
| `waiting` | PR in review, or waiting on a person or external gate | Tracked on the board until unblocked. |
| `outside-goal` | Backlog spin-off outside the Goal | One line in `backlog.md`; no copied prose in `progress.md` State. Reports only on PR opened, PR merged/closed, blocked on parent, or done. |
| `done` | Merged or finished | **Keep the worktree and its Worktrees table row on disk** unless the user asks to remove them; group in `done` so active lanes stay clean. |

## The `Parent:` line and the Worktrees table

In the child's `spec.md`, right under the title, one line (never hardcode a terminal handle — handles go stale across chats):

```text
Parent: `/abs/path/of/parent-worktree`, <task and step>, <serves the Goal | outside the Goal: backlog item "<name>">. Mode: <worker | workshop>. Lane: <critical-path | waiting | outside-goal | done>. Binding parent decisions: <D36 (all work local for now)>.
```

The parent's `spec.md` `## Worktrees` table has one row per child: path in backticks (with `Orca child of <name>` when its Orca parent is another child), branch and base, part, and where its task docs live. Keep live status (lane, mode, PR state, `Updated`) in the Worktrees board of `progress.md`, not in `spec.md`.

## Files are the durable bus; the Mailbox is the live doorbell

A fact is durable once written to the child's `docs/task/progress.md`. Live child reports go to a dedicated, disposable **Mailbox** agent in the parent worktree — never to the user's conceptual Strategist chat.

### Mailbox role and single-writer ownership

- **Identity (`docs/task/.mailbox-handle`):** A 1-line file in `<parent>/docs/task/.mailbox-handle` stores the Mailbox terminal's handle (`term_...`). Never identify the Mailbox by pane title (terminal agents overwrite their own titles).
- **Exclusive file (`docs/task/inbox.md`):** The Mailbox writes **only** to `<parent>/docs/task/inbox.md`, keeping one live section per reporting child (timestamp, event, what changed, evidence path, and `Needs you` question if any) and replacing that child's previous section on each new report. Keeping one section per child bounds `inbox.md` without the Strategist ever needing to edit it.
- **No write race, no decisions:** The Mailbox never edits `<parent>/docs/task/progress.md` or child files, never makes design decisions, and fixes `lint-task-docs.sh` findings only in `docs/task/inbox.md`. Because all durable state lives in child `progress.md` and parent `inbox.md`, the user can close the Mailbox terminal whenever its context grows; the next child report launches a fresh one automatically (writing `<parent>/docs/task/.mailbox-handle` is the one operational pointer file a child may update in the parent).
- **Boundary with `worker_done`:** Dispatched `worker`s (`worker-start`) still send `ask` and `worker_done` to whichever chat spawned them; the Mailbox handles all `workshop` and peer child reports.

### Child to parent: report events

For `critical-path` and `waiting` children, report in the turn any of these happens:
- child starts (`docs/task/` exists, with its Next action);
- a user decision changes what the parent uses (scope, number, plan, branch base, Orca parent);
- a measured or calculated result;
- PR opened, merged, or closed;
- blocked on the parent or on the user (always send `--type question` when waiting on a user decision so it lands in the parent's unified `Needs you` list);
- done, or a correction of an earlier report.

For `outside-goal` children: report only PR opened, PR merged/closed, blocked on the parent, or done. Progress inside a step that changes no fact is not an event.

```text
Subject: <child worktree name>: <event in a few words>
- What changed: <fact, number, where measured>
- Parent record it affects: <task and step, or decision>
- Evidence: <absolute path in child>
- Needs from the parent: <nothing | decision needed, with recommendation>
```

Delivery steps (self-healing Mailbox lookup):
1. Write the fact to the child's `docs/task/progress.md` first (refresh `Updated:`).
2. Read `<parent>/docs/task/.mailbox-handle` (if present) and check `orca terminal list --worktree path:<parent> --json` for that exact `handle` with `verdict: "live"`.
3. If live, send the report via `orca orchestration send --to <mailbox-handle> --type status|question --subject '<subject>' --body-file <file>` (a dispatched `worker` finishing sends `worker_done` to its spawner instead).
4. If `.mailbox-handle` is missing or its handle is not live, launch a fresh Mailbox quietly (without `--focus`):
   ```bash
   orca agent launch --agent omp --model anthropic/claude-haiku-5-5 --worktree path:<parent> --prompt "You are the Mailbox clerk for this parent worktree. Read ~/.agents/skills/tracking-task-progress/parent-child.md (Mailbox section). When orchestration mail arrives from a child worktree, update only docs/task/inbox.md with that child's latest report (one section per child, replacing its previous entry, with labels expanded in brackets), then stop. Never edit docs/task/progress.md or child files." --json
   ```
   Write `result.launch.outcome.handle` to `<parent>/docs/task/.mailbox-handle`, then send the report to that handle.
5. **Hard guard:** Never fall back to mailing an arbitrary live terminal in the parent worktree (that interrupts the user's conceptual Strategist chat). If launching the Mailbox or sending fails, stop — the fact is already durable in the child's `progress.md` and `check-children.sh` will reconcile it on the parent's next sync.

### Parent to child

Send: the start brief (part, acceptance criteria, binding decisions, edit scope, checks, and `Parent:` line with `Mode` and `Lane`), binding decision/number changes, and answers to questions.

Choose the delivery path by whether the child must act now:

- **Informational sync** (a binding decision, target number, or parent plan changed): record the change in the parent's record of that part, look up a live child agent (`orca terminal list --worktree path:<child path> --json`), and send a doorbell mail if one exists. If no live agent exists, the child reads the parent record at its next session start.
- **User-approved mechanical action on an existing child** (updating a PR description, committing or pushing, applying a clear review fix, rerunning a check): never execute it from the parent and never rely on a fire-and-forget doorbell mail to an idle `workshop` terminal (unread mail leaves child files and GitHub out of sync). First check `orca terminal list --worktree path:<child path> --json` (and agent state) to confirm no agent is actively editing that worktree; if none is active, spawn a scoped `worker` in that child worktree (`orca orchestration worker-start --worktree path:<child path>`) so it updates child files and GitHub together and returns `worker_done` (a one-off helper worker does not change `Mode: workshop` in the child's `Parent:` line). If an agent is actively working there, tell the user and wait until it finishes before spawning (only send it a follow-up if this parent chat started that worker).

One exception to the no-direct-edit rule: a child with no live agent and no `Parent:` line gets that one-line `Parent:` edit in its `spec.md` from the parent, and the user is told.

When a report arrives at the Mailbox, it updates only `docs/task/inbox.md` and does not reply to questions itself. When the Strategist syncs (from `inbox.md`, `worker_done`, or `check-children.sh`), it updates the Worktrees board row, State line, `Needs you` list (if a question arrived), Worktrees table (if branch/base/parent changed), and every copy in drafts and trackers, and sends answers back to the child once decided.

## Checks and session loop

- **Parent (session start — "sync"):** read `<parent>/docs/task/inbox.md` (if present, read-only; owned by the Mailbox) and run [check-children.sh](check-children.sh) with `--active --summary` at routine session start (and full `check-children.sh` when checking `outside-goal` PRs, before writing/posting GitHub text about the whole task, and before closing a milestone). `check-children.sh` stops recursing below any child that is a Sub-coordinator (has its own `## Worktrees` table), because that Sub-coordinator audits its own leaves. Never truncate its output, and do not run ad-hoc per-child `git` or `gh pr view` / GraphQL loops for state that `check-children.sh` already reports. Fix every printed difference (parent files directly; child files via sync/worker or the one-line `Parent:` exception). Compare `inbox.md`, PR state, review state, git state, and `Updated` date against the Worktrees board; when a child is newer, read its `progress.md`, update the board and `Needs you` list, and present the readout.
- **Status readout ("what is our status / what needs attention / current PRs"):** Never answer from recent chat turns alone, and scope the readout **only to this task's children** (the worktrees tracked by [check-children.sh](check-children.sh) and the Worktrees table). Do not run account-wide or repo-wide PR searches (`gh search prs --author @me`, `gh search prs --review-requested @me`, or unfiltered `gh pr list`) unless the user explicitly asks about PRs outside this task; unrelated PRs (such as Dependabot updates or separate Orca worktrees) stay out of this task's readout and `Needs you` list. For a multi-worktree parent, present:
  1. The active rows of the Worktrees board (`critical-path` first, then `waiting`), explicitly calling out any child with **no PR opened**, **uncommitted local code**, **draft PR**, or **missing reviewer**.
  2. *"Needs you now"* separated from *"Waiting on others"*. For each item in *"Needs you now"*, lead with the exact decision or action requested in plain words (one sentence) and why it matters (one sentence), without assuming the user remembers PR numbers or shorthand from earlier sessions.
- **Child (session start):** read the record of its part in the parent and the binding decisions named in its `Parent:` line. Apply any unapplied parent change and report it; if a child record is newer than the parent's copy, report it.
