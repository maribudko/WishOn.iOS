#!/usr/bin/env bash
# Module dependency rules from AGENTS.md, checked instead of trusted:
#   - a feature never depends on another feature (Package.swift or `import`);
#   - Core never depends on a feature.
# Features talk to each other through routes the app fills in (see WishListsRoutes and
# WishOn/Sources/App/AppRoutes.swift); only the app and PreviewHost import concrete features.
# Usage: scripts/check-architecture.sh
source "$(dirname "$0")/lib/common.sh"

features_dir="$MODULES_DIR/Features"
core_dir="$MODULES_DIR/Core"
features="$(find "$features_dir" -mindepth 2 -maxdepth 2 -name Package.swift -exec dirname {} \; \
  | xargs -n1 basename | sort)"
[ -n "$features" ] || die "No feature packages found in $features_dir"

is_feature() { printf '%s\n' "$features" | grep -qx "$1"; }

violations=0
violation() { fail "$1"; violations=$((violations+1)); }

# Swift files of a module's own code and tests (not build output).
swift_files() {
  find "$1" -name '*.swift' -not -name Package.swift \
    -not -path '*/.build/*' -not -path '*/.swiftpm/*' -not -path '*/Generated/*'
}

# `import X` lines naming a feature, as "file:line:import X".
feature_imports() {
  swift_files "$1" | while read -r f; do
    # grep exits 1 on a file with no imports; that is not an error here.
    { grep -nE '^[[:space:]]*(@testable[[:space:]]+)?import[[:space:]]+WO[A-Za-z]*Feature([[:space:]]|$)' "$f" || true; } \
      | sed "s|^|${f#$ROOT/}:|"
  done
}

for module in $features; do
  dir="$features_dir/$module"
  for dep in $(module_deps "$module"); do
    if is_feature "$dep"; then violation "$module depends on feature $dep in Package.swift"; fi
  done
  while IFS= read -r hit; do
    imported="$(printf '%s' "$hit" | grep -oE 'WO[A-Za-z]*Feature' | tail -1)"
    [ "$imported" = "$module" ] && continue
    violation "$module imports feature $imported ($hit)"
  done < <(feature_imports "$dir")
done

while read -r pkg; do
  module="$(basename "$pkg")"
  for dep in $(module_deps "$module"); do
    if is_feature "$dep"; then violation "Core module $module depends on feature $dep in Package.swift"; fi
  done
  while IFS= read -r hit; do
    violation "Core module $module imports a feature ($hit)"
  done < <(feature_imports "$pkg")
done < <(find "$core_dir" -mindepth 2 -maxdepth 2 -name Package.swift -exec dirname {} \; | sort)

if [ $violations -eq 0 ]; then
  pass "architecture: no feature depends on another feature, Core depends on none"
else
  echo "  Fix: declare what the feature needs as an XRoutes struct and let the app fill it in (AGENTS.md, Module map)."
  exit 1
fi
