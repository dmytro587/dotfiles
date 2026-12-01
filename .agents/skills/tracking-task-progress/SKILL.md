---
name: tracking-task-progress
description: Use when the current worktree has a `./docs/task/` folder, at session start, and before you read or change `progress.md` or other files in `./docs/task/`.
---

# Tracking task progress in `./docs/task/`

`./docs/task/` is development-time context only. Never create it, never stage or commit it, and never reference it from durable places.

## Entry point

- `./docs/task/progress.md` is the entrypoint. At session start, read it first. Read other files in `./docs/task/` only when `progress.md` links them and the current work needs them. If `./docs/task/` exists but `progress.md` does not, ask;

## Task handoffs and continuation

Task files describe state; they do not authorize work. Apply these rules to the task the user currently asks to execute, resume, or discuss, not to unrelated pending items.

- **Orient at a handoff.** When the user asks for overall task status or resumes tracked execution, or when you stop execution with requested work unfinished, explain the goal, current step, verified result, remaining work, and next action in a compact reply. Name the blocker and next actor if they affect that action. Use the recorded state without inventing missing context; follow Entry point if `progress.md` is missing. Before you report the next action, apply the Next action test (in "Open questions and phase changes") to the recorded Next action. If it fails, report the item that blocks it and the corrected next action; do not repeat the recorded line. Distinguish an earlier check from current evidence. A returning reader needs this frame; a direct follow-up such as "which file?" needs only its answer, not another task summary.
- **Check the reply against the Goal.** Hooks repeat the Goal of `progress.md` next to each user prompt. Before the final reply, compare the reply with it. If the reply goes deep into details the user did not ask about, say in one line how they move the Goal; if they do not move it, stop digging and say so. A direct answer to the user's own question needs no Goal line.
- **Continue execution, not every pending task.** During a request to execute or continue work, take the next step when its prerequisites are met and the user's authorization covers it. Recording one completed step is not a stopping condition while such work remains. A request only for an explanation, status, review findings, or a proposal does not authorize execution of pending steps. Answer within that request instead, and obey an instruction to pause. Do not resume unrelated backlog items to avoid ending a turn.
- **Make waiting explicit.** If requested work cannot proceed until time passes, external input arrives, or a tool becomes available, state the dependency, the next check or action, and who must initiate it. Distinguish a system collecting telemetry from an agent reviewing it. Report an agent check as running or scheduled only when tool-reported state supports that claim. If no job was started, say no agent check is scheduled; if a started job's state is unknown, say so. If scheduling is unavailable, state that limit. A waiting trial needs this handoff; a completed check does not require creating a watcher.
- **Explain a blocking choice before asking.** State the decision's connection to the goal, established evidence, unknowns, material tradeoffs, and your recommendation. If evidence cannot support a preference, explain what fact would settle it. Reuse established evidence; investigate missing facts only within the current request's scope and permissions. Ask only for information or choices that change the next action. Do not claim an untested improvement will solve the problem or make it a required step without evidence or user approval. A real tradeoff needs this reasoning; a missing required value with no meaningful alternatives does not need invented options.
- **Finish the request.** When the requested work and its checks are complete, report the outcome and any applicable limitations, then stop. Do not invent follow-up work or force the handoff frame onto a completed small task.

## `progress.md`

- Keep `progress.md` short, with these sections: Goal, Next action, State, Decisions, Known risks, Open questions and risks, Context files. Known risks and Open questions and risks can be empty:
  - It shows the current state of the work. It is not a log. Replace stale content, and do not append events;
  - Each record must be clear when read alone. The reader can see what it belongs to, what its status is, and why it matters;
  - A record that points to a plan step in another file names the step in full and links the section that holds it, so the reader can go there without a search (for example 'Waits for: rollout step 4, "Logins for each role" ([design.md](design.md#rollout-steps))', not "rollout step 4"). A step that is a line in State needs the name only. When the heading of that section changes, update the links in the same edit;
  - A label (a number or a code) never stands alone: write what it stands for next to it, in every part of the file, also in diagrams and tables (for example "waits for task 3 (the Cilium switch)", not "waits for task 3");
  - A record is the conclusion and its reason, in 1 to 3 sentences. When a record needs more (how the mechanism works, the evidence, a method), move that detail to the context file for its topic and link it. Do not create a file for one paragraph: a small task with no context files keeps the longer record;
  - Put what the reader needs first: the conclusion or outcome, then who decided it, then the reason and the evidence. For example, an accepted risk starts with what we accept ("a removed teammate keeps access for up to 8 hours"), not with how the mechanism works. A record whose first words already are the conclusion (for example "Direction: option 3") needs no change;
  - Name who decided only when the section does not show it. Decisions holds only what I confirmed, so a record there does not say "confirmed by the user". A decision that came from another person or team names them (for example "the platform team requires IMDSv2");
  - When the Goal can be read wider than the task (for example the Goal names "the clusters", but the work stops at testing-dev), state the limit as a scope decision. If I did not confirm the limit, add a Question. A Goal that matches the task needs no such record;
  - Before you add a record, look for a record that already covers the topic, and change that record;
  - If a record will not matter next week, do not add it;
- Next action lists the steps that come next in the current scope, each with its actor; status goes in State. Like every part that shows the current state (for example open questions and risks, Dependencies, blocker lists, dependency diagrams), it holds only what is still true: remove an item that is no longer true, after its outcome is in its home (State, Decisions, the backlog, or the prerequisite of the task that waited). The kind of item does not decide: "file the GitHub issue" stays when I want it now, and leaves when I put it in the backlog;
- `progress.md` and chat must not contradict each other;
- Update `progress.md` when I confirm a decision, when the state of a step changes, when the next action changes, or when you find a risk, blocker, dependency or plan gap. Do not record unconfirmed proposals. Findings are not proposals: record them;
  - When the state of a step changes, read all of `progress.md` in the same turn, not only the line you change. A one-line edit leaves the other records that the same change affects out of date;
  - Remove an open item that the step answered, after you write its outcome in its home (for example "Question: does the importer accept empty files?" after the import step passed with empty files). Keep an item that still applies after the step (for example "Risk: a rollback needs a manual image copy" after a rollout step);
  - Update every other file in `./docs/task/` that tracks the same step, for example a checklist in `PR_DESCRIPTION.md`: tick its box, do not delete the item;
  - Keep the State line of the finished step with its result. These updates change statuses; they do not delete the record of finished work;
- When a finding changes the task outcome or verification, preserve the affected behavior, triggering condition, observed result, supporting evidence, and relation to the current change. The next reader must understand what remains unresolved, not just see a label such as "legacy issue". If the cause, relation, or whether the change addresses it is unknown, say so;
  - Keep the short status in `progress.md` and the supporting detail in an existing relevant linked context file. Create a separate file only when the Context files rules call for one;
  - For example, explain how a new retry path exposes old queue records when that blocks rollout. A completed wording correction with no finding needs no findings section or new context file;
- State shows where each activity is now:
  - A phase is one separate activity, planned or not (for example "Design", "Implementation", "Sandbox validation", "PR");
  - Each phase has one short status line (for example "Design: confirmed"). Do not write "ready" or "done" while a blocker applies;
  - Plan steps and the parts of a phase are nested under that phase, one short line each. Do not put them at the phase level;
  - A step line has the step name, its status and its check result (for example "Step 2, Go origin AAD: done, `go test ./...` passes"). Do not write test counts or intermediate results;
  - A review or a fix that changes finished work updates the line of the step it changed. Do not add a new line next to that step;
  - Off-plan work with its own goal gets its own phase, not a line under another phase;
  - When a phase has several conditions, list each one with its status (for example "Images: published", "Deploy: not confirmed", "Portal check: open");

## Decisions

- Each confirmed decision has one home:
  - By default, a decision goes in the context file for its stage (for example `design.md`, or `design/design.md` when the design phase has 2 or more files), in the section it belongs to. This includes decisions made during implementation or review;
  - A decision goes in `progress.md` Decisions, at any level, only if it meets one of these tests:
    - It limits what we claim to users;
    - It accepts a risk. The record goes in Known risks, not in Decisions;
    - It limits the scope of the whole task (for example "change code only in this repo"). A single parameter or feature that we did not build is not a scope limit;
    - It governs the work of several phases, and no single phase owns it (for example "direction: option 3", which research, design and rollout all follow). A decision about the content of one phase (for example the identity model of a design) goes in the file of that phase, also when later phases build on it;
    - Undoing it would cause harm, and the code does not show that it was deliberate;
  - Before you add a decision to `progress.md`, name the test it meets. If no test clearly fits, use the context file;
  - These tests are guidance. If I ask to keep a decision in `progress.md`, it stays there;
  - When the context file for the stage does not exist yet (for example a design decision that I confirm during research), put the decision in `progress.md`. When that file is written, move to it the decisions that meet no test, and update the references to them in the other files;
  - A context file can hold proposals that I did not confirm yet (for example a design draft), which `progress.md` cannot. Its first lines then say so, and the file shows which parts are confirmed: a "Confirmed decisions" section, and "Proposed" in the heading of each part that is not confirmed. When I confirm a part, remove its mark in the same turn. A file with no proposals (for example research facts) needs no status line;
  - One decision per record: if one part can change while the other stays true, split the record. A reason or a detail of the same choice stays in the record;
  - When a decision changes, replace the record. Do not add a second record;
  - When the list is long, group the records as a nested list, from high level to low level: a top-level item names the group (for example "- Infrastructure:"), and the group's records are nested under it. Do not use Markdown headings (`###`) for groups, because headings split one section of `progress.md` into many small sections. A short list (for example 4 records) stays flat; a list of 10 records from several areas gets groups;
  - A temporary decision holds only until a step or an event in this task, for example "only the user's account runs until the deploy check passes". Put it in a "Temporary:" group at the top of Decisions, and end the record with "Until: <step or event>". If you cannot name that step or event, ask; do not write "for now" without one:
    - When its step or event happens, remove the record. Write the result in that step's State line, or, if the decision stays true, move it to its normal group without "Until";
    - A settled decision has no "for now" and no "Until". If nothing in this task will reopen a decision (for example "no bought domain" when the task never needs a public name), it is settled; write it without "for now";
    - A task with no temporary decisions has no "Temporary:" group;
  - Values that change with each build or run (versions in use, digests, generated hashes) are facts, not decisions. Put them in a context file;

## Known risks

Where a risk lives:

| State of the risk | Home |
| --- | --- |
| No confirmed mitigation, not accepted | Open questions and risks |
| Confirmed mitigation that still has open checks | Open questions and risks, with the checks nested |
| Confirmed mitigation removes the risk | A decision in its plan step or stage file; the risk is deleted |
| Confirmed mitigation lowers the risk or gives a recovery path | Known risks, Mitigated |
| Accepted by me | Known risks, Accepted by the user |

- Known risks holds the risks that need no action now, so that Open questions and risks shows only what needs action. Group the records by type as a nested list, so the reader sees the type before the records: a top-level item names the group ("- Mitigated:" or "- Accepted by the user:"), and the group's records are nested under it. Leave out a group that has no records:
  - Mitigated: "<risk>. Mitigation: <phase or step>" for a risk that can still happen after a mitigation I confirmed: the mitigation lowers its chance or its effect, or gives a recovery path (for example "a broken Tailscale blocks SSH; recovery: reopen port 22 in the security list"). Keep it while it can still happen;
  - Accepted by the user: "<what we accept, with its limit>. <why it happens, and the evidence>" for a risk that I accepted. The group name shows who accepted it, so the record does not repeat it. This record is the decision; do not copy it to Decisions;
- When a confirmed mitigation removes the risk (for example "secrets limited to `main`" makes "every branch can read the secrets" impossible), it is not a known risk. Write the mitigation as a decision in its home, for example a line nested under its plan step in State, or the context file for its stage, ending with "Why: prevents <risk>". Then remove the risk. If part of the risk stays after the mitigation, record that part as Mitigated or Accepted by the user;
- A fix that you suggested but I did not confirm does not move a risk here. That risk stays in Open questions and risks, also when its text already names the fix;
- A risk with a confirmed mitigation stays in Open questions and risks while that mitigation has open checks that can change it (for example, a fix that depends on a test of which commands still work). Nest those checks under the risk, so that one topic has one record. When no open check is left (for example, "the testing-dev rollout goes first" has no check that can change it), move the risk to Mitigated or into its plan step, by the rules above;

## Open questions and phase changes

- Open questions and risks holds only items that need action or my decision, each with a label (Blocker, Risk, Question). An item stays only while its result is unknown or it needs me: a question with no answer, a risk with no confirmed mitigation that I did not accept, or a confirmed mitigation with a check that can still change it (see Known risks):
  - An item that is still true but only waits for a planned step to carry out a confirmed fix is not open. Write the risk into that step ("Why: prevents <risk>") and remove the item. A dependency between planned steps goes in State or the dependency diagram, not here. For example, "the node ports go around the policy; task 5 removes them" leaves; "nginx trusts node addresses; the task 6 fix is proven only in source code, and a live test can change it" stays, with the test nested as its check;
  - When an item is resolved, remove it: record the outcome as one decision in its home, and put its details in the related context file;
  - When I confirm a mitigation step or accept a risk, move the risk as the Known risks table says;
  - Out-of-scope items for later go in `backlog.md`, linked from Context files;
  - An open item has one home, `progress.md`. A context file can mark a fact "Not verified" next to its evidence, but it keeps no list of open questions of its own (for example an "Open questions" section at the end of `design.md` that repeats `progress.md`). Review records are the exception: review findings and review feedback keep their status in their own file (`review/findings.md` by `tracking-pr-reviews`, `review-feedback.md` by `pr-review-readiness`, `<spec-name>-review.md` by `reviewing-task-specs`). `progress.md` gets their counts in the State line of that phase, and an open item only for one that blocks Next action or needs my decision;
  - The reader must see which items block Next action. When some items need me now and others wait for a planned step, group them as a nested list, as in Known risks: "- Needs the user now:" for items that need my decision or my action, and "- Waits for a planned step:" for checks whose result is not known yet and that a later step will answer, each ending with "Waits for: <phase or step>". An item that no planned step answers goes in the first group. An item that fails the Next action test for the current Next action also goes in the first group, even when a later step would answer it. A list with one kind of item stays flat;
  - The words of an open item must not read as finished. For a check that a later step will answer, write "Waits for: rollout step 4", not "Answered by: rollout step 4";
- When I ask to close the open items, work on every item in Open questions and risks, Risks included, not only the Questions. A Risk needs my decision: present the options and their effects, and ask;
- **Next action test.** Next action names a step whose inputs are settled, because work done before a result that can change it may have to be redone. Before you write Next action, and before you report it at a handoff, read every item that is not done or open, in State and in Open questions and risks, and ask: can its result change what the Next action step produces (code, a plan, a configuration, a decision)?
  - Yes: the item comes first, or it runs in parallel and the step waits for it before it makes the affected output. Name the item in Next action, with who does it. If the item needs my decision, ask me before the step starts. For example, a production caller inventory that can add allow rules blocks writing the policy code, also when its record says "needed before the production rollout";
  - No: the item does not block, even when it is open and needed later. For example, a check of production firewall rules that changes no code of the step, or a production rollout risk during design. Leave it where it is;
  - Judge the effect of the result, not the deadline in the record. "Needed before the production rollout" says when the item must be done, not which work its result can change;
  - Write the effect into the record of a blocking item, so the next reader does not have to work it out again (for example "Production caller inventory: not done; can change the task 4 allow-list");
  - With no open or not-done items, the test changes nothing;
- Before Next action moves to a new phase (research, design, implementation, or a rollout to the next environment), read all of `progress.md` again, apply the Next action test to the first step of the new phase, and write what blocks the new phase in Open questions and risks:
  - When the phase ends with a design or plan file, offer a fresh-reader review with `reviewing-task-specs`. If the user already requested that review, start it without asking twice; otherwise wait for approval. Skip the offer after an explicit “draft only” request or when there is no spec;

## Context files

- Put long details (investigations, comparisons, research) in separate files in `./docs/task/`, one topic per file. Link each file from Context files with one line that says what the file settles;
- Write designs and plans in decision order, not conversation order: outcome → constraints → chosen approach and why → work and dependencies → acceptance checks. Use only the parts the reader needs. This is not a template for research notes or `progress.md`;
- Group context files by phase, so that a large task does not become one long flat list:
  - When a phase has 2 or more context files, put them in a folder named for that phase, in kebab-case (for example "Sandbox validation" gets `sandbox-validation/`). For example, 3 research files go in `research/`;
  - A phase with 1 file keeps it at the root of `./docs/task/`. A small task with 2 files from different phases stays flat;
  - `progress.md`, `backlog.md` and `PR_DESCRIPTION.md` always stay at the root, because they belong to the whole task, not to one phase;
  - When a phase gets its second file, move both files into the folder. When you move a file, update all links to it, in `progress.md` and in the other context files;
