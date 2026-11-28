#!/usr/bin/env bash
# Regenerate SwiftGen code in WOResources (L10n strings + Assets). Never edit Generated/*.swift by hand.
# Usage: scripts/gen.sh
source "$(dirname "$0")/lib/common.sh"
command -v swiftgen >/dev/null || die "swiftgen missing: scripts/bootstrap.sh"
res="$(module_path WOResources)"
(cd "$res" && swiftgen config run --config swiftgen.yml)
git -C "$ROOT" status --short -- "${res#$ROOT/}/Sources/WOResources/Resources/Generated"
pass "swiftgen"
