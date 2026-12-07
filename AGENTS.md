# AGENTS.md

Instructions for coding agents (Claude Code, Cursor, Codex, Copilot…) working on WishOn, an iOS wishlist app. SwiftUI, local SPM modules, Firebase Auth + Firestore, Swinject DI. Product overview: `README.md`.

## Verify every change

Run from the repo root. First time on a machine: `scripts/bootstrap.sh`.

- `scripts/check.sh` is the Definition of Done for any change. It checks the project file (`scripts/check-project.sh`) and the module rules below (`scripts/check-architecture.sh`), lints changed files, tests the changed modules and every module that depends on them, and builds WishOn and PreviewHost when they're affected.
- `check.sh` only sees uncommitted changes. To verify a whole branch after committing, run `scripts/lint.sh --base main` and `scripts/test-changed.sh --base main`.
- `scripts/ui-test.sh [Class[/test]]`: also run this when you change a screen, an accessibility identifier, or PreviewHost.
- `scripts/screenshot.sh [screen…] [--dark] [--large]`: when you change layout, take screenshots and look at them before reporting done (screens: root, root-empty, new-wishlist, add-item, login, to-give). They land in `.harness/screenshots/`. The root and New Wishlist screens use realistic fakes (`ShowcaseFakeWishListRepository`: photo covers of different shapes, long names); tests pass while layout bugs show only on a screenshot.
- Narrower loops: `scripts/test.sh <Module>…`, `scripts/build.sh <Module|WishOn|PreviewHost>`, `scripts/lint.sh`.
- Full logs and `.xcresult` bundles land in `.harness/results/`. Read them only when the summary isn't enough.
- Never report a change as done with red output. If something was already failing before your change, say so.

## Module map

```
WishOn/Modules/
  Core/WOResources          L10n + Assets (SwiftGen), SF Symbol names. Depends on nothing.
  Core/WOCore               Models (WishList, Wish), repositories + fakes, auth, validators,
                            AccessibilityIdentifiers. → WOResources, Firebase
  Core/WODesign             Design tokens, reusable views, UI state types (IconState,
                            TextFieldState), BaseSwiftUIModule. → WOCore, WOResources
  Core/DependencyInjection  AppAssembler (Swinject) + DIResolver
  Features/WO*Feature       One feature per package (Login, WishListsRoot, NewWishList, ToGive)
```

- Dependencies go Features → Core, never Core → Features.
- **No Feature → Feature dependencies**, in `Package.swift` or as `import`. A feature that opens screens of other features declares what it needs as a `XRoutes` struct of closures (see `WishListsRoutes`) and takes it in its Assembly's init. The app fills it in (`WishOn/Sources/App/AppRoutes.swift`, mirrored in `PreviewHost/AppRoutes.swift`). Results come back through closures too (e.g. `WishListSaveHandler`). Only the app and PreviewHost import concrete features. `scripts/check-architecture.sh` fails on a Feature → Feature or Core → Feature dependency.
  - Switching between Login and the wishlists is the app's job (`WishOnApp`, driven by `CurrentUserManager.isLoggedIn`). Features don't present the app's root screens.
- Before splitting code into a new package, check that it is used on its own. Two "features" that are only ever shown together are one feature (that's why the add-a-wish dialog lives in `WONewWishListFeature`).
- App entry is `WishOn/Sources/App/WishOnApp.swift`: it registers assemblies and switches between Login and WishLists. Keep app-target code minimal; logic belongs in modules.
- `PreviewHost/` is a separate app that renders each screen with fakes for UI tests. It never talks to Firebase.

## Step-by-step procedures

Before one of these tasks, read the matching file. They are plain Markdown, written as Claude Code skills, and any agent can follow them.

- `.claude/skills/new-feature/SKILL.md`: add a feature package (Xcode project entries, DI, routes, schemes).
- `.claude/skills/preview-screen/SKILL.md`: show a screen in PreviewHost with a UI test and a screenshot.
- `.claude/skills/add-string/SKILL.md`: add text, an image or an SF Symbol through WOResources / SwiftGen.

## Feature pattern

Every feature uses the same layers. Copy them from an existing feature (`WONewWishListFeature` is the most complete):

- `XStateMachine`: owns mutable screen state, validation and the transitions between states. No SwiftUI.
- `XStateFactory`: maps machine state to an immutable view state (localized strings, icons).
- `XViewModel` (`ObservableObject`): calls the state machine, then publishes `viewState = stateFactory.make(from: stateMachine.state)`. Talks to data through a UseCase (protocol plus an Interactor, as in `WishListsInteractor`), and the UseCase uses a `WishListRepositoryProtocol`.
- `XView`: renders the view state and forwards user actions to the ViewModel. It holds no business logic.
- `XModule: BaseSwiftUIModule` + `XAssembly`: registers everything in Swinject. Register the assembly in both `WishOnApp` and `PreviewHostApp`.

## Conventions

- **Strings and assets:** only through `L10n.*` / `Assets.*`. Add strings to `WOResources/.../en.lproj/Localizable.strings`, then run `scripts/gen.sh`. Never edit `Generated/*.swift` by hand.
- **No literals in views:** no hard-coded strings, colors or numbers.
  - Text through `L10n`, accessibility IDs through `AccessibilityIdentifiers`.
  - Colors, paddings and sizes through `WODesign` tokens (`HomeGridPalette`, `AppDimensions`, `AppPaddings`, `AppRadiuses`, `AppShadows`, `AppOpacityLevels`). Add a token if one is missing.
- **Accessibility IDs:** define them in `WOCore/AccessibilityIdentifiers.swift` and use them both in the view and in the UI test. Every interactive element a test touches needs one.
- **Tests:**
  - Module unit tests use Swift Testing (`import Testing`, `@Test`, `#expect`) and live in the module's `Tests/`. Use fakes (`FakeWishListRepository`, `EmptyFakeWishListRepository`), never Firebase.
  - UI tests use XCTest in `PreviewHostUITests/`. A new screen gets a `PreviewScreen` case, a launch argument in `PreviewHost/Constants.swift`, and a test class.
  - UI tests force portrait in `setUp`. Wait for elements (`waitForExistence`, or a hittable predicate after navigation) instead of sleeping.
  - Type with `field.tapAndType("text", in: app)` (`PreviewHostUITests/XCUIElement+Typing.swift`), never `tap()` + `typeText()`: typing while the keyboard slides in loses characters. Don't end typed text with `"\n"` to close the keyboard: the last key can be lost. Assert the field's value after typing when the test depends on it.
  - No fixed sleeps in unit tests either: if the code under test is synchronous with fakes, assert right away; if it is really asynchronous, poll for the condition with a timeout.
  - A new or changed UI test must pass `scripts/ui-test.sh --repeat 10 <Class/test>` before it is done. A test that failed once and passes on a rerun is flaky, not fixed: find the cause (the `.xcresult` holds a screenshot, a screen recording and the UI hierarchy at the failure).
- **SwiftLint:** config is `.swiftlint.yml`. Never add `swiftlint:disable`: fix the code (e.g. split a long view into subviews). If a rule seems wrong, ask the user; project-wide changes go in `.swiftlint.yml`.

## Don't

- Edit `WishOn.xcodeproj/project.pbxproj` unless the task needs a project change (new target, build setting, new package). Prefer changes inside SPM packages.
- Add a package under `WishOn/Modules` without also adding it to the WishOn target's `membershipExceptions` in `project.pbxproj` (`WishOn/` is a synchronized folder; otherwise Xcode compiles the package's `Package.swift` into the app). `scripts/check-project.sh` catches a missing entry, CLI builds don't. When adding or removing a package, tell the user to quit and reopen Xcode: an open Xcode doesn't reload the exceptions.
- Commit `xcuserdata/`, per-module `Package.resolved`, or `.harness/`. Do commit `WishOn.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` when app dependencies change.
- Touch `GoogleService-Info.plist`, or add any credentials, service accounts or tokens.
- Edit the shared `PackageTests` / `PreviewHost` schemes by hand. They're generated by `scripts/gen-schemes.sh`; rerun it after adding a module or a test target.

## Git and PRs

- Branch from `main` with a type prefix: `feat/`, `fix/`, `chore/`, `docs/`, `refactor/`, `test/`, then a kebab-case summary (`fix/preview-host-ui-tests`).
- Commit subjects are a plain sentence in the imperative, ending with a period ("Show a loading state on the home grid."). Put the why in the body.
- PRs target `main` in `maribudko/WishOn.iOS` (remote `origin`) and are opened from the `maribudko` GitHub account. They're merged with a merge commit. The PR description says what was tested and how.
- Keep unrelated changes in separate branches.
