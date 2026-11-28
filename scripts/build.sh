#!/usr/bin/env bash
# Compile-check an app target or a single module for the harness simulator.
# Usage:
#   scripts/build.sh                 # WishOn app (default)
#   scripts/build.sh PreviewHost     # UI-test host app
#   scripts/build.sh WODesign        # any local SPM module (builds its package scheme)
#   scripts/build.sh all             # WishOn + PreviewHost
source "$(dirname "$0")/lib/common.sh"

targets=("${@:-WishOn}")
[ "${targets[0]}" = "all" ] && targets=(WishOn PreviewHost)

dest="$(destination)" || exit 1
status=0
for t in "${targets[@]}"; do
  case "$t" in
    WishOn|PreviewHost) scheme="$t" ;;
    *) module_path "$t" >/dev/null; scheme="$t" ;;
  esac
  # shellcheck disable=SC2046
  run_xcodebuild "build-$t" build \
    -project "$PROJECT" -scheme "$scheme" -destination "$dest" \
    $(common_xcodebuild_flags) CODE_SIGNING_ALLOWED=NO || status=$?
done
exit $status
