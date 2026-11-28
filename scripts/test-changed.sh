#!/usr/bin/env bash
# Fast feedback loop: test only what the current changes can break.
#   changed module + every module that depends on it (transitively) -> unit tests
#   app sources / project file -> build WishOn;  PreviewHost* -> build PreviewHost
# Usage:
#   scripts/test-changed.sh                    # working tree vs HEAD (+ untracked)
#   scripts/test-changed.sh --base origin/main # whole branch
#   scripts/test-changed.sh --dry-run          # only print the plan
source "$(dirname "$0")/lib/common.sh"

base="HEAD"; dry=0
while [ $# -gt 0 ]; do
  case "$1" in
    --base) [ $# -ge 2 ] || die "--base needs a value"; base="$2"; shift ;;
    --dry-run) dry=1 ;;
    *) die "unknown arg: $1" ;;
  esac
  shift
done

modules=""; build_app=0; build_host=0
while IFS= read -r f; do
  case "$f" in
    *.md|*.txt|.gitignore|.swiftlint.yml|scripts/*|.claude/*|*/xcuserdata/*|WishOn/Modules/*/Package.resolved) continue ;;
    WishOn/Modules/*) m="$(module_of_file "$f")"; [ -n "$m" ] && modules="$modules $m" ;;
    PreviewHost/*|PreviewHostUITests/*) build_host=1 ;;
    WishOn/*|WishOn.xcodeproj/*|*.yml) build_app=1 ;;
  esac
done < <(changed_files "$base")

affected=""
for m in $(echo "$modules" | tr ' ' '\n' | sed '/^$/d' | sort -u); do
  affected="$affected $m $(module_dependents "$m" | tr '\n' ' ')"
done
affected="$(echo "$affected" | tr ' ' '\n' | sed '/^$/d' | sort -u | tr '\n' ' ')"
# Feature changes can break the app and the host that link them.
[ -n "$affected" ] && { build_app=1; build_host=1; }

testable=""; for m in $affected; do module_has_tests "$m" && testable="$testable $m"; done

log "Changes vs $base"
echo "  affected modules: ${affected:-none}"
echo "  modules with tests: ${testable:-none}"
echo "  build WishOn: $([ $build_app -eq 1 ] && echo yes || echo no), build PreviewHost: $([ $build_host -eq 1 ] && echo yes || echo no)"
[ $dry -eq 1 ] && exit 0

status=0
if [ -n "$testable" ]; then
  # shellcheck disable=SC2086
  "$ROOT/scripts/test.sh" $testable || status=1
fi
targets=""
[ $build_app -eq 1 ] && targets="$targets WishOn"
[ $build_host -eq 1 ] && targets="$targets PreviewHost"
if [ -n "$targets" ]; then
  # shellcheck disable=SC2086
  "$ROOT/scripts/build.sh" $targets || status=1
fi
[ -z "$testable$targets" ] && pass "nothing to test"
exit $status
