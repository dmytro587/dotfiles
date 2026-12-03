# Where a decision, a risk or an open item lives

Load this file before you add, move or remove a record in `decisions.md`, Known risks, or Open questions and risks.

## Decisions

- A decision about one task goes in its task file, in the section it belongs to. This includes decisions made during implementation or review.
- A decision goes in `decisions.md` only if it meets one of these tests. Name the test before you add it; if none clearly fits, use the task file:
  - It limits what we claim to users.
  - It limits the scope of the whole task (for example "change code only in this repo"). A parameter or a feature that we did not build is not a scope limit.
  - It governs the work of several tasks or phases, and no single one owns it (for example "testing-dev first, then production"). A decision about the content of one task (for example its identity model) stays in its file, also when later tasks build on it.
  - Undoing it would cause harm, and the code does not show that it was deliberate.
  - It accepts a risk: that record goes in Known risks of `progress.md`, not in `decisions.md`.
- If the user asks to keep a decision in `decisions.md`, it stays there.
- A design decision confirmed before its task file exists goes in `decisions.md`. When the file is written, move to it the decisions that meet no test, and replace each moved record with one line: "Dn (...): moved to <file>".
- Decisions holds only what the user confirmed, so a record does not say "confirmed by the user". A decision from another person or team names them ("the platform team requires IMDSv2").
- One decision per record: if one part can change while the other stays true, split it.
- Group a long list as a nested list from high level to low level ("- Design:", "- Scope:", "- Operations:"); no `###` headings. A list of about 4 records stays flat.
- A temporary decision holds only until a step or an event in this task. Put it in a "Temporary:" group at the top and end it with "Until: <step or event>". If you cannot name that step or event, ask; never write "for now" without one. When you are not sure that the step or event happened (two readings fit, or its condition depends on another open item), keep the record and ask: ending the user's decision is the user's call. Contrast: "Until: the deploy check passes" after a passed check is clear. When the step or event happens, remove it (the result goes in the State line of that step), or move it to its normal group without "Until" if it stays true. A decision that nothing in this task will reopen is settled: no "for now", no "Until".
- Values that change with each build or run (versions in use, digests, hashes) are facts, not decisions: they go in the task file or the run README.

## Risks

| State of the risk | Home |
| --- | --- |
| No confirmed mitigation, not accepted | Open questions and risks |
| Confirmed mitigation that still has open checks | Open questions and risks, with the checks nested |
| Confirmed mitigation removes the risk | A decision in the task file of the step that carries it ("Why: prevents <risk>"); the risk is deleted |
| Confirmed mitigation lowers the risk or gives a recovery path | Known risks, "Mitigated:" |
| Accepted by the user | Known risks, "Accepted by the user:" |

- Known risks holds risks that need no action now. Group them: "- Mitigated:" records read "<risk>. Mitigation: <step>"; "- Accepted by the user:" records read "<what we accept, with its limit>. <why, and the evidence>". The accepted record is the decision; do not copy it to `decisions.md`. Leave out an empty group.
- A fix that you suggested but the user did not confirm does not move a risk out of Open questions and risks.
- Contrast: "secrets limited to `main`" makes "every branch can read the secrets" impossible, so the risk leaves; "the testing-dev rollout goes first" only lowers the effect of a failed production rollout, so it stays as Mitigated.

## Open questions and risks

- Each item needs action or the user's decision, and has a label: Blocker, Risk or Question. An item stays only while its result is unknown or it needs the user.
- An item that is still true but only waits for a planned step to carry out a confirmed fix is not open: write the risk into that step and remove the item. A dependency between planned steps goes in State or the task map. Contrast: "the node ports go around the policy; task 5 (ClusterIP change) removes them" leaves; "nginx trusts node addresses; the fix is proven only in source code, and a live test can change it" stays, with the test nested as its check.
- When items need the user now and others wait for a planned step, group them: "- Needs the user now:" and "- Waits for a planned step:", each item of the second group ending with "Waits for: <step>". An item that no planned step answers, or that fails the Next action test, goes in the first group. A list with one kind stays flat.
- The words must not read as finished: "Waits for: rollout step 4", not "Answered by: rollout step 4".
- When an item is resolved, remove it after you record the outcome in its home (a decision, a State line, a task file).
- An open item has one home, `progress.md`. A context file can mark a fact "Not verified" next to its evidence, but keeps no list of open questions. Exception: review records keep their own status (`review/findings.md` by `tracking-pr-reviews`, `review-feedback.md` by `pr-review-readiness`, `spec-review/` by `reviewing-task-specs`); `progress.md` gets their counts in a State line, and an open item only for a finding that blocks Next action or needs the user.
- When the user asks to close the open items, work on every item, Risks included. A Risk needs the user's decision: present the options and their effects, and ask.
