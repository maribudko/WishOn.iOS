#!/usr/bin/env bash
# Run PreviewHost UI tests (screens rendered with fakes, no Firebase) on the harness simulator.
# Usage:
#   scripts/ui-test.sh                                   # all PreviewHostUITests
#   scripts/ui-test.sh WishListsRootViewTests            # one test class
#   scripts/ui-test.sh WishListsRootViewTests/testFoo    # one test
#   scripts/ui-test.sh --repeat 20 Class/testFoo         # flakiness check: up to 20 runs, stops at the first failure
source "$(dirname "$0")/lib/common.sh"

only=(); ids=(); repeat=()
label="ui-test"
while [ $# -gt 0 ]; do
  case "$1" in
    --repeat)
      [ $# -ge 2 ] && [ "$2" -ge 1 ] 2>/dev/null || die "--repeat needs a number"
      repeat=(-test-iterations "$2" -run-tests-until-failure); label="$label-repeat$2"; shift ;;
    *) ids+=("$1") ;;
  esac
  shift
done
if [ ${#ids[@]} -gt 0 ]; then
  for id in "${ids[@]}"; do only+=("-only-testing:PreviewHostUITests/$id"); done
  label="$label-$(echo "${ids[@]}" | tr ' /' '+.')"
fi

dest="$(destination)" || exit 1
status=0
# shellcheck disable=SC2046
run_xcodebuild "$label" test \
  -project "$PROJECT" -scheme PreviewHost -destination "$dest" \
  $(common_xcodebuild_flags) CODE_SIGNING_ALLOWED=NO \
  ${repeat[@]+"${repeat[@]}"} ${only[@]+"${only[@]}"} || status=$?
print_test_summary "$RESULTS_DIR/$label.xcresult"
exit $status
