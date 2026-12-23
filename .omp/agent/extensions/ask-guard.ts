// Blocks `ask` tool calls when OMP hid the assistant's pre-tool text as a
// `narration: true` thinking block, leaving the user with a bare form and no
// visible explanation. Self-contained `ask` calls without a narration block
// pass through unchanged.

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent"

type ContentPart = {
  type?: string
  text?: string
  narration?: boolean
}

export function inspectAssistantParts(parts: readonly ContentPart[]) {
  let hasVisibleText = false
  let hasNarration = false
  for (const part of parts) {
    if (part.type === "text" && typeof part.text === "string" && part.text.trim().length > 0) {
      hasVisibleText = true
    }
    if (part.type === "thinking" && part.narration === true) {
      hasNarration = true
    }
  }
  return { hasVisibleText, hasNarration }
}

export default function (pi: ExtensionAPI) {
  let hasVisibleText = false
  let hasNarration = false

  pi.on("before_agent_start", async () => {
    hasVisibleText = false
    hasNarration = false
  })

  pi.on("message_end", async event => {
    const message = event.message
    if (message.role !== "assistant") return
    const state = inspectAssistantParts(message.content as readonly ContentPart[])
    hasVisibleText = state.hasVisibleText
    hasNarration = state.hasNarration
  })

  pi.on("tool_call", async event => {
    if (event.toolName !== "ask") return
    if (!hasNarration || hasVisibleText) return
    return {
      block: true,
      reason:
        "The user cannot see your narration block. Write your explanation as visible text first, then call ask (or end in plain text if no decision is needed yet).",
    }
  })
}
