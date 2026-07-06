#!/usr/bin/env bash
#
# install.sh — copy the todos-* skills into Claude Code's commands directory so
# the running agents pick up edits. Run after changing anything in skills/.
#
#   ./install.sh          copy skills/*.md -> ~/.claude/commands/
#   ./install.sh --check  list skills that are missing or out of date, copy
#                         nothing, and exit non-zero if any drift is found
#
# Set CLAUDE_COMMANDS_DIR to override the destination.

set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/skills" && pwd)"
dest="${CLAUDE_COMMANDS_DIR:-$HOME/.claude/commands}"
skills=("$src"/*.md)

if [[ "${1:-}" == "--check" ]]; then
  drift=0
  for f in "${skills[@]}"; do
    if ! cmp -s "$f" "$dest/${f##*/}"; then
      echo "out of date: ${f##*/}"
      drift=1
    fi
  done
  if [[ $drift -eq 0 ]]; then
    echo "all ${#skills[@]} skills up to date in $dest"
  fi
  exit $drift
fi

mkdir -p "$dest"
cp "${skills[@]}" "$dest"/
echo "installed ${#skills[@]} skills to $dest"
