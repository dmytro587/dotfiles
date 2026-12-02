# Reviewer questions

Pass the common rules, the "Whole task" questions and, when the review has a focus, the "Focus spec" checks to the reviewer, word for word, with the input paths.

## Common rules

- You only read files. Do not change, create or delete files. Do not run commands that reach live systems: no `kubectl`, no port-forward, no cloud CLI, no database client, even read-only. Do not start subagents.
- You have no history of this work. Read as a new senior teammate who knows the technology but not this project.
- Read `spec.md` first (Goal, acceptance criteria, task map), then `decisions.md` and `progress.md` (Next action, State, Known risks, Open questions); in older task folders without `spec.md`, all of these are in `progress.md`. Then read every other file in the task folder. Do not open earlier review files (`spec-review/`, `*-review.md`), the PR review folder (`review/`) or the `raw/` folders of runs. Read source code to check a claim that decides a finding.
- A limit that the user already accepted (Known risks in `progress.md`, or `decisions.md`) is not a finding, unless the files state it wrongly, or a cheap way around it exists that nobody weighed.
- Report only real problems. If a question finds nothing, write "No finding". Do not invent findings to fill the report.
- For each finding, give:
  - **Severity:** Blocker (a stage or the Next action builds on a wrong point), Major (the gap changes the design or the work of a stage), or Nit (wording or placement; at most 5).
  - **Stages:** the stages or files involved.
  - **Place:** the file and section.
  - **Problem:** what is wrong, and why it matters for the Goal.
  - **Proposed fix and its cost:** each fix has a cost (more work, a new risk, a lost option). State it.
  - **Observed or inferred:** observed in a file or the code (path and line), or inferred.
- Start with a verdict of 3 to 5 sentences: does the task, as written, reach its Goal, and what blocks it most. No filler, no praise, no summary of tool use. Keep the report under 2500 words.

## Whole task (always)

1. **Goal and criteria.** For each sentence of the Goal and each acceptance criterion: do the stages together deliver it? Name each one that no stage delivers, or that the files claim but the decided design does not give.
2. **Gaps that no stage owns.** A path, caller, object, risk or follow-up that no stage and no backlog item owns.
3. **Conflicts.** Places where two stages contradict each other, or contradict the Decisions, the Known risks or the Goal. For example, one stage assumes a fact that another stage changes.
4. **Order.** Does the order work? Does a stage use a result that a later stage makes? Does the order leave an exposure window that the files do not state?
5. **Combined rollback.** For each point in the order: the state after rolling back one stage while the others stay live. Flag a rollback that removes something that a live stage depends on.
6. **Lasting effect.** What would detect it if a result silently stops working after the task ends (a deleted object, a changed setting, an upgrade)? Flag a result that only a one-time test proves.
7. **Next action.** Is the recorded Next action the right next step? Is anything missing that must happen before it?

## Focus spec (when the review has one)

Check the focus spec in detail, and always against the whole task:

1. **Fit.** What does this spec contribute to the Goal and the criteria? Does it claim more or less than that? Does it agree with the other stages and the Decisions?
2. **Paraphrase.** Write what the spec proposes, in 2 to 5 sentences. If a section cannot be paraphrased, that section is a Blocker. Name the steps or facts that a new reader cannot follow from the task files.
3. **Readiness.** Can an implementer run each step without an important decision of their own? Is each changed file, resource or setting named, with what changes? Does each step have a check that proves it, and will that evidence still exist when the check runs? Does the order of the steps work?
4. **Failure and reversal.** What state does each change and each rollback step leave? Which trade-offs does it accept, and does a different order, a split or an existing mechanism remove one? Which single points of failure does it create?
5. **Simplicity.** Does it fix the root cause? Does it build for a need that no file states? Does the repository already have a pattern, file or tool it could reuse? Name the path.
