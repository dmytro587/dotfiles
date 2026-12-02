---
name: zooming-out
description: Use when the user says they are lost, asks to zoom out, step back or rethink the whole task; when a confirmed decision is reopened a second time; when a user correction changes the frame of the task, not a detail; when open questions depend on each other in a circle; or when you cannot state the task's goal in one sentence. Applies to designs, plans, debugging, reviews and documents that grew.
---

# Zooming out

## Overview

In a long task, knowledge piles up in discussion order. The item discussed last looks the biggest, and early choices become anchors only because they came first. Zooming out breaks the pile into single items, doubts each one, and rebuilds them as one tree, ordered by what each item serves.

Do not use it when the user asked for depth on one detail on purpose, for a quick follow-up about the line just discussed, or for a small task with a clear goal (state the goal in one line instead).

## Steps

1. **Step out.** Stop work on the current detail. Name the signal that triggered the zoom-out.
2. **Collect the sources** that exist: the user's requests in the conversation, the issue or spec, all task docs (not only the entry file), PRs, code, and decisions made in chat.
3. **Atomize** (working material; do not show the full list). Write one claim per item. Mark each as a fact (observed or inferred), a requirement, a decision (confirmed by the user, with the date), a proposal, or an assumption.
4. **Doubt each item.** Is it still true? Where does it come from? What does it serve?
   - Whether a source is binding depends on who wrote it and whether the user made it binding. Do not assume. When a third party's text (an issue, a spec) and the user's later wording differ, show the conflict; its owner decides.
   - You may question a confirmed decision, but only the user reverses it. Show it as "confirmed on <date>, in doubt because X".
5. **Set the root**: the purpose in one sentence.
   - If a binding source states it, use it.
   - If not, infer it from the user's request, mark it "inferred", and make its confirmation the first question.
   - If two plausible roots would give different trees, ask before you build.
6. **Choose the axis** that answers the question the task is stuck on. Name it, and name one axis you rejected and why. Add short status marks where they help (for example "observed or inferred", "decided or open"). The axis differs per case:

   | Case | Example axis |
   |---|---|
   | A design that grew | purpose → outcome → means; now or later |
   | Stuck bug hunt or incident | symptom → cause → root cause |
   | Large plan or epic | what depends on what; what unblocks the most |
   | Task with acceptance criteria | criterion → work that meets it → status |
   | A document or rule set that grew | reader question → answer → evidence |
   | Many review findings | harm to users → defect → style |

7. **Build the tree.** The purpose is the root. Each item sits under the item it serves, once. The tree fits one screen.
8. **Look at the whole.** Next to the tree, list what applies: orphans (items that serve nothing), duplicates, contradictions, reopened items, risks nobody accepted, and what changes compared with the current plan. "Nothing changes; the current plan holds" is a valid result.
9. **Show it and stop.** Give the short answer (the root and the main change) in the first lines, then the tree, then the lists, then the questions, ordered by how much each answer changes the tree. Record nothing until the user confirms.
10. **After confirmation**, if the task has docs, restructure them in the tree's order. Follow the doc skill in use (for `./docs/task/`, `tracking-task-progress`). Put the tree at the head of the entry doc (for `./docs/task/`, the task map in `spec.md`), so that each new item is placed under a node or flagged as an orphan.

## Limits

- Use what is already known. A quick check of one fact is fine. If an unknown item needs an investigation and would change the tree, list it as a question; do not start the investigation.
- A zoom-out does not change code, deployed state or published text.

## Common mistakes

- Re-summarizing in discussion order or in the docs' existing order. That is a recap, not a zoom-out.
- Copying the axis from an earlier case.
- Inventing a change to justify the rebuild.
- Dropping a confirmed decision without the user.
- Building the tree on a guessed purpose without marking it.

## Related skills

- `grill-me` stress-tests a plan with questions. Zoom out first when the plan itself is a pile.
- `tracking-task-progress` owns the format of `./docs/task/`. This skill decides the order.
- `reviewing-task-specs` checks a finished spec with fresh readers.
