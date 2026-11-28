#!/usr/bin/env bash
# Prepare a machine for building/testing WishOn from the command line.
# Usage: scripts/bootstrap.sh [--no-install]
#   Checks Xcode, installs missing brew tools (swiftlint, swiftgen, xcbeautify),
#   creates the "WishOn-iPhone" simulator on the newest iOS runtime, resolves SPM packages.
source "$(dirname "$0")/lib/common.sh"

INSTALL=1
[ "${1:-}" = "--no-install" ] && INSTALL=0
problems=0

log "Xcode"
xcodebuild -version | head -n1 || die "Xcode is not installed or xcode-select is not set"

log "Tools"
for tool in swiftlint swiftgen xcbeautify; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool $("$tool" --version 2>/dev/null | head -n1)"
  elif [ $INSTALL -eq 1 ] && command -v brew >/dev/null 2>&1; then
    log "Installing $tool via Homebrew"; HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1 brew install "$tool"
  else
    fail "$tool missing (brew install $tool)"; problems=$((problems+1))
  fi
done

log "Simulator '$SIM_NAME'"
if [ -n "$(sim_udid)" ]; then
  pass "exists: $(sim_udid)"
else
  runtime="$(xcrun simctl list runtimes available | grep -E '^iOS ' | tail -n1 | sed -E 's/.* - (com\.apple\.CoreSimulator\.SimRuntime\.[^ ]+).*/\1/')"
  [ -n "$runtime" ] || die "No iOS simulator runtime installed. Run: xcodebuild -downloadPlatform iOS"
  devtype="$(xcrun simctl list devicetypes | grep -E '^iPhone [0-9]+ \(' | sed -E 's/.*\((com\.apple[^)]+)\).*/\1/' \
    | awk -F'iPhone-' '{print $2" "$0}' | sort -n | tail -n1 | cut -d' ' -f2)"
  [ -n "$devtype" ] || die "No iPhone device type found"
  udid="$(xcrun simctl create "$SIM_NAME" "$devtype" "$runtime")"
  pass "created $SIM_NAME ($devtype, $runtime): $udid"
fi

log "Resolving Swift packages"
# shellcheck disable=SC2046
if xcodebuild -resolvePackageDependencies -project "$PROJECT" -scheme WishOn $(common_xcodebuild_flags) >"$RESULTS_DIR/resolve.log" 2>&1; then
  pass "packages resolved"
else
  fail "package resolution (see .harness/results/resolve.log)"; problems=$((problems+1))
fi

[ $problems -eq 0 ] && pass "bootstrap complete" || die "bootstrap finished with $problems problem(s)"
