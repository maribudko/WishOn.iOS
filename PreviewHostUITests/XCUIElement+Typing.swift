//
//  XCUIElement+Typing.swift
//  PreviewHostUITests
//

import XCTest

extension XCUIElement {
    /// Taps a text field, waits until the keyboard has finished sliding in, then types.
    ///
    /// `typeText` presses keys at their screen positions. While the keyboard is still
    /// animating, a press can land on the app instead; the app's tap-outside handler then
    /// closes the keyboard and the rest of the text is lost (seen as "P" instead of "Party").
    func tapAndType(_ text: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        tap()
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 5), "The keyboard did not appear", file: file, line: line)
        XCTAssertTrue(keyboard.waitUntilStill(), "The keyboard kept moving", file: file, line: line)
        typeText(text)
    }

    /// Waits until the element's frame stops changing (an animation has ended).
    /// Returns false if it is still moving after `timeout`.
    func waitUntilStill(timeout: TimeInterval = 3, interval: TimeInterval = 0.1) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        var previous = frame
        while Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(interval))
            let current = frame
            if current == previous { return true }
            previous = current
        }
        return false
    }
}
