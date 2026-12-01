#!/usr/bin/env bash
# PostToolUse hook: format and lint the file Claude just edited with Biome.
# Exit 2 sends the remaining diagnostics back to Claude. Does nothing in a repo
# without a Biome config.
set -euo pipefail

file=$(jq -r '.tool_input.file_path // .tool_response.filePath // empty')
[[ -n "$file" && -f "$file" ]] || exit 0

# Lint with the checkout that holds the file, so a file in a worktree uses the
# worktree's Biome config. Files outside the project, such as Claude's memory
# files in ~/.claude, are skipped: Biome panics on them.
root=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null) || exit 0
project=$(realpath "$CLAUDE_PROJECT_DIR")
[[ "$root" == "$project" || "$root" == "$project"/* ]] || exit 0
cd "$root"
[[ -f biome.json || -f biome.jsonc ]] || exit 0

# On the host, mise resolves Node from .node-version; the dev container has no mise.
run() { if command -v mise >/dev/null; then mise exec -- "$@"; else "$@"; fi; }

if ! output=$(run pnpm exec biome check --write --no-errors-on-unmatched --files-ignore-unknown=true "$file" 2>&1); then
  echo "$output" >&2
  exit 2
fi
