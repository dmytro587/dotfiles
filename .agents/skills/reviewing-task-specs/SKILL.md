---
name: reviewing-task-specs
description: Use when the user asks to review a task, its specs, plans or designs in ./docs/task/, or says yes to a review offered at the end of a phase.
---

# Reviewing task specs

The session that wrote a task shares its assumptions, so it does not see the gaps that a new reader finds. This skill gives the task to one read-only reviewer that has no conversation history, then checks and records what it reports.

**REQUIRED BACKGROUND:** `tracking-task-progress` (workspace rules, `progress.md`). PR reviews use `tracking-pr-reviews`, not this skill.

## Every review is a review of the whole task

A spec is one stage of a task. Its value depends on the Goal, the other stages, the order, and the decisions in `decisions.md` (in older task folders, in `progress.md`). A reviewer that reads one file finds gaps that another file already answers, and misses the gaps between files: a criterion that no stage delivers, two stages that contradict each other, a rollback that breaks a stage that is still live.

So the reviewer always reads the whole task. When the user names one spec, that spec is the **focus**: the reviewer checks it in detail and checks how it fits the whole task. The focus does not narrow the inputs.

| Request | Focus | Inputs |
| --- | --- | --- |
| "Review the task", "review docs/task", "review everything" | None: the plan as a whole | The whole task folder |
| "Review the task 3 plan" | `tasks/t3-...md` | The whole task folder |
| A phase ends with `design.md`, and the user says yes to the review | `design.md` | The whole task folder |

Never split a review into one reviewer for each file, or one for each lens.

## When to run

- The user asks for a review of the task or of a spec in it, including by explicitly invoking `drafting-task-specs` without excluding review. Automatic selection of the drafting skill is not a review request.
- `tracking-task-progress` offers a review at a phase end, and the user says yes.

Do not start a reviewer without one of these.

## Steps

1. **Choose the inputs.** Give the reviewer the path of the task folder and of the repository root. It reads `spec.md` and `progress.md` first (only `progress.md` in older task folders), then every file in the folder. Leave out earlier review files (`spec-review/`, `*-review.md`), the PR review folder (`review/`) and the `raw/` folders of runs (dumps and scripts): they hold the conclusions of other readers, and the reviewer must form its own. Add files outside the folder (another worktree, a linked PR) when the task depends on them.
2. **Tell the user before you start:** the reviewer count (one), the model, the focus, and the inputs. Start without waiting, unless you need more than one reviewer.
3. **Start one reviewer.** Use the strongest review model available, at medium effort (in omp: agent kind `reviewer:medium`). A fast or small model (`scout`, `sonic`, a "haiku" model) writes plausible findings that do not hold. Pass the common rules, the "Whole task" questions and, when there is a focus, the "Focus spec" checks from [lenses.md](lenses.md), word for word.
   - A second reviewer needs the user's yes. It gets the same inputs and a different question set, not a different file.
4. **Handle a failed reviewer.** A reviewer that times out, fails or returns no report did not review. Start it again one time. If it fails again, say "not run"; never report "no findings".
5. **Check the report yourself.** The main agent does this, not a subagent. For each finding, read the place it cites and the evidence it gives:
   - Drop a finding that is false, or that another task file already answers with no gap left. List the dropped ones in one line each, with the reason.
   - Mark a finding **Known** when a task file already records it as an open risk or question; link the place.
   - Keep each remaining finding as **New**.
6. **Write the review file** (format below). No subagent creates or edits files in `./docs/task/`. Rewrite the report to the writing rules in AGENTS.md before you save it. Then give the user a short summary: the verdict, the counts, and each Blocker and Major finding in one sentence with your lean.
7. **Apply authorized fixes.** Change a spec only for findings the user decided to fix. In a requested draft-and-review pass, the drafting agent may correct evidence-backed omissions within the agreed design. Ask before changing scope, a confirmed choice, or an accepted risk.

## Reviewer rules

The reviewer only reads files. It does not run commands that reach live systems: no `kubectl`, no port-forward, no cloud CLI, no database client, even read-only. A finding that needs live evidence says so, and the main agent asks the user. It starts no subagents.

## Output and status

Review files live in `./docs/task/spec-review/`. One file for each review round, named for its date and focus, for example `spec-review/2026-11-30-whole-task.md` or `spec-review/2026-12-02-t3-cilium-switch.md`. Older `<spec-name>-review.md` files stay where they are; do not move them.

```markdown
# Review of <the whole task | focus spec file name>

Reviewed: <date>. Focus: <none | spec path>. Reviewer: <model>, inputs: <folder and other paths>.

<Verdict: 3 to 5 sentences. Does the task, as written, reach its Goal? What blocks it most?>

| ID | Severity | Finding | Stages | Proposed fix | Triage | Status |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | Blocker | The testing-dev roll uses other versions than production | task 3 | Decide production versions first | New | Open |

## W1. <short title>

- **Place:** <file and section>
- **Problem:** <what is wrong, why it matters for the Goal; observed or inferred>
- **Proposed fix and its cost:** <checked by the main agent>

## Dropped

- <finding>: <why it does not hold>
```

- **Severity:**
  - Blocker: a stage or the Next action builds on a wrong point.
  - Major: the gap changes the design or the work of a stage.
  - Nit: wording or placement; what is built does not change. Keep at most 5.
- **Status:** Open (the user has not decided), Fixed (the spec is changed), Moved (now a record in `progress.md` or `decisions.md`; name it), Rejected (the user decided not to act; give the reason).
- **Proposed fix** column: a few words, so that the user can decide from the table alone. When no fix is known, write "Not decided" and give the options in the detail section.
- Known findings get one row with the link, and no detail section.
- `progress.md` gets one State line with the counts and a link. It gets an open item only for a finding that blocks Next action or needs the user's decision now.

## Re-review

After the specs change, update the same review file. Do not start a new full review unless the user asks.

- Recheck each Open and Fixed finding against the current files. Mark a fix that does not hold as Open again, with the reason.
- Add new findings with the next IDs. Add a line for the round under the header: date, what changed, and who rechecked.
