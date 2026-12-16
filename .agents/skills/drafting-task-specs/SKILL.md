---
name: drafting-task-specs
description: Use when the user wants a complex feature, fix, or chore shaped into a design or implementation spec. Not for an ordinary implementation request, a status recap, or a review of an existing draft alone.
---

# Draft a task spec

Lead the work from request to reviewed spec. Choose and use the relevant skills yourself. Explicit `/drafting-task-specs` requests independent review of the resulting spec unless the user says “draft only” or “no review.” Automatic skill selection is not permission to start reviewers. Drafting does not authorize implementation, production access, publication, or acceptance of risk.

## Start with the request

Establish the intended outcome, binding constraints, scope, and what would count as success. Distinguish a suggested method from a requirement. Reuse decisions already made. If this is a small, settled change and no spec was requested, handle the request directly; do not start a drafting workflow.

## Resolve only what changes the draft

- **A fact is missing:** inspect the narrowest authorized source that can settle it. Use the relevant domain skill. Distinguish observation from inference; do not turn an accessible fact into a question for the user.
- **A choice belongs to the user:** use `grill-me` to ask the one question whose answer changes the design. Give your recommendation and its tradeoff. Use `grill-with-docs` instead if the choice turns on project terminology or a documented decision. Wait for the answer; do not record a proposal as confirmed.
- **The framing no longer holds:** use `zooming-out` if decisions keep reopening or the proposed method has displaced the goal. Resume at the decision that changed, not at the start of the workflow.
- **Nothing material is missing:** draft now. If evidence is inaccessible, separate what can be specified from what remains blocked; name what would unblock it.

## Write for the next reader

Use decision order, not conversation order: outcome → constraints → chosen approach and why → work and dependencies → acceptance checks. Omit parts that add nothing. Split work only where ownership, independent delivery, or rollback warrants it. Use `write-migration-steps` if a change to deployed state needs an ordered rollout.

Track the task in `docs/task/` with `tracking-task-progress`; load that skill before you write the first file. Starting a task folder is part of this skill, also when the skill was picked automatically: when the current git worktree has no `docs/task/`, create it once the intended outcome is established and before you ask about any design choice, and record each decision when the user confirms it, not at the end. Skip the folder only when the user asks for a chat-only draft or names another destination, or when the work is not in a git worktree. When `docs/task/` exists, read its `progress.md` and `spec.md` first and put the draft in the existing structure: a task design or plan goes in `tasks/`, and a change to the Goal or an acceptance criterion goes in `spec.md` only after the user confirms it. Keep confirmed decisions distinct from proposals.

## Close the review loop

Use `reviewing-task-specs` on a tracked spec. For an untracked or chat-only draft, give one fresh read-only reviewer the draft, the task context it belongs to, and the questions from that skill; return findings in the requested medium without creating tracking files. If review is not authorized, offer it unless explicitly excluded. If independent review is unavailable, say it did not run.

In a requested draft-and-review pass, correct evidence-backed omissions within the agreed design and recheck the affected finding. Ask before a fix changes scope, a confirmed choice, or accepted risk. Deliver the reviewed spec or identify the blocker and next actor. Do not start implementation.
