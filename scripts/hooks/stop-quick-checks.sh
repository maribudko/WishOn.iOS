#!/usr/bin/env bash
# Claude Code Stop hook.
# Before the agent finishes, runs the fast static checks (project file, module rules).
# If one fails, the agent is told why and keeps working; tests stay in scripts/check.sh.
set -euo pipefail

root="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
input="$(cat)"

# Already continuing because of this hook: don't block again, or the agent could loop forever.
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false')" = "true" ] && exit 0

# Nothing changed in the code or the project file: skip (the checks take ~2 s).
# Committed changes are covered by scripts/check.sh and CI.
[ -n "$(git -C "$root" status --porcelain -- WishOn WishOn.xcodeproj 2>/dev/null)" ] || exit 0

out=""
for check in check-project.sh check-architecture.sh; do
  if ! result="$("$root/scripts/$check" 2>&1)"; then
    out+="$result"$'\n'
  fi
done
[ -n "$out" ] || exit 0

jq -n --arg reason "Quick checks failed before finishing. Fix these, then run scripts/check.sh:
$out" '{decision: "block", reason: $reason}'
