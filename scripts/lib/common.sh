#!/usr/bin/env bash
# Shared helpers for WishOn harness scripts. Source it, don't run it.
# Compatible with macOS bash 3.2 (no associative arrays).

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROJECT="$ROOT/WishOn.xcodeproj"
MODULES_DIR="$ROOT/WishOn/Modules"
HARNESS_DIR="$ROOT/.harness"
DERIVED_DATA="$HARNESS_DIR/DerivedData"
SOURCE_PACKAGES="$HARNESS_DIR/SourcePackages"
RESULTS_DIR="$HARNESS_DIR/results"
SIM_NAME="${WISHON_SIM_NAME:-WishOn-iPhone}"

mkdir -p "$RESULTS_DIR"

if [ -t 1 ]; then
  C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_BOLD=$'\033[1m'; C_RESET=$'\033[0m'
else
  C_RED=""; C_GREEN=""; C_YELLOW=""; C_BOLD=""; C_RESET=""
fi

log()  { printf '%s==>%s %s\n' "$C_BOLD" "$C_RESET" "$*"; }
warn() { printf '%sWARN%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '%sERROR%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }
pass() { printf '%sPASS%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
fail() { printf '%sFAIL%s %s\n' "$C_RED" "$C_RESET" "$*"; }

# ---------- modules ----------

# All local SPM module names, one per line.
all_modules() {
  find "$MODULES_DIR" -name Package.swift -not -path "*/.build/*" -not -path "*/.swiftpm/*" \
    | while read -r p; do basename "$(dirname "$p")"; done | sort
}

# Absolute directory of a module by name.
module_path() {
  local name="$1" p
  p="$(find "$MODULES_DIR" -type d -name "$name" -not -path "*/.build/*" -maxdepth 3 | head -n1)"
  [ -n "$p" ] && [ -f "$p/Package.swift" ] || die "Unknown module: $name (known: $(all_modules | tr '\n' ' '))"
  echo "$p"
}

# True if the module has a Tests/ folder with Swift files.
module_has_tests() {
  local p; p="$(module_path "$1")"
  [ -d "$p/Tests" ] && [ -n "$(find "$p/Tests" -name '*.swift' | head -n1)" ]
}

# Test target names of a module (folders under Tests/).
module_test_targets() {
  local p; p="$(module_path "$1")"
  [ -d "$p/Tests" ] || return 0
  find "$p/Tests" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort
}

# Local modules that $1 depends on directly (via .package(path:)).
module_deps() {
  local p; p="$(module_path "$1")"
  grep -oE '\.package\(path: *"[^"]+"' "$p/Package.swift" | sed -E 's/.*"([^"]+)"/\1/' \
    | while read -r rel; do basename "$rel"; done
}

# Modules that depend on $1, transitively (excluding $1).
module_dependents() {
  local target="$1" changed=1 result="" m
  local frontier=" $target "
  while [ $changed -eq 1 ]; do
    changed=0
    for m in $(all_modules); do
      case "$frontier" in *" $m "*) continue ;; esac
      for d in $(module_deps "$m"); do
        case "$frontier" in *" $d "*)
          frontier="$frontier$m "; result="$result $m"; changed=1; break ;;
        esac
      done
    done
  done
  echo "$result" | tr ' ' '\n' | sed '/^$/d' | sort -u
}

# ---------- simulator ----------

sim_udid() {
  xcrun simctl list devices available | grep -E "^ +$SIM_NAME \(" | head -n1 \
    | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/'
}

require_sim() {
  local udid; udid="$(sim_udid)"
  [ -n "$udid" ] || die "Simulator '$SIM_NAME' not found. Run scripts/bootstrap.sh"
  echo "$udid"
}

# Use as: dest="$(destination)" || exit 1
destination() {
  local udid; udid="$(require_sim)" || exit 1
  echo "platform=iOS Simulator,id=$udid"
}

# ---------- xcodebuild ----------

# run_xcodebuild <label> <xcodebuild args...>
# Full log -> .harness/results/<label>.log, result bundle -> .harness/results/<label>.xcresult.
# Console shows a compact view (xcbeautify if installed). Returns xcodebuild's status.
run_xcodebuild() {
  local label="$1"; shift
  local logf="$RESULTS_DIR/$label.log" bundle="$RESULTS_DIR/$label.xcresult" status=0
  rm -rf "$bundle"
  log "xcodebuild [$label] (log: ${logf#$ROOT/})"
  if command -v xcbeautify >/dev/null 2>&1; then
    local xcb_flags=(--quieter)
    [ -t 1 ] || xcb_flags+=(--disable-colored-output)
    [ "${HARNESS_VERBOSE:-0}" = "1" ] && xcb_flags=(--quiet)
    set +e
    xcodebuild "$@" -resultBundlePath "$bundle" 2>&1 | tee "$logf" | xcbeautify "${xcb_flags[@]}" \
      | { grep -vE '^(-+ xcbeautify -+|Version: .*|-+)$' || true; }
    status=${PIPESTATUS[0]}
    set -e
  else
    xcodebuild "$@" -resultBundlePath "$bundle" >"$logf" 2>&1 || status=$?
  fi
  if [ $status -ne 0 ]; then
    fail "$label"
    echo "--- first errors (full log: ${logf#$ROOT/}) ---"
    grep -E "error:|: error|Test .* failed|✘|FAILED|issue recorded" "$logf" | grep -v "^note:" | awk '!seen[$0]++' | head -n 25 || true
  else
    pass "$label"
  fi
  return $status
}

common_xcodebuild_flags() {
  echo -derivedDataPath "$DERIVED_DATA" -clonedSourcePackagesDirPath "$SOURCE_PACKAGES" -skipPackagePluginValidation -skipMacroValidation HARNESS_SKIP_LINT=1
}

# print_test_summary <xcresult> — one-line totals plus each failure (target, test, message).
print_test_summary() {
  local bundle="$1"
  [ -d "$bundle" ] || return 0
  xcrun xcresulttool get test-results summary --path "$bundle" 2>/dev/null \
    | /usr/bin/python3 -I "$ROOT/scripts/lib/xcresult_summary.py" || true
}

# changed_files [base] — repo-relative paths changed vs base (default HEAD) plus untracked files.
changed_files() {
  local base="${1:-HEAD}"
  { git -C "$ROOT" diff --name-only "$base" --; git -C "$ROOT" ls-files --others --exclude-standard; } | sort -u
}

# module_of_file <repo-relative path> — module name owning the file, or empty.
module_of_file() {
  local dir="$ROOT/$(dirname "$1")"
  while [ "$dir" != "$ROOT" ] && [ "$dir" != "/" ]; do
    if [ -f "$dir/Package.swift" ]; then basename "$dir"; return 0; fi
    dir="$(dirname "$dir")"
  done
}
