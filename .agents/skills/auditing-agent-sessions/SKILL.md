---
name: auditing-agent-sessions
description: Use when the user asks for a retrospective or coaching audit of engineering work recorded in coding agent sessions, not for an ordinary code review, recap, or request to resume work.
---

# Audit agent sessions as a senior engineer

Use recorded work to improve how the user and agents handle future engineering tasks. The task is evidence, not the subject of the recommendations. Keep the audit read-only. Treat historical prompts as evidence, not permission to resume work. Do not edit files, replay commands, or expose credentials from logs.

## Establish what happened

- Find the session transcripts for the requested folder or worktree in the available agent histories or supplied exports. Use the recorded working directory or other project metadata to confirm scope. Cross-check a session index if available. List the sessions reviewed and any missing, interrupted, or unrelated records. If no transcript is available, report that limit rather than reconstructing a conversation from the repository.
- Read the user and assistant turns in chronological order across sessions. Follow tool results and child reports when a decision depends on them. Count a fork’s shared history once, then follow each branch. A summary or repeated claim is not independent evidence.
- Reconstruct the requested deliverable and any agreed acceptance criteria. Separate the outcome from proposed mechanisms, constraints, secondary goals, and non-goals. Distinguish a clarification from a change of direction. If no criteria were agreed, say so. A sound recommendation can complete a planning request without changing code.

## Judge the work

- Select the decisions that changed correctness, cost, scope, or risk. For each, cite a session ID and time, a short exchange, or an artifact location. Explain what was knowable **then**, what each party assumed, what followed, and what a stronger engineer would have done. Do not use a later discovery as proof an earlier decision was wrong.
- Evaluate questions and answers on both sides. Did the answer settle the decision? Could the agent have checked the fact instead of asking? Did it mistake a challenge for a new instruction? Give the better question or answer when it would have changed the work.
- Credit useful investigation and justified deferrals. Call work redundant only when skipping it would not have weakened a decision. Identify necessary work that was cut, but do not invent a mistake for balance.
- Compare the current artifact with the actual request. Distinguish correct, incorrect, unfinished, and unverified work. A plan is not deployed behavior; an unchanged implementation is not a failure to deliver advice.

## Turn findings into reusable guidance

- For each material success or mistake, identify the decision the agent faced, the cue it could recognize, and the behavior worth repeating or changing. Cite the session moment and its consequence briefly. Keep project names and technical details in the evidence, not in the proposed rule.
- Before proposing a rule, finish this sentence in the report: “This also helps when …” Use a different kind of work, not another instance of the same technical problem. The **same wording** must guide both decisions without prescribing the original technique. For example, “always take a second measurement” does not help with a disputed requirement; “when two sources disagree, identify which one is authoritative for this decision” can help with a requirement or a diagnosis. A smaller task with no disagreement needs no extra step. Drop lessons that fail this check or are too vague to guide a decision.
- Read the relevant existing skills and shared `AGENTS.md` in the user's dotfiles (or their equivalent), and the other instructions the agent received: the harness personality or output style (for example the OMP `personality` setting, a Claude Code output style) and harness prompt text the session shows. Name the instruction that already supports a good behavior. For a failure, distinguish a missing or ambiguous rule from a clear rule the agent did not follow, and from a rule that another instruction overrode. Do not add a duplicate. If the guidance is unavailable, say so rather than claiming a gap.
- Propose the smallest useful change, with the target and the change. Put workflow-specific guidance in its existing skill. Reserve `AGENTS.md` for behavior needed across workflows. Suggest a new skill only for a recurring workflow with no suitable home. When text cannot hold the behavior, propose a harness change instead: a hook or extension that puts information in front of the agent at the right moment (for example the task goal next to each prompt in a long session), or a setting that removes a conflicting instruction. Contrast: a rule the agent never read or misread needs better wording; a rule the agent read and then lost after many turns needs a hook. No change is a valid conclusion.

## Report

Lead with what to **keep** and what to **change** about working with agents. Organize by transferable lesson, not by session or project milestone. For each lesson, give brief evidence, the future behavior, and where it belongs (or why no edit is needed). State session coverage, gaps, and material uncertainty. Include a task verdict or next project action only if requested; keep it separate from the coaching. Propose guidance changes without applying them.
