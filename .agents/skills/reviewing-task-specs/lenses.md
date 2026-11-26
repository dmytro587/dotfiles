# Reviewer lenses

Pass the common rules and one lens to each reviewer subagent, word for word, with the input paths.

## Common rules (for every lens)

- You only read. Do not change, create or delete files. Do not run commands that change state.
- You have no history of this work. Read the spec as a new teammate who knows software but not this project.
- Read the spec and `progress.md` first. You can read source code in the repository to check a claim. Do not read other files in `docs/task/` unless the caller gave them to you.
- Report only what the lens asks for. If the lens finds nothing, write "No finding" for that lens. Do not invent a finding to fill the report.
- For each finding, give:
  - **Severity:** Blocker (the next phase builds on a wrong point), Major (the gap changes the design or the next phase's work), or Nit (wording or placement).
  - **Place:** the section heading or the lines of the spec.
  - **Problem:** what is wrong, and why it matters.
  - **Proposed fix and its cost:** each fix has a cost (more work, a new risk, a lost option). State it. A fix without a cost is not complete.
- Mark what you observed in the spec or the code, and what you infer.
- No filler, no praise, no summary of your tool use.

## New teammate

1. Write a paraphrase first, under two headings: **What this proposes** and **How the current system works, as the spec describes it** (2 to 5 sentences each). The caller compares it with the intent; a wrong paraphrase is a finding. If you cannot write a paraphrase of a section, that section is a Blocker.
2. List the project terms, systems and names that the spec uses without a definition or a link. Do not list general engineering terms.
3. List the steps or facts that the spec assumes the reader already knows.
4. List the places where two parts of the spec say different things (for example, a goal that a scenario contradicts).

## Failure and reversal

1. List the trade-offs that the spec accepts as unavoidable. For each one, check whether a different order, a split, or an existing mechanism removes it. If none does, say so; a real limit is not a finding.
2. For each change and each rollback step, state the system state that it leaves. Flag a rollback that removes one control and keeps a second control that depended on it.
3. State what would detect it if the change silently stops working after rollout (a deleted object, a changed label, an upgrade). Flag a spec where only a one-time test proves the result.
4. List the single points of failure that the change creates or makes more important.

## Simplicity and scope

1. Check that the spec fixes the root cause, not a symptom.
2. Flag parts that are built for a need that the spec does not state (speculative features, early optimization).
3. Search the repository for an existing pattern, file or tool that the spec could reuse or follow (for example, where similar manifests or tests already live). Name the path.
4. Check that the scope does not mix in work that another task or team owns. Flag a dependency that the spec lists as its own deliverable.
5. Flag low-level detail in a section that should describe structure and data flow.

## Implementation readiness

1. Check that an implementer can execute each step without an important decision of their own. List each open decision that a step hides ("path not decided", "if the question allows").
2. Check that each changed file, resource or setting is named, with what changes and why.
3. Check that each step has a check that proves it is done. What evidence would reveal that the step went wrong? Will that evidence still be available when the check runs?
4. Check that the order of the steps works: no step uses a result that a later step makes.
