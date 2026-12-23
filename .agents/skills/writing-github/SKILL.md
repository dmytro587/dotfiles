---
name: writing-github
description: Use when drafting, updating, or reviewing text that goes to GitHub: a pull request description, a new or updated issue body, an issue or pull request comment, a review body or line comment, or a thread reply, including local drafts in ./docs/task/. Not for code comments (code-comments-writer) or local review reports (writing-review-findings).
---

# Writing GitHub text

People read GitHub text without our chat context, task notes, or local docs, and then approve, decide, review, or fix something. Every sentence must help them do that.

## Load the matching reference

- **Issue or PR comment, review body, review line comment, or thread reply** (including `requested-changes-comments.md`): **REQUIRED:** load [comments.md](comments.md).
- **New or updated GitHub issue body** (including local drafts in `./docs/task/github/`): **REQUIRED:** load [issues.md](issues.md).
- **Pull request description** (including `./docs/task/PR_DESCRIPTION.md`): **REQUIRED:** load [pr-descriptions.md](pr-descriptions.md).

## Shared rules

Apply these rules to every GitHub text, together with the loaded reference.

1. **Draft locally first; no unapproved GitHub write.** Posting or editing on GitHub needs the user's explicit request or approval to post in this conversation. When asked to create or draft an issue, write the draft locally and wait for approval to post, unless the user explicitly asks to post right away.
2. **Stand alone without our context.** Leave out local bookkeeping: decision IDs, finding numbers, "confirmed by the user", links to `./docs/`, and names that exist only in our notes.
3. **No social language by default.** No thanks, praise, agreement, apology, or self-criticism. State the fact, the decision, or the answer directly.
4. **A number shows where it comes from.** Mark a measured number with what and where it was measured. Give a calculated number with its inputs next to it, and mark each input that is an estimate or assumption.
5. **Do not guess who owns the repository.** Do not frame options around an external repo owner or write proposal-to-user wording ("recommended", "choose one, or reject both") by default. Mention another decision owner only when the user says so.
6. **Check the whole text after each edit.** Reread all of it against these rules and the loaded reference, not only the part you changed. After an approved post or edit, read the result back from GitHub.
