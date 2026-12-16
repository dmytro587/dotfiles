---
name: review
description: Use when asked to review a pull request, a diff, a branch, a commit range, or code files, for example "review this before I merge" or "is this code safe?". Not for task specs in ./docs/task/ (reviewing-task-specs), a standalone README or doc (writing-documentation), or whether review feedback on my own PR is addressed (pr-review-readiness).
argument-hint: "<PR number or URL, commit range, branch, or file path>"
---

# Review

Review code changes, and for a pull request also the reason it exists. I read the verdict to decide what happens to the change, so every finding names what to change.

Reviews are read-only. Do not fix code, and do not write to GitHub without my approval (see "Pull requests" in AGENTS.md).

## Choose the mode

- **PR mode:** I ask about a pull request as a whole ("review PR #12", a PR URL, "review the PR" on a branch that has one). Review the issue, the PR, the code, and the threads.
- **Code mode:** I ask about code (a diff, a commit range, a branch, files, "my changes", "the code of PR #12"). Review the code, its comments and its docs. Do not read the issue tracker or the threads unless I ask.

## Scope first

State the scope before the review: the exact diff range, and whether staged, unstaged and untracked changes are included. Never guess it.

- A PR covers its committed diff against its own base branch, which is not always `main`: a stacked PR targets another feature branch. Read the base from `gh pr view <N> --json baseRefName,headRefOid`. Take the diff with `gh pr diff <N>`, or locally with `git fetch origin <base>`, then `git fetch origin pull/<N>/head` (the second fetch sets `FETCH_HEAD` to the PR head), then `git diff origin/<base>...FETCH_HEAD`, so that the comparison is against the merge-base. Read surrounding files at the PR head (`git show FETCH_HEAD:<path>`), not from the local checkout. Say so when local uncommitted work exists and is excluded.
- Against a fixed point (a commit, branch, tag, or `main`), use `git diff <fixed-point>...HEAD`, so that the comparison is against the merge-base, and list the commits with `git log <fixed-point>..HEAD --oneline`.
- For work in progress, review `git diff` and `git diff --staged`, and ask whether untracked files belong.
- When the target is ambiguous ("review my changes" in a worktree with several kinds of changes), ask which parts.

## Sources

- **Spec**, in this order: a path I give; `./docs/task/spec.md` and `decisions.md` when `./docs/task/` exists; the issue linked from the PR or from commit messages (`#123`, `Closes #45`); a PRD or spec under `docs/` that matches the branch. If sources conflict, ask which one is authoritative. If there is none, say so, and the spec step reports "no spec".
- **Standards:** the repo's own documents: `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `CONTEXT.md` files, `docs/adr/`, style guides. Note linter and formatter configs, but do not check again what tooling checks. My personal rules in `~/.agents/AGENTS.md` are not a standard for other people's code; apply them only to code written for me.

## PR mode

Read the PR body, the linked issue, the diff, CI, and the threads and review bodies (`~/.agents/skills/pr-review-readiness/scripts/fetch-pr-feedback.sh --pr <N>` reads all of them). Then review in this order. A failed step limits the steps after it, because effort on code that should not exist is wasted.

1. **The issue.** Is the problem real (a report, a reproduction, a metric, a user need), not already solved in the codebase or by configuration, in the right layer, and worth the cost of the change? A clear bug with a reproduction passes in one line. When the issue fails, that is the verdict: give the concrete reason and the cheaper path, and in step 4 report only defects that every redesign would keep.
2. **The PR against the issue and spec.** Requirements that are missing or partial, behavior nobody asked for, and requirements that look implemented but are wrong. Quote the spec line for each.
3. **The approach.** Does the design fit the problem and the architecture (ADRs, existing patterns)? Is there a simpler way, such as an existing helper or a smaller change?
4. **The code:** [code.md](code.md).
5. **Comments and docs in the diff:** check comments with `code-comments` and Markdown with `writing-documentation`, and check that both still match the code.
6. **Threads and requested changes.** Map each thread and review request, resolved or not, to the current code with the "Map Feedback to Code" steps and the States of `pr-review-readiness`. A thread that is resolved but not fixed is a finding.

When `./docs/task/` exists, save the review by `tracking-pr-reviews` (workspace, status table, refresh). Otherwise answer in chat only, and say that nothing was saved.

## Code mode

Run steps 4 and 5. When a spec exists, also run step 2 against the diff. Answer in chat.

## PostgreSQL

When the diff changes PostgreSQL queries, schema, or migrations, also apply `postgresql-code-review`.

## Output

Give the verdict first: **Approve**, **Request changes**, **Needs discussion**, or in PR mode **Close** (the issue does not need this PR). Follow it with one line for each step you ran: its result, or why you skipped it, so that a pass in one step does not hide a failure in another.

Then the findings, most harmful first. Each finding gives the location, what goes wrong and when, and the specific change that fixes it. Leave out cosmetic notes (naming, formatting) when the review has larger findings, because they bury the findings that matter. A review with no findings says so.

A saved report file follows `writing-review-findings`.
