//
//  PreviewHostUITests.swift
//  PreviewHostUITests
//
//  Created by Mari Budko on 18.07.2025.
//

import XCTest
import WOCore

final class WishListsRootViewTests: XCTestCase {
    
    private var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        // Layout assumes portrait; the simulator may be left rotated.
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launchArguments.append(Constants.wishListRootScreen)
        app.launch()
    }
    
    func testEmptyWishListVisible() throws {
        app.terminate()
        app.launchArguments.append(Constants.emptyWishLists)
        app.launch()

        let emptyLabel = app.staticTexts[AccessibilityIdentifiers.emptyWishList]
        XCTAssertTrue(emptyLabel.waitForExistence(timeout: 2.0), "Empty list should be shown.")
    }
    
    func testCalendarButtonExists() throws {
        let button = app.buttons[AccessibilityIdentifiers.showCalendarButton]
        XCTAssertTrue(button.exists, "Calendar button should exist.")
    }
    
    func testMenuButtonExists() throws {
        let button = app.buttons[AccessibilityIdentifiers.showMenuButton]
        XCTAssertTrue(button.exists, "Menu button should exist.")
    }
    
    func testAddButtonExists() throws {
        let button = app.buttons[AccessibilityIdentifiers.addWishlistButton]
        XCTAssertTrue(button.exists, "Add button should exist.")
    }
    
    func testToGiveButtonExists() throws {
        let button = app.buttons[AccessibilityIdentifiers.showToGiveViewButton]
        XCTAssertTrue(button.exists, "ToGive button should exist.")
    }
    
    func testAddWishListButtonNavigatesToWishListView() {
        let button = app.buttons[AccessibilityIdentifiers.addWishlistButton]
        XCTAssertTrue(button.exists, "Add button should exist.")
        
        button.tap()
        chooseWishlistType()
        
        let newWishListTextField = app.staticTexts[AccessibilityIdentifiers.newWishListLabel]
        let exists = newWishListTextField.waitForExistence(timeout: 2.0)
        
        debugPrint(app.debugDescription)
        
        XCTAssertTrue(exists, "Should navigate to NewWishList screen.")
    }
    
    func testToGiveButtonNavigatesToToGiveView() {
        let button = app.buttons[AccessibilityIdentifiers.showToGiveViewButton]
        XCTAssertTrue(button.exists, "ToGive button should exist.")
        
        button.tap()

        let toGiveContent = app.scrollViews[AccessibilityIdentifiers.toGiveLabel]
        let exists = toGiveContent.waitForExistence(timeout: 2.0)
        
        XCTAssertTrue(exists, "Should navigate to ToGive screen.")
    }
    
    func testNewWishListSaveButtonNavigatesBack() {
        let button = app.buttons[AccessibilityIdentifiers.addWishlistButton]
        XCTAssertTrue(button.exists, "Add button should exist.")
        
        button.tap()
        chooseWishlistType()
        
        let newWishListTextField = app.staticTexts[AccessibilityIdentifiers.newWishListLabel]
        let exists = newWishListTextField.waitForExistence(timeout: 2.0)
        
        XCTAssertTrue(exists, "Should navigate to NewWishList screen.")
        
        // Saving requires a name.
        let nameField = app.textFields[AccessibilityIdentifiers.newWishListName]
        XCTAssertTrue(nameField.waitForExistence(timeout: 2))
        // No "\n": Return pressed milliseconds after the last key closed the keyboard before
        // that key reached the field ("Part"). Save is reachable with the keyboard up.
        nameField.tapAndType("Party", in: app)
        XCTAssertEqual(nameField.value as? String, "Party", "The whole name should have been typed.")
        
        let saveButton = app.buttons[AccessibilityIdentifiers.newWishListSaveButton]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        // The push animation may still be running; tap only once the button is on screen.
        let hittable = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: saveButton)
        XCTAssertEqual(XCTWaiter().wait(for: [hittable], timeout: 5), .completed, "Save button should become tappable.")
        saveButton.tap()
        
        let rootViewLabel = app.staticTexts[AccessibilityIdentifiers.wishListsLabel]
        if !rootViewLabel.waitForExistence(timeout: 5) {
            let screenshot = XCUIScreen.main.screenshot()
            let attachment = XCTAttachment(screenshot: screenshot)
            attachment.lifetime = .keepAlways
            add(attachment)
            XCTFail("Expected rootViewLabel did not appear")
        }
    }
    
    /// The "+" button opens a menu to pick what to create.
    private func chooseWishlistType() {
        let wishlistType = app.buttons[AccessibilityIdentifiers.addWishlistTypeButton]
        XCTAssertTrue(wishlistType.waitForExistence(timeout: 2.0), "Create menu should offer a wishlist.")
        wishlistType.tap()
    }

    override func tearDownWithError() throws {
        app = nil
    }
}
