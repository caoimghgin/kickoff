#!/usr/bin/env bash
# Install or update the kickoff skill from this working copy.
# Usage: bash install.sh

src="$(cd "$(dirname "$0")" && pwd)"
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/kickoff"

if [ "$src" = "$dest" ]; then
  echo "Already installed at $dest. Nothing to do."
  exit 0
fi

mkdir -p "$dest" || { echo "Could not create $dest" >&2; exit 1; }
(cd "$src" && tar cf - --exclude .git --exclude .DS_Store .) | (cd "$dest" && tar xf -) || {
  echo "Copy failed" >&2; exit 1; }
chmod +x "$dest"/scripts/*.sh "$dest"/templates/claude/hooks/*.sh 2>/dev/null

echo "Kickoff installed at $dest"
echo "Open a new Claude Code conversation in any project and type: /kickoff"
