---
name: verification-before-completion
description: Use before claiming success on work the user asked to change or a check they asked to run, or before an authorized commit, pull request creation, or handoff of that work. Do not use for ordinary questions, status reports about existing work, or read-only reviews and drafts.
---

# Verification Before Completion

## Overview

Use evidence that matches the result you claim. Verification does not authorize more work.

## Scope comes first

- The request sets the scope. A skill, a task list, or a reminder to continue does not add checks or authorize a return to earlier work.
- Match the check to the requested change. For a rename that preserves behavior, inspect the name and its references. Do not run tests by default. For a behavior fix, use the narrowest check that exercises the affected path, if the request permits it.
- Reading the source, task notes, or an existing check result to answer a question is part of answering, not a separate verification workflow.
- Do not widen one check into related commands, repeats, or parallel or background work. One long-running command at a time.
- If inspection proves the claim, stop there. If stronger evidence is needed but collecting it is outside scope, state the limit instead of making the stronger claim.

## The Iron Law

```
NO IN-SCOPE COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE
```

Reuse a check from this session while its relevant inputs (code, configuration, environment, and tests) are unchanged. If they changed, repeat the check only if it is still in scope and needed for the claim. Do not present earlier evidence as a new run.

## The Gate Function

Before claiming success on an in-scope change or check:

1. Identify the exact result you intend to claim and what evidence would prove it.
2. Inspect the result or reuse a valid check. If that is not enough and a run is in scope, run the narrowest check that proves the claim.
3. For a run, read the result, including the exit status and any failures.
4. Report only what the evidence supports. State a relevant limit if the evidence does not prove the full claim.

## Common Failures

| Claim | Requires | Not Sufficient |
|-------|----------|----------------|
| Tests pass | Test command output: 0 failures | Stale result, "should pass" |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Build succeeds | Build command: exit 0 | Linter passing, logs look good |
| Bug fixed | Test original symptom: passes | Code changed, assumed fixed |
| Regression test works | Red-green cycle verified | Test passes once |
| Agent completed | VCS diff shows changes | Agent reports "success" |
| Requirements met | Line-by-line checklist | Tests passing |

## Red Flags - STOP

- Committing or creating a PR without evidence for the results you claim.
- Trusting agent success reports
- Relying on partial verification
- Claiming an in-scope result that the available evidence does not support.

## Proportionality

Match the check to the claim. A targeted test supports a claim about the changed path; it does not support a claim about the whole suite. State the boundary with the result ("the auth tests pass; the full suite was not run").

Read-only review never requires mutating the worktree, reverting edits, or running project code that could have side effects. Static inspection plus stated limitations is valid evidence for read-only claims. Never revert a fix or run an unsafe script merely to satisfy a procedural rule; a mutation test belongs in an approved isolated environment.

## Rationalization Prevention

| Excuse | Reality |
|--------|---------|
| "Should work now" | Use in-scope evidence or qualify the claim |
| "I'm confident" | Confidence ≠ evidence |
| "Just this once" | No exceptions |
| "Linter passed" | Linter ≠ compiler |
| "Agent said success" | Verify independently |
| "I'm tired" | Exhaustion ≠ excuse |
| "Partial check is enough" | Prove the part you claim; scope the claim to the part you proved |
| "The skill says verify" | Do not add work to produce evidence the request does not require |
| "Different words so rule doesn't apply" | Spirit over letter |

## Key Patterns

**Tests:**
```
✅ [Run test command] [See: 34/34 pass] "All tests pass"
❌ "Should pass now" / "Looks correct"
```

**Regression tests (TDD Red-Green):**
```
✅ Write → Run (pass) → Revert fix → Run (MUST FAIL) → Restore → Run (pass) — in approved isolation, on your own change
❌ "I've written a regression test" (without red-green verification)
❌ Reverting user work or uncommitted changes to manufacture a red state
```

**Build:**
```
✅ [Run build] [See: exit 0] "Build passes"
❌ "Linter passed" (linter doesn't check compilation)
```

**Requirements:**
```
✅ Re-read plan → Create checklist → Verify each → Report gaps or completion
❌ "Tests pass, phase complete"
```

**Agent delegation:**
```
✅ Agent reports success → Check VCS diff → Verify changes → Report actual state
❌ Trust agent report
```

## Why This Matters

From 24 failure memories:
- your human partner said "I don't believe you" - trust broken
- Undefined functions shipped - would crash
- Missing requirements shipped - incomplete features
- Time wasted on false completion → redirect → rework
- Violates: "Honesty is a core value. If you lie, you'll be replaced."

## When To Apply

Use this skill before claiming success on work the user asked you to change or a check they asked you to run. It also applies before an authorized commit, pull request creation, or handoff of that work.

Do not use it for an ordinary question, a status report about existing work, or a read-only review or draft. For example, “Did CI pass?” uses the recorded CI result. “Run the tests and tell me if they pass” uses this skill.

## The Bottom Line

**No shortcuts for an in-scope check. No extra checks to satisfy this skill.**

Inspect when inspection proves the claim. Run a check only when it is in scope and needed. If neither proves the result, state the limit.
