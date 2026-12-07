# WishOn

**WishOn** is an iOS client for personal and event wishlists.

## Status

Early MVP / prototype. Google Sign-In and viewing wishlists from Firestore work; saving wishlist/wish, Apple Sign-In, profile, calendar, and To Give are partial or stubs. Task backlog: [Issues](https://github.com/maribudko/WishOn.iOS/issues).

## Tech stack

| | |
|---|---|
| UI | SwiftUI |
| Language | Swift |
| Modules | Local SPM packages |
| Backend | Firebase Auth + Cloud Firestore |
| Sign-in | Google Sign-In (Apple Sign-In button exists; logic is TODO) |
| DI | Swinject (`DependencyInjection`) |
| Other | SwiftGen (`WOResources`), SwiftLint |

Feature pattern: **StateMachine → StateFactory → ViewModel → View** (plus UseCase / Repository for wishlists).

## Module layout

```
WishOn (app) / PreviewHost
├── Modules/Core
│   ├── DependencyInjection   — AppAssembler, Swinject
│   ├── WOCore                — models, Auth, WishListRepository
│   ├── WODesign              — design tokens and reusable views
│   └── WOResources           — L10n, Assets (SwiftGen)
└── Modules/Features
    ├── WOLoginFeature
    ├── WOWishListsRootFeature
    ├── WONewWishListFeature
    └── WOToGiveFeature
```

App entry: `WishOn/Sources/App/WishOnApp.swift`.  
UI-test host: `PreviewHost`.

## Open and build

1. Clone the repo and open `WishOn.xcodeproj` in **Xcode** (current Xcode targeting ~iOS 18.x for the app).
2. Wait for SPM to resolve (Firebase, GoogleSignIn, Swinject, and local packages).
3. Select the **WishOn** scheme and a simulator or device, then Run.

### Firebase

`WishOn/GoogleService-Info.plist` is already in the repository (normal for Firebase iOS clients). It is client config for the Firebase project `wishonapp`, not a server secret. Safe use still requires correct **Firestore Security Rules** and Auth in the Firebase Console. Do not commit service accounts, CI tokens, or other credentials.

## Command line (harness)

Build and test without opening Xcode. Same commands for people, agents and CI. Outputs (DerivedData, logs, `.xcresult`) go to `.harness/` (git-ignored).

| Command | What it does |
|---|---|
| `scripts/bootstrap.sh` | Checks Xcode, installs swiftlint/swiftgen/xcbeautify, creates the `WishOn-iPhone` simulator, resolves packages |
| `scripts/check.sh` | **Definition of Done**: `check-project.sh` + `check-architecture.sh` + lint changed files + `test-changed.sh` |
| `scripts/check-project.sh` | Project checks a CLI build misses (every package under `WishOn/Modules` excluded from the app target) |
| `scripts/check-architecture.sh` | Module rules: no feature depends on another feature, Core depends on no feature (`Package.swift` and `import`) |
| `scripts/test-changed.sh [--base origin/main] [--dry-run]` | Tests changed modules and their dependents; builds WishOn/PreviewHost if affected |
| `scripts/test.sh all \| <Module>... \| --only <Target/Suite/test>` | SPM module unit tests (shared `PackageTests` scheme) |
| `scripts/ui-test.sh [--repeat N] [TestClass[/test]]` | PreviewHost UI tests; `--repeat N` runs them up to N times and stops at the first failure (flakiness check) |
| `scripts/screenshot.sh [screen…] [--dark] [--large]` | Screenshots of PreviewHost screens with realistic fake data, saved to `.harness/screenshots/` |
| `scripts/build.sh [WishOn \| PreviewHost \| <Module> \| all]` | Compile check |
| `scripts/lint.sh [--all] [--strict] [files...]` | SwiftLint (fails on errors) |
| `scripts/gen.sh` | SwiftGen for `WOResources` |
| `scripts/gen-schemes.sh` | Regenerates `PackageTests` / `PreviewHost` shared schemes (run after adding a module or test target) |

Step-by-step procedures for agents live in `.claude/skills/` (new feature package, PreviewHost screen, strings and assets).

Claude Code hooks (`.claude/settings.json`, scripts in `scripts/hooks/`) block edits to protected files, lint each edited Swift file, and run the project and architecture checks before the agent finishes.

`HARNESS_VERBOSE=1` shows full xcbeautify output; `WISHON_SIM_NAME` overrides the simulator.
The in-build SwiftLint phase is skipped when `HARNESS_SKIP_LINT=1` (the scripts set it and lint via `scripts/lint.sh`).

## What works / what does not

**Present in code:** Google Login, root wishlists screen (Firestore), New Wishlist / Add Wish forms, To Give UI, design system, unit tests in SPM packages, PreviewHost UI tests.

**Not ready yet:** end-to-end save of wishlist/wish from the UI, Apple Sign-In, profile and calendar, real To Give data, CI.

## Repository

[maribudko/WishOn.iOS](https://github.com/maribudko/WishOn.iOS)
