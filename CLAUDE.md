@AGENTS.md

## Claude Code specifics

- The shell may be zsh: run harness scripts as `scripts/x.sh` (they have a bash shebang), not by sourcing them.
- Hooks in `.claude/settings.json` (scripts in `scripts/hooks/`) run on their own:
  - editing a protected file (`GoogleService-Info.plist`, SwiftGen `Generated/*.swift`, the generated shared schemes) is denied with what to do instead;
  - after each edit of a Swift file, SwiftLint errors in that file come back to you: fix the code;
  - before you finish, if `WishOn/` or the Xcode project changed, `check-project.sh` and `check-architecture.sh` run, and a failure sends you back to fix it.
  They don't replace `scripts/check.sh`: tests and builds still run only there.
- Project skills in `.claude/skills/` (`new-feature`, `preview-screen`, `add-string`) load when a task matches them; use them instead of improvising those steps.
- `gh` has several accounts on this machine. Before any PR or issue operation, make sure `maribudko` is active: `gh auth switch --user maribudko`.
