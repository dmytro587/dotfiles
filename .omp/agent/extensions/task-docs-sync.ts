// Asks the agent, once per user prompt, to bring the task files in ./docs/task/ in line
// with the current state when one of them changed during the run. On each user prompt
// it also adds the Goal section of docs/task/spec.md (or progress.md) next to the prompt.
//
// The check, the goal and the request text live in ~/.agents/hooks/task-docs-sync.sh,
// which the Claude Code hooks also call, so both agents get the same text.

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent"
import { homedir } from "node:os"
import { join } from "node:path"

const SCRIPT = join(homedir(), ".agents", "hooks", "task-docs-sync.sh")
const SCRIPT_TIMEOUT_MS = 5_000

export default function (pi: ExtensionAPI) {
  // One marker per OMP process, so parallel sessions do not share it.
  const session = `omp-${process.pid}-${Date.now()}`
  let requested = false
  let requestRunPending = false
  // Set once the request went into the run as passive context, so the run ends with
  // the agent's own answer and no follow-up turn is needed.
  let remindedInRun = false

  pi.on("before_agent_start", async (_event, ctx) => {
    // The run that the request starts must not set a new mark, or the request would
    // repeat after every reconciliation. Pi sends before_agent_start for that run and
    // OMP does not, so the flag is also cleared when that run ends.
    if (requestRunPending) return
    requested = false
    remindedInRun = false
    await pi.exec("bash", [SCRIPT, "start", session, ctx.cwd], { timeout: SCRIPT_TIMEOUT_MS })
    const result = await pi.exec("bash", [SCRIPT, "goal", ctx.cwd], { timeout: SCRIPT_TIMEOUT_MS })
    const goal = result.stdout.trim()
    if (result.code !== 0 || !goal) return
    return { message: { customType: "task-goal", content: goal, display: false } }
  })

  // After any tool call, if task files changed since the prompt, hand the request to
  // the model before its next step: it syncs the files before the final answer.
  pi.on("tool_result", async (_event, ctx) => {
    if (remindedInRun || ctx.agent.kind === "sub") return
    const result = await pi.exec("bash", [SCRIPT, "check", session, ctx.cwd], {
      timeout: SCRIPT_TIMEOUT_MS,
    })
    const request = result.stdout.trim()
    if (result.code !== 0 || !request) return
    remindedInRun = true
    return { additionalContext: request }
  })

  pi.on("agent_end", async (event, ctx) => {
    // OMP marks agent_end events that are not the end of the run with willContinue.
    if ("willContinue" in event && event.willContinue === true) return
    // The request already reached the model inside the run.
    if (remindedInRun) return
    if (requested) {
      requestRunPending = false
      return
    }
    const result = await pi.exec("bash", [SCRIPT, "check", session, ctx.cwd], {
      timeout: SCRIPT_TIMEOUT_MS,
    })
    const request = result.stdout.trim()
    if (result.code !== 0 || !request) return
    requested = true
    requestRunPending = true
    pi.sendMessage(
      { customType: "task-docs-sync", content: request, display: false },
      { triggerTurn: true, deliverAs: "followUp" }
    )
  })
}
