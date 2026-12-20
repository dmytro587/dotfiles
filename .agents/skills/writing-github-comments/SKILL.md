---
name: writing-github-comments
description: Use when drafting, updating, or reviewing text that goes to GitHub as an issue or pull request comment, a review body or review comment, a reply in a thread, or the body of a new issue, including local drafts of such text, such as `requested-changes-comments.md` or an issue comment draft in `./docs/task/`. Not for pull request descriptions (pr-description-maker), code comments (code-comments-writer), or review reports kept as local files (writing-review-findings).
---

# Writing GitHub comments

People read a GitHub comment without our context, and then approve, decide, or fix something. Every sentence must help them do that.

## Who owns what

- This skill sets how the text reads.
- The skill that produced the text sets what to draft and its format, for example `tracking-pr-reviews` (which findings to draft, severity labels, location links, checkboxes) or `pr-review-readiness` (draft replies). Use that format and apply these rules inside it.
- Posting or editing on GitHub needs the user's request or approval in the conversation, as AGENTS.md says. This skill grants no write.

## Rules

1. **One job per comment.** A proposal, the answers to a review, and a status update are separate comments. A proposal holds the current plan only, with no answers to reviewers and no history of earlier versions.
2. **Update in place.** To update a posted text, fetch its current body from GitHub just before you edit (for example `gh api repos/OWNER/REPO/issues/comments/ID --jq .body`), and edit that text. When a local draft exists, start from the posted body anyway and carry over only the draft's new facts. Change only the claims and numbers that changed, and keep each explanation that is still true. The result reads as if it was written today: no "Updated on", "What changed", "since the review", "previously", or "now" that compares with an earlier version. What changed goes in a separate reply, when the user wants one.
3. **No social language by default.** No thanks, praise, agreement, apology, or self-criticism ("Thanks for the review", "Good point", "Agreed", "You are right", "This part was written badly"). State the fact, the decision, or the answer. Example: "Agreed: it was too low. The new estimate is about $150." becomes "The new estimate is about $150 per campaign."
   - **Polite mode:** when the user asks for polite mode for a text, add the courtesy its readers expect, for example one opening line that thanks the reviewer. Keep every fact unchanged. It applies only to the text the user named.
4. **A request is a direct order.** A reviewer states what must change; the author decides how, or answers why not. A request written as a question or a wish reads as optional and invites debate, so state it as an order: say what is wrong, then what must change, with no softening words ("please", "could", "maybe", and similar). A nit is still an order; its severity label tells the author that they may skip it. Polite mode (rule 3) adds courtesy only when the user asks for it.
   - Ask a question only when the answer is a fact we lack and it decides our request. Contrast, same item: "Item 2.1 also asks to find people inside teams. Is that planned for later?" stays a question, because only the author knows the plan. "Could you add an index on `keyId`?" becomes "Add an index on `keyId`.", because we already know that it is needed.
5. **Keep only what a reader acts on.** For each sentence, ask whether a reader decides or does something differently because of it. If not, delete it. Answer a review point only when the answer changes the plan, or the reviewer must act or decide; a point that changes nothing gets no answer. When one sentence holds the answer and its reason, use one sentence. Evidence, research, rejected options, and history stay in local files.
6. **A number shows where it comes from.** Give a calculated number with its inputs next to it, and mark each input that is an estimate ("0.8 to 1.2 KB per token, an estimate, not measured"). Give a measured number with what and where it was measured ("measured on staging"). A reader can then dispute an input.
7. **A decision shows what changes, why now, and how.** "We fix it before campaign 1" alone leaves the reader unable to approve it. Say what breaks, why it cannot wait, and the fix, or link the issue or PR that says so.
8. **The text stays true and stands alone.** Mark a temporary state as temporary ("today ..."), mark example numbers and configurable defaults, and link commits instead of bare SHAs. Leave out local bookkeeping: decision IDs, finding numbers, "confirmed by the user", links to `./docs`, and names that only exist in our notes.
9. **Check the whole text after each edit.** Reread all of it against rules 1 to 8, not only the part you changed. After an approved post or edit, read the result back from GitHub.

