#!/usr/bin/env bash
# Stop hook: run `make check` when the working tree has uncommitted changes.
# The first failure blocks the stop and sends the output to Claude. If it fails
# again after Claude's retry, the stop goes through and the user is warned, so
# an unfixable failure cannot loop forever. Does nothing in a repo without a
# `check` target.
set -euo pipefail

input=$(cat)
retry=$(jq -r '.stop_hook_active // false' <<<"$input")

# Check the checkout the session works in. In a worktree session, cwd is the
# worktree while $CLAUDE_PROJECT_DIR stays at the main checkout.
cwd=$(jq -r '.cwd // empty' <<<"$input")
cd "${cwd:-$CLAUDE_PROJECT_DIR}"
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root"
make -n check >/dev/null 2>&1 || exit 0
[[ -n "$(git status --porcelain)" ]] || exit 0

# On the host, mise resolves the runtime from .node-version or .python-version;
# the dev container has no mise.
run() { if command -v mise >/dev/null; then mise exec -- "$@"; else "$@"; fi; }

if output=$(run make --no-print-directory check 2>&1); then
  exit 0
fi

if [[ "$retry" == "true" ]]; then
  jq -n '{systemMessage: "make check is still failing after a retry. Run it to see the errors."}'
  exit 0
fi

echo "make check failed. Fix it before finishing:" >&2
echo "$output" | tail -n 60 >&2
exit 2
