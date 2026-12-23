# Writing GitHub comments

Use this reference for issue or pull request comments, review bodies, review line comments, and thread replies (including local drafts such as `requested-changes-comments.md`).

## Who owns what

- This reference sets how the text reads.
- The skill that produced the text sets what to draft and its format, for example `tracking-pr-reviews` (which findings to draft, severity labels, location links, checkboxes) or `pr-review-readiness` (draft replies). Use that format and apply these rules and the shared rules in `SKILL.md` inside it.

## Rules

1. **One job per comment.** A proposal, the answers to a review, and a status update are separate comments. A proposal holds the current plan only, with no answers to reviewers and no history of earlier versions.
2. **Update in place.** To update a posted text, fetch its current body from GitHub just before you edit (for example `gh api repos/OWNER/REPO/issues/comments/ID --jq .body`), and edit that text. When a local draft exists, start from the posted body anyway and carry over only the draft's new facts. Change only the claims and numbers that changed, and keep each explanation that is still true. The result reads as if it was written today: no "Updated on", "What changed", "since the review", "previously", or "now" that compares with an earlier version. What changed goes in a separate reply, when the user wants one.
3. **Polite mode (social language exception).** Shared rule 3 bans social language ("Thanks for the review", "Good point", "Agreed", "You are right"). Example: "Agreed: it was too low. The new estimate is about $150." becomes "The new estimate is about $150 per campaign." When the user explicitly asks for polite mode for a text, add the courtesy its readers expect, for example one opening line that thanks the reviewer. Keep every fact unchanged. It applies only to the text the user named.
4. **A request is a direct order.** A reviewer states what must change; the author decides how, or answers why not. A request written as a question or a wish reads as optional and invites debate, so state it as an order: say what is wrong, then what must change, with no softening words ("please", "could", "maybe", and similar). A nit is still an order; its severity label tells the author that they may skip it. Polite mode adds courtesy only when the user asks for it.
   - Ask a question only when the answer is a fact we lack and it decides our request. Contrast, same item: "Item 2.1 also asks to find people inside teams. Is that planned for later?" stays a question, because only the author knows the plan. "Could you add an index on `keyId`?" becomes "Add an index on `keyId`.", because we already know that it is needed.
5. **Keep only what a reader acts on.** For each sentence, ask whether a reader decides or does something differently because of it. If not, delete it. Answer a review point only when the answer changes the plan, or the reviewer must act or decide; a point that changes nothing gets no answer. When one sentence holds the answer and its reason, use one sentence. Evidence, research, rejected options, and history stay in local files.
6. **A decision shows what changes, why now, and how.** "We fix it before campaign 1" alone leaves the reader unable to approve it. Say what breaks, why it cannot wait, and the fix, or link the issue or PR that says so.
7. **The text stays true and stands alone.** Mark a temporary state as temporary ("today ..."), mark example numbers and configurable defaults, and link commits instead of bare SHAs.
