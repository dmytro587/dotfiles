---
name: writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

# Writing Skills

## Overview

Write skills that agents can apply without guessing. Give each rule a clear purpose and scope. Use evidence suited to what the skill adds or changes.

**Personal skills live in agent-specific directories (`~/.claude/skills` for Claude Code, `~/.agents/skills/` for Codex)** 

Use test-driven development (TDD) when a change affects what the agent must do. For a reference fact, check the source. For a prose-only edit, inspect the wording.

For more authoring patterns, see [Anthropic's skill authoring guidance](anthropic-best-practices.md).

## What is a Skill?

A **skill** is a reference guide for proven techniques, patterns, or tools. Skills help future Claude instances find and apply effective approaches.

**Skills are:** Reusable techniques, patterns, tools, reference guides

**Skills are NOT:** Narratives about how you solved a problem once

## When to Create a Skill

**Create when:**
- Technique wasn't intuitively obvious to you
- You'd reference this again across projects
- Pattern applies broadly (not project-specific)
- Others would benefit

**Don't create for:**
- One-off solutions
- Standard practices well-documented elsewhere
- Project-specific conventions (put in CLAUDE.md)
- Mechanical constraints (if it's enforceable with regex/validation, automate it—save documentation for judgment calls)

## Skill Types

### Technique
Concrete method with steps to follow (condition-based-waiting, root-cause-tracing)

### Pattern
Way of thinking about problems (flatten-with-flags, test-invariants)

### Reference
API docs, syntax guides, tool documentation (office docs)

## Directory Structure


```
skills/
  skill-name/
    SKILL.md              # Main reference (required)
    supporting-file.*     # Only if needed
```

**Flat namespace** - all skills in one searchable namespace

**Separate files for:**
1. **Heavy reference** (100+ lines) - API docs, comprehensive syntax
2. **Reusable tools** - Scripts, utilities, templates

**Keep inline:**
- Principles and concepts
- Code patterns (< 50 lines)
- Everything else

## SKILL.md Structure

**Frontmatter (YAML):**
- Two required fields: `name` and `description` (see [agentskills.io/specification](https://agentskills.io/specification) for all supported fields)
- Max 1024 characters total
- `name`: Use letters, numbers, and hyphens only (no parentheses, special chars)
- `description`: Third-person, describes ONLY when to use (NOT what it does)
  - Start with "Use when..." to focus on triggering conditions
  - Include specific symptoms, situations, and contexts
  - **NEVER summarize the skill's process or workflow** (see CSO section for why)
  - Keep under 500 characters if possible

The structure below is a menu, not a template to fill. After the frontmatter, give the reader a clear entry point and include only the sections that help them use the skill.

```markdown
---
name: Skill-Name-With-Hyphens
description: Use when [specific triggering conditions and symptoms]
---

# Skill Name

## Overview
What is this? Core principle in 1-2 sentences.

## When to Use
[Small inline flowchart IF decision non-obvious]

Bullet list with SYMPTOMS and use cases
When NOT to use

## Core Pattern (for techniques/patterns)
Before/after code comparison

## Quick Reference
Table or bullets for scanning common operations

## Implementation
Inline code for simple patterns
Link to file for heavy reference or reusable tools

## Common Mistakes
What goes wrong + fixes

## Real-World Impact (optional)
Concrete results
```


## Claude Search Optimization (CSO)

**Critical for discovery:** Future Claude needs to FIND your skill

### 1. Rich Description Field

**Purpose:** Claude reads description to decide which skills to load for a given task. Make it answer: "Should I read this skill right now?"

**Format:** Start with "Use when..." to focus on triggering conditions

**CRITICAL: Description = When to Use, NOT What the Skill Does**

The description should ONLY describe triggering conditions. Do NOT summarize the skill's process or workflow in the description.

**Why this matters:** Testing revealed that when a description summarizes the skill's workflow, Claude may follow the description instead of reading the full skill content. A description saying "code review between tasks" caused Claude to do ONE review, even though the skill's flowchart clearly showed TWO reviews (spec compliance then code quality).

When the description was changed to just "Use when executing implementation plans with independent tasks" (no workflow summary), Claude correctly read the flowchart and followed the two-stage review process.

**The trap:** Descriptions that summarize workflow create a shortcut Claude will take. The skill body becomes documentation Claude skips.

```yaml
# ❌ BAD: Summarizes workflow - Claude may follow this instead of reading skill
description: Use when executing plans - dispatches subagent per task with code review between tasks

# ❌ BAD: Too much process detail
description: Use for TDD - write test first, watch it fail, write minimal code, refactor

# ✅ GOOD: Just triggering conditions, no workflow summary
description: Use when executing implementation plans with independent tasks in the current session

# ✅ GOOD: Triggering conditions only
description: Use when implementing any feature or bugfix, before writing implementation code
```

**Content:**
- Use concrete triggers, symptoms, and situations that signal this skill applies
- Describe the *problem* (race conditions, inconsistent behavior) not *language-specific symptoms* (setTimeout, sleep)
- Keep triggers technology-agnostic unless the skill itself is technology-specific
- If skill is technology-specific, make that explicit in the trigger
- Write in third person (injected into system prompt)
- **NEVER summarize the skill's process or workflow**

```yaml
# ❌ BAD: Too abstract, vague, doesn't include when to use
description: For async testing

# ❌ BAD: First person
description: I can help you with async tests when they're flaky

# ❌ BAD: Mentions technology but skill isn't specific to it
description: Use when tests use setTimeout/sleep and are flaky

# ✅ GOOD: Starts with "Use when", describes problem, no workflow
description: Use when tests have race conditions, timing dependencies, or pass/fail inconsistently

# ✅ GOOD: Technology-specific skill with explicit trigger
description: Use when using React Router and handling authentication redirects
```

### 2. Keyword Coverage

Use words Claude would search for:
- Error messages: "Hook timed out", "ENOTEMPTY", "race condition"
- Symptoms: "flaky", "hanging", "zombie", "pollution"
- Synonyms: "timeout/hang/freeze", "cleanup/teardown/afterEach"
- Tools: Actual commands, library names, file types

### 3. Descriptive Naming

**Use active voice, verb-first:**
- ✅ `creating-skills` not `skill-creation`
- ✅ `condition-based-waiting` not `async-test-helpers`

### 4. Token Efficiency (Critical)

**Problem:** getting-started and frequently-referenced skills load into EVERY conversation. Every token counts.

**Target word counts:**
- getting-started workflows: <150 words each
- Frequently-loaded skills: <200 words total
- Other skills: <500 words (still be concise)

**Techniques:**

**Move details to tool help:**
```bash
# ❌ BAD: Document all flags in SKILL.md
search-conversations supports --text, --both, --after DATE, --before DATE, --limit N

# ✅ GOOD: Reference --help
search-conversations supports multiple modes and filters. Run --help for details.
```

**Use cross-references:**
```markdown
# ❌ BAD: Repeat workflow details
When searching, dispatch subagent with template...
[20 lines of repeated instructions]

# ✅ GOOD: Reference other skill
Always use subagents (50-100x context savings). REQUIRED: Use [other-skill-name] for workflow.
```

**Compress examples:**
```markdown
# ❌ BAD: Verbose example (42 words)
your human partner: "How did we handle authentication errors in React Router before?"
You: I'll search past conversations for React Router authentication patterns.
[Dispatch subagent with search query: "React Router authentication error handling 401"]

# ✅ GOOD: Minimal example (20 words)
Partner: "How did we handle auth errors in React Router?"
You: Searching...
[Dispatch subagent → synthesis]
```

**Eliminate redundancy:**
- Don't repeat what's in cross-referenced skills
- Don't explain what's obvious from command
- Don't include multiple examples of same pattern

**Verification:**
```bash
wc -w skills/path/SKILL.md
# getting-started workflows: aim for <150 each
# Other frequently-loaded: aim for <200 total
```

**Name by what you DO or core insight:**
- ✅ `condition-based-waiting` > `async-test-helpers`
- ✅ `using-skills` not `skill-usage`
- ✅ `flatten-with-flags` > `data-structure-refactoring`
- ✅ `root-cause-tracing` > `debugging-techniques`

**Gerunds (-ing) work well for processes:**
- `creating-skills`, `testing-skills`, `debugging-with-logs`
- Active, describes the action you're taking

### 4. Cross-Referencing Other Skills

**When writing documentation that references other skills:**

Use skill name only, with explicit requirement markers:
- ✅ Good: `**REQUIRED SUB-SKILL:** Use superpowers:test-driven-development`
- ✅ Good: `**REQUIRED BACKGROUND:** You MUST understand superpowers:systematic-debugging`
- ❌ Bad: `See skills/testing/test-driven-development` (unclear if required)
- ❌ Bad: `@skills/testing/test-driven-development/SKILL.md` (force-loads, burns context)

**Why no @ links:** `@` syntax force-loads files immediately, consuming 200k+ context before you need them.

## Prefer a Visual Form When It Is Shorter

A skill costs tokens each time an agent loads it. When content has a structure that can be shown (a comparison, a hierarchy, a mapping, a flow), compare the visual form with the text version. Use the visual form when it takes fewer tokens and keeps every condition and exception. Otherwise keep the text. Do not include both.

- **Visual is shorter:** a directory layout as a tree, because the indentation replaces "contains" and "inside".
- **Text is shorter:** a single yes/no decision, because a flowchart repeats each node name in its definitions and edges.

For flowcharts, the limits in the next section also apply.

## Flowchart Usage

```dot
digraph when_flowchart {
    "Need to show information?" [shape=diamond];
    "Decision where I might go wrong?" [shape=diamond];
    "Use markdown" [shape=box];
    "Small inline flowchart" [shape=box];

    "Need to show information?" -> "Decision where I might go wrong?" [label="yes"];
    "Decision where I might go wrong?" -> "Small inline flowchart" [label="yes"];
    "Decision where I might go wrong?" -> "Use markdown" [label="no"];
}
```

**Use flowcharts ONLY for:**
- Non-obvious decision points
- Process loops where you might stop too early
- "When to use A vs B" decisions

**Never use flowcharts for:**
- Reference material → Tables, lists
- Code examples → Markdown blocks
- Linear instructions → Numbered lists
- Labels without semantic meaning (step1, helper2)

See @graphviz-conventions.dot for graphviz style rules.

**Visualizing for your human partner:** Use `render-graphs.js` in this directory to render a skill's flowcharts to SVG:
```bash
./render-graphs.js ../some-skill           # Each diagram separately
./render-graphs.js ../some-skill --combine # All diagrams in one SVG
```

## Code Examples

**One excellent example beats many mediocre ones**

Choose most relevant language:
- Testing techniques → TypeScript/JavaScript
- System debugging → Shell/Python
- Data processing → Python

**Good example:**
- Complete and runnable
- Well-commented explaining WHY
- From real scenario
- Shows pattern clearly
- Ready to adapt (not generic template)

**Don't:**
- Implement in 5+ languages
- Create fill-in-the-blank templates
- Write contrived examples

You're good at porting - one great example is enough.

## File Organization

### Self-Contained Skill
```
defense-in-depth/
  SKILL.md    # Everything inline
```
When: All content fits, no heavy reference needed

### Skill with Reusable Tool
```
condition-based-waiting/
  SKILL.md    # Overview + patterns
  example.ts  # Working helpers to adapt
```
When: Tool is reusable code, not just narrative

### Skill with Heavy Reference
```
pptx/
  SKILL.md       # Overview + workflows
  pptxgenjs.md   # 600 lines API reference
  ooxml.md       # 500 lines XML structure
  scripts/       # Executable tools
```
When: Reference material too large for inline

## Match Verification to the Change

Use the checks that match the content you add or change:

| Change | Evidence |
| --- | --- |
| Trigger, decision, required action, or workflow | Run a focused scenario. Compare behavior before and with the change. For a new skill, the baseline is the agent without that skill. |
| Reference fact, such as a field name or command option | Check the new fact against the authoritative source. Run a scenario only if the edit also changes the instructions for finding the fact or the procedure that uses it. |
| Prose or layout only, with no change to facts or behavior | Inspect the edit for clarity and confirm it preserves meaning. No scenario is needed. |

For mixed changes, use each check that addresses a distinct risk. If you cannot obtain the evidence, say what you could not verify.

## Choose Scenarios for the Skill Type

Use the cases below that could expose a failure in the changed behavior.

### Discipline-Enforcing Skills (rules/requirements)

**Examples:** TDD, verification-before-completion, designing-before-coding

Check application under realistic pressure if the agent could skip or stretch the rule. Combine pressures when they occur together. When the change could affect scope or authority, check:
- **Nonactivation:** does the skill stay dormant on tasks outside its trigger? A broad description that fires everywhere is a defect.
- **User-intent conflicts:** when the skill's rule and the user's explicit instruction collide, does the agent surface the conflict and follow the user?
- **Read-only contexts:** does the skill demand mutations or commands it cannot have permission for?

**Success criteria:** Agent follows the rule under pressure AND within the user's actual authority and intent; compliance that overrides the user is failure.

### Technique Skills (how-to guides)

**Examples:** condition-based-waiting, root-cause-tracing, defensive-programming

**Test with:**
- Application scenarios: Can they apply the technique correctly?
- Variation scenarios: Do they handle edge cases?
- Missing information tests: Do instructions have gaps?

**Success criteria:** Agent successfully applies technique to new scenario

### Pattern Skills (mental models)

**Examples:** reducing-complexity, information-hiding concepts

**Test with:**
- Recognition scenarios: Do they recognize when pattern applies?
- Application scenarios: Can they use the mental model?
- Counter-examples: Do they know when NOT to apply?

**Success criteria:** Agent correctly identifies when/how to apply pattern

### Reference Skills (documentation/APIs)

**Examples:** API documentation, command references, library guides

**Test with:**
- Retrieval scenarios: Can they find the right information?
- Application scenarios: Can they use what they found correctly?
- Gap testing: Are common use cases covered?

**Success criteria:** Agent finds and correctly applies reference information

### Write Rules That Work Across Cases

Start with the purpose of the skill and the workflows it serves. Identify the decision the rule must guide and the problem it must prevent. Treat the case that prompted the rule as evidence of the problem, not as a template for every case.

**Check for different readings.** Read the rule without the original case. Independent readers should agree on when it applies, what it requires or forbids, and what it leaves to judgment. Replace terms such as “when appropriate” with observable conditions. If more than one action is valid, name the facts that guide the choice and any limits that still apply.

**Check for harm to other workflows.** Apply the rule to the case that prompted it and to other relevant cases. Look for a smaller case, a different workflow, and a case that does not need the step or output. Select cases that could expose a problem. One case can cover several contrasts.

Check what the agent would do in each case. If a rule adds work that does not serve its purpose, blocks a valid path, or forces the agent to invent content, narrow the condition or state what to do on the affected path. State the purpose of the condition and give a contrast case on each side.

**Example:** Replace “Include a rollback plan when appropriate” with “For a proposed change to deployed state, explain how to reverse it or state that it cannot be reversed. This helps the operator decide whether to accept the change. A live configuration update needs this information. A read-only diagnosis does not.”

**Make each example carry its deciding fact.** An example teaches only the facts that it states. Write contrast cases as a minimal pair: the same kind of action on both sides, with only the deciding fact changed (for example, "file the issue" stays when the user wants it now, and leaves when the user moved it to the backlog). Read each example without the conversation that produced it. If a reader could take the action, the tool or the file as the reason, add the deciding fact or change the example.

**State the property, not a list of cases.** A rule that allows or forbids an action only in listed cases sends every unlisted case to the default, so each failure adds one more case. Write the property that decides (for example "remove what is no longer true, after its outcome is in its home") and the guard that protects the rule's purpose; mark listed cases as examples. Keep a closed list only when something outside the skill fixes the cases, such as a protocol or the allowed values of an API.

**Write a preference as a fact with its reason.** In AGENTS.md, memory, and other always-on files, write a user preference as a fact about the user with its reason ("I decide from the brief whether to say go"), not as a bare imperative ("ALWAYS show the run plan"). A bare imperative is read as absolute and can override the user's current request. Keep imperatives for procedure steps and hard limits. Contrast: "NEVER commit without my approval" is a hard limit and stays an imperative; "use a small diagram when it makes the idea clearer" is a preference.

**Success criteria:** The rule solves the original problem without adding unnecessary work or blocking a valid path. Different allowed choices are not a failure when readers agree on the rule's boundaries.

## Diagnose Rule Failures Before Tightening

Check why the agent took the wrong action:

- **Unclear rule:** The agent read the trigger or action differently. State what to observe and what to do.
- **Overbroad rule:** The agent followed the wording, but it blocked valid work. Narrow the trigger or state what to do on that path.
- **Valid rule ignored:** The agent understood the applicable boundary but bypassed it. Name the specific workaround to avoid, then verify that the change still permits valid alternatives.
- **Rule lists cases:** The case was not on the rule's list, so the agent took the default. When the same rule fails a second time after a case was added, do not add another case: restate the rule as its property (see "State the property, not a list of cases").

For example, if an approval rule blocks read-only diagnosis, narrow it to the changes that need approval. If the agent knows that a production change requires approval but treats approval for a different change as sufficient, say that approval must cover the specific change.

## Compare and Refine Behavior

Before editing behavior, record what the agent does in a representative scenario. If the baseline already behaves correctly, keep the case as a regression check. Do not look for a failure just to justify an edit. Add a rule that repeats working behavior only if it serves a purpose, such as recording a policy the agent must not infer.

After editing, repeat the scenario and check the expected action. Include a relevant contrast case if the change could affect another workflow. If a case fails, diagnose it before changing the wording again.

For pressure scenarios and test design, see [Testing Skills With Subagents](testing-skills-with-subagents.md).

## Anti-Patterns

### ❌ Narrative Example
"In session 2025-10-03, we found empty projectDir caused..."
**Why bad:** Too specific, not reusable

### ❌ Multi-Language Dilution
example-js.js, example-py.py, example-go.go
**Why bad:** Mediocre quality, maintenance burden

### ❌ Code in Flowcharts
```dot
step1 [label="import fs"];
step2 [label="read file"];
```
**Why bad:** Can't copy-paste, hard to read

### ❌ Generic Labels
helper1, helper2, step3, pattern4
**Why bad:** Labels should have semantic meaning

## Before Handing Off a Skill

- Check that the skill says when to use it and gives the reader the guidance needed for that task.
- Check that new or changed rules have clear decision criteria and work across relevant cases.
- Include code, examples, diagrams, tables, and extra sections only when they help the reader make a decision or perform a step.
- Report what you verified and what you could not verify. Do not commit, publish, or push without the user's approval.

## Discovery Workflow

How future Claude finds your skill:

1. **Encounters problem** ("tests are flaky")
3. **Finds SKILL** (description matches)
4. **Scans overview** (is this relevant?)
5. **Reads the guidance** (uses an example or reference if the task needs one)

**Optimize for this flow** - put searchable terms early and often.
