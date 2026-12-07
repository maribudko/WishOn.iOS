//
//  ScreenshotTests.swift
//  PreviewHostUITests
//
//  Screenshots of each screen for looking at the layout, run by scripts/screenshot.sh.
//  They check nothing about behaviour and are skipped in normal UI test runs.
//

import XCTest
import WOCore

final class ScreenshotTests: XCTestCase {

    private var environment: [String: String] { ProcessInfo.processInfo.environment }

    override func setUpWithError() throws {
        // scripts/screenshot.sh sets this (as TEST_RUNNER_WISHON_SCREENSHOTS) for its runs only.
        try XCTSkipUnless(environment["WISHON_SCREENSHOTS"] == "1", "Run through scripts/screenshot.sh")
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    func testRoot() throws {
        snap("root", arguments: [Constants.wishListRootScreen, Constants.showcaseData],
             waitFor: { $0.staticTexts[AccessibilityIdentifiers.wishListsLabel] })
    }

    func testRootEmpty() throws {
        snap("root-empty", arguments: [Constants.wishListRootScreen, Constants.emptyWishLists],
             waitFor: { $0.staticTexts[AccessibilityIdentifiers.emptyWishList] })
    }

    func testNewWishList() throws {
        snap("new-wishlist", arguments: [Constants.newWishListScreen, Constants.showcaseData],
             waitFor: { $0.staticTexts[AccessibilityIdentifiers.newWishListLabel] })
    }

    func testAddItem() throws {
        snap("add-item", arguments: [Constants.addNewItemScreen],
             waitFor: { $0.textFields[AccessibilityIdentifiers.addNewItemName] })
    }

    func testLogin() throws {
        snap("login", arguments: [Constants.loginScreen],
             waitFor: { $0.buttons[AccessibilityIdentifiers.googleAuthButton] })
    }

    func testToGive() throws {
        snap("to-give", arguments: [Constants.toGiveScreen],
             waitFor: { $0.staticTexts[AccessibilityIdentifiers.toGiveLabel] })
    }

    /// Launches PreviewHost on a screen, waits until it is on screen, and attaches a screenshot
    /// named "<screen>-<variant>" (variant from WISHON_SCREENSHOT_VARIANT, e.g. "light" or "dark-large").
    private func snap(_ screen: String, arguments: [String], waitFor element: (XCUIApplication) -> XCUIElement) {
        let app = XCUIApplication()
        app.launchArguments = arguments
        if environment["WISHON_LARGE_TEXT"] == "1" {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
        }
        app.launch()

        let marker = element(app)
        let onScreen = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: marker)
        XCTAssertEqual(XCTWaiter().wait(for: [onScreen], timeout: 10), .completed, "\(screen) did not appear")

        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "\(screen)-\(environment["WISHON_SCREENSHOT_VARIANT"] ?? "light")"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
