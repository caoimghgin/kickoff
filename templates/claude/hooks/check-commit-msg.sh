#!/usr/bin/env bash
# Commit-message check, called by git's commit-msg hook.
#
# Rule: every commit message starts with a ticket id, and that ticket exists.
#   T-003: add empty state to results list
#   T-003 test: cover empty results
#
# Applies to every commit in this clone, whoever makes it.

msg_file="$1"
[ -f "$msg_file" ] || exit 0

# First line that is not blank and not a git comment.
subject=$(grep -v '^#' "$msg_file" | grep -v '^[[:space:]]*$' | head -n 1)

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
