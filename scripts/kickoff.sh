#!/usr/bin/env bash
# Kickoff scaffold. Safe to run more than once: never overwrites an existing file.
# Usage: kickoff.sh [install|check]
#
# Installs into the current repository:
#   .claude/rules/working-agreement.md   the working agreement (loads every session)
#   .claude/agents/journalist.md         journal-writing subagent
#   .claude/agents/reviewer.md           fresh-eyes review subagent
#   .claude/hooks/guard-tests.sh         test guard
#   .claude/hooks/check-commit-msg.sh    ticket-id check, wired into git's commit-msg hook
#   .claude/settings.json                hook registration (merged if the file exists)
#   process/                             context.md, JOURNAL.md, README.md, tickets/, reviews/

set -u

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tpl="$here/../templates"

# Subcommands: install (default) or check.
case "${1:-install}" in
  check) exec bash "$here/check.sh" ;;
  install) ;;
  *) echo "usage: kickoff.sh [install|check]" >&2; exit 2 ;;
esac

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root" || exit 1
project="$(basename "$root")"

echo "Kickoff scaffold -> $root"

created=()
skipped=()

install_file() { # src dest
  local src="$1" dest="$2"
  if [ -e "$dest" ]; then
    skipped+=("$dest")
  else
    mkdir -p "$(dirname "$dest")"
    cp "$src" "$dest"
    created+=("$dest")
  fi
}

install_file "$tpl/claude/rules/working-agreement.md" ".claude/rules/working-agreement.md"
install_file "$tpl/claude/agents/journalist.md"       ".claude/agents/journalist.md"
install_file "$tpl/claude/agents/reviewer.md"         ".claude/agents/reviewer.md"
install_file "$tpl/claude/hooks/guard-tests.sh"       ".claude/hooks/guard-tests.sh"
install_file "$tpl/process/README.md"                 "process/README.md"
install_file "$tpl/process/JOURNAL.md"                "process/JOURNAL.md"
install_file "$tpl/process/tickets/TEMPLATE.md"       "process/tickets/TEMPLATE.md"

if [ ! -e "process/context.md" ]; then
  sed "s/{{PROJECT}}/$(printf '%s' "$project" | sed 's/[&/\]/\\&/g')/" "$tpl/process/context.md" > "process/context.md"
  created+=("process/context.md")
else
  skipped+=("process/context.md")
fi

mkdir -p process/tickets/todo process/tickets/done process/tickets/backlog process/reviews
[ -e process/tickets/todo/.gitkeep ] || : > process/tickets/todo/.gitkeep
[ -e process/tickets/done/.gitkeep ] || : > process/tickets/done/.gitkeep
[ -e process/tickets/backlog/.gitkeep ] || : > process/tickets/backlog/.gitkeep
[ -e process/reviews/.gitkeep ] || : > process/reviews/.gitkeep

install_file "$tpl/claude/hooks/check-commit-msg.sh"  ".claude/hooks/check-commit-msg.sh"
chmod +x .claude/hooks/guard-tests.sh .claude/hooks/check-commit-msg.sh 2>/dev/null

# Wire the commit-message check into git. Respects a custom hooks path (husky and similar).
hook_note=""
if git rev-parse --git-dir >/dev/null 2>&1; then
  hooks_dir="$(git rev-parse --git-path hooks)"
  shim="$hooks_dir/commit-msg"
  if [ -e "$shim" ] && grep -q "check-commit-msg.sh" "$shim" 2>/dev/null; then
    skipped+=("$shim (ticket-id check already wired)")
  elif [ -e "$shim" ]; then
    hook_note="$shim"
  else
    mkdir -p "$hooks_dir"
    cat > "$shim" <<'SHIM'
#!/bin/sh
# Installed by /kickoff: every commit message must start with a ticket id.
exec "$(git rev-parse --show-toplevel)/.claude/hooks/check-commit-msg.sh" "$1"
SHIM
    chmod +x "$shim"
    created+=("$shim (git hook: ticket id required in commit messages)")
  fi
else
  hook_note="none"
fi

# Register the hook in .claude/settings.json without disturbing what is there.
settings=".claude/settings.json"
fragment="$tpl/claude/settings.hooks.json"
merge_note=""
if [ ! -e "$settings" ]; then
  cp "$fragment" "$settings"
  created+=("$settings")
elif grep -q "guard-tests.sh" "$settings" 2>/dev/null; then
  skipped+=("$settings (guard already registered)")
elif command -v python3 >/dev/null 2>&1; then
  if python3 - "$settings" "$fragment" <<'PY'
import json, sys
path, frag = sys.argv[1], sys.argv[2]
with open(path) as f:
    cur = json.load(f)
with open(frag) as f:
    add = json.load(f)
hooks = cur.setdefault("hooks", {})
hooks.setdefault("PreToolUse", []).extend(add["hooks"]["PreToolUse"])
with open(path, "w") as f:
    json.dump(cur, f, indent=2)
    f.write("\n")
PY
  then
    created+=("$settings (guard merged into existing file)")
  else
    cp "$fragment" ".claude/settings.kickoff.json"
    merge_note="yes"
  fi
else
  cp "$fragment" ".claude/settings.kickoff.json"
  merge_note="yes"
fi

# Baseline tag, so the reviewer can diff the whole change later.
baseline=""
if git rev-parse --verify HEAD >/dev/null 2>&1; then
  if git rev-parse --verify refs/tags/baseline >/dev/null 2>&1; then
    baseline="baseline tag already exists"
  elif git tag baseline >/dev/null 2>&1; then
    baseline="tagged current commit as 'baseline'"
  fi
else
  baseline="no commits yet: after the first commit, run 'git tag baseline'"
fi

echo
echo "Created:"
if [ ${#created[@]} -eq 0 ]; then echo "  (nothing)"; else printf '  %s\n' "${created[@]}"; fi
echo "Skipped (already existed):"
if [ ${#skipped[@]} -eq 0 ]; then echo "  (nothing)"; else printf '  %s\n' "${skipped[@]}"; fi
echo "Baseline: $baseline"

echo
echo "Existing instruction files:"
found=""
for f in CLAUDE.md .claude/CLAUDE.md AGENTS.md CLAUDE.local.md; do
  [ -e "$f" ] && { echo "  $f"; found="yes"; }
done
[ -z "$found" ] && echo "  (none)"
echo "  The working agreement is a rule file, so it loads alongside these and replaces none of them."

if [ "$hook_note" = "none" ]; then
  echo
  echo "HOOK NOTE: this is not a git repository, so the ticket-id commit check was not wired."
  echo "  After 'git init', run /kickoff again."
elif [ -n "$hook_note" ]; then
  echo
  echo "HOOK NOTE: a commit-msg hook already exists at $hook_note and was left alone."
  echo "  To enforce ticket ids, add this line to the project's own commit-msg hook"
  echo "  (with husky, that is .husky/commit-msg):"
  echo '    "$(git rev-parse --show-toplevel)/.claude/hooks/check-commit-msg.sh" "$1" || exit 1'
fi

if [ -n "$merge_note" ]; then
  echo
  echo "MERGE NEEDED: .claude/settings.json already exists and could not be merged automatically."
  echo "  Add the PreToolUse entry from .claude/settings.kickoff.json to the hooks in .claude/settings.json,"
  echo "  then delete .claude/settings.kickoff.json."
fi
exit 0
