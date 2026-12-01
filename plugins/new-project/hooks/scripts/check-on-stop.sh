#!/usr/bin/env bash
# Stop hook: run `pnpm check` when the working tree has uncommitted changes.
# The first failure blocks the stop and sends the output to Claude. If it fails
# again after Claude's retry, the stop goes through and the user is warned, so
# an unfixable failure cannot loop forever. Does nothing in a repo without a
# `check` script.
set -euo pipefail

input=$(cat)
retry=$(jq -r '.stop_hook_active // false' <<<"$input")

# Check the checkout the session works in. In a worktree session, cwd is the
# worktree while $CLAUDE_PROJECT_DIR stays at the main checkout.
cwd=$(jq -r '.cwd // empty' <<<"$input")
cd "${cwd:-$CLAUDE_PROJECT_DIR}"
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root"
[[ -f package.json ]] && jq -e '.scripts.check' package.json >/dev/null || exit 0
[[ -n "$(git status --porcelain)" ]] || exit 0

# On the host, mise resolves Node from .node-version; the dev container has no mise.
run() { if command -v mise >/dev/null; then mise exec -- "$@"; else "$@"; fi; }

if output=$(run pnpm check 2>&1); then
  exit 0
fi

if [[ "$retry" == "true" ]]; then
  jq -n '{systemMessage: "pnpm check is still failing after a retry. Run it to see the errors."}'
  exit 0
fi

echo "pnpm check failed. Fix it before finishing:" >&2
echo "$output" | tail -n 60 >&2
exit 2
