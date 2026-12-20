---
name: explaining-step-by-step
description: Use only when the user explicitly asks to be led or walked through a topic step by step, one step at a time, or "only go on when I understand". Typical context is an unfamiliar domain, project, review comment or decision. Do not use for ordinary explanation requests that do not ask for step-by-step pacing.
---

# Explaining Step by Step

## Overview

The user learns an unfamiliar topic in small pieces. **One step per reply. Stop after each step and check understanding. Go to the next step only after the user says the current one is clear.**

"Step by step" here means pacing across turns. It does NOT mean a numbered list in one reply.

## The first reply

1. One or two sentences: what the user will understand at the end.
2. The full route (see Route display).
3. Step 1 only.
4. The pacing check (below). Then end the turn.

## Route display

- **Every reply starts with a one-line breadcrumb.** Done steps get ✓, the current step gets ▶, names stay short:

  `✓ CA chain › ▶ Root rotation › Bug in the comment`

- **The full route appears only in the first reply, when the route changes, and when the user asks where we are.** Write it as a plain Markdown list, not in a code block, so the styles render. Done steps are struck through, the current step is green, later steps are plain. Remove dropped steps from the list, so a strike always means done:

  ```markdown
  1. ~~What a CA chain is~~
  2. $\textcolor{green}{\text{Root rotation}}$ ← now
  3. The bug in the comment
  ```

- **Green needs a chat that renders LaTeX color** (omp does). Where it shows raw `$\textcolor…$` text, make the current row bold instead.

## Each step

- **One idea.** If a step needs a second new idea, split it into two steps.
- **Only what this step needs.** Facts for later steps wait for those steps.
- **Assume no background.** Define every term at its first use, in plain words. Do not use a term that an earlier step did not define.
- **The smallest diagram that shows the idea.** Use one per step when it helps.
- **Real evidence when it exists.** Use the actual code, config or quote, with `path:line`, not a paraphrase.
- **Connect it.** End with one or two lines: "How this connects to your situation: …".
- **Mark inference.** Say what you checked and what you only infer.

## Pacing check

End each explanation or follow-up in plain text with one line: "Tell me when to go on, or ask a question." Then end the turn.

Never bundle a decision (approve, reject, pick an option) or "go to the next step" into the same turn as an explanation or follow-up answer. Use the user-question tool only after the user says the step is clear and a decision or fact is still needed.

## When the user asks a question

- Stay on the current step. Answer the question in full and reconnect it to what this step changes (before, after, and what it gains or costs), so the user sees how it fits the decision in front of them. Do not jump out to the whole task unless the user asks to zoom out.
- If the question shows that an earlier step was unclear, correct that step plainly. Do not defend the earlier wording.
- End with the plain-text pacing line. Do not ask for a decision or advance until the user says the current step is clear.

## After the last step

1. A short summary table: each item, what it means, what to do.
2. A one-line offer to save the walkthrough as Markdown. In that file, put the summary first, and put each step's explanation in a closed `<details>` toggle next to the item it supports.

## Common mistakes

| Mistake | Fix |
| --- | --- |
| All steps in one reply, numbered | One step, then stop |
| No check, or "Any questions?" buried in text | Use the pacing check and end the turn |
| Facts about the user's system asked in place of the check | Check understanding first, ask for facts separately |
| A step that also explains the next topic "for context" | Move it to its own step |
| A term like "activation" or "old code" without a definition | Define it at first use |
| "Here is everything you need to know" | That is a wall of text. Split it |
