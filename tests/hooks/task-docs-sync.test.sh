#!/bin/bash

# Tests of .agents/hooks/task-docs-sync.sh. They run on the host: the hook only reads
# file times and writes its marks in TMPDIR, which points to a temporary folder here.
#
# Usage: bash tests/hooks/task-docs-sync.test.sh

set -uo pipefail

readonly HOOK="$(cd "$(dirname "$0")/../.." && pwd)/.agents/hooks/task-docs-sync.sh"
readonly LINT="$(cd "$(dirname "$0")/../.." && pwd)/.agents/skills/tracking-task-progress/lint-task-docs.sh"
readonly SESSION="test-session"

WORK_DIR="$(mktemp -d)"
readonly WORK_DIR
readonly REPO_DIR="$WORK_DIR/repo"
readonly TASK_DIR="$REPO_DIR/docs/task"
export TMPDIR="$WORK_DIR/tmp"

pass_count=0
fail_count=0

function cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

# Print PASS or FAIL for one check. The arguments after the name are the command to run.
function check() {
  local -r name="$1"
  shift
  if "$@"; then
    echo "PASS $name"
    pass_count=$((pass_count + 1))
  else
    echo "FAIL $name"
    fail_count=$((fail_count + 1))
  fi
}

# Some filesystems store coarse file times. The pause keeps a change after a mark newer than the mark.
function pause() {
  sleep 0.1
}

function hook_input() {
  jq --compact-output --null-input \
    --arg session "$SESSION" --arg cwd "$REPO_DIR" --argjson active "$1" \
    '{session_id: $session, cwd: $cwd, stop_hook_active: $active}'
}

function submit_prompt() {
  hook_input false | bash "$HOOK" claude-prompt
  pause
}

# Succeeds when the Stop hook blocks. The argument is the value of stop_hook_active.
function stop_blocks() {
  local output
  output="$(hook_input "$1" | bash "$HOOK" claude-stop)"
  readonly output
  [[ "$(jq --raw-output '.decision // empty' <<<"$output" 2>/dev/null)" == "block" ]]
}

# Writes a progress.md of short records, larger than the size warning threshold.
# The argument is the number of records (5 words each).
function write_large_progress() {
  {
    printf '# Progress\n\n## State\n\n'
    seq 1 "$1" | sed 's/^/- Step: status done /'
  } >"$TASK_DIR/progress.md"
}

function stop_passes() {
  ! stop_blocks "$1"
}

function main() {
  mkdir -p "$TASK_DIR/research" "$TMPDIR"
  touch "$TASK_DIR/progress.md" "$TASK_DIR/research/notes.md"

  check "no mark: stop passes" stop_passes false

  submit_prompt
  check "no change: stop passes" stop_passes false

  echo "state changed" >>"$TASK_DIR/progress.md"
  check "edit: stop blocks" stop_blocks false
  check "turn after the request: stop passes" stop_passes true
  pause
  check "next stop with no new prompt: stop passes" stop_passes false

  echo "state changed again" >>"$TASK_DIR/progress.md"
  check "later edit with no new prompt: stop blocks" stop_blocks false

  submit_prompt
  check "new prompt: stop passes" stop_passes false

  mv "$TASK_DIR/research/notes.md" "$TASK_DIR/notes.md"
  check "file moved: stop blocks" stop_blocks false

  submit_prompt
  rm "$TASK_DIR/notes.md"
  check "file deleted: stop blocks" stop_blocks false

  submit_prompt
  mkdir -p "$REPO_DIR/src"
  touch "$REPO_DIR/src/code.ts"
  check "change outside docs/task: stop passes" stop_passes false

  check "session start with docs/task: notice names the skill" \
    grep --quiet "tracking-task-progress" <(hook_input false | bash "$HOOK" claude-session-start)

  check "session start without docs/task: no output" \
    test -z "$(bash "$HOOK" notice "$WORK_DIR")"

  check "progress.md without a Goal section: no goal output" \
    test -z "$(bash "$HOOK" goal "$REPO_DIR")"

  printf '# Task\n\n## Goal\n\nShip the worker.\n\n### Scope\nOnly sandbox.\n\n## Next action\n\nDeploy.\n' \
    >"$TASK_DIR/progress.md"
  local goal_output
  goal_output="$(hook_input false | bash "$HOOK" claude-prompt)"
  check "prompt: goal output has the Goal section and its subsections" \
    grep --quiet "Only sandbox" <<<"$goal_output"
  check "prompt: goal output stops at the next section" \
    test -z "$(grep "Deploy" <<<"$goal_output")"
  check "prompt: goal output names the skill" \
    grep --quiet "tracking-task-progress" <<<"$goal_output"

  check "goal without docs/task: no output" \
    test -z "$(bash "$HOOK" goal "$WORK_DIR")"

  printf '# Spec\n\n## Goal\n\nShip the queue.\n\n## Acceptance criteria\n\nCriteria table.\n' \
    >"$TASK_DIR/spec.md"
  goal_output="$(bash "$HOOK" goal "$REPO_DIR")"
  check "spec.md present: goal comes from spec.md" \
    grep --quiet "Ship the queue" <<<"$goal_output"
  check "spec.md present: goal header names spec.md" \
    grep --quiet "docs/task/spec.md" <<<"$goal_output"
  check "spec.md present: goal output stops at the next section" \
    test -z "$(grep "Criteria table" <<<"$goal_output")"

  local stop_output
  submit_prompt
  printf '# Progress\n\n## Next action\n\n1. Agent: deploy task 3. Check: it runs.\n' >"$TASK_DIR/progress.md"
  stop_output="$(hook_input false | bash "$HOOK" claude-stop)"
  check "spec.md present, lint finding: the request lists it" \
    grep --quiet 'task 3.* has no meaning' <<<"$stop_output"

  submit_prompt
  printf '# Progress\n\n## Next action\n\n1. Agent: deploy task 3 (queue worker). Check: it runs.\n' >"$TASK_DIR/progress.md"
  stop_output="$(hook_input false | bash "$HOOK" claude-stop)"
  check "spec.md present, lint passes: the request has no lint part" \
    test -z "$(grep "lint-task-docs" <<<"$stop_output")"

  rm "$TASK_DIR/spec.md"
  submit_prompt
  printf '# Progress\n\n## Next action\n\n1. Agent: deploy task 3. Check: it runs.\n' >"$TASK_DIR/progress.md"
  stop_output="$(hook_input false | bash "$HOOK" claude-stop)"
  check "no spec.md: no lint part in the request" \
    test -z "$(grep "lint-task-docs" <<<"$stop_output")"

  printf '# Spec\n\n## Goal\n\nShip the queue.\n' >"$TASK_DIR/spec.md"

  submit_prompt
  write_large_progress 700
  stop_output="$(hook_input false | bash "$HOOK" claude-stop)"
  check "large progress.md that grew: size warning under the information header" \
    grep --quiet 'Size warnings of lint-task-docs.sh, for information' <<<"$stop_output"
  check "large progress.md that grew: the warning names the growth" \
    grep --quiet 'grew from [0-9]* to [0-9]* words' <<<"$stop_output"
  check "size warning only: no fix header" \
    test -z "$(grep "Fix these findings" <<<"$stop_output")"

  submit_prompt
  echo "- Later: one item." >>"$TASK_DIR/backlog.md"
  stop_output="$(hook_input false | bash "$HOOK" claude-stop)"
  check "large progress.md that did not grow: no size warning" \
    test -z "$(grep "Size warnings" <<<"$stop_output")"

  submit_prompt
  write_large_progress 700
  perl -e 'print "- Risk: ", join(" ", ("word") x 160), ".\n"' >>"$TASK_DIR/progress.md"
  stop_output="$(hook_input false | bash "$HOOK" claude-stop)"
  check "long record: size warning names the record" \
    grep --quiet 'a record of [0-9]* words' <<<"$stop_output"

  local lint_output
  printf '# Progress\n\n## Next action\n\n1. Agent: fix P8 (merge deploys at once). Check: done.\n\n## State\n\n- Review: P3 open; waits for Next action 1.\n- Attacker: normal pod (P1).\n\n```text\n├── P2: hostNetwork pod\n```\n' \
    >"$TASK_DIR/progress.md"
  lint_output="$(bash "$LINT" --task-dir "$TASK_DIR" 2>/dev/null)"
  check "lint: a bare review finding ID P3 is a finding" \
    grep --quiet '"P3" has no meaning' <<<"$lint_output"
  check "lint: P8 with its meaning, (P1) after its meaning, and P2: in a diagram pass" \
    test -z "$(grep '"P[128]"' <<<"$lint_output")"
  check "lint: a Next action number outside Next action is a finding" \
    grep --quiet 'step-number: progress.md:9' <<<"$lint_output"
  check "lint: Next action numbers inside Next action pass" \
    test "$(grep -c 'step-number' <<<"$lint_output")" -eq 1

  echo "$pass_count passed, $fail_count failed"
  [[ "$fail_count" -eq 0 ]]
}

main "$@"
