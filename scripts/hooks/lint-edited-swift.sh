#!/usr/bin/env bash
# Claude Code PostToolUse hook (Edit|Write|MultiEdit).
# Lints the Swift file that was just edited and reports SwiftLint errors back to the agent,
# so it fixes them now instead of at the end of the task. Warnings are left to scripts/lint.sh.
# Exit 2 with the errors on stderr feeds them to the agent; exit 0 stays silent.
set -euo pipefail

root="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
file="$(jq -r '.tool_input.file_path // empty')"

case "$file" in
  "$root"/WishOn/*.swift|"$root"/PreviewHost*/*.swift) ;;
  *) exit 0 ;;
esac
case "$file" in */Generated/*|*/.build/*) exit 0 ;; esac
[ -f "$file" ] || exit 0
command -v swiftlint >/dev/null || exit 0

cd "$root"
errors="$(swiftlint lint --quiet --force-exclude --reporter xcode "${file#$root/}" 2>/dev/null \
  | grep ': error: ' || true)"
[ -n "$errors" ] || exit 0

{
  echo "SwiftLint errors in the file you just edited (fix the code; never add swiftlint:disable):"
  echo "$errors"
} >&2
exit 2
