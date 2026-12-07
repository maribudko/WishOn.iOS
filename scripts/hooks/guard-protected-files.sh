#!/usr/bin/env bash
# Claude Code PreToolUse hook (Edit|Write|MultiEdit|NotebookEdit).
# Blocks edits to files that AGENTS.md says not to edit by hand, and says what to do instead.
# Input: the hook's JSON on stdin. Output: a deny decision as JSON, or nothing to allow.
set -euo pipefail

file="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')"
[ -n "$file" ] || exit 0

reason=""
case "$file" in
  */GoogleService-Info.plist)
    reason="GoogleService-Info.plist is Firebase client config and must not be changed (AGENTS.md, Don't)." ;;
  */WOResources/*/Generated/*.swift)
    reason="Generated/*.swift is SwiftGen output. Change Localizable.strings or the asset catalog, then run scripts/gen.sh." ;;
  */xcshareddata/xcschemes/PackageTests.xcscheme|*/xcshareddata/xcschemes/PreviewHost.xcscheme)
    reason="This shared scheme is generated. Run scripts/gen-schemes.sh instead of editing it." ;;
esac

[ -n "$reason" ] || exit 0
jq -n --arg reason "$reason" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: $reason
  }
}'
