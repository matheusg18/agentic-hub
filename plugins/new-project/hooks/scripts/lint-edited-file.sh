#!/usr/bin/env bash
# PostToolUse hook: format and lint the file Claude just edited through
# `make format-file FILE=<path>`, so the repo picks the tool for its stack.
# Exit 2 sends the remaining diagnostics back to Claude. Does nothing in a repo
# without that target.
set -euo pipefail

file=$(jq -r '.tool_input.file_path // .tool_response.filePath // empty')
[[ -n "$file" && -f "$file" ]] || exit 0

# Lint with the checkout that holds the file, so a file in a worktree uses the
# worktree's config. Files outside the project, such as Claude's memory files in
# ~/.claude, are skipped: linters reject or panic on them.
root=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null) || exit 0
project=$(realpath "$CLAUDE_PROJECT_DIR")
[[ "$root" == "$project" || "$root" == "$project"/* ]] || exit 0
cd "$root"
make -n format-file FILE="$file" >/dev/null 2>&1 || exit 0

# On the host, mise resolves the runtime from .node-version or .python-version;
# the dev container has no mise.
run() { if command -v mise >/dev/null; then mise exec -- "$@"; else "$@"; fi; }

if ! output=$(run make --no-print-directory format-file FILE="$file" 2>&1); then
  echo "$output" >&2
  exit 2
fi
