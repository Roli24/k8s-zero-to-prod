#!/usr/bin/env bash
# Manual pipeline: optionally apply a patch, run tests, build, then push on success.
# No LLM calls here — plain mvn/git. Run this yourself whenever you have changes ready.
#
# Usage:
#   ./scripts/ship.sh                              # test + build + push current changes
#   ./scripts/ship.sh "commit message"             # ...with a custom commit message
#   ./scripts/ship.sh changes.patch                # apply a patch first, then test + build + push
#   ./scripts/ship.sh changes.patch "commit msg"   # apply a patch, custom commit message

set -euo pipefail
cd "$(dirname "$0")/.."

PATCH_FILE=""
COMMIT_MSG="Automated build: $(date '+%Y-%m-%d %H:%M:%S')"

if [[ "${1:-}" == *.patch || "${1:-}" == *.diff ]]; then
  PATCH_FILE="$1"
  shift
fi
if [[ -n "${1:-}" ]]; then
  COMMIT_MSG="$1"
fi

if [[ -n "$PATCH_FILE" ]]; then
  echo "==> Applying patch: $PATCH_FILE"
  git apply "$PATCH_FILE"
fi

echo "==> Running tests + build (mvn clean package)"
if ! mvn -q clean package; then
  echo "FAILED: tests or build did not pass. Nothing committed, nothing pushed." >&2
  exit 1
fi

echo "==> Build succeeded."

if git diff --quiet && git diff --cached --quiet; then
  echo "No changes to commit. Nothing pushed."
  exit 0
fi

echo "==> Committing and pushing"
git add -A
git commit -m "$COMMIT_MSG"
git push

echo "==> Done. Pushed to $(git remote get-url origin 2>/dev/null || echo '<no remote set>') on branch $(git branch --show-current)."
