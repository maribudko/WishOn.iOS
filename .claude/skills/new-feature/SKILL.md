---
name: new-feature
description: Add a new feature package (a screen or flow) to WishOn under WishOn/Modules/Features. Use when a task needs a new WO*Feature SPM package. It covers the package layout, the Xcode project entries a CLI build doesn't check, DI registration, routes from other features, and verification.
---

# New feature package

First check that it really is a new feature. If it is only ever shown from one existing feature, it belongs inside that feature (see AGENTS.md, Module map; that's why the add-a-wish dialog lives in `WONewWishListFeature`).

Below, `X` is the feature name (`Profile`), so the package is `WOXFeature`.

## 1. Package

Create `WishOn/Modules/Features/WOXFeature/` by copying `WOToGiveFeature/Package.swift`. Rename the package, product and targets. It must have:

- `// swift-tools-version: 5.7` and `platforms: [.iOS(.v16)]`.
- Dependencies only on Core: `../../Core/WODesign`, `../../Core/WOCore`, `../../Core/WOResources`, Swinject. Add `../../Core/DependencyInjection` only if the feature resolves something itself. **Never another feature**: `scripts/check-architecture.sh` fails on it.
- A test target `WOXFeatureTests` depending on `WOXFeature`.

Sources go in `Sources/WOXFeature/`, tests in `Tests/WOXFeatureTests/` (Swift Testing: `import Testing`, `@Test`, `#expect`).

## 2. Layers

Follow AGENTS.md, Feature pattern. Copy the shape from `WONewWishListFeature`:

- `XStateMachine`: state and transitions, no SwiftUI.
- `XStateFactory`: machine state into view state. Strings come from `L10n` (skill `add-string`).
- `XViewModel`: `ObservableObject`, publishes `viewState`.
- `XView`: renders `viewState`. No literals: use `WODesign` tokens and `AccessibilityIdentifiers`.
- `XModule: BaseSwiftUIModule` and `XAssembly` (Swinject) register the pieces above.

Data goes through a UseCase protocol and `WishListRepositoryProtocol` (or a new repository protocol in WOCore with a fake next to `FakeWishListRepository`).

## 3. Xcode project (`WishOn.xcodeproj/project.pbxproj`)

A CLI build does **not** catch mistakes here, so do all of it.

1. **Exclude the package from the app sources.** Add `Modules/Features/WOXFeature,` to the `membershipExceptions` of the set `Exceptions for "WishOn" folder in "WishOn" target`, in alphabetical order. Without it, Xcode compiles `Package.swift` into the app ("Unable to resolve module dependency: 'PackageDescription'"). `scripts/check-project.sh` checks this.
2. **Link the product to each app target that imports it** (`WishOn` in `WishOnApp.swift`/`AppRoutes.swift`, `PreviewHost` in `PreviewHost/*.swift`). Each target needs four entries, modelled on the existing `WOToGiveFeature` ones:
   - a `PBXBuildFile` (`/* WOXFeature in Frameworks */`, `productRef = <product id>`);
   - that build file in the target's `PBXFrameworksBuildPhase` `files`;
   - the product id in the target's `packageProductDependencies`;
   - an `XCSwiftPackageProductDependency` block with `productName = WOXFeature;`.

   Pick new 24-hex-digit IDs and check that `grep` doesn't find them in the file yet. A product that comes in only through another package's dependencies may build today and break when that dependency is removed (this happened with To Give in #41).

## 4. Wiring

- Register `XAssembly()` in `WishOnApp.registerAssemblies()` and in `PreviewHostApp.init()`.
- If another feature opens this one, don't import it there. That feature declares a closure in its `XRoutes` struct (see `WishListsRoutes`). The app fills it in `WishOn/Sources/App/AppRoutes.swift` and in the mirror `PreviewHost/AppRoutes.swift`.
- Results come back through closures (see `WishListSaveHandler`).
- Switching root screens (Login vs main) stays in `WishOnApp`.

## 5. Schemes, PreviewHost, docs

- `scripts/gen-schemes.sh`: adds the test target to the shared `PackageTests` scheme. The schemes are generated; never edit them by hand (a hook blocks it).
- Give the screen a PreviewHost entry, a UI test and a screenshot: skill `preview-screen`.
- Add the package to the module tree in `README.md`, and to the feature list in AGENTS.md (Module map).

## 6. Verify

```
scripts/check.sh            # project + architecture checks, lint, tests, both app builds
scripts/test.sh WOXFeature
scripts/ui-test.sh <XViewTests>
scripts/screenshot.sh <screen>   # then look at the PNG
```

Then tell the user to quit Xcode (⌘Q) and reopen it before building there: an open Xcode doesn't reload the package exceptions.
