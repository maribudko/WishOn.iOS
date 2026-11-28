#!/usr/bin/env bash
# Run unit tests of local SPM modules on the harness simulator (one shared build via the PackageTests scheme).
# Usage:
#   scripts/test.sh all                       # every module test target
#   scripts/test.sh WOCore WOLoginFeature     # selected modules
#   scripts/test.sh --only WOCoreTests/SomeSuite/someTest   # pass-through -only-testing identifiers
# Output: compact log + summary; full log and .xcresult in .harness/results/.
source "$(dirname "$0")/lib/common.sh"

[ $# -gt 0 ] || { sed -n '2,8p' "$0"; exit 2; }

only=()
label="test"
if [ "$1" = "all" ]; then
  label="test-all"
elif [ "$1" = "--only" ]; then
  shift; [ $# -gt 0 ] || die "--only needs at least one Target[/Suite[/test]] identifier"
  for id in "$@"; do only+=("-only-testing:$id"); done
  label="test-only"
else
  for m in "$@"; do
    module_path "$m" >/dev/null
    if module_has_tests "$m"; then
      for t in $(module_test_targets "$m"); do only+=("-only-testing:$t"); done
    else
      warn "$m has no test target; skipped (use scripts/build.sh to compile-check it)"
    fi
  done
  [ ${#only[@]} -gt 0 ] || { warn "nothing to test"; exit 0; }
  label="test-$(echo "$@" | tr ' ' '+')"
fi

dest="$(destination)" || exit 1
status=0
# shellcheck disable=SC2046
run_xcodebuild "$label" test \
  -project "$PROJECT" -scheme PackageTests -destination "$dest" \
  $(common_xcodebuild_flags) CODE_SIGNING_ALLOWED=NO \
  ${only[@]+"${only[@]}"} || status=$?
print_test_summary "$RESULTS_DIR/$label.xcresult"
exit $status
