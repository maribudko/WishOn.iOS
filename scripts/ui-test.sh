#!/usr/bin/env bash
# Run PreviewHost UI tests (screens rendered with fakes, no Firebase) on the harness simulator.
# Usage:
#   scripts/ui-test.sh                                   # all PreviewHostUITests
#   scripts/ui-test.sh WishListsRootViewTests            # one test class
#   scripts/ui-test.sh WishListsRootViewTests/testFoo    # one test
source "$(dirname "$0")/lib/common.sh"

only=()
label="ui-test"
if [ $# -gt 0 ]; then
  for id in "$@"; do only+=("-only-testing:PreviewHostUITests/$id"); done
  label="ui-test-$(echo "$@" | tr ' /' '+.')"
fi

dest="$(destination)" || exit 1
status=0
# shellcheck disable=SC2046
run_xcodebuild "$label" test \
  -project "$PROJECT" -scheme PreviewHost -destination "$dest" \
  $(common_xcodebuild_flags) CODE_SIGNING_ALLOWED=NO \
  ${only[@]+"${only[@]}"} || status=$?
print_test_summary "$RESULTS_DIR/$label.xcresult"
exit $status
