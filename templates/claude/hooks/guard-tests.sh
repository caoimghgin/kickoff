#!/usr/bin/env bash
# Test guard for Claude Code (PreToolUse hook on Edit/Write).
#
# Rule: a test file that is already committed may only be changed with
# the developer's explicit approval. New test files, and test files not yet
# committed, can be written freely.
#
# How: if the target is a test file that exists in HEAD, tell Claude Code
# to ask the user before the edit goes ahead. Everything else passes through.

input=$(cat)

# Pull tool_input.file_path out of the hook's JSON with whatever is installed.
if command -v jq >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
elif command -v python3 >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | python3 -c 'import json,sys
try:
    print(json.load(sys.stdin).get("tool_input", {}).get("file_path", ""))
except Exception:
    pass' 2>/dev/null)
elif command -v node >/dev/null 2>&1; then
  file=$(printf '%s' "$input" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{console.log((JSON.parse(s).tool_input||{}).file_path||"")}catch(e){}})' 2>/dev/null)
else
  file=""
fi

[ -z "$file" ] && exit 0

# Is it a test file? Compare in lowercase.
lower=$(printf '%s' "$file" | tr '[:upper:]' '[:lower:]')
base=${lower##*/}
is_test=0
case "$lower" in
  *.test.*|*.spec.*|*_test.*|*.stories.test.*) is_test=1 ;;
  */__tests__/*|*/__snapshots__/*|*/tests/*|*/test/*|*/e2e/*|*/cypress/*|*/playwright/*) is_test=1 ;;
  __tests__/*|tests/*|test/*|e2e/*|cypress/*|playwright/*) is_test=1 ;;
esac
case "$base" in
  test_*.py|*.snap) is_test=1 ;;
esac

[ "$is_test" -eq 0 ] && exit 0

# Is it already committed? (Exists in HEAD, not merely staged.)
root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
rel=$(git -C "$root" ls-files --full-name -- "$file" 2>/dev/null | head -n 1)
[ -z "$rel" ] && exit 0
git -C "$root" cat-file -e "HEAD:$rel" 2>/dev/null || exit 0

# Committed test file: require the user's approval.
safe=$(printf '%s' "$rel" | sed 's/\\/\\\\/g; s/"/\\"/g')
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s is a committed test. Tests change only with the developer'"'"'s explicit approval, in their own commit. Explain why the test is wrong before asking."}}\n' "$safe"
exit 0
