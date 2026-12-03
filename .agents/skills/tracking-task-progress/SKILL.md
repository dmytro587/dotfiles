---
name: tracking-task-progress
description: Use when the current worktree has a `./docs/task/` folder, at session start, and before you read or change `progress.md` or other files in `./docs/task/`.
---

# Tracking task progress in `./docs/task/`

`./docs/task/` is the development-time context of one task. It keeps the stable spec apart from the changing state, so that each fact has one home: status lives only in the State section of `progress.md`.

## Layout

```text
docs/task/
  progress.md    status banner, Next action, State, Known risks, Open questions and risks, Context files
  spec.md        Goal, acceptance criteria AC1..ACn, scope and non-goals, task map (no status), finish list
  decisions.md   D1..Dn: the decisions that govern more than one task
  tasks/         one file per task: design, plan, Done when, rollback
  runs/<task>/   README.md (what ran, the results) + raw/ (dumps, logs, scripts, kept as they are)
  side/          work outside the Goal, each file with its own short state
  backlog.md     later work, out of scope
```

- Formats: [templates/](templates/) (`progress.md`, `spec.md`, `decisions.md`) and one filled [example](example/progress.md). Copy the shape, not the content.
- A task folder made before this layout (no `spec.md`) keeps its layout. Move it to this layout only when the user asks; then give every old record a home and run the lint.
- Context files with more detail (research, design) go in a folder named for their phase (`research/`, `boundary-design/`) when the phase has 2 or more files. Link each from Context files with what it settles.

## Life cycle

- Never create `./docs/task/` on your own. Never reference it from code, READMEs, PR descriptions or other durable places.
- The user may stage `./docs/task/` to see in `git diff` what you add during the work. Do not stage, unstage, commit or push it, unless the user asks you to stage it. Never commit or push it: when the user asks to push it, refuse and say why (these are development notes, and pushing them is not allowed by default; the lint reports such commits).
- When the finish list in `spec.md` holds, offer two things: copy the decisions that must last into durable places (the PR description, a README such as `deploy/README.md`), and archive the folder with the `archiving-docs-to-topics` skill (the user starts it).

## Mechanical rules: run the lint

`lint-task-docs.sh` in this skill folder checks relative links and their anchors, labels without a meaning in brackets, `Status:` paragraphs in task files, and unpushed commits that touch `./docs/task/`. Run it after you edit the folder (`bash ~/.agents/skills/tracking-task-progress/lint-task-docs.sh`), and fix every finding before you end the turn. The Stop hook runs it too when the folder has `spec.md` and changed in the turn. When a finding is wrong, fix the script, not the text.

It also gives size warnings: a large `progress.md` that grew, or a long record. A size warning is a question, not a failure: which records are no longer current state (history of finished steps, evidence, side work, closed items)? The only fix is to move such text to the file that owns it and link it. Never shorten a conclusion, a reason, a risk or an open item, and never split a record, to make a warning go away. A huge task can have a large honest State; if nothing can move, keep it and say so in one line of your reply.

Labels: every label, at every mention, in chat and in files, has its meaning in brackets: "task 3 (Cilium switch)", "AC2 (unapproved pods are rejected)", "D7 (no trust list)". The meaning in brackets holds no other bare label.

## Entry point and handoffs

Task files describe state; they do not authorize work. Apply these rules to the task the user currently asks to execute, resume, or discuss, not to unrelated pending items.

- **Entry point.** At session start, read `progress.md` first; read `spec.md` for the Goal and the criteria. Read other files only when `progress.md` or `spec.md` links them and the current work needs them. If `./docs/task/` exists but `progress.md` does not, ask.
- **Orient at a handoff.** When the user asks for overall task status or resumes tracked execution, or when you stop execution with requested work unfinished, explain the goal, current step, verified result, remaining work, and next action. When the user asks what comes next or asks you to lead, add the [milestone brief](#milestone-brief). Name the blocker and next actor if they affect that action. Use the recorded state without inventing missing context. Before you report the next action, apply the Next action test to it. If it fails, report the item that blocks it and the corrected next action; do not repeat the recorded line. Distinguish an earlier check from current evidence. A direct follow-up such as "which file?" needs only its answer, not another task summary.
- **Check the reply against the Goal.** Hooks repeat the Goal of `spec.md` next to each user prompt. Before the final reply, compare the reply with it. If the reply goes deep into details the user did not ask about, say in one line how they move the Goal; if they do not move it, stop digging and say so. A direct answer to the user's own question needs no Goal line.
- **Continue execution, not every pending task.** During a request to execute or continue work, take the next step when its prerequisites are met and the user's authorization covers it. Recording one completed step is not a stopping condition while such work remains. A request only for an explanation, status, review findings, or a proposal does not authorize execution of pending steps; answer within that request, and obey an instruction to pause. Do not resume unrelated backlog or side items to avoid ending a turn.
- **Check the next milestone before you report one done.** A milestone is done when its "Done when" holds. Before you report that, read the plan of the next milestone and compare it with what the finished work changed: text on the branch or in the task files that is now wrong, a missing prerequisite, a decision the user must make, an open review finding. Fix what the current request covers. Report the rest in the milestone brief, each item with its evidence (a file and line, or a command output) and your recommendation: a fix you can make becomes a step of "On go", and a decision, a consent or a command the user runs goes under "Needs you". A gap you cannot show is not a gap. Contrast: a step inside a milestone (one command, one edit) needs only its own check.
- **Make waiting explicit.** If requested work cannot proceed until time passes, external input arrives, or a tool becomes available, state the dependency, the next check or action, and who must start it. Report an agent check as running or scheduled only when tool-reported state supports that claim. A waiting trial needs this handoff; a completed check does not require a watcher.
- **Explain a blocking choice before asking.** State the decision's connection to the goal, established evidence, unknowns, tradeoffs, and your recommendation. If evidence cannot support a preference, name the fact that would settle it. Ask only for information or choices that change the next action. Do not claim an untested improvement will solve the problem.
- **Finish the request.** When the requested work and its checks are complete, report the outcome and any limitations, then stop. When the finished work completes a milestone, end with the brief of the next milestone. Do not add a brief after a small task (one answer, one edit, one step inside a milestone).

## Milestone brief

The user decides from the brief whether to say "go" (AGENTS.md, reply mode 3), so the parts follow the order of the user's questions. They are questions to answer, not headings to fill: leave out a part with nothing to say, except "Needs you". A small unit can take 3 lines. Take each part from the task files, and do not invent what they do not record.

1. **The unit, and why it is next:** what it changes in the system, what it waits for (nothing, or what is done), and what waits for it. Source: Next action in `progress.md` and the task map of `spec.md`.
2. **Done when:** the result the user can observe, with the criteria it covers. Source: the task file.
3. **Scope, risk, cost and rollback.** Mark an estimate as an estimate and an untested rollback as untested. Source: the task file.
4. **On "go":** your steps in order, with a link to the full plan. Mark each stop point where you report and wait: a failed check, a step that needs another person, a command the user runs. For an open choice that has a safe default, "go" accepts your recommendation; name it at the step it affects. A gap that you can resolve yourself is a step here, not a question.
5. **Needs you:** each thing that "go" cannot give (a decision with no safe default, another person's consent, a command the user runs), with its evidence, your recommendation, and the step it blocks. Write "nothing" when nothing is needed. A recorded decision is not a gap; name it again only when new evidence changes it, and show that evidence.
6. **Work that can run at the same time**, the user's and yours.
7. **Last line:** the words the user says, and the first step you take after them. When an item of "Needs you" blocks that first step, ask it with the ask-user tool after the brief, with your recommendation preselected.

A finding outside the milestone stays out of the brief. If it changes what the user does next (for example, staged files that a commit would push), give it one line after the brief.

## `progress.md`: the current state

- **Status banner** (5 lines, for the human reader): current phase, last verified result, next action and who does it, what needs the user now, date of the update. Update it with every change of State or Next action.
- **Next action:** one step per line, each with its actor and its check ("2. Agent: patch the 6 Services. Check: each is `ClusterIP`."). Only steps that come next in the current scope.
- **State:** one short status line per phase; plan steps nested under their phase. Replace a status, do not append events: what ran and its results go to `runs/<task>/README.md` or the task file, and State links them. Do not write "ready" or "done" while a blocker applies. Keep the line of a finished step with its result.
- **Records** in every section: the conclusion first, then who decided and why, in 1 to 3 sentences; details go to the file that owns them, with a link. Before you add a record, change the record that already covers the topic. A record that will not matter next week does not belong.
- **Update** `progress.md` when the user confirms a decision, a step changes state, the next action changes, or you find a risk, blocker, dependency or plan gap. Read all of `progress.md` in the same turn, not only the line you change. Remove an item that is no longer true only after its outcome is in its home (State, `decisions.md`, the backlog, a task file). Do not record unconfirmed proposals; findings are not proposals.
- A finding that changes the outcome or the verification keeps the affected behavior, the trigger, the observed result, the evidence and its relation to the current change, in the task file it belongs to; `progress.md` gets the short status.
- **Next action test.** Next action names a step whose inputs are settled. Before you write it, and before you report it at a handoff, read every item that is not done or open (State, Open questions and risks) and ask: can its result change what the step produces (code, a plan, a configuration, a decision)?
  - Yes: the item comes first, or runs in parallel and the step waits for it. Name it in Next action with its actor, and write the effect into its record ("Production caller inventory: not done; can change the task 4 (API NetworkPolicy) allow-list").
  - No: it does not block, even when it is open and needed later. Judge the effect of the result, not the deadline in the record.
  - Before Next action moves to a new phase, read all of `progress.md` again and apply the test to the first step of the new phase. When the phase ends with a design or plan file, offer a fresh-reader review with `reviewing-task-specs`.
- **Open questions and risks and Known risks:** where a risk or an open item lives, how to group them, and review records: load [reference.md](reference.md) before you edit these sections.

## `spec.md`, `decisions.md`, `tasks/`

- `spec.md` changes only when the user changes the Goal, a criterion or the scope. It holds no status. Each acceptance criterion has an ID (AC1, AC2, ...). Each task's "Done when" and each test name the criteria they cover ("covers AC2 (unapproved pods are rejected)"). When the Goal can be read wider than the task, state the limit in the scope section, or ask.
- `decisions.md` holds confirmed decisions that govern more than one task, each with an ID (D1, D2, ...), the decision, who and when, and the reason. Other records cite the ID ("per D7 (no trust list)") instead of repeating the reason. One decision per record. When a decision changes, add the new record and shorten the old one to one line: "D6 (whole pod pool): Replaced by D7 (no trust list) on 30 November 2026: <reason>". That line stops the decision from being opened again. Never reuse an ID. Before you add or move a decision, load [reference.md](reference.md) for where it lives.
- A task file holds the task's goal, design, plan, "Done when" and rollback, and the decisions that belong to that task only. It has no status paragraph. A file that holds proposals says so in its first lines and marks each part that is not confirmed.
- When a change alters which part calls or reaches which other part, or the order of steps in a flow, draw it as a before/after text diagram, so that the next reader and the PR see the new shape without reading the diff. The task file holds the planned diagram. `runs/<task>/README.md` links it and adds the observed result next to each path that a check covered; mark a path that no check covered as inferred. For example, routing requests through a new proxy gets a diagram; changing that proxy's timeout does not.

## Scope gate: `side/` and `backlog.md`

Work that does not serve the Goal in `spec.md` stays out of the main State and Decisions by default:

- Done now at the user's request: `side/<topic>.md`, with its own state line at the top, its decisions and its results.
- For later: `backlog.md`.
- It enters `progress.md` State only when it blocks a task or the PR, as one line that links the side file. For example, a fix on the branch that is outside the issue blocks a clean PR; a repair of an unrelated service does not.
