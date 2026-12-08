#!/usr/bin/env bash
# Kickoff self-check. Run from inside a project that has been kicked off.
# Prints PASS / WARN / FAIL lines. Changes nothing in the repository.

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root" || exit 1

pass=0; warn=0; fail=0
ok()   { echo "PASS  $1"; pass=$((pass+1)); }
note() { echo "WARN  $1"; warn=$((warn+1)); }
bad()  { echo "FAIL  $1"; fail=$((fail+1)); }

echo "Kickoff check -> $root"
echo

# 1. Files in place
missing=""
for f in .claude/rules/working-agreement.md .claude/agents/journalist.md .claude/agents/reviewer.md \
         .claude/hooks/guard-tests.sh .claude/hooks/check-commit-msg.sh .claude/settings.json \
         process/context.md process/JOURNAL.md process/tickets/TEMPLATE.md; do
  [ -e "$f" ] || missing="$missing $f"
done
if [ -z "$missing" ]; then ok "scaffold files are in place"; else bad "missing:$missing (run /kickoff)"; fi

# 2. Test guard registered and runnable
if grep -q "guard-tests.sh" .claude/settings.json 2>/dev/null; then
  ok "test guard is registered in .claude/settings.json"
else
  bad "test guard is not registered in .claude/settings.json"
fi

if command -v jq >/dev/null 2>&1 || command -v python3 >/dev/null 2>&1 || command -v node >/dev/null 2>&1; then
  ok "test guard can read its input (jq, python3, or node found)"
else
  bad "test guard cannot read its input: install jq, python3, or node"
fi

if [ -x .claude/hooks/guard-tests.sh ]; then
  out=$(printf '{"tool_name":"Edit","tool_input":{"file_path":"%s/src/not-a-test.txt"}}' "$root" | CLAUDE_PROJECT_DIR="$root" .claude/hooks/guard-tests.sh 2>&1)
  if [ -z "$out" ]; then ok "test guard lets ordinary files through"; else bad "test guard objected to an ordinary file: $out"; fi

  committed_test=$(git ls-files 2>/dev/null | grep -Ei '(\.test\.|\.spec\.|_test\.|(^|/)__tests__/|(^|/)tests?/|(^|/)e2e/)' | while read -r t; do
    git cat-file -e "HEAD:$t" 2>/dev/null && { echo "$t"; break; }
  done)
  if [ -n "$committed_test" ]; then
    out=$(printf '{"tool_name":"Edit","tool_input":{"file_path":"%s/%s"}}' "$root" "$committed_test" | CLAUDE_PROJECT_DIR="$root" .claude/hooks/guard-tests.sh 2>&1)
    case "$out" in
      *'"permissionDecision":"ask"'*) ok "test guard asks before editing a committed test ($committed_test)" ;;
      *) bad "test guard did not ask for a committed test ($committed_test)" ;;
    esac
  else
    note "no committed test file yet, so the guard's prompt could not be exercised"
  fi
else
  bad ".claude/hooks/guard-tests.sh is not executable"
fi

# 3. Ticket-id commit check
if [ -x .claude/hooks/check-commit-msg.sh ]; then
  tmp=$(mktemp)
  echo "no ticket here" > "$tmp"
  if KICKOFF_TEST_BRANCH=check .claude/hooks/check-commit-msg.sh "$tmp" >/dev/null 2>&1; then
    bad "commit check accepted a message with no ticket id"
  else
    ok "commit check rejects a message with no ticket id"
  fi
  echo "T-000: kickoff" > "$tmp"
  if KICKOFF_TEST_BRANCH=check .claude/hooks/check-commit-msg.sh "$tmp" >/dev/null 2>&1; then
    ok "commit check accepts a well-formed message"
  else
    bad "commit check rejected a well-formed message"
  fi
  echo "T-999: no such ticket" > "$tmp"
  if [ -d process/tickets ] && KICKOFF_TEST_BRANCH=check .claude/hooks/check-commit-msg.sh "$tmp" >/dev/null 2>&1; then
    bad "commit check accepted a ticket id with no ticket file"
  else
    ok "commit check rejects a ticket id with no ticket file"
  fi
  echo "T-000: on main" > "$tmp"
  if KICKOFF_TEST_BRANCH=main .claude/hooks/check-commit-msg.sh "$tmp" >/dev/null 2>&1; then
    bad "commit check accepted a direct commit on main"
  else
    ok "commit check rejects direct commits on main"
  fi
  rm -f "$tmp"
else
  bad ".claude/hooks/check-commit-msg.sh is not executable"
fi

if git rev-parse --git-dir >/dev/null 2>&1; then
  shim="$(git rev-parse --git-path hooks)/commit-msg"
  if [ -x "$shim" ] && grep -q "check-commit-msg.sh" "$shim" 2>/dev/null; then
    ok "git runs the commit check on every commit"
  elif grep -rqs "check-commit-msg.sh" .husky 2>/dev/null; then
    ok "the project's own commit-msg hook calls the commit check"
  else
    bad "git is not wired to the commit check (see the HOOK NOTE from /kickoff)"
  fi
  if git remote get-url origin >/dev/null 2>&1; then
    ok "origin remote is set, so branches can be pushed"
    if ! command -v gh >/dev/null 2>&1; then
      note "GitHub CLI (gh) not installed: no pull requests; 'merge' will merge locally"
    elif ! gh auth status >/dev/null 2>&1; then
      note "GitHub CLI signed out (run 'gh auth login'): no pull requests; 'merge' will merge locally"
    else
      ok "GitHub CLI is signed in, so pull requests can be opened"
      settings=$(gh repo view --json squashMergeAllowed,rebaseMergeAllowed 2>/dev/null)
      case "$settings" in
        *'"squashMergeAllowed":true'*|*'"rebaseMergeAllowed":true'*)
          note "GitHub allows squash or rebase merges, which erase the test-first commits (gh repo edit --enable-squash-merge=false --enable-rebase-merge=false)" ;;
        *'"squashMergeAllowed":false'*) ok "GitHub allows merge commits only" ;;
      esac
    fi
  else
    note "no 'origin' remote: no pull requests; 'merge' will merge locally"
  fi
  if git rev-parse --verify refs/tags/baseline >/dev/null 2>&1; then
    ok "baseline tag exists"
  else
    note "no 'baseline' tag: the reviewer will diff against the first commit"
  fi
else
  bad "not a git repository"
fi

# 4. Has the project been kicked off?
if [ -f process/context.md ]; then
  goals=$(awk '/^## Goals/{f=1;next} /^## /{f=0} f && NF' process/context.md | head -n 1)
  if [ -n "$goals" ]; then ok "process/context.md has been filled in"; else note "process/context.md is still an empty template"; fi
fi

todo=$(ls process/tickets/todo/T-*.md 2>/dev/null | wc -l | tr -d ' ')
done_n=$(ls process/tickets/done/T-*.md 2>/dev/null | wc -l | tr -d ' ')
backlog=$(ls process/tickets/backlog/T-*.md 2>/dev/null | wc -l | tr -d ' ')
if [ "$((todo + done_n))" -gt 0 ]; then ok "tickets: $todo to do, $done_n done, $backlog in backlog"; else note "no tickets yet"; fi

entries=$(grep -c '^## [0-9][0-9]:[0-9][0-9]' process/JOURNAL.md 2>/dev/null)
if [ "${entries:-0}" -gt 0 ]; then ok "journal has $entries entries"; else note "journal has no entries yet"; fi

echo
echo "$pass passed, $warn warnings, $fail failed."
echo "Not checkable from a script: whether Claude Code shows the guard's approval prompt,"
echo "loads the agreement, and lists the subagents. '/kickoff next' reports the last two."
[ "$fail" -eq 0 ]
