#!/usr/bin/env bash
# Definition of Done for a change: project and architecture checks + lint changed files +
# test/build everything affected.
# Usage: scripts/check.sh [--base origin/main]
source "$(dirname "$0")/lib/common.sh"

args=("$@")
status=0
"$ROOT/scripts/check-project.sh" || status=1
"$ROOT/scripts/check-architecture.sh" || status=1
"$ROOT/scripts/lint.sh" ${args[@]+"${args[@]}"} || status=1
"$ROOT/scripts/test-changed.sh" ${args[@]+"${args[@]}"} || status=1
echo
if [ $status -eq 0 ]; then pass "check: all green"; else fail "check: see output above"; fi
exit $status
