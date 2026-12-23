#!/usr/bin/env bash
# Shows what the parent's notes may have missed about its child worktrees:
# children that the Worktrees table of docs/task/spec.md does not list, rows of
# that table that are no longer children, and for each child its PR state and
# the Updated and Next lines of its docs/task/progress.md.
# A child is a descendant in Orca's worktree lineage, or a worktree whose
# docs/task/spec.md has a "Parent:" line that names the parent's path.
set -euo pipefail

readonly ORCA_BIN="${ORCA_CLI_COMMAND:-orca}"

function usage() {
  cat >&2 <<'EOF'
Usage: check-children.sh [--parent <worktree path>] [--no-github] [--summary] [--active]

  --parent <path>  the parent worktree (default: the git top level of the current directory)
  --no-github      skip the PR lookup with gh
  --summary        print only the compact summary table and differences
  --active         omit done and outside-goal children from output when they have no differences
  --help           show this help

Prints one block per child (unless --summary), a compact summary table, then the
differences. Exit code 0 even when differences exist; 1 when Orca or the parent
cannot be read.
EOF
}

# Prints "<depth>\t<path>\t<branch>\t<projectId>\t<orca parent name>" for every
# Orca descendant of the worktree at $2, from the JSON file at $1.
# Stops recursing below any child that is a Sub-coordinator (its docs/task/spec.md
# has a "## Worktrees" table), because that Sub-coordinator owns auditing its leaves.
function list_orca_descendants() {
  local subcoords_file="$3" path spec
  : > "$subcoords_file"
  while IFS= read -r path; do
    [[ "$path" == "$2" ]] && continue
    spec="$path/docs/task/spec.md"
    if [[ -f "$spec" ]] && grep -qE '^## Worktrees$' "$spec"; then
      printf '%s\n' "$path" >> "$subcoords_file"
    fi
  done < <(jq -r '.result.worktrees[].path' "$1")

  local subcoords_json
  subcoords_json="$(jq -R -s 'split("\n") | map(select(length > 0))' "$subcoords_file")"

  jq -r --arg parent "$2" --argjson subcoords "$subcoords_json" '
    .result.worktrees as $all
    | def name($id): ([$all[] | select(.id == $id) | .path | split("/") | last] | first // "?");
      def below($id; $depth):
        $all[] | select(.parentWorktreeId == $id)
        | ([$depth, .path, ((.branch // "") | sub("^refs/heads/"; "")), (.projectId // ""), name(.parentWorktreeId)] | @tsv),
          (.path as $p | if ($subcoords | index($p)) then empty else below(.id; $depth + 1) end);
    ([$all[] | select(.path == $parent) | .id] | first) as $root
    | if $root == null then error("not an Orca worktree: \($parent)") else below($root; 1) end
  ' "$1"
}

# Prints "<path>\t<branch>\t<projectId>" for every Orca worktree whose spec.md
# has a Parent: line naming the parent, from the JSON file at $1.
function list_declared_children() {
  local path branch project spec
  while IFS=$'\t' read -r path branch project; do
    [[ "$path" == "$2" ]] && continue
    spec="$path/docs/task/spec.md"
    [[ -f "$spec" ]] || continue
    if grep -E '^Parent:' "$spec" | grep -qF "$2"; then
      printf '%s\t%s\t%s\n' "$path" "$branch" "$project"
    fi
  done < <(jq -r '.result.worktrees[] | [.path, ((.branch // "") | sub("^refs/heads/"; "")), (.projectId // "")] | @tsv' "$1")
}

function pr_state() {
  local project="$1" branch="$2" repo
  [[ "$project" == github:* && -n "$branch" ]] || { printf 'no GitHub repo'; return; }
  repo="${project#github:}"
  gh pr list --repo "$repo" --head "$branch" --state all \
    --json number,state,isDraft,reviewDecision,mergeable,mergeStateStatus,statusCheckRollup \
    --jq '
      def review_tag:
        if .reviewDecision == "APPROVED" then "approved"
        elif .reviewDecision == "CHANGES_REQUESTED" then "changes-requested"
        elif .reviewDecision == "REVIEW_REQUIRED" then "review-required"
        else empty end;
      def merge_tag:
        if .mergeable == "CONFLICTING" or .mergeStateStatus == "DIRTY" then "conflict"
        else empty end;
      def checks_tag:
        (.statusCheckRollup // []) as $r |
        if ($r | length) == 0 then empty
        elif any($r[]; (.conclusion // "" | IN("FAILURE","TIMED_OUT","CANCELLED","ACTION_REQUIRED")) or (.state // "" | IN("FAILURE","ERROR"))) then "checks:fail"
        elif any($r[]; ((.status // "") != "" and (.status // "") != "COMPLETED") or (.state // "") == "PENDING") then "checks:pending"
        else "checks:pass" end;
      if length == 0 then "no PR"
      else map(
        "#\(.number) \(.state)" +
        (if .isDraft then " (draft)" else "" end) +
        (if .state == "OPEN" then
          ([review_tag, merge_tag, checks_tag] | if length > 0 then " [" + join(", ") + "]" else "" end)
        else "" end)
      ) | join(", ") end
    ' 2>/dev/null \
    || printf 'gh failed'
}

# Extracts the Lane value from the Parent: line of spec.md, or "-".
function lane_of_child() {
  local spec="$1/docs/task/spec.md" line
  [[ -f "$spec" ]] || { printf '-'; return; }
  line="$(grep -m1 -E '^Parent:' "$spec" 2>/dev/null || true)"
  if [[ "$line" =~ Lane:[[:space:]]*([a-z-]+) ]]; then
    printf '%s' "${BASH_REMATCH[1]}"
  else
    printf '-'
  fi
}

# Reports non-docs/task uncommitted changes and unpushed commits for a worktree.
function git_state() {
  local path="$1" code_dirty docs_dirty ahead parts=""
  if ! git -C "$path" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'no git'
    return
  fi
  code_dirty="$(git -C "$path" status --porcelain=v1 2>/dev/null | grep -cvE '^.. docs/task/' || true)"
  docs_dirty="$(git -C "$path" status --porcelain=v1 2>/dev/null | grep -cE '^.. docs/task/' || true)"
  if (( code_dirty > 0 )); then
    parts="dirty(${code_dirty})"
  elif (( docs_dirty > 0 )); then
    parts="docs-only"
  else
    parts="clean"
  fi
  ahead="$(git -C "$path" rev-list --count '@{u}..HEAD' 2>/dev/null || true)"
  if [[ "$ahead" =~ ^[0-9]+$ ]] && (( ahead > 0 )); then
    parts="${parts}, ahead(${ahead})"
  fi
  printf '%s' "$parts"
}

# Prints the text after the bold label $2 in the banner of progress.md $1,
# cut at 200 characters.
function banner_line() {
  local line
  line="$(grep -m1 -E "^> \*\*$2:\*\*" "$1" 2>/dev/null || true)"
  line="${line#*\*\* }"
  if (( ${#line} > 200 )); then
    printf '%s [cut]' "${line:0:200}"
  else
    printf '%s' "$line"
  fi
}

function main() {
  local parent="" github=1 summary_only=0 active_only=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --parent) parent="${2:?--parent needs a path}"; shift 2 ;;
      --no-github) github=0; shift ;;
      --summary) summary_only=1; shift ;;
      --active) active_only=1; shift ;;
      --help) usage; exit 0 ;;
      *) usage; exit 1 ;;
    esac
  done
  [[ -n "$parent" ]] || parent="$(git rev-parse --show-toplevel)"
  parent="$(cd "$parent" && pwd -P)"
  readonly parent github summary_only active_only

  local tmp
  tmp="$(mktemp -d)"
  # Expanded now: $tmp is out of scope when the EXIT trap runs.
  trap "rm -rf '$tmp'" EXIT
  "$ORCA_BIN" worktree list --json > "$tmp/worktrees.json"

  local spec="$parent/docs/task/spec.md"
  [[ -f "$spec" ]] || { printf 'no %s\n' "$spec" >&2; exit 1; }

  list_orca_descendants "$tmp/worktrees.json" "$parent" "$tmp/subcoords.txt" > "$tmp/orca.tsv"
  list_declared_children "$tmp/worktrees.json" "$parent" > "$tmp/declared.tsv"

  # One row per child: path, branch, project, how it is linked, Orca parent
  # name when that parent is another child (else empty).
  local parent_name="${parent##*/}"
  {
    awk -F'\t' -v top="$parent_name" '{
      middle = ($5 == top) ? "" : $5
      printf "%s\t%s\t%s\tOrca child of %s, depth %s\t%s\n", $2, $3, $4, $5, $1, middle
    }' "$tmp/orca.tsv"
    while IFS=$'\t' read -r path branch project; do
      cut -f2 "$tmp/orca.tsv" | grep -qxF "$path" || printf '%s\t%s\t%s\tParent: line only\t\n' "$path" "$branch" "$project"
    done < "$tmp/declared.tsv"
  } > "$tmp/children.tsv"

  local -a differences=() summary_rows=()
  local path branch project link middle progress row pr gstate lane updated updated_short name
  local skipped_done=0 skipped_outside=0 child_diff_start
  while IFS=$'\t' read -r path branch project link middle; do
    progress="$path/docs/task/progress.md"
    name="${path##*/}"
    lane="$(lane_of_child "$path")"
    child_diff_start="${#differences[@]}"
    if [[ ! -f "$progress" ]]; then
      differences+=("no docs/task/progress.md: $path")
    fi
    row="$(grep -m1 -F "| \`$path\`" "$spec" || true)"
    if [[ -z "$row" ]]; then
      differences+=("not in the Worktrees table: $path")
    else
      [[ -z "$branch" || "$row" == *"\`$branch\`"* ]] || differences+=("branch $branch is not the one in its Worktrees row: $path")
      [[ -z "$middle" || "$row" == *"Orca child of \`$middle\`"* || "$row" == *"Orca child of $middle"* ]] \
        || differences+=("Orca parent $middle is not in its Worktrees row: $path")
    fi
    { [[ -f "$path/docs/task/spec.md" ]] && grep -qE '^Parent:' "$path/docs/task/spec.md"; } \
      || differences+=("no Parent: line in its spec.md: $path")

    if (( active_only )) && (( ${#differences[@]} == child_diff_start )) && [[ "$lane" == "done" || "$lane" == "outside-goal" ]]; then
      if [[ "$lane" == "done" ]]; then
        (( skipped_done += 1 ))
      else
        (( skipped_outside += 1 ))
      fi
      continue
    fi

    gstate="$(git_state "$path")"
    if (( github )); then
      pr="$(pr_state "$project" "$branch")"
    else
      pr="skipped"
    fi
    if [[ -f "$progress" ]]; then
      updated="$(banner_line "$progress" Updated)"
      updated_short="${updated%%[., (]*}"
      [[ -n "$updated_short" ]] || updated_short="-"
    else
      updated=""
      updated_short="-"
    fi
    summary_rows+=("$(printf '| %s | %s | %s | %s | %s |' "$name" "$lane" "$gstate" "$pr" "$updated_short")")
    if (( ! summary_only )); then
      printf '%s\n' "$path"
      printf '  branch: %s; %s; git: %s\n' "$branch" "$link" "$gstate"
      if (( github )); then printf '  PR: %s\n' "$pr"; fi
      if [[ -f "$progress" ]]; then
        printf '  Updated: %s\n' "$updated"
        printf '  Next: %s\n' "$(banner_line "$progress" Next)"
      fi
    fi
  done < "$tmp/children.tsv"

  # Rows of the Worktrees table that are not children.
  while IFS= read -r row; do
    [[ "$row" == "$parent" ]] && continue
    cut -f1 "$tmp/children.tsv" | grep -qxF "$row" && continue
    if [[ -d "$row" ]]; then
      differences+=("in the Worktrees table, but not a child: $row")
    else
      differences+=("in the Worktrees table, but the worktree is gone: $row")
    fi
  done < <(grep -oE '^\| `/[^`]+`' "$spec" | sed -E 's/^\| `//; s/`$//')

  printf '\nSummary:\n'
  printf '| Worktree | Lane | Git | PR | Updated |\n'
  printf '| --- | --- | --- | --- | --- |\n'
  if (( ${#summary_rows[@]} > 0 )); then
    printf '%s\n' "${summary_rows[@]}"
  fi
  if (( active_only && (skipped_done > 0 || skipped_outside > 0) )); then
    printf '(omitted %d done, %d outside-goal with no differences)\n' "$skipped_done" "$skipped_outside"
  fi

  printf '\nDifferences:\n'
  if (( ${#differences[@]} == 0 )); then
    printf '  none\n'
  else
    printf '  %s\n' "${differences[@]}"
  fi
  printf '\nCompare each PR state and Updated date with the record of that part (its State line, or its backlog or side entry).\n'
}

main "$@"
