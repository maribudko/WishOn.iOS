#!/usr/bin/env bash
# SwiftLint with the repo config. Fails on errors; warnings are printed but don't fail (use --strict).
# Usage:
#   scripts/lint.sh                  # Swift files changed vs HEAD + untracked
#   scripts/lint.sh --base origin/main
#   scripts/lint.sh --all            # whole project
#   scripts/lint.sh path/to/File.swift ...
#   add --strict to fail on warnings too
#   A change to .swiftlint.yml switches the changed-files mode to --all.
source "$(dirname "$0")/lib/common.sh"
command -v swiftlint >/dev/null || die "swiftlint missing: scripts/bootstrap.sh"

strict=(); mode="changed"; base="HEAD"; files=()
while [ $# -gt 0 ]; do
  case "$1" in
    --strict) strict=(--strict) ;;
    --all) mode="all" ;;
    --base) [ $# -ge 2 ] || die "--base needs a value"; base="$2"; shift ;;
    *) mode="files"; files+=("$1") ;;
  esac
  shift
done

cd "$ROOT"
if [ "$mode" = "changed" ] && changed_files "$base" | grep -qx '.swiftlint.yml'; then
  log ".swiftlint.yml changed: linting the whole project"; mode="all"
fi
if [ "$mode" = "changed" ]; then
  while IFS= read -r f; do
    case "$f" in WishOn/*.swift) [ -f "$f" ] && files+=("$f") ;; esac
  done < <(changed_files "$base")
  [ ${#files[@]} -gt 0 ] || { pass "lint: no changed Swift files"; exit 0; }
fi

out="$RESULTS_DIR/lint.log"; status=0
if [ "$mode" = "all" ]; then
  swiftlint lint --quiet ${strict[@]+"${strict[@]}"} >"$out" 2>&1 || status=$?
else
  swiftlint lint --quiet --force-exclude ${strict[@]+"${strict[@]}"} "${files[@]}" >"$out" 2>&1 || status=$?
fi
sed "s|$ROOT/||" "$out" | grep -E "(warning|error):" || true
e=$(grep -c "error:" "$out" || true); w=$(grep -c "warning:" "$out" || true)
if [ $status -eq 0 ]; then pass "lint ($mode): $e errors, $w warnings"; else fail "lint ($mode): $e errors, $w warnings"; fi
exit $status
