---
name: review
description: Use when asked to review a pull request, a diff, a branch, a commit range, or code files, or only their code quality, for example "review this before I merge", "is this code safe?" or "check the code quality of my changes". Not for task specs in ./docs/task/ (reviewing-task-specs), a standalone README or doc (writing-documentation), or whether review feedback on my own PR is addressed (pr-review-readiness).
argument-hint: "<PR number or URL, commit range, branch, or file path>"
---

# Review

Review code changes, and for a pull request also the reason it exists. I read the verdict to decide what happens to the change, so every finding names what to change.

Reviews are read-only, except for the review files in `./docs/task/` (see "Save the review"). Do not fix code, and do not write to GitHub without my approval (see "Pull requests" in AGENTS.md).

## Choose the mode

- **PR mode:** I ask about a pull request as a whole ("review PR #12", a PR URL, "review the PR" on a branch that has one). Review the issue, the PR, the code, and the threads.
- **Code mode:** I ask about code (a diff, a commit range, a branch, files, "my changes", "the code of PR #12"). Review the code, its comments and its docs. Do not read the issue tracker or the threads unless I ask.
- **Quality mode:** I ask only about code quality ("check the code quality", "quality review of PR #12"). Review how the code is written, not what it does: whether it does the right thing is outside this mode.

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

First start a subagent that reads the PR body, the linked issue and the code at the base commit, but not the diff. A reviewer who has read the author's code argues for it. The subagent answers:

1. **The problem.** What problem does the PR solve, in its own words? Is it real and worth this change? If not, the verdict is **Close**, and the review stops here.
2. **How would it solve it?** For every part where code already exists, the question is: why not change the existing code? Find every place that uses it. If all of them are in code we own, the answer is to change the existing code and adapt those places. If you found no other use but still suspect one, ask me.

Then read the diff, CI, and the threads and review bodies (`~/.agents/skills/pr-review-readiness/scripts/fetch-pr-feedback.sh --pr <N>` reads all of them). Each place where the subagent's solution is better than the PR's is a numbered finding.

3. **The code:**
   - **Against the issue and spec:** requirements that are missing or partial, behavior nobody asked for, and requirements that look implemented but are wrong. Quote the spec line for each.
   - **Code checks:** [code.md](code.md).
   - **Comments, names and docs in the diff:** check comments, test names and new identifiers with `code-comments-writer`; its rule "lasting behavior, not implementation history" applies to names too, so a name like `OLD_X` or a test "works as before" is a finding, not a naming nit. Check Markdown with `writing-documentation`, and check that both still match the code.
   - **Threads and requested changes:** map each thread and review request, resolved or not, to the current code with the "Map Feedback to Code" steps and the States of `pr-review-readiness`. A thread that is resolved but not fixed is a finding.

## Code mode

**REQUIRED:** read [code.md](code.md) and load `code-comments-writer` before you judge the code, also when the request brings its own list of checks. That list adds to these checks and does not replace them.

Run every section of code.md, and the comments, names and docs check of PR mode. When a spec exists, also check the diff against it.

## Quality mode

Run the Simplicity, Structure and Maintainability sections of [code.md](code.md), and the comments, names and docs check. Skip the spec, the issue, the threads, and the Security, Performance and Correctness sections. A defect you see without looking for it (a crash, a security hole) gets one line under **Also found**.

## Save the review

Save every review, in every mode, in `./docs/task/` of the current git worktree, so that the findings stay available after the chat. **REQUIRED SUB-SKILL:** load `tracking-task-progress` before you write the first file, and run its lint after the last one.

- **No `./docs/task/` yet:** create it once the scope is stated, without asking. Write only what the review needs: `progress.md` (status banner, one State line for the review, Context files) and `spec.md`, whose Goal is the verdict on the stated scope. Add `decisions.md` and other files only when the review or a later request needs them.
- **PR mode:** the `review/` workspace of `tracking-pr-reviews` (status table, refresh).
- **Code and quality mode:** one file per review round in `./docs/task/code-review/`, named for the date, the mode and the scope, for example `code-review/2026-12-21-quality-auth-retry.md`. A later round of the same scope gets a new file that links the earlier one and gives the current status of each earlier finding. Only the reviewer ticks `- [x] Resolved` in `code-review/*.md` (unless the user or Coordinator explicitly waives re-review for a specific item), so an unverified report never looks clean. The author records fixes and pending checks in `progress.md`, not in the review report.
- **`progress.md`:** link the review from Context files, and keep one State line for it with the verdict and the count of open findings. A finding that blocks the current Next action also goes into Next action.
- **Not saved:** only when I ask for a chat-only review or name another place, or when the work is not in a git worktree. Then say in the answer that nothing was saved and why.
- **As a subagent:** do not write in `./docs/task/`. Return the report; the agent that started you saves it.

The chat answer summarizes the saved review, gives its path, and holds nothing that the file lacks.

## PostgreSQL

When the diff changes PostgreSQL queries, schema, or migrations, also apply `postgresql-code-review`.

## Output

Give the verdict first: **Approve**, **Request changes**, **Needs discussion**, or in PR mode **Close** (the issue does not need this PR). Follow it with one line for each step you ran: the checklist file or skill you read for it and its result, or why you skipped it. A step whose file you did not read is reported as skipped, not as passed.

Then the findings, most harmful first. Each finding gives the location, what goes wrong and when, and the specific change that fixes it. When suggesting a specific code fix whose correctness depends on runtime behavior (for example timing, concurrency, focus, or query ordering), state whether you ran it under the failing condition or only reasoned from code. Leave out cosmetic notes (formatting, a name that is only a matter of taste) when the review has larger findings, because they bury the findings that matter. Only those are cosmetic: a long function, duplication or a missing index is a finding. A name that misleads the reader is not cosmetic: it says something the code does not do, or it describes the change instead of the code. Report it with the other findings. Report everything else you noticed in this answer. A problem outside the diff goes under **Also found**, and the saved review keeps it too (in PR mode, in `findings.md`), because I read a finding that appears only after my question as one you hid. A review with no findings says so.

While a PR is not merged, valid low-severity findings are still fixed rather than deferred as "not worth a push", or explicitly recorded as rejected with a reason. Contrast: after merge, follow-up cleanup is weighed against the cost of a new PR.

A saved report file follows `writing-review-findings`.
