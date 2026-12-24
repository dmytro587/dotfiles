#!/bin/bash
#
# Checks the mechanical rules of a ./docs/task/ folder (see SKILL.md in this folder), so
# that the skill text keeps only the rules that need judgment:
#
#   size       a warning, not a failure: progress.md is large (and grew in this turn,
#              when --baseline-words is given), or a list item of progress.md or
#              decisions.md (a record) is long. Size only points to accumulation:
#              history, evidence or side work that stayed in the current state. The
#              only fix is to move such text to the file that owns it; text must never
#              be shortened or split to pass.
#   link       every relative Markdown link resolves, also its #anchor.
#   label      a task number, an AC (acceptance criterion) ID, a D (decision) ID, a review
#              finding ID (W, P) or an issue number has its meaning in brackets next to it, for
#              example "task 3 (Cilium switch)".
#   step-number   "Next action 2" outside the Next action section of progress.md; the
#              number changes when the list is renumbered, so name the step itself.
#   status     a task file has no "Status:" paragraph; status lives in progress.md State.
#   open-items Open questions and risks in progress.md mixes user-blocked and step-blocked
#              items in a flat list instead of grouping them (see reference.md).
#   unpushed   no commit that is not pushed yet touches docs/task/, because it must never
#              be pushed.
#
# Files in a raw/ folder (dumps, logs, scripts) are not checked.
#
# Exit status: 0 when every hard check passes (size warnings may exist), 1 when a hard
# check fails, 2 for a usage error. Findings go to stdout, one per line:
# "<check>: <file>:<line>: <problem>". Size warnings use the check name "size-warning",
# and the last of them says what to do.

set -uo pipefail

# About twice the normal size. The messages do not print these numbers, so that they do
# not become a target to write down to.
readonly PROGRESS_WARN_WORDS=3000
readonly RECORD_WARN_WORDS=150
readonly BANNER_WARN_WORDS=80

readonly SIZE_GUIDANCE="size-warning: no fix is required. If a record is no longer current state (history of finished steps, evidence, side work, closed items), move it to the file that owns it and link it. Do not shorten a conclusion, a reason, a risk or an open item, and do not split a record, to make the file smaller. If nothing can move, leave the file as it is; the reply needs no line about it."

function usage() {
  cat >&2 <<'EOF'
Usage: lint-task-docs.sh [--task-dir PATH] [--baseline-words N] [--help]

  --task-dir PATH       the task folder to check (default: docs/task in the git
                        worktree of the current directory)
  --baseline-words N    the word count of progress.md at the start of the turn; the
                        size warning for progress.md then needs growth as well
  --help            show this help
EOF
}

# Markdown files to check, relative to the task folder, one per line.
function list_markdown() {
  (cd "$1" && find . -name '*.md' -not -path '*/raw/*' | sed 's|^\./||' | LC_ALL=C sort)
}

# Warnings only. A large file that did not grow in the turn is not reported when the
# caller gives the baseline: an honest current state of a huge task can be large, and
# the signal that matters is text that piles up.
function check_size() {
  local dir=$1 baseline=$2 words file
  if [ -f "$dir/progress.md" ]; then
    words=$(wc -w < "$dir/progress.md" | tr -d ' ')
    if [ "$words" -gt "$PROGRESS_WARN_WORDS" ]; then
      if [ -z "$baseline" ]; then
        echo "size-warning: progress.md:1: $words words. Which records are no longer current state?"
      elif [ "$words" -gt "$baseline" ]; then
        echo "size-warning: progress.md:1: grew from $baseline to $words words in this turn. Which records are no longer current state?"
      fi
    fi
  fi
  for file in progress.md decisions.md; do
    [ -f "$dir/$file" ] || continue
    awk -v file="$file" -v max="$RECORD_WARN_WORDS" -v bmax="$BANNER_WARN_WORDS" '
      /^```/ { fence = !fence; next }
      fence { next }
      file == "progress.md" && /^> \*\*[^*]+:\*\*/ {
        if (NF > bmax) printf "size-warning: %s:%d: a banner line of %d words. Replace it with the current snapshot; move older results to State or runs/.\n", file, NR, NF
      }
      /^[[:space:]]*([-*]|[0-9]+\.)[[:space:]]/ {
        if (NF > max) printf "size-warning: %s:%d: a record of %d words. Does part of it (history, evidence, method) belong in the file that owns that detail?\n", file, NR, NF
      }
    ' "$dir/$file"
  done
}

# Prints "<file>:<line>:<target>" for each relative link, skipping fenced code and inline
# code, where link syntax is only an example.
function extract_links() {
  local dir=$1 file
  while IFS= read -r file; do
    perl -CSD -ne '
      BEGIN { $f = shift @ARGV }
      if (/^\s*```/) { $fence = !$fence; next }
      next if $fence;
      s/`[^`]*`//g;
      while (/\]\(([^)\s]+)\)/g) {
        my $t = $1;
        next if $t =~ m{^(?:[a-z][a-z0-9+.-]*:|//)}i;
        print "$f:$.:$t\n";
      }
    ' "$file" "$dir/$file"
  done < <(list_markdown "$dir")
}

# Prints the GitHub anchors of the headings in a Markdown file, one per line. It follows
# the GitHub rule: lower case, punctuation removed, spaces become "-", and a repeated
# heading gets "-1", "-2". A link to "file.md#some-heading" is valid only if this list
# has "some-heading".
function list_anchors() {
  perl -CSD -ne '
    if (/^\s*```/) { $fence = !$fence; next }
    next if $fence;
    next unless /^#{1,6}\s+(.*?)\s*#*\s*$/;
    my $s = lc $1;
    $s =~ s/`//g;
    $s =~ s/[^\p{L}\p{N}\s_-]//g;
    $s =~ s/\s/-/g;
    my $n = $seen{$s}++;
    print $n ? "$s-$n\n" : "$s\n";
  ' "$1"
}

# Reports each link whose file does not exist, or whose #anchor names no heading
# in that file. Files move often in a task folder, so stale links are the most common
# finding. A link with only an anchor ("#section") points into its own file. Anchors are
# checked only in Markdown files; a link to a folder or a raw file needs only to exist.
function check_links() {
  local dir=$1 entry file line target path anchor resolved
  while IFS= read -r entry; do
    file=${entry%%:*}
    entry=${entry#*:}
    line=${entry%%:*}
    target=${entry#*:}
    path=${target%%#*}
    anchor=""
    [[ "$target" == *"#"* ]] && anchor=${target#*#}
    if [ -z "$path" ]; then
      resolved="$dir/$file"
    elif [[ "$path" == /* ]]; then
      resolved="$path"
    else
      resolved="$(dirname "$dir/$file")/$path"
    fi
    if [ ! -e "$resolved" ]; then
      echo "link: $file:$line: $target does not exist"
      continue
    fi
    if [ -n "$anchor" ] && [ -f "$resolved" ] && [[ "$resolved" == *.md ]]; then
      if ! list_anchors "$resolved" | grep -qxF -- "$anchor"; then
        echo "link: $file:$line: $target has no heading with the anchor #$anchor"
      fi
    fi
  done < <(extract_links "$dir")
}

# A label is followed by " (" and its meaning. Inline code is skipped; text diagrams in
# fenced blocks are checked, because they need the meaning too.
function check_labels() {
  local dir=$1 file
  while IFS= read -r file; do
    perl -CSD -ne '
      BEGIN { $f = shift @ARGV }
      if (/^\s*```/) { $fence = !$fence; next }
      my $heading = /^#{1,6}\s/;
      s/`[^`]*`//g;
      my $list = qr/\d+(?:(?:,\s*|\s+and\s+|\s+to\s+|\s+or\s+)\d+)*/;
      my @labels;
      push @labels, $1 while /\b([Tt]asks?\s+(?>$list))(?!\s*\()/g;
      push @labels, $1 while /(?<![\w\/-])((?:AC|D|W|P)\d+)\b(?!\s+\()/g;
      # GitHub-facing drafts (PR descriptions, issue/comment drafts under github/) go to
      # GitHub, which renders "#123" titles itself and forbids local bracket bookkeeping.
      if ($f !~ m{(?:^|/)github/}i && $f !~ m{(?:^|/)(?:[^/]*[-_])?pr[-_]description[^/]*\.md$}i) {
        push @labels, $1 while /(?<![\w&\/])(#\d{2,})\b(?!\s+\()/g;
      }
      for my $l (@labels) {
        # Where a label is defined: a heading ("## W1. Title", "# Task 3: Title") or
        # the first cell of a table row ("| W1 | Blocker | ...").
        next if $heading && /\Q$l\E[:.]/;
        next if /^\|\s*\Q$l\E\s*\|/;
        # The meaning before the label: "Normal pod (P1)", "AWS Config (P3)".
        next if /\w\s+\(\Q$l\E\)/;
        # A text diagram names a node after a colon: "├── P3: hostNetwork pod".
        next if $fence && /\Q$l\E:\s+\S/;
        print "label: $f:$.: \"$l\" has no meaning in brackets after it\n";
      }
    ' "$file" "$dir/$file"
  done < <(list_markdown "$dir")
}

# Finds references to a Next action step by its number, for example "waits for Next
# action 6" in State or in a task file. Next action is a numbered list in progress.md, and
# its numbers change each time a step is done or added, so such a reference soon points
# to the wrong step. The reference must name the step instead ("waits for the new sandbox
# image on goodkey-dev").
#
# The Next action section of progress.md itself is skipped: its steps may refer to each
# other by number, because they change together. The perl code tracks the current "## "
# section of each file to know when it is inside that section.
function check_step_numbers() {
  local dir=$1 file
  while IFS= read -r file; do
    perl -CSD -ne '
      BEGIN { $f = shift @ARGV }
      $inside = ($1 eq "Next action") if /^## (.*?)\s*$/;
      next if $f eq "progress.md" && $inside && !/^## /;
      while (/\b(Next action\s+\d+)/g) {
        print "step-number: $f:$.: \"$1\" changes when Next action is renumbered; name the step itself\n";
      }
    ' "$file" "$dir/$file"
  done < <(list_markdown "$dir")
}

# Reports a "Status:" paragraph in a task file. Status lives only in the State section
# of progress.md; a second copy in the task file goes out of date without anyone noticing.
function check_status() {
  local dir=$1 file
  [ -d "$dir/tasks" ] || return 0
  while IFS= read -r file; do
    grep -n '^Status:' "$dir/$file" | while IFS=: read -r line _; do
      echo "status: $file:$line: a Status paragraph; status lives only in the State section of progress.md"
    done
  done < <(cd "$dir" && find tasks -name '*.md' | LC_ALL=C sort)
}

# Reports when progress.md's "Open questions and risks" mixes user-blocked items and
# step-blocked items ("Waits for: <step>") in a flat list instead of grouping them under
# "- Needs the user now:" and "- Waits for a planned step:" (see reference.md).
function check_open_items_grouping() {
  local dir=$1
  [ -f "$dir/progress.md" ] || return 0
  perl -CSD -ne '
    if (/^\s*```/) { $fence = !$fence; next }
    next if $fence;
    if (/^## (.*?)\s*$/) {
      $inside = ($1 eq "Open questions and risks");
      $sec_line = $. if $inside;
      next;
    }
    next unless $inside;
    if (/^[-*]\s+(Needs the user now|Waits for a planned step):/i) {
      $grouped = 1;
      next;
    }
    if (/^[-*]\s+(.*)$/) {
      my $item = $1;
      next if $item =~ /^(none|nothing)\b\.?$/i;
      if ($item =~ /\bWaits for:\s*(.+)$/i) {
        my $target = $1;
        if ($target =~ /^(?:the\s+)?user\b/i) {
          $user_items++;
        } else {
          $step_items++;
        }
      } else {
        $user_items++;
      }
    }
    END {
      if (!$grouped && $user_items && $step_items) {
        print "open-items: progress.md:$sec_line: mixes $user_items user-blocked and $step_items step-blocked items in a flat list; group under \"- Needs the user now:\" and \"- Waits for a planned step:\" (see reference.md)\n";
      }
    }
  ' "$dir/progress.md"
}

# Reports local commits that are not pushed yet and change docs/task/. The user may stage
# the folder to watch the agent's edits, so a plain "git commit" can take it into the
# branch; this catches that before a push. Without an upstream branch, "not pushed" means
# not on any remote branch.
function check_unpushed() {
  local dir=$1 root range commits
  root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || return 0
  if git -C "$root" rev-parse --verify --quiet '@{upstream}' >/dev/null; then
    range='@{upstream}..HEAD'
  else
    range='HEAD --not --remotes'
  fi
  # $range is word-split on purpose: it is one or three git arguments.
  # shellcheck disable=SC2086
  commits=$(git -C "$root" log --format='%h %s' $range -- "$dir" 2>/dev/null)
  [ -n "$commits" ] || return 0
  while IFS= read -r line; do
    echo "unpushed: commit $line: changes docs/task/, which must never be pushed; ask the user how to take it out of the branch"
  done <<< "$commits"
}

function main() {
  local dir="" baseline="" findings warnings
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --task-dir)
        [[ $# -ge 2 ]] || { usage; exit 2; }
        dir=$2
        shift 2
        ;;
      --baseline-words)
        [[ $# -ge 2 && "$2" =~ ^[0-9]+$ ]] || { usage; exit 2; }
        baseline=$2
        shift 2
        ;;
      --help) usage; exit 0 ;;
      *) usage; exit 2 ;;
    esac
  done
  if [ -z "$dir" ]; then
    dir="$(git rev-parse --show-toplevel 2>/dev/null || pwd)/docs/task"
  fi
  if [ ! -d "$dir" ]; then
    echo "lint-task-docs: no task folder at $dir" >&2
    exit 2
  fi
  readonly dir baseline
  findings=$(
    check_links "$dir"
    check_labels "$dir"
    check_step_numbers "$dir"
    check_status "$dir"
    check_open_items_grouping "$dir"
    check_unpushed "$dir"
  )
  warnings=$(check_size "$dir" "$baseline")
  readonly findings warnings
  [ -z "$findings" ] || printf '%s\n' "$findings"
  if [ -n "$warnings" ]; then
    printf '%s\n%s\n' "$warnings" "$SIZE_GUIDANCE"
    echo "lint-task-docs: $(printf '%s\n' "$warnings" | wc -l | tr -d ' ') size warnings in $dir" >&2
  fi
  if [ -n "$findings" ]; then
    echo "lint-task-docs: $(printf '%s\n' "$findings" | wc -l | tr -d ' ') findings in $dir" >&2
    exit 1
  fi
  echo "lint-task-docs: all hard checks pass in $dir" >&2
}

main "$@"
