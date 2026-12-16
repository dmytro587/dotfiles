// Adds a short reminder of the reply rules next to every user prompt, the way Claude
// Code repeats one line of its output style each turn. The rules stay in AGENTS.md:
// in tests, the full rules next to the prompt did not change replies, and this short
// reminder there did. The same reminder in the system prompt had no effect.
//
// The text lives in ~/.agents/hooks/reply-reminder.md, which the Claude Code
// UserPromptSubmit hook also prints, so both agents get the same words. The file is
// read on every prompt, so an edit applies at the next message.

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent"
import { readFile } from "node:fs/promises"
import { homedir } from "node:os"
import { join } from "node:path"

const REMINDER_FILE = join(homedir(), ".agents", "hooks", "reply-reminder.md")

export default function (pi: ExtensionAPI) {
  pi.on("before_agent_start", async () => {
    const reminder = (await readFile(REMINDER_FILE, "utf8").catch(() => "")).trim()
    if (!reminder) return
    return { message: { customType: "reply-reminder", content: reminder, display: false } }
  })
}
