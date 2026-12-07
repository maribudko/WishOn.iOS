#!/usr/bin/env bash
# Screenshots of PreviewHost screens on the harness simulator, for looking at the layout.
# The root and New Wishlist screens use realistic fake data (ShowcaseFakeWishListRepository).
# Usage:
#   scripts/screenshot.sh                       # every screen
#   scripts/screenshot.sh root new-wishlist     # some screens
#   scripts/screenshot.sh root --dark --large   # dark appearance, accessibility text size
# Screens: root, root-empty, new-wishlist, add-item, login, to-give
# Output: .harness/screenshots/<screen>-<variant>.png (variant: light, dark, light-large, ...)
source "$(dirname "$0")/lib/common.sh"

screens=(); dark=0; large=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dark) dark=1 ;;
    --large) large=1 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    -*) die "Unknown option: $1" ;;
    *) screens+=("$1") ;;
  esac
  shift
done

test_for() {
  case "$1" in
    root) echo testRoot ;;
    root-empty) echo testRootEmpty ;;
    new-wishlist) echo testNewWishList ;;
    add-item) echo testAddItem ;;
    login) echo testLogin ;;
    to-give) echo testToGive ;;
    *) die "Unknown screen: $1 (root, root-empty, new-wishlist, add-item, login, to-give)" ;;
  esac
}

only=()
if [ ${#screens[@]} -eq 0 ]; then
  only=(-only-testing:PreviewHostUITests/ScreenshotTests)
else
  for s in "${screens[@]}"; do only+=("-only-testing:PreviewHostUITests/ScreenshotTests/$(test_for "$s")"); done
fi

variant="light"; [ $dark -eq 1 ] && variant="dark"
[ $large -eq 1 ] && variant="$variant-large"

udid="$(require_sim)" || exit 1
xcrun simctl bootstatus "$udid" -b >/dev/null
# Same look on every run: fixed status bar, chosen appearance. Restored on exit.
xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 \
  --cellularBars 4 --wifiBars 3 >/dev/null
xcrun simctl ui "$udid" appearance "$([ $dark -eq 1 ] && echo dark || echo light)"
restore() {
  xcrun simctl status_bar "$udid" clear >/dev/null 2>&1 || true
  xcrun simctl ui "$udid" appearance light >/dev/null 2>&1 || true
}
trap restore EXIT

label="screenshots"
export TEST_RUNNER_WISHON_SCREENSHOTS=1
export TEST_RUNNER_WISHON_SCREENSHOT_VARIANT="$variant"
export TEST_RUNNER_WISHON_LARGE_TEXT="$large"
status=0
# shellcheck disable=SC2046
run_xcodebuild "$label" test \
  -project "$PROJECT" -scheme PreviewHost -destination "platform=iOS Simulator,id=$udid" \
  $(common_xcodebuild_flags) CODE_SIGNING_ALLOWED=NO \
  "${only[@]}" || status=$?

out="$HARNESS_DIR/screenshots"
mkdir -p "$out"
export_dir="$(mktemp -d)"
xcrun xcresulttool export attachments --path "$RESULTS_DIR/$label.xcresult" --output-path "$export_dir" >/dev/null
# manifest.json maps each exported file to the attachment name set by ScreenshotTests.
saved="$(jq -r '.[].attachments[] | "\(.exportedFileName)\t\(.suggestedHumanReadableName)"' "$export_dir/manifest.json" \
  | while IFS=$'\t' read -r file name; do
      base="${name%%_*}"; base="${base%.png}"
      cp "$export_dir/$file" "$out/$base.png" && echo "$out/$base.png"
    done)"
rm -rf "$export_dir"

[ -n "$saved" ] || { fail "screenshots: none saved (see $RESULTS_DIR/$label.log)"; exit 1; }
printf '%s\n' "$saved"
[ $status -eq 0 ] && pass "screenshots: $(printf '%s\n' "$saved" | wc -l | tr -d ' ') saved in ${out#$ROOT/}" || exit $status
