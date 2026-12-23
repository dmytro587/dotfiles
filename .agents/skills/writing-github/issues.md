# Writing GitHub issues

Use this reference when drafting, updating, or rewriting a GitHub issue body.

## Output location

- Save the draft to `./docs/task/github/<topic>-issue-draft.md` (for example `./docs/task/github/redis-memory-issue-draft.md`).
- If `./docs/task/` does not exist yet, create `./docs/task/github/` for the draft alone. Do not create `progress.md`, `spec.md`, or other task-tracking files just to hold an issue draft.
- If `./docs/task/progress.md` exists, add or keep one link to the draft under Context files.
- Writing the draft does not authorize posting or editing on GitHub. Publish only after explicit approval to post, unless the user explicitly asks to post right away.

## Audience and boundaries

- **Switch out of chat voice.** An issue is a standalone document for the target repository, not a proposal to the user. Remove proposal-to-user wording ("recommended", "choose one, or reject both", "not proposed") unless the user asks to state a recommendation.
- **Keep only what the target repository can act on.** Drop caller-side limits, thresholds, or deployment facts that do not change what the target repository builds or chooses. For example, an issue in an IdP repository states how many bytes the IdP stores per person and why; it does not state a caller service's Redis `maxmemory` setting or what happens when that caller's Redis fills up.
- **Do not assume who owns or decides the repository.** Mention an external decision owner only when the user says so.

## Structure

Use only the parts this issue needs. Keep clear boundaries between problem, evidence, options, and any open decision:

1. **Summary** (1 to 2 sentences): what happens today and why it matters.
2. **Problem:** the mechanism and the code or config links that show it (pinned to a commit or tag).
3. **Size or evidence:** a short table of measured numbers, with inputs or reproduction details in a collapsed `<details>` block.
4. **Options** (when more than one approach is open):
   - Start with one side-by-side view showing what differs across current state and each option.
   - Show each option as a compact code sketch or `diff`, not a long paragraph.
   - Add a comparison table of real tradeoffs (size, complexity, internal API risk, tests), with calculations in a collapsed `<details>` block.
5. **Decision needed** (only when options remain open): one clear line stating what needs to be chosen.

## Visuals

**REQUIRED SUB-SKILL:** use `show-me` when a mechanism, check order, timeline, or side-by-side comparison is easier to scan visually than prose. Keep one claim per visual, and include only the steps and labels the reader needs.

## External standards and references

When justifying a requirement or option with a standard, RFC, library default, or another product's behavior:

- Verify the claim against the primary source text and link that exact source.
- Remove any claim you did not check.

## Updating an existing issue

Fetch the current body from GitHub before editing (`gh issue view <number> -R OWNER/REPO --json body --jq .body`). Carry over only the new or corrected facts, keep unaffected sections intact, and reread the whole text before asking for approval to edit.
