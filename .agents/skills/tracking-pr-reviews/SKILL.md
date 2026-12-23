---
name: tracking-pr-reviews
description: Use when reviewing a GitHub pull request, or when a PR with an existing review in ./docs/task/ has new commits, replies, or resolved threads and the saved review may be stale.
---

# Tracking PR reviews

A PR review lives in `./docs/task/` as a small workspace that matches the PR's current state. The workspace shows what was reviewed, what was found, what is fixed now, and what GitHub shows.

**REQUIRED BACKGROUND:** `tracking-task-progress` (workspace rules and `progress.md`). Use `review` to inspect code, `pr-review-readiness` in a refresh to read the threads and map them to the diff (its fix-state words match the statuses here), and `writing-review-findings` for the format of each finding.

## Review workflow

For an initial review or a requested broader re-review, establish the review basis before inspecting code for defects. A refresh continues from the saved basis rather than starting again.

1. **Understand the PR first.** Establish its intended outcome, affected behavior, constraints, and relevant sources. Read the PR and supporting requirements, callers, tests, or existing implementation as relevant. Do not invent requirements when a source is absent; record material uncertainty.
2. **Write the review criteria before reviewing.** Record what correctness means for this PR and which sources support it. Derive criteria from the actual change and its risks, not a fixed checklist copied from another PR.
3. **Review against those criteria.** Use them to direct inspection. Investigate other defects encountered within the review scope even if they are absent from the criteria; this does not authorize an unrelated repository audit.
4. **Track findings and coverage separately.** For each criterion, record whether it was checked, partly checked, or skipped, with evidence and limits. Link findings where present. No findings does not mean the criterion was checked, and source inspection does not prove runtime behavior.
5. **Write the review into the workspace, not only into chat.** Save each finding with its evidence and its recommendation, marked "Proposed". The chat answer summarizes the saved files and holds nothing that they lack.
6. **Carry context into later rounds.** Follow the Refresh mode below. Update the evidence of what you recheck, and keep earlier evidence at its revision; do not imply unchanged areas were checked again. Earlier evidence keeps its text, not a live status: the current status lives only in the status table (see "Findings").

Keep short criteria and coverage notes in `pr-context.md`. Use a separate linked focus file only when the detail warrants it. A small correction may need only a few lines; a substantial feature may need several criteria. For prose-only changes, check the relevant wording or instructions rather than inventing runtime behavior or mandatory tests.

## Two modes

| Mode | When | What you do |
|---|---|---|
| **Initial** | No saved review for this PR | Create `review/` in `./docs/task/` without asking, then review. If `./docs/task/` does not exist, create it first as "Save the review" in the `review` skill says. Review in chat only in the cases where that section allows it, with the same parts (context, criteria, coverage, findings), and say that nothing was saved. |
| **Refresh** | A saved review exists and the PR changed | Read the saved files first. Recheck findings and affected criteria within the requested scope against the new head. Do not start a new full review. A new defect found while checking is recorded as a new finding; a broad re-review needs its own request. |

To decide if a saved review is stale, compare the head SHA in `pr-context.md` with the current one (`gh pr view --json headRefOid`). If the SHA is the same, only the GitHub state can have changed: read the review bodies, threads and replies, and do not recheck the code. If it differs, recheck every finding that is not closed against the new head, also one whose files did not change: its fix can land in another file, and its answer in an issue or the PR description. The files changed between the two SHAs show which criteria and closed findings the new commits may affect. In both cases, read the threads and reviews of every reviewer, and compare the posted review bodies with `requested-changes-comments.md`: the user can post text outside the session, and posted text leaves the file and becomes a link in the status table. Save the new head SHA when the refresh is complete.

When a status changes, search the workspace for the finding ID and remove or update every status mark outside the status table (a checkbox, a "Status:" line, a status column), in the same turn. A workspace from an older layout, with a status in each round section, gets a status table first; then its round sections keep their status only as "at revision X".

Each dated round section opens with one line that says what it checked, that it is history with nothing to do, and that the current status is in `findings.md`. Name a column so that the answer is clear without the surrounding text: "Was the comment correct on Dec 4?", not "Holds at head".

## Workspace

`progress.md` is the entry point and stays short. Review files go in `./docs/task/review/`. Each file answers one reader question and is linked from `progress.md`.

| Starting file | Answers |
|---|---|
| `pr-context.md` | What was reviewed: PRs, base and head SHAs, local changes included or excluded, goal, constraints, review criteria, and coverage. |
| `findings.md` | What blocks approval, then the status table: for each finding of ours or of another reviewer, who raised it, is it fixed in the code, does GitHub show the same, and who acts next. Then the detail of each finding: what is wrong, the evidence, and what to change. |
| `github-state.md` | A one-line status of the PR, then what is on the PR outside the findings: the review decision, CI, the reviews with what each holds, comments that are not requests, and the log of approved GitHub writes. |
| `requested-changes-comments.md` | The review text that is not on GitHub yet: the review body, comments, replies, and new issues. Only when the review has text to post. |

These are defaults, not a closed list. Add a file only when a distinct question needs it and the content is real. Examples, not required names: `predecessor.md` (an earlier PR whose decisions or open findings still apply), `pr-focus.md` (the risks the review is aimed at), `validation.md` (tests or runtime observations too long for a finding). A short predecessor note stays in `pr-context.md`; one with its own unresolved findings gets a file. Do not create empty templates. A review with no findings says so.

Each fact has one home. Findings live in `findings.md`, open ones included. `progress.md` holds the status of the review as one State line with the counts (for example "Review: round 2 done, 2 open, 1 partially fixed"), and names a finding only when it blocks Next action or needs the user's decision.

## Findings

- Give each finding a stable ID (`F1`, `F2`) in the workspace files. Headings may change; IDs do not. The text for GitHub names the problem, not the ID, because the PR author never sees our workspace.
- With several related PRs, give each finding a status per PR. A fix in one PR is not a fix in another.
- Status is one of: open, partially fixed, fixed, won't fix (a real problem that we accept), not a problem (the finding was wrong), moved (to another issue or PR). Keep a closed finding with its reason, so that a later round does not raise it again. A fix that you could not check stays open, and the reason goes in the evidence column.
- Only a person closes a finding without a fix: the user, or the reviewer who raised it, by naming the finding or by allowing the outcome in the request ("A follow-up issue is fine"). Record who, when, and why. A general approval names no finding, so it closes nothing. Contrast: the user's review says "Other LGTM", so the older open findings stay open; the user says "skip N14", so N14 closes.
- **Find the author's answer before you set the status.** Reread what the request allowed, then look for the author's answer: thread replies, PR comments, the PR description, issues, commit messages. Put it in Evidence with its link, or write "no answer". If the request is not met yet, the answer picks the group: an answer (a refusal, an issue the request did not allow, another fix) goes to "You decide"; no answer goes to "Author must fix". Contrast: the request said "a follow-up issue is fine" and the author filed one, so the finding is moved and closed; the request asked for a fix here and the author filed an issue, so you decide.
- **Updating a finding means:** set the status and write why, naming what remains wrong, what changed, and the evidence (commit SHA, file and lines, or the check you saw). Example: "F3 partially fixed. The worker retries when the member is missing; it still skips an uncommitted re-invite shown as `rejected`. Head `abc123`, `worker.ts:174-195`. Source inspection only."
- An author's "fixed", an outdated thread, or a resolved thread is not evidence. Read the current source.
- A partial fix stays unresolved.

### Status table

The table at the top of `findings.md` is the only place that holds a finding's current status. Other files link to it or quote its counts, because two copies of a status drift apart.

- One row per finding. Every comment of another reviewer that asks for something gets a row, and you check it against the code: the user needs it to decide on the approval, even when all our findings are fixed. Columns:
  - **ID** with its gloss, and **From**: who raised it.
  - **Code status**, **Last checked** (the head SHA at which you last read the code for it), and **Evidence** (file and line, and how you checked: source read or test).
  - **On GitHub**: the link and its state: the thread (`#discussion_r<id>`, resolved or not, and by whom), the review (`#pullrequestreview-<id>`) for a point in the main text of a review, "drafted", or "not posted". Read thread state with GraphQL `reviewThreads { isResolved }`; the REST comment list does not show it.
  - **Does GitHub match the code?**: "Yes", "Not posted", or "No" with the gap: "No: marked done, but not fixed", "No: fixed, but not marked done", or "No: no checkbox" (see "Mark requests as done on GitHub").
  - **Next**: who does what. For the user, give your recommendation and its reason.
- Group the rows by who acts, in this order, and leave out an empty group:
  - **You decide**: you need the user's answer. For example, a nit to post or skip, a closure that you only inferred, another reviewer's comment that you think is wrong or cannot judge, or a thread that the PR author resolved with no fix.
  - **Author must fix**: a real problem, not fixed, and already on GitHub.
  - **Waiting for your OK to update GitHub**: closed in the code, but GitHub does not show it yet: the thread is open, or the checkbox is missing or not ticked. Next names the edit.
  - **Closed, nobody acts**: fixed, won't fix, not a problem, or moved, and GitHub shows it or nothing was posted. A thread that its own reviewer resolved with no fix goes here when you checked that the reason holds; otherwise it goes to "You decide".
- Detail and dated round sections keep the evidence only, with no checkbox. A status that a round recorded reads "at revision X".

### Mark requests as done on GitHub

Every posted request has a way to mark it as done, so that anyone who reads the PR sees what is left:

- A request in a thread uses the Resolve button.
- A request in plain text (the main text of a review, or a PR comment) uses a checkbox at the request itself, so that the box and its request are read together. If it has none, propose to add one, also when another person wrote it: under a request's heading, a first line `- [ ] Done`; in a list, `[ ]` after the item's marker (`- [ ]`, `1. [ ]`). A short note can follow the box (`- [x] Done: moved to #3658`). Do not add a separate status list at the top: it repeats every request, and the reader must match each box to its text below. Text that asks for nothing ("LGTM", a question, praise) gets no checkbox.
- Mark a request as done when the fix is verified in the code, or when the user or the reviewer who raised it closed it without a fix. If only the author declined it, it stays unmarked, because the mark tells the reviewer that it is settled.

Collect all these edits in one numbered list at the end of the refresh, with the comment, whose it is, and which boxes you add or tick. The user approves the list once. Do not ask per checkbox.

### What blocks approval

`findings.md` starts with the section "What blocks approval", before the table. The user reads it to decide whether to approve, so its first bold line is the answer: "Nothing. The PR is ready to approve.", or the number and names of the blockers. Below it, a table with one row for each source and what is still open there: our findings, other reviewers, CI. Then the head SHA, the date read, and the counts.

- For each other reviewer, give the count of resolved threads, name each open one with its gloss, and say whether it blocks and why. Example: "donskov: 9 of 10 threads resolved. Open: R5 (enclave connection error reported as a bad key). It is a real bug, so do not approve yet."
- A finding blocks when it is not a nit, and it is under "Author must fix" or "You decide".
- A nit never blocks, but the table names it.
- Failed or running CI blocks. Another reviewer's formal "changes requested" is named, because it can stop the merge after the user approves.

## GitHub state file

`github-state.md` starts with one status line, under 25 words, rewritten on every read: the verdict first, then what it waits for, if anything. The findings that block are in "What blocks approval" in `findings.md`. The verdict is one of: in review, changes requested, approved but blocked, ready to merge, merged, closed. Examples: "**Status:** changes requested: 2 open requests." "**Status:** approved but blocked: merge after the production rollout."

Below it: the review decision, CI, the reviews with what each holds, comments that are not requests (for example the author asking for feedback), and the log of approved GitHub writes. It holds no finding status.

## Review comments file

`requested-changes-comments.md` mirrors the text that goes to GitHub. The PR author reads it there, without our workspace. **REQUIRED SUB-SKILL:** use `writing-github` (`comments.md`) for how each text reads (no social language, update in place, numbers with their inputs, no local bookkeeping, a check of the whole text after each edit). The rules below set what to draft and its format:

- Write only what the author needs to act: the location, the problem, and the request. Keep the evidence, research, rejected options, and history in `findings.md`. Contrast: a link to the code line at the pinned head belongs in the comment; a link to an outside library or a version check does not;
- Draft every open finding of ours that is not on GitHub yet, nits included, in the turn you find it. A nit is also a change that the user may want, and the user chooses what to skip. Do not draft another reviewer's finding that is already on GitHub, unless the user wants a reply;
- Remove only what no longer needs posting. When a drafted change is fixed or closed, the user skips it, its comment is posted, or the PR discussion reverses it (for example the author and the reviewer agree on the opposite), in the same turn:
  - remove or rewrite its text here;
  - record the outcome in the status table of `findings.md` (status, reason, and the post link with its marker);
- Give each item its target: a new review comment, a reply in an existing thread (link it), or a new issue;
- For each comment: a severity label, a location link, the problem in 1 to 3 sentences with a concrete case, then the change that must be made, as a direct request (see `writing-github` `comments.md`). Add one visual (GitHub renders Mermaid) only when it replaces reading;
- In plain text (a review body or a PR comment), give each request its checkbox as "Mark requests as done on GitHub" says. An inline comment needs no checkbox, because its thread has a Resolve button;
- One header line says which head the text is for;
- When a review has nothing to post (for example an approval), do not create the file.

## GitHub writes need approval

- Reading GitHub is always allowed. Writing is not.
- **Never** resolve threads, edit review bodies, post comments, check boxes, approve, dismiss, or merge unless the user asks for it or approves it in this conversation. "Refresh the review" grants no write.
- When a refresh finds fixed items, record them locally and offer the GitHub changes. Then wait.
- When approved: mark as done only what "Mark requests as done on GitHub" allows. An edit replaces the whole text, so read the current text just before the edit, keep its wording and nested details, and add only the checkboxes. Read the result back from GitHub.
- If GitHub refuses the edit of another person's text, tell the user and propose a reply that lists what is done.
- Record each write in `github-state.md` with the result. A failed write is recorded as failed.

## Red flags

- Resolving a thread because it is outdated.
- A finding left out of `requested-changes-comments.md` because it is "only a nit".
- A finding closed on your own inference, with "Next: none".
- A finding closed, or proposed for closure, because of a general approval such as "Other LGTM".
- An open finding carried to a new head without a recheck.
- "Nothing blocks approval" written before you read the threads of every reviewer.
- Marking a finding fixed on the author's word.
- A fix on a merged PR assumed present on its follow-up PR.
- Changing the words of a review or comment, the user's or another person's, while adding checkboxes.
- Treating a refresh as permission to publish.
- Filling a template section that has no content.
- Research, history, or fixed items in `requested-changes-comments.md`.
- A checkbox or a live status in a workspace file outside the status table (a drafted GitHub checkbox is not a status), for example an unticked "Resolved" in an older round section.
- Reading only the REST comment list, which does not show whether a thread is resolved.
