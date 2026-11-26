---
name: reviewing-task-specs
description: Use when a design or plan file in ./docs/task/ must be reviewed by readers who do not have the session's context, before its phase ends or when the user asks for a review of a task spec.
---

# Reviewing task specs

The session that wrote a spec shares its assumptions, so it does not see the gaps that a new reader finds. This skill gives the spec to read-only subagents that have no conversation history, then triages what they report against the task files.

**REQUIRED BACKGROUND:** `tracking-task-progress` (workspace rules, `progress.md`, phase folders). PR reviews use `tracking-pr-reviews`, not this skill.

## What a spec is

A spec is a context file in `./docs/task/` that proposes what to build or how to roll it out: a design, an implementation plan, a rollout plan. Research facts, inventories and explainers are not specs, because they do not propose a change; review them only when the user asks, with the "New teammate" lens.

## When to run

- The user asks for a review of a spec, including by explicitly invoking `drafting-task-specs` without excluding review. Automatic selection of the drafting skill is not a review request.
- `tracking-task-progress` offers a review at a phase end, and the user says yes.

Do not start the reviewers without one of these. A review starts subagents, and only the user's request authorizes that.

## Steps

1. **Choose the inputs.** Give each reviewer the spec, `progress.md`, and the path of the repository root. Do not give the research files, so that the reviewer reads as a new teammate does. Add other files only when the user names them. Tell the user which files the reviewers get.
2. **Choose the lenses** from [lenses.md](lenses.md):
   - A design: "New teammate" and "Failure and reversal".
   - A plan: "New teammate" and "Implementation readiness".
   - Add "Simplicity and scope" when the spec proposes new components, services or infrastructure.
3. **Start one subagent for each lens, in parallel.** Pass the common rules and the lens text from `lenses.md` word for word, with the input paths. The reviewers only read; the main agent writes all files.
4. **Handle a failed reviewer.** A reviewer that times out, fails or returns no report did not review. Start it again one time. If it fails again, its status is "not run". Never count it as a lens with no findings.
5. **Merge.** When two lenses report the same problem, keep one finding and name both lenses. Agreement between lenses is a signal; keep it visible.
6. **Triage each finding** against all files in `./docs/task/`, the research files too:
   - **New:** no task file has it.
   - **Known:** a task file already has it. Link the place.
   - **Missing context:** a file that the reviewer did not get answers it. Link that file. This can show that the spec does not stand alone: say so when the spec claims something that only the research files explain.
7. **Write the review file** (format below). Then give the user a short summary: the counts, and each new finding in one sentence with your lean.
8. **Apply authorized fixes.** In a standalone review, change the spec only for findings the user decided to fix. In a requested draft-and-review pass, the drafting agent may correct evidence-backed omissions within the agreed design. Ask before changing scope, a confirmed choice, or accepted risk. Record the outcome as described below.

## Output and status

The review file is `<spec-name>-review.md` next to the spec, for example `boundary-design/boundary-design-review.md`. Never put it in `docs/task/review/`, which holds only the PR review. When the spec is alone at the root of `./docs/task/`, the review file is the second file of that phase, so move both files into a phase folder by the `tracking-task-progress` rule.

```markdown
# Review of <spec file name>

Spec: <path>. Reviewed: <date>. Reviewer inputs: <files>.
Lenses: <lens> (completed), <lens> (not run), ...

| ID | Severity | Finding | Proposed fix | Lenses | Triage | Status |
| --- | --- | --- | --- | --- | --- | --- |
| S1 | Major | Rollback keeps the wide trust list | Roll back the trust list with the policy | Failure and reversal | New | Open |

## S1. <short title>

- **Place:** <section or lines of the spec>
- **Problem:** <what is wrong, and why it matters>
- **Proposed fix and its cost:** <from the reviewer, checked by the main agent>
```

- **Severity:**
  - Blocker: the phase must not end before this is decided, because the next phase builds on the wrong point.
  - Major: the gap changes the design or the work of the next phase.
  - Nit: wording or placement; what is built does not change.
- **Status:**
  - Open: the user has not decided.
  - Fixed: the spec is changed.
  - Moved: the finding is now a record in `progress.md` (an open Risk, a Question that reopens a decision, or a Known risk that the user accepted). Write which record.
  - Rejected: the user decided not to act. Write the reason.
- **Proposed fix** column: the fix in a few words, so that the user can decide from the table alone. The detail section gives the full fix and its cost. When the lenses do not agree on a fix, or no fix is known yet, write "Not decided" and give the options in the detail section.
- Known and Missing-context findings get one row each, with the link, and no detail section. Their Proposed fix cell names the fix that the linked file already has, or "None" when that file has no fix.
- `progress.md` gets the counts in the State line of the phase (for example "Spec review: 2 open, 3 fixed"). It gets an open item only for a finding that blocks Next action or needs the user's decision now.

## Re-review

After the spec changes, update the same review file. Do not start a full review again unless the user asks.

- Recheck each Open and Fixed finding against the current spec. Mark a fix that does not hold as Open again, with the reason.
- Add new findings with the next IDs. Add a line for the round under the header: date, what changed in the spec, lenses that ran.
