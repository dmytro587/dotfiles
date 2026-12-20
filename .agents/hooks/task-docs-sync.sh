#!/bin/bash
#
# Asks the agent, once per user prompt, to bring the task files in ./docs/task/ in line
# with the current state when one of them changed during the turn.
#
# Agents edit these files one line at a time when a step changes, and then miss the
# other records that the same change resolves (open questions, checklist boxes in
# other files). The check runs at the end of the turn, so it sees every edit method,
# including shell edits.
#
# It also tells the agent at session start that the worktree has ./docs/task/, so the
# load of the tracking-task-progress skill does not depend on the agent's memory.
#
# On each user prompt it repeats the Goal section of spec.md (progress.md in task folders
# made before spec.md existed). In a long session the agent loses the goal under the
# details; the copy next to the latest message keeps it in view.
#
# When docs/task changed and the folder has spec.md, the end-of-turn request also lists
# the findings of lint-task-docs.sh from the tracking-task-progress skill. Older folders
# are not linted here, because the findings would push the agent into a restructure
# that the user did not ask for. Size warnings come under their own header that asks
# for no fix: a hard size limit made agents shorten text to fit the number. The mark
# holds the word count of progress.md at the prompt, so that the size warning needs
# growth in the turn, not only a large file.
#
# Shared by Claude Code (hooks in ~/.claude/settings.json) and OMP
# (~/.omp/agent/extensions/task-docs-sync.ts).
#
# Usage:
#   task-docs-sync.sh start <session> [<dir>]  mark the start of a user prompt
#   task-docs-sync.sh check <session> <dir>    print the request when docs/task changed since the mark
#   task-docs-sync.sh notice <dir>             print the session-start notice when docs/task exists
#   task-docs-sync.sh goal <dir>               print the Goal section of docs/task/spec.md (or progress.md) with its header
#   task-docs-sync.sh claude-prompt            Claude Code UserPromptSubmit hook, hook JSON on stdin
#   task-docs-sync.sh claude-stop              Claude Code Stop hook, hook JSON on stdin
#   task-docs-sync.sh claude-session-start     Claude Code SessionStart hook, hook JSON on stdin

set -uo pipefail

readonly MARKER_DIR="${TMPDIR:-/tmp}/task-docs-sync"

# The request points to the skill, which holds the full rules. It repeats only the
# rules that agents break most: what to update, and what must stay.
read -r -d '' REQUEST <<'EOF'
Files in docs/task/ changed in this turn. Before you end the turn, follow the `tracking-task-progress` skill (load it if it is not loaded): read all of progress.md and each other file in docs/task/ that tracks the same work (for example a checklist in PR_DESCRIPTION.md), and make them match the current state.
- Update: the status banner, Next action, a status that is no longer true, and the checklist box of finished work (tick it). Status lives only in the State section of progress.md. If a file moved, update the links to it.
- Replace a record that changed. Do not add a second record next to it.
- Parts that show the current state (for example Next action, open questions and risks, Dependencies, blocker lists, dependency diagrams) hold only what is still true. Remove an item that is no longer true, after its outcome is in its home (a State line, a decision, the backlog, or a context file). A risk that still applies stays.
- Records stay: State lines of finished steps and their results, checklist items, decisions that still hold, and context file content. Change their status; do not delete them.
- In PR_DESCRIPTION.md, this sync ticks checklist boxes. Make any other change to it with the `pr-description-maker` skill, which checks the whole text after each edit.
- If a step became done in this turn, check the next milestone as the skill says ("Check the next milestone before you report one done"). If your reply did not brief it, give the brief now.
- If you are not sure that an item is resolved, keep it and say so to the user.
EOF
readonly REQUEST

readonly CLOSING='If everything already matches, end the turn with no edit.'

# Added only for a PR review workspace, so other tasks do not get it.
read -r -d '' REVIEW_REQUEST <<'EOF'
This is a PR review (docs/task/review/, see the `tracking-pr-reviews` skill). When a finding or a decision changed, also bring these in line in the same turn:
- requested-changes-comments.md (or requested-changes.md): draft every open finding of ours that is not on GitHub yet, nits included; rewrite or remove the comment of a finding that changed.
- findings.md: the status table is the only place with a finding's status. Update its row and its group (You decide, Author must fix, Closed), and the section "What blocks approval"; remove any other status mark.
- github-state.md: PR-level facts only (review decision, CI, the reviews, comments that are not requests, the write log).
EOF
readonly REVIEW_REQUEST

readonly LINT_HEADER='Fix these findings of lint-task-docs.sh (tracking-task-progress skill) before you end the turn:'
readonly SIZE_HEADER='Size warnings of lint-task-docs.sh, for information. Do not shorten text to make them go away:'

# Relative to this file, so it works from the dotfiles copy and from ~/.agents/hooks.
LINT="$(dirname "${BASH_SOURCE[0]}")/../skills/tracking-task-progress/lint-task-docs.sh"
readonly LINT

readonly SESSION_NOTICE='This worktree has a ./docs/task/ folder. Before other work, load the `tracking-task-progress` skill and read ./docs/task/progress.md. If progress.md does not exist, ask the user.'

readonly GOAL_HEADER='Goal of the task in this worktree, from docs/task/%s. Compare your reply with it silently; mention it only as the `tracking-task-progress` skill says ("Check the reply against the Goal"). If this turn finishes a milestone, end the reply with the brief of the next one ("Check the next milestone before you report one done"). The Goal:'

# The mark file of one agent session. The session ID becomes a safe file name, so that
# parallel sessions in the same worktree keep separate marks.
function marker_path() {
  echo "$MARKER_DIR/$(printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '_')"
}

# The worktree root of <dir>, or <dir> itself outside a git repository.
function worktree_root() {
  git -C "$1" rev-parse --show-toplevel 2>/dev/null || echo "$1"
}

# The mark is a file whose time is the start of the turn. With a directory, it also holds
# the word count of progress.md at that time.
function start() {
  local marker words=""
  marker=$(marker_path "$1")
  readonly marker
  if [ -n "${2:-}" ] && [ -f "$(worktree_root "$2")/docs/task/progress.md" ]; then
    words=$(wc -w < "$(worktree_root "$2")/docs/task/progress.md" | tr -d ' ')
  fi
  readonly words
  mkdir -p "$MARKER_DIR" && printf '%s' "$words" > "$marker"
}

# Prints the end-of-turn request when any file or folder in docs/task/ is newer than the
# mark of this session, that is, when this turn changed the task docs. Prints nothing
# otherwise, so a turn that did not touch them ends normally.
function check() {
  local marker root
  marker=$(marker_path "$1")
  readonly marker
  # No mark means the hook was installed during the session: nothing to compare with.
  [ -f "$marker" ] || return 0
  root=$(worktree_root "$2")
  readonly root
  [ -d "$root/docs/task" ] || return 0
  # Directories are included on purpose: a move or a delete changes the time of the
  # folder, but not the time of a file.
  if [ -n "$(find "$root/docs/task" -newer "$marker" -print -quit)" ]; then
    printf '%s\n' "$REQUEST"
    if [ -d "$root/docs/task/review" ]; then
      printf '%s\n' "$REVIEW_REQUEST"
    fi
    lint_findings "$root/docs/task" "$marker"
    printf '%s\n' "$CLOSING"
  fi
}

# Runs lint-task-docs.sh and prints its output in two blocks: hard findings under a
# "fix these" header, and size warnings under a header that asks for no fix. The word
# count saved in the mark is passed as the baseline, so the size warning for
# progress.md fires only when the file also grew in this turn.
# Arguments: the task folder, the mark file.
function lint_findings() {
  local baseline output hard size
  [ -f "$1/spec.md" ] && [ -f "$LINT" ] || return 0
  baseline=$(cat "$2" 2>/dev/null)
  readonly baseline
  if [[ "$baseline" =~ ^[0-9]+$ ]]; then
    output=$(bash "$LINT" --task-dir "$1" --baseline-words "$baseline" 2>/dev/null)
  else
    output=$(bash "$LINT" --task-dir "$1" 2>/dev/null)
  fi
  readonly output
  hard=$(grep -v '^size-warning: ' <<< "$output")
  size=$(grep '^size-warning: ' <<< "$output")
  readonly hard size
  [ -z "$hard" ] || printf '%s\n%s\n' "$LINT_HEADER" "$hard"
  [ -z "$size" ] || printf '%s\n%s\n' "$SIZE_HEADER" "$size"
}

function notice() {
  local root
  root=$(worktree_root "$1")
  readonly root
  [ -d "$root/docs/task" ] || return 0
  printf '%s\n' "$SESSION_NOTICE"
}

# Prints the "## Goal" section of the task with a header that tells the agent what to
# do with it. Prints nothing when the folder or the section does not exist.
function goal() {
  local root goal_file text
  root=$(worktree_root "$1")
  readonly root
  # Task folders made before spec.md existed keep the Goal in progress.md.
  if [ -f "$root/docs/task/spec.md" ]; then
    goal_file=spec.md
  elif [ -f "$root/docs/task/progress.md" ]; then
    goal_file=progress.md
  else
    return 0
  fi
  readonly goal_file
  # The section runs to the next heading of level 1 or 2. Blank lines at its edges are
  # dropped.
  text=$(awk '
    /^## Goal[[:space:]]*$/ { inside = 1; next }
    inside && /^##? / { exit }
    inside && NF { started = 1 }
    inside && started { lines[++count] = $0; if (NF) last = count }
    END { for (i = 1; i <= last; i++) print lines[i] }
  ' "$root/docs/task/$goal_file")
  readonly text
  [ -n "$text" ] || return 0
  # shellcheck disable=SC2059 # the header is a constant format with one %s
  printf "$GOAL_HEADER\n\n%s\n" "$goal_file" "$text"
}

function claude_prompt() {
  local input session dir
  input=$(cat)
  readonly input
  session=$(jq -r '.session_id // empty' <<< "$input")
  dir=$(jq -r '.cwd // empty' <<< "$input")
  readonly session dir
  [ -n "$session" ] && start "$session" "$dir"
  [ -n "$session" ] && rm -f "$(marker_path "$session").reminded"
  # Claude Code adds the stdout of a UserPromptSubmit hook to the context.
  [ -n "$dir" ] && goal "$dir"
  return 0
}

# After a tool call, hands the request to Claude as passive context once per prompt, so
# the files are synced before the final answer and the Stop hook has nothing to block.
# The ".reminded" file next to the mark records that; the next prompt removes it.
function claude_post_tool() {
  local input session dir reminded request
  input=$(cat)
  readonly input
  session=$(jq -r '.session_id // empty' <<< "$input")
  dir=$(jq -r '.cwd // empty' <<< "$input")
  readonly session dir
  [ -n "$session" ] && [ -n "$dir" ] || return 0
  reminded="$(marker_path "$session").reminded"
  readonly reminded
  [ -f "$reminded" ] && return 0
  request=$(check "$session" "$dir")
  readonly request
  [ -n "$request" ] || return 0
  : > "$reminded"
  jq -n --arg context "$request" \
    '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $context}}'
}

function claude_stop() {
  local input session dir request
  input=$(cat)
  readonly input
  session=$(jq -r '.session_id // empty' <<< "$input")
  dir=$(jq -r '.cwd // empty' <<< "$input")
  readonly session dir
  [ -n "$session" ] && [ -n "$dir" ] || return 0
  # The request already reached Claude inside the turn.
  [ -f "$(marker_path "$session").reminded" ] && return 0
  # The request blocks the stop only once, so the turn that follows it can end. That
  # turn made the files match, so the mark moves here. Without this, a later turn that
  # starts with no user prompt (a background task notice, a scheduled wake-up) gets the
  # same request again.
  if [ "$(jq -r '.stop_hook_active // false' <<< "$input")" = "true" ]; then
    start "$session" "$dir"
    return 0
  fi
  request=$(check "$session" "$dir")
  readonly request
  [ -n "$request" ] || return 0
  jq -n --arg reason "$request" '{decision: "block", reason: $reason}'
}

function claude_session_start() {
  local dir
  dir=$(jq -r '.cwd // empty')
  readonly dir
  [ -n "$dir" ] || return 0
  # Claude Code adds the stdout of a SessionStart hook to the context.
  notice "$dir"
}

case "${1:-}" in
  start) start "$2" "${3:-}" ;;
  check) check "$2" "$3" ;;
  notice) notice "$2" ;;
  goal) goal "$2" ;;
  claude-prompt) claude_prompt ;;
  claude-stop) claude_stop ;;
  claude-post-tool) claude_post_tool ;;
  claude-session-start) claude_session_start ;;
  *)
    echo "Usage: $0 start <session> | check <session> <dir> | notice <dir> | goal <dir> | claude-prompt | claude-post-tool | claude-stop | claude-session-start" >&2
    exit 2
    ;;
esac
