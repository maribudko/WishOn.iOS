---
name: preview-screen
description: Make a WishOn screen available in PreviewHost (rendered with fakes, no Firebase) so it gets UI tests and screenshots. Use when adding a new screen, or when a screen has no PreviewHost entry, UI test or screenshot yet.
---

# Screen in PreviewHost, UI tests and screenshots

PreviewHost is a separate app that shows one screen at a time, chosen by a launch argument, with fake data. UI tests and `scripts/screenshot.sh` both drive it. Below, the screen is `Profile`.

## 1. PreviewHost

1. `PreviewHost/PreviewScreen.swift`: add `case ProfileView`.
2. `PreviewHost/Constants.swift`: add `static let profileScreen = "PROFILE_SCREEN"`. This file is shared with the UI test target (pbxproj membership exception), so tests use the same constant.
3. `PreviewHost/UITestHelper.swift`: add the constant to the array in `screenFromLunchArguments()` and a `case Constants.profileScreen: return .ProfileView`.
4. `PreviewHost/PreviewHost.swift`:
   - in `content(for:)`, build the view with fakes, as `getWishListRootView()` does. Use a fake repository from WOCore (`FakeWishListRepository`, `EmptyFakeWishListRepository`, `ShowcaseFakeWishListRepository` for realistic data), never Firebase;
   - pass `routes: .app` where the feature takes routes;
   - add a `#Preview("ProfileView")` at the bottom;
   - if the feature's assembly is needed (something resolves from DI), it must also be registered in `PreviewHostApp.init()`.
5. If PreviewHost imports a new feature package, PreviewHost must link it (skill `new-feature`, section 3).

## 2. Accessibility identifiers

Every element a test touches, plus one marker that proves the screen is on screen (usually the title), gets an ID. Define it in `WishOn/Modules/Core/WOCore/Sources/WOCore/AccessibilityIdentifiers.swift` (`public static let profileTitle = "profileTitle"`) and set it in the view with `.accessibilityIdentifier(AccessibilityIdentifiers.profileTitle)`.

## 3. UI test

Add `PreviewHostUITests/ProfileViewTests.swift`, shaped like `WishListsRootViewTests`:

- `setUpWithError`: `continueAfterFailure = false`, then `XCUIDevice.shared.orientation = .portrait`, then launch with `app.launchArguments.append(Constants.profileScreen)`.
- Wait for elements with `waitForExistence(timeout:)`, or a hittable predicate after navigation. Never `sleep`.
- Query by the type the element really is (`app.buttons[...]` for a button with an image, `app.staticTexts[...]` for a label).
- Type with `field.tapAndType("text", in: app)`, not `tap()` + `typeText()`. Don't end the text with `"\n"`.
- Before calling it done, run `scripts/ui-test.sh --repeat 10 ProfileViewTests`: a new test must not be flaky.

## 4. Screenshot

1. `PreviewHostUITests/ScreenshotTests.swift`: add
   ```swift
   func testProfile() throws {
       snap("profile", arguments: [Constants.profileScreen],
            waitFor: { $0.staticTexts[AccessibilityIdentifiers.profileTitle] })
   }
   ```
2. `scripts/screenshot.sh`: add `profile) echo testProfile ;;` to `test_for`, and `profile` to both screen lists (the header comment and the error message).
3. AGENTS.md: add `profile` to the screen list on the `scripts/screenshot.sh` line.

## 5. Verify

```
scripts/ui-test.sh ProfileViewTests
scripts/screenshot.sh profile            # look at .harness/screenshots/profile-light.png
scripts/screenshot.sh profile --large    # accessibility text size
```

Look at each PNG: truncated text, overlaps, things off screen, placeholder text. A green UI test doesn't mean the layout is right.
