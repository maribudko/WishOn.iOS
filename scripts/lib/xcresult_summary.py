"""Print a compact summary of `xcresulttool get test-results summary` JSON read from stdin."""
import json
import sys

try:
    s = json.load(sys.stdin)
except Exception:
    sys.exit(0)

print("Tests: %s passed, %s failed, %s skipped -> %s" % (
    s.get("passedTests", 0), s.get("failedTests", 0), s.get("skippedTests", 0), s.get("result")))
for f in s.get("testFailures", [])[:30]:
    print("  x %s / %s: %s" % (f.get("targetName", ""), f.get("testName", ""), (f.get("failureText") or "").strip()))
