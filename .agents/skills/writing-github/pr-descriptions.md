# PR Description Creation Instructions

Write PR descriptions for reviewers, not for local implementation planning.

## Checks: run them on every write and every edit

Run these checks before you return a description, when you wrote it from scratch, rebuilt it, or changed one line of an existing one. A small edit does not exempt the rest of the text: the old text can hold the problems that the checks find.

1. For each section, name the question a reviewer asks that it answers. A section with no such question is removed.
2. Read the text from the start as a reader with no task notes. At each sentence, ask: from where, to what, and what is this?
   - For each problem, exception, or limitation, first ask whether it affects review, verification, or use of this change. Remove it if not, even when it was discovered during the task.
   - If it matters, explain the affected behavior, triggering condition, consequence, and relation to this PR. Conversation and task-note facts are not shared reviewer knowledge; calling a problem "legacy", "existing", or "known" does not explain it.
   - An unrelated worker failure does not belong in a small export-format fix. A certificate failure that blocks a changed endpoint's rollout does need an explanation. If no material exception exists, add no limitations paragraph or section.
3. Read each heading as the reviewer: "X of what? Why does it matter?" If a section does not answer both questions without our context, add the background. For example, "The dry run uses apply's decisions" fails: the reader does not know which dry run, what it is for, or what "apply" means.
4. Ask of each part: would this reader miss it if it were gone? If not, remove it.
5. Search the text for four defects and remove each one you find: a diff block that repeats the PR diff, first-person wording ("I did not"), how you reached the change (where you first put it, what you tried before), and a line that credits a tool or an agent (add one only if the user or the repository asks).
6. For each change, ask: would a teammate know the problem, why this change addresses it, and the main tradeoff without our context?
7. For each feature, exclusion, or limit, ask: does the reader know what it is and why it matters?
8. If the description includes `## Changes`, verify each part is a compact structural sketch (such as a `diff` block, target call flow, contract, type, or shallow file tree), not prose paragraphs or a file-by-file changelog.

## Rules

- Write for a teammate. They know the product and its components, but they did not see this task, its discussions, or local docs. Before you state a change's reason, say what the affected feature is and what it is for, unless a teammate already knows it.
- For each term, ask where its meaning lives, not how technical it is:
  - The reader can learn it outside this task (for example AES-GCM, ACME, or a known service of the product): use it. Add a few words only if the PR depends on it and a teammate may not know it.
  - Its meaning exists only in this work (for example "apply", "the new flow", "this commit", or a name that sounds like a standard but comes from one internal library): explain it or replace it.
- Do not write a reference in place of a statement ("See decision 1"). The reader must not need to look elsewhere for the point of the sentence.
- If a description file already exists, rebuild it from the current diff. Do not add to it. Remove the history of the work: earlier attempts, removed tests, intermediate counts, and which session or agent ran what.
- Do not use internal phase names, local planning labels, or private implementation sequencing as substitutes for the actual changes and reasons.
- Say who or what the change affects, when the diff alone does not show it (for example, which product flow hit the error). Follow the callers until you reach that flow, including other apps in the repo.
- State a reason plainly when the change itself makes it obvious. If a reason could be wrong and a reader would rely on it, mark it as an inference or leave it out. Do not write as yourself ("my reading", "I did not").
- Describe the change at the level the reader works with: what a route, page, package, service or user sees before and after, in exact terms ("`Authorization` is not removed", not "the removal did not work"). Name these things when you first mention them, not later. Mention internals such as functions, locale keys or file paths only if the reader needs them to judge the change. Move reference material that is useful but not essential, such as a test coverage list or sample output, into a details block instead of deleting it.
- Put context in the section it explains. Do not leave a paragraph above a heading if that section only continues it.
- Before you write "always", "never", "only" or "all" about code, check every path. If you did not, name what you checked.
- Do not use vague sentences or formulations such as "improves reliability", "handles edge cases", or "adds guardrails" without explaining the affected component, exact behavior or mechanism, conditions, and observable result.
- Include the reason for the change and the new behavior. Include previous behavior, affected scope, verification, setup, and rollout details when the reader needs them to review or use the change. Describe a problem only when something is broken. A missing feature is not a bug.
- Put essential context in the PR body. Links to issues, code, documents, or discussions can support the explanation, but must not replace it.
- Exclude temporary task documents, progress files, investigation notes, and local plans from the PR description, including its change list and links, unless the user explicitly requests their inclusion. Their presence does not require an inclusion question.
- If a statement depends on configuration, use the precise configured scope. For example, say "pods in monitored namespaces" instead of "GoodKey pods" when collection is namespace-scoped.
- When explaining a technology choice, include the real selection reason: maintainership, adoption, official or widely used references, integration value, operational tradeoff, or compatibility with existing project constraints.
- Output location:
  - If the user names an output file, write or update that file. Do not create an extra copy;
  - Otherwise, if `./docs/task/` exists, write or update `./docs/task/PR_DESCRIPTION.md`. If `./docs/task/progress.md` exists, keep one line for it under Context files that names the scope and the head SHA it was built from (for example "- [PR_DESCRIPTION.md](PR_DESCRIPTION.md): PR description for reviewers, built from PR #12 at head `abc1234` plus local changes"). When the current head differs from that SHA, the description can be stale, and its `## Testing` results are not from the current diff. Never create `./docs/task/` for this;
  - Otherwise, return the PR body as Markdown in chat;
  - Drafting or updating a description file does not authorize a GitHub edit. Publish or edit the live PR body only when the user explicitly requests that action.

## How to get diff

If the source of changes is not explicit, look for a recorded scope first: `./docs/task/progress.md`, or the Context files line of `PR_DESCRIPTION.md` in it, can already name the PR and whether local changes are included. If it does, use that scope and state it. If nothing records it, stop and ask the user to choose one scope before reading anything:

- The remote branch against the base branch: `gh pr view`, `gh pr diff`.
- The remote branch plus local changes against the base branch: `gh pr view`, `gh pr diff`, `git diff --staged`, `git diff`.
- Only the local diff: `git diff --staged`, `git diff`.

Use exactly the scope the user picked; do not mix scopes or silently fall back to another one. When the scope includes local changes, enumerate untracked files, exclude known temporary task documents by default, and ask whether other untracked files belong in the description.

After the diff scope is chosen, use available task context to understand its reason, constraints, and verification: read `progress.md` and the relevant linked context files, including task context named by the user in another repository. Use those facts to explain the selected diff, not to expand its change scope. Excluding temporary task documents from the PR body does not mean ignoring their relevant facts. If no task context exists, use the diff and callers; do not create task documents for the description.

If you need structured data for the description, add `--json` to `gh pr view` and filter with `--jq`.

## Choosing the parts

There is no fixed form. Start from the diff, and ask what a reader of this PR needs to review it or understand it later. Include a part only if this PR has real content for it.

Treat the table below as a menu, not a form. Add a part only if you can name a question from a reviewer that it answers and that the text above it does not answer. A one-line config change can be a short paragraph on why, who it affects, and how it reaches each environment. A new feature that adds a table, an endpoint, and a service needs more parts, because the reader has no other way to see how they fit.

- The size follows the PR. A small, clear fix can be the issue and the fix, in a few lines.
- A small PR can still need a large part. For example, a one-line fix that chose between two non-obvious options needs its reason.
- Never invent a decision, alternative, limit, or plan to fill a part. If the PR has no real content for a part, leave it out.
- Do not write how you reached the final change: where you first put it, what you tried before, or a scope that changed during the work. A reviewer cannot argue with it. "Values are in the shared file, not in each environment file" is history when the diff shows it and no reviewer would ask for the other way.
- Put first what changes for the people the PR affects (users, operators, teammates who read alerts or call an API), then how it works. The reader judges the mechanism against its effect, so the effect comes first. Contrast: a PR that changes what an alert shows opens with the new alert, then the proxy behind its links; a refactor with no visible effect opens with the changed structure. Put reference detail later, or in `<details>` blocks:
  - The visible text must make sense with every block collapsed: the change and its short reason. Never hide a risk, a required migration, downtime, or a behavior change; these change the review decision.
  - Collapse optional depth: how it works, evidence and measurements, alternatives, sample output, long test notes. Keep an explanation of one or two sentences inline; a collapsed block for it only adds a click.
  - If every item needs the same generic collapsed explanation, the visible lines are too vague. Rewrite them first.
  - For Orca's Markdown view, write `<details class="orca-details">`, then `<summary>` on its own line, then Markdown content without HTML tags.
- If the PR is large, or the reasons are not clear from the diff and the context, show the user the main points and the order before the full draft. For a small, clear PR, write it.

The examples below show each side of the choice. They are not limits.

| Part | Question it answers | Use it, for example | Leave it out, for example |
|---|---|---|---|
| Opening line | Which issue is this, and what does this PR fix or add? | `Fix: #123`. For a fix with some detail, one line that says what is fixed, where, and under what condition | No issue exists, and the text below says it at once |
| Background or problem | What exists, and what is broken or missing? | The reader cannot see why the change is needed from the title | The title and one sentence already say it |
| Summary or solution | What does this PR do, and why does it matter? | Almost always, in one or two sentences | The background and fix already say it in a few lines |
| How it works | How does it behave at runtime? | The behavior is not clear from the summary | The change has no runtime behavior to explain |
| Diagram | Is there a flow to show? | Parts interact or something happens in sequence, even if the flow is not complicated. A path that changed between before and after a fix | Nothing flows, for example a changed default value. A diagram would only repeat one sentence |
| Decisions | Why this way, and not another? | A reviewer could reasonably ask for another approach, or the choice has a cost. State the reason, and the alternative and the cost if they are real | Only one reasonable way exists, or you know the behavior but not the reason. Describe the behavior under How it works, or ask the user |
| Limits | What would a reader wrongly assume that this does? | The approach leaves a lasting gap that a reader should know | Nothing here could mislead a reader. A gap that planned work closes is not a limit |
| Future work | Would knowing the plan change how the reader judges this PR? | The change looks incomplete now, a decision only makes sense because of what comes later, or code is not used yet and a known next step needs it. State intent and result, not implementation steps | We might improve it some day, and that changes nothing in how this PR reads. Never write a plan that nobody stated |
| Changes | What is the changed shape of the system? | Several separate changes or a structural change across files. Use the sketch shape in "Changes section" below | One small change that the text above already describes. A few lines of diff that the reviewer sees in the PR diff add nothing: show a structure the diff does not show, or leave the section out |
| Other changes | What was done outside the task? | A refactor made along with the task | Nothing outside the task |
| Testing | What can a reviewer not see from CI? | Behavior that the tests do not cover, manual steps with their result, or a test coverage list in a details block. Put these under their own `## Testing` heading, not under another section | Only that CI passed, because the PR shows it. Also syntax, format, or `git diff --check` results, or failures that must be fixed before merge |
| Manual migrations | What must an operator do by hand? | Any action on a cluster or environment that CI/CD does not apply, whatever kind of change causes it. Follow "Manual migrations list" below | CI/CD applies every change |
| Notes | What else could surprise the reader? | A rollout or deployment scope note | Nothing else |

When you use a diagram, show actual runtime behavior with accurate labels, not speculative or future components. In Mermaid sequence diagrams, do not put `;` or `#` in message text: `;` ends the statement and breaks the diagram. If `docs/task/` holds a before/after diagram for this change, start from it: copy it, check each label against the final code, replace internal task labels with the names of the parts, and do not link `docs/task/`.

```md
sequenceDiagram
  participant Source as Accurate source label
  participant System as Runtime component
  Source->>System: Accurate interaction label
```

## Visual proof

Include screenshots when visual output is needed to judge a changed screen, layout, or user-visible message. A typo fix or internal refactor needs none.

- Mark each changed part on a copy so a reviewer sees what changed without reading the diff (for example a red frame and short label, cropped to the changed area). Never change the app to produce marks.
- When the screen existed before, show before and after with the same data.
- In a local draft, name the image paths without committing image files. Attach them with `gh pr create --attach` or `gh pr edit --attach` only when creating or editing the live PR with approval.

## Changes section

Make `## Changes` a compact structural sketch, not prose paragraphs or a file-by-file changelog. The reader must see the changed shape of the system in seconds without reading the diff.

Show the shape with a `diff` block (call flow, contract, type, or shallow file tree) and short inline comments for invariants, instead of narrating each file (for other visual shapes, see the `show-me` skill):

Bad (prose changelog):
- `OrderService.submit` now calls `validateItems` before `chargeCard`, and `validateItems` in `orders/validate.ts` rejects empty carts with HTTP 400 while preserving idempotency keys.

Good (structural sketch):
```diff
 OrderService.submit
+  validateItems(cart)    # empty cart -> 400
   chargeCard(payment)    # idempotency key unchanged
```

Include only the views that help explain this PR. A view with no real change in this PR stays out: a PR that changes only an endpoint gets no file tree or component tree. Possible views:

- SQL table and endpoint contract changes, plus pseudocode for the business logic.
- Key data structure or type changes.
- A shallow file tree that shows where a responsibility moved, not every touched file. Contrast: "validation moves from `routes/` to `services/`" is a structural view; a tree that lists each changed file with a note on what changed in it is a file-by-file changelog.
- React component tree changes, including the important hooks, state, and package boundaries.
- Call-tree, call-stack, control-flow, or data-flow changes.
- Any other structure that this PR changes and that a reviewer must see.

Prefer a `diff` block when you show a change to an existing shape that the PR diff does not show at a glance, such as a file tree, a type, or a contract across several files. Do not paste lines the reviewer sees in the PR diff: a one-line value change is said in words ("sets `LOG_LEVEL` from `debug` to `warn`"), not in a diff block.

Show the complete target shape instead when most of it is new, or when diff notation would hide which part owns what or the order of steps.

## Testing section

- Add a `## Testing` section only when it tells reviewers something that they cannot see from CI: how to verify the behavior, what the tests do not cover, or what they cover, in a details block. Omit it when the available evidence is only that CI passed, or routine syntax, formatting, or diff-hygiene checks.
- A command by itself is not useful testing evidence. Include it only with the behavior it verifies and its result; do not turn incomplete local status into a PR-body checklist.
- Keep verified results apart from assumptions, partial checks, and checks not run. Do not write an assumption as a verified result.
- Each result in `## Testing` must come from a run on the current diff. A result copied from an existing description or an earlier session is not evidence: run it again, mark it as not rerun, or remove it.
- Before you write that something was not run or not tested, check CI, read how the repo runs it, and run it if you can. Report the limit only if it remains. Name the exact environment and status, and do not assume them.
- Include manual verification steps when the PR changes deployed infrastructure or UI-visible behavior.
- If reviewers need credentials or internal endpoints to verify the change, document how to read the relevant secret. NEVER include secret values, tokens, or passwords in the PR body.
- A failed check caused by this PR means the PR is not ready: fix it, do not describe it as a known issue. Disclose material verification limits in the body (for example, "full suite not run; auth tests pass") instead of omitting them when they affect reviewer judgment. Mention an unrelated validation failure only when it materially affects reviewer verification, and include the command, failure, and why it is unrelated.

## Manual migrations list

Every action on a cluster or environment that CI/CD does not apply goes in this list, also when a code change causes it (for example, a moved file that a Deployment command in the cluster still names). Use the `write-migration-steps` format.

The list is the record of the rollout. An operator ticks it by hand, before and after the merge, so it must show what was really done and where.

- An action that runs on more than one target (cluster, namespace, region, environment) is one parent checkbox with one child checkbox for each target. Name each child by the environment name the team uses, for example `- [ ] Staging`. Add a cluster, context or namespace only where a command needs a value that the environment name does not give, for example a non-default namespace. Text that is the same for every target goes under the parent. A command or value that differs per target goes in its child.
- Do not write "do the same for the other clusters" or "repeat for production". Do not list the targets as plain bullets, in a sentence, or in a table under one checkbox. A target without its own checkbox cannot be marked done, so the list cannot show where the action is still open.
- An action that runs once for the whole system, such as one schema migration, has no children.
- A tick records an action that was done. A rebuild of the description must not remove it. Before you rebuild a description file, and before you publish over a live PR body, read the ticks in the existing list, and in the live body too, because the operator ticks there. Keep each tick on its item. If a ticked item is not in the new list, tell the user; do not drop it silently.

## Writing Guidance

- Do not imply wider coverage than the implementation provides.
- Keep decision rationale dense. Do not expand it with generic benefits; name the concrete reason the chosen option is better than the main alternative.
- If the PR adds a setup or rollout script, mention what it installs or changes and where it runs.
- If the PR adds UI, dashboards, or deployed infrastructure, include the access path reviewers need to inspect it.

