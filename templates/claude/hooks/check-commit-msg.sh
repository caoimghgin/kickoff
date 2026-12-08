#!/usr/bin/env bash
# Commit-message check, called by git's commit-msg hook.
#
# Rules: no direct commits on main (merges excepted), and every commit message
# starts with a ticket id whose ticket file exists.
#   T-003: add empty state to results list
#   T-003 test: cover empty results
#
# Applies to every commit in this clone, whoever makes it.

msg_file="$1"
[ -f "$msg_file" ] || exit 0

# First line that is not blank and not a git comment.
subject=$(grep -v '^#' "$msg_file" | grep -v '^[[:space:]]*$' | head -n 1)

# No direct commits on main: work happens on a branch and reaches main by merge.
# KICKOFF_TEST_BRANCH lets /kickoff check exercise this without switching branch.
branch="${KICKOFF_TEST_BRANCH:-$(git symbolic-ref --short -q HEAD 2>/dev/null)}"
case "$branch" in
  main|master)
    if [ -n "${KICKOFF_TEST_BRANCH:-}" ] || ! git rev-parse -q --verify MERGE_HEAD >/dev/null 2>&1; then
      {
        echo "Commit rejected: no direct commits on $branch."
        echo "  Create a branch first: git switch -c T-003-short-title"
        echo "  Work reaches $branch only by merge, when the developer says \"commit\"."
      } >&2
      exit 1
    fi ;;
esac

# Commits git writes for itself are let through.
case "$subject" in
  "Merge "*|"Revert "*|"fixup! "*|"squash! "*|"amend! "*) exit 0 ;;
esac

if ! printf '%s' "$subject" | grep -Eq '^T-[0-9]{3,}( test)?: .+'; then
  {
    echo "Commit rejected: the message must start with a ticket id."
    echo "  Got:      $subject"
    echo "  Expected: T-003: short summary"
    echo "        or: T-003 test: short summary"
  } >&2
  exit 1
fi

id=$(printf '%s' "$subject" | grep -Eo '^T-[0-9]{3,}')

# T-000 is the kickoff itself and has no ticket file.
[ "$id" = "T-000" ] && exit 0

root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
tickets="$root/process/tickets"
[ -d "$tickets" ] || exit 0

found=""
for f in "$tickets"/todo/"$id"[-.]* "$tickets"/done/"$id"[-.]*; do
  [ -e "$f" ] && { found="yes"; break; }
done

if [ -z "$found" ]; then
  {
    echo "Commit rejected: no ticket file for $id."
    echo "  Looked in process/tickets/todo/ and process/tickets/done/ for $id-*.md"
    echo "  Create the ticket first, or correct the id."
  } >&2
  exit 1
fi
exit 0
