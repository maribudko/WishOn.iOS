#!/usr/bin/env bash
# Static checks of the Xcode project that a command-line build doesn't catch.
#   Every SPM package inside the synchronized "WishOn" folder must be listed in that folder's
#   membershipExceptions in project.pbxproj. Otherwise Xcode treats the package as plain app
#   sources and compiles its Package.swift into the app ("Unable to resolve module dependency:
#   'PackageDescription'"), while xcodebuild may still succeed.
# Usage: scripts/check-project.sh
source "$(dirname "$0")/lib/common.sh"

pbx="$PROJECT/project.pbxproj"
exceptions="$(awk '/Exceptions for "WishOn" folder in "WishOn" target/,/target = /' "$pbx")"
[ -n "$exceptions" ] || die "Could not find the WishOn folder exception set in project.pbxproj"

missing=0
while read -r pkg; do
  rel="${pkg#$ROOT/WishOn/}"
  if ! printf '%s\n' "$exceptions" | grep -qE "^[[:space:]]*\"?$rel\"?,\$"; then
    fail "$rel is not excluded from the WishOn target (add it to membershipExceptions in project.pbxproj)"
    missing=$((missing+1))
  fi
done < <(find "$ROOT/WishOn/Modules" -name Package.swift -not -path "*/.build/*" -not -path "*/.swiftpm/*" -exec dirname {} \; | sort)

[ $missing -eq 0 ] && pass "project: all packages excluded from the app target" || exit 1
