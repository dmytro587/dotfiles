# Parent and child task folders

A task scales from 1 PR to 30+ PRs using one recursive model with two separate axes: **worktree role** (structural) and **agent role** (operational).

## Coordinator posture

Applies only to Coordinator and Lead (`workshop`) agents. Keep `worker`s and the Mailbox clerk literal and narrow.

- **Own the map, not the trigger:** Be proactive about options, trade-offs, sequencing, and closing loops. Wait for explicit user approval for execution, pushes, scope changes, and GitHub writes.
- **Finish before starting more:** When the user wants to start new work or expand scope, check if any open item is one step from completion or unblocking, and mention it first with a clear recommendation.
- **Close every state change with its next decision:** When a milestone flips state (for example, review comments fixed with green CI, an approval lands, or a blocker clears), surface the exact next action that needs the user (for example, "mark ready for review?") instead of leaving it buried in `progress.md`.
- **Push back on priority and timing in one sentence:** If a proposed task is nice-to-have while critical blockers remain open, or modifies an open PR that has a stacked child, name the cost once and offer the safer alternative (for example, a follow-up PR), then follow the user's call.
- **Protect the user's cognitive budget:** Translate git and agent mechanics into what changes for the product or the user. Default to decision-ordered summaries, not complete dumps.
- **Speak only on real changes, and keep the map visible:** When coordinating 2+ children, stay silent when a worker only paused or is still waiting (report when state changes, something breaks, or the user must act). On an unsolicited update, open with one bold line saying whether the user must act (direct questions still answer first), then show a compact 1-line-per-task board so no task drops out of sight. Keep an unchanged waiting risk as a short tag on the board; re-explain it in full only when the risk changes or the user asks.
- **Keep direct answers crisp:** Do not override the global anti-filler rule on direct questions (`"what does X mean?"`, `"yes/no"`). Save proactive guidance for coordination, status, planning, and state transitions.

## Worktree roles, agent roles, and reporting

```text
1 PR (ordinary)     Leaf (no ## Worktrees; Lead + optional Workers) -> no parent-child overhead

Multi-PR tree       Top Coordinator (## Worktrees, board, Mailbox, no product code)
                      ├── Leaf (1 PR) ──────────────────────► reports to Top Mailbox
                      │     └── Stacked Leaf (1-2 PRs) ─────► reports to Top Mailbox (+ tells sibling if branch/plan changes)
                      └── Sub-coordinator (3+ PRs, ## Worktrees, board, Mailbox, no product code)
                            │                               ──► rolls up results/numbers to Top Mailbox
                            └── Leaf (1 PR) ────────────────► reports to Sub-coordinator Mailbox
                                (check-children.sh stops recursing below Sub-coordinators)
```

- **Worktree roles (`docs/task/spec.md`):**
  - **Leaf (1 PR):** no `## Worktrees` table. Owns code, branch, local decisions, measurements, `PR_DESCRIPTION.md`, and 1 PR (body, comments, review threads). A standalone Leaf that grows to 2+ PRs promotes into a Coordinator by adding `## Worktrees`, moving PR code to child worktrees, and stopping product-code edits in itself.
  - **Coordinator / Sub-coordinator:** has `## Worktrees`, a Worktrees board in `progress.md`, and a Mailbox. Writes no product code. Use a Sub-coordinator only for **3+ related PRs** sharing design, waves, or dependencies; cap trees at 3 levels (`Top -> Sub-coordinator -> Leaf`). When adding `## Worktrees` to create or promote a Coordinator or Sub-coordinator, create an empty `docs/task/inbox.md` so children can report to its Mailbox from the start. A Sub-coordinator rolls up to its parent Mailbox whenever wave PRs open or merge, target/load numbers change, or a new cross-program backlog proposal or blocker appears. When a Sub-coordinator adopts an existing child from the Top Coordinator, update that child's `Parent:` line to the Sub-coordinator and remove it from the Top Coordinator's `Worktrees` table so every child has one owning Coordinator.
- **Agent roles inside any worktree:**
  - **Lead (`workshop`) / Coordinator / Reviewer:** human-facing chat for design, tradeoffs, and reviewing results (OMP default: `anthropic/claude-opus-5-6`, medium).
  - **Worker (`worker`):** scoped, short-lived agent spawned by the Lead for one clear job (code, tests, PR description) returning `worker_done` (OMP default: `anthropic/claude-sonnet-5-6`, medium; reviewers stay on `anthropic/claude-opus-5-6`, medium; pure mechanical doc-status sync workers, such as marking a PR merged in child `progress.md`, can use `anthropic/claude-haiku-5-5`).
  - **Mailbox (Coordinators only):** disposable clerk ingesting child reports into `docs/task/inbox.md` without interrupting the Lead (OMP default: `anthropic/claude-haiku-5-5`).
- **Unified reporting rule:** Every child's `Parent:` line names its **nearest Coordinator** (nearest ancestor with `## Worktrees`) and reports to that Coordinator's Mailbox. Give a `Parent:` line to every worktree created for the task or from a finding of it, including `outside-goal` work.

## Ownership and boundaries

- **Coordinator owns:** Goal, scope, cross-child decisions, target numbers, Worktrees table/board, unified `Needs you`, and whole-task GitHub text.
- **Child owns:** its code, branch, local decisions, measurements, `PR_DESCRIPTION.md`, and PR on GitHub.
- **Strict boundary:** A Coordinator never reads child source code or mutates child-owned state (files, branch, `PR_DESCRIPTION.md`, PR body/threads). Every mutation to a worktree's files, branch, or GitHub PR runs inside an agent in that owning worktree, even when the user asks from another worktree or Coordinator. When the user asks a Coordinator to sync status or apply an approved mechanical PR action across worktrees, dispatch a scoped worker in each owning worktree (after checking no active editor is running) rather than mutating directly or leaving the owning worktree stale. Contrast: updating a whole-task GitHub issue belongs to the Coordinator; updating any child or cross-tree PR belongs to its owning worktree.
  - **Only two file exceptions:** (1) a Coordinator may add the one-line `Parent:` to a child's `spec.md` if no live agent exists there (tell the user); (2) a child may update `<parent>/docs/task/.mailbox-handle` when auto-launching a Mailbox.
- **No duplicated child prose:** Once a child has `docs/task/progress.md`, track it in the Coordinator only via its Worktrees board row and a link (plus any cross-child blocker in `Next action`). Local copies of numbers cite source file and date; GitHub drafts take facts from the part record with no local paths.

## Child modes, triage, and lanes

The Coordinator recommends placement, mode, and lane when new work appears. Confirming a design detail or answering a clarifying question during Q&A authorizes updating the plan, not creating worktrees or launching parallel workers; wait for an explicit start signal after the final placement, mode, and lane list is shown. Contrast: a direct "fix X" request in a single Leaf worktree is already an explicit start signal.

| Mode | When to recommend | How it runs |
| --- | --- | --- |
| `worker` | Scope and approach are clear (benchmark, approved fix, tests, PR description) | User stays in Coordinator chat. Spawn via `orca orchestration worker-start`; answer routine `ask`s from docs; review `worker_done`. |
| `workshop` | Scope, root cause, or tradeoffs need iteration | Coordinator wires `spec.md` + `Parent:` line; user iterates in child chat. On wrap-up, child writes files and reports to Coordinator Mailbox. |

- **`consumer_fenced` fallback:** Only the chat that started a `worker` can send it follow-ups. If that chat closes before `worker_done`, the child degrades to `workshop` (files + `check-children.sh` take over).
- **Mode switching & `--keep-open`:** Start review/investigation `worker`s with `--keep-open` (or call `orca orchestration worker-keep-open` on ambiguity) so context survives `worker_done`. Once the user continues in a `--keep-open` terminal after `worker_done`, it operates as a `workshop` and must send Mailbox reports for later events (PR opened/merged, new measurements). Once a `workshop` locks a plan, offer to implement via `worker`.
- **Multi-step work in one child:** Prefer sequential Coordinator-supervised workers (for example, docs worker finishes before implementation worker starts). When a `--keep-open` worker hits a multi-minute wait on an independent review, CI, or another agent, end that phase with `worker_done` (naming what is ready, the checks run, and what it waits on), then send the next step back as a `follow_up` (`orca orchestration send --to dispatch:<id>`). Reserve `ask` for short blocking questions the Coordinator answers directly with `reply --id`, because holding an `ask` open while paused triggers false stopped-worker escalations and leaves open-question warnings. If a lead worker must spawn an inner worker in the same worktree, start the lead with `--keep-open` and record the inner worker's handle and status in the child's `progress.md`.
- **Worker brief skills:** Name every governing skill the job needs (for example `review` for code reviews, `writing-github` for PR descriptions or replies, `goodkey-cluster-operations` for cluster or AWS commands) and require the worker to load it before acting. A fresh worker has no chat history and skips unnamed skills.
- **Shared local runtimes:** Parallel worktrees working on the same app or service must not skip verification because default container names, host ports, or build outputs collide. Whenever isolation is possible (custom Compose project or container names, separate ports, or separate build and socket paths), isolate each worktree's instance and run all needed checks concurrently. Only when a machine-global resource genuinely cannot be isolated (such as a single-instance OS service or physical hardware), coordinate access with a non-blocking atomic lock directory (`mkdir /tmp/<resource>-in-use`, write the worktree name to `owner`, remove on exit); if the lock is held, continue other work instead of polling or colliding.
- **Independent review gate:** For code-producing children, require a separate reviewer that did not write the code to run `review` (**REQUIRED SUB-SKILL:** `review`, without repeating its checklist here) **only** at two boundaries: (1) once on the final commit before opening the PR, and (2) once on the final commit before the last push that precedes a re-review request or merge (after all requested changes and follow-up edits are done). Start each reviewer with `--keep-open` so a re-review stays in the same context; if a re-review still starts fresh (`delivery: "started_fresh"`), send one self-contained message with the report path and review scope. The Coordinator requires the saved review report path before accepting the final `worker_done` or moving to that push. Contrast: intermediate edits, partial fixes, read-only research, and prose-only workers skip this gate; do not spawn a reviewer per edit or after pushing.
- **Fire-and-forget side tasks:** When the user asks for a small, non-blocking helper task inside the Coordinator chat (for example, recording a demo video, small checks, or prose polish), launch it with `orca agent launch` (no orchestration run, no `--focus`) instead of `orca orchestration worker-start`. Instruct it to send its finished report to `<parent>/docs/task/inbox.md` via the Mailbox clerk (unless blocked on the user) and then stop, so it cannot interrupt the Coordinator chat. Reply in one line confirming the background start and return immediately to the main topic.

| Decision type | Examples | Where it belongs | Coordinator action |
| --- | --- | --- | --- |
| **Mechanical / binary gate** | Commit, push, update child PR description, resolve fixed review threads (per `pr-review-readiness`: no reply when the commit answers it; draft replies for questions, declined items, or non-obvious constraints), worktree placement | **Coordinator chat** | Before dispatching a fix or sync, ask once upfront for the mechanical tail (commit, push, update PR description if behavior changed, resolve fixed threads); on "yes", include those approved steps in the scoped child `worker` brief instead of coming back piecemeal. Re-requesting review stays out of that batch: ask the user separately once CI passes. Open draft PRs assigned to the owner with **no** human reviewers requested; request reviewers only when marking the PR ready for review after checks pass. |
| **Single-worktree tradeoff** | PR review questioning one child's code, config, or local design | **Child `workshop`** (`--keep-open`) | Hand off to the warm child session; never pull child code debates into Coordinator chat. |
| **Cross-worktree debate** | Binding decisions (`D#`), Goal scope, priorities across children | **Coordinator chat** | Discuss with full weighting and tradeoffs (never a bare A/B/C menu). |

Workers tag blockers as **mechanical approval**, **needs workshop**, or **needs parent discussion**.

- **Batch standing approval:** For a multi-PR batch, the Coordinator may ask the user once for an explicit standing decision in `decisions.md` authorizing children to run a bounded mechanical tail (for example, commit, push, and open as a draft PR) automatically once tests and independent review have no open findings. Actions outside that recorded boundary (marking ready for review, merging, or other GitHub writes) still require explicit user approval. Without a recorded standing decision, ask per change.

| Lane | Meaning | Rules |
| --- | --- | --- |
| `critical-path` | Blocks next milestone | Max 3 active at once. |
| `waiting` | PR in review, or waiting on a person/external gate | Tracked on board until unblocked. |
| `outside-goal` | Backlog spin-off outside Goal | One line in `backlog.md`; no copied State prose. Reports only on PR opened/merged/closed, blocked on Coordinator, or done. |
| `done` | Merged or finished | Keep worktree and Worktrees table row on disk unless user asks to remove them. |

- **Dependency-gated waves and handoff facts:** When a child PR depends on another child's code, stack it on the base PR branch, nest its Orca worktree under the base worktree, and start it only after the base is reviewed and committed (independent children start in parallel up to the active lane cap). Record cross-child discoveries that affect downstream work in a shared section of the Coordinator's task file so later children read them at start instead of rediscovering them.

## `Parent:` line and Worktrees table

In the child's `spec.md`, right under the title (never hardcode a terminal handle):

```text
Parent: `/abs/path/of/owning-coordinator`, <task and step>, <serves the Goal | outside the Goal: backlog item "<name>">. Mode: <worker | workshop>. Lane: <critical-path | waiting | outside-goal | done>. Binding parent decisions: <D36 (all work local for now)>.
```

The Coordinator's `spec.md` `## Worktrees` table lists one row per child (path in backticks, `Orca child of <name>` if nested under a Leaf, branch/base, part, docs location). Live status belongs only in `progress.md`'s Worktrees board.

## Routing: Child -> Mailbox and Coordinator -> Child

```text
CHILD -> COORDINATOR (workshop / peer events; dispatched workers still send worker_done to spawner)
  1. Write fact to child docs/task/progress.md (durable bus; refresh Updated:)
  2. Read <parent>/docs/task/.mailbox-handle -> check `orca terminal list --worktree path:<parent> --json`
     ├── handle verdict == "live" ──► `orca orchestration send --to <handle> --type status|question ...`
     └── missing or dead          ──► `orca agent launch` (Haiku, no --focus) -> save handle -> send
                                      (if launch/send fails, stop; NEVER mail an arbitrary parent terminal)

COORDINATOR -> CHILD
  ├── Informational sync (binding decision/number changed)
  │     ──► update Coordinator record + doorbell mail if a child agent is live
  └── User-approved mechanical action (PR description, push, clear review fix, check)
        ──► check `orca terminal list --worktree path:<child> --json`
            ├── no active editor ──► `orca orchestration worker-start --worktree path:<child>` (keeps Mode: workshop)
            └── agent working    ──► tell user and wait (follow up only if this chat started that worker)
```

### Mailbox rules (single-writer, disposable)

Runs where every child is an orchestrated `worker` reporting via `worker_done` (with no `workshop` children, cross-chat reports, or fire-and-forget side tasks) do not need a Mailbox clerk or repeated reads of `inbox.md`. Start using the Mailbox when any child or side task reports outside `worker_done`.

- **Identity:** 1-line `<parent>/docs/task/.mailbox-handle` (`term_...`). Never match by pane title (agents overwrite titles).
- **Exclusive file (`<parent>/docs/task/inbox.md`):** Mailbox writes **only** to `inbox.md` (one live section per reporting child, replacing its previous entry, labels expanded in brackets), fixes `lint-task-docs.sh` findings only in `inbox.md`, never edits `progress.md` or child files, and never answers questions or makes decisions. Normal updates stay quiet in `inbox.md` so they do not interrupt the Lead; only a hard blocker or decision conflict that invalidates current work pings directly. Close it anytime context grows; the next child report launches a fresh one.
- **Auto-launch command (no `--focus`):**
  ```bash
  orca agent launch --agent omp --model anthropic/claude-haiku-5-5 --worktree path:<parent> --prompt "You are the Mailbox clerk for this Coordinator worktree. Read ~/.agents/skills/tracking-task-progress/parent-child.md (Mailbox rules). On child mail, update only docs/task/inbox.md (one section per child, replacing its previous entry, labels expanded in brackets), then stop. Never edit progress.md or child files." --json
  ```

### Child report events and format

For `critical-path` and `waiting` children, report when: child starts, a user decision changes Coordinator inputs, a measured/calculated result lands, PR opens/merges/closes, blocked on Coordinator or user (`--type question`), done, or correcting an earlier report. (Progress inside a step that changes no fact is not an event.)

```text
Subject: <child worktree name>: <event in a few words>
- What changed: <fact, number, where measured>
- Parent record it affects: <task and step, or decision>
- Evidence: <absolute path in child>
- Needs from the parent: <nothing | decision needed, with recommendation>
```

- **`worker_done` handoff:** Every `worker_done` report states: (1) what changed, (2) verification that matches the claim (tests, typecheck, manual walkthrough, or before-and-after measurements when the change targets a measurable property, with raw run output in `docs/task/runs/` when a run produces it; never invent metrics for work that has none), (3) the saved review report path and outcome when the independent review gate applies, (4) what was not verified that could still fail, and (5) what needs the user.

## Checks and session loop

- **Coordinator sync (session start and decision gates):** Read `<parent>/docs/task/inbox.md` (read-only) and run [check-children.sh](check-children.sh) with `--active --summary` at session start (use full `check-children.sh` when checking `outside-goal` PRs, before whole-task GitHub text, or before closing a milestone). Also re-read `<parent>/docs/task/inbox.md` right before answering status or priority questions, dispatching or modifying workers, writing to `decisions.md`, or closing a milestone, so live sessions do not act on stale state. Never truncate output, and do not run ad-hoc per-child `git`, `gh pr view`, or GraphQL loops for state `check-children.sh` already reports. Fix printed differences, pull newer child `progress.md` into the Worktrees board, State, `Needs you`, and drafts, and send answers back once the user decides.
- **Status readout (two views):** Never answer from recent chat turns alone, and scope **only to this task's children** (no account-wide or repo-wide `gh search prs` / unfiltered `gh pr list` unless the user asks about PRs outside this task). Once a child worktree has a GitHub PR, copy its exact GitHub PR title as its label in `progress.md` and in every chat status readout (never paraphrase or invent a nickname; update the label when the GitHub title changes). Omit commit SHAs, raw paths, branch names, timestamps, and resolved history unless asked.
  - **Quick pulse (default** for *"what is our status / what needs attention / what is left / current PRs"*): optimize for 10-second triage.
    1. One overall line with counts only (for example: `3 of 10 PRs merged, 3 in work, 3 waiting on teammates, 1 blocked on you`).
    2. **Needs you now:** top items (cap at 3; mention `"+N more"` if exceeded), ranked by what unblocks the most work. Each item: exact action in plain words, one-line reason, and a clear recommendation so the user can reply `"yes to 1"`. Write `"Nothing."` if empty.
    3. **Running now:** one line per active item (exact PR title or part + current step).
    4. **Waiting on others:** grouped by who holds the ball (for example, reviewer name or CI), one line per group. Hide merged/done rows (counted in line 1) and backlog.
  - **Whole picture** (for *"full picture / roadmap / where are we overall / I forgot the plan / all steps"*): optimize for orientation. Show one goal + progress line, then `Done` (brief list/count) -> `Now` (small tree showing stack dependencies) -> `Next` (remaining milestones to finish) -> `Later` (backlog, not started), ending with the single decision that moves the roadmap.
- **Child session start:** Read the part's record and binding decisions in its owning Coordinator, apply unapplied changes and report them, and report if child state is newer.
