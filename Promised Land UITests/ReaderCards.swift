import XCTest

/// Gets past the reader's opening cards ("How reading works", then the tap tip). Both are optional:
/// each is closed only if it shows up within `timeout`. Once tapped, each must be gone.
extension XCUIApplication {
    @MainActor
    func passReaderCards(timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        tapStartReading(timeout: timeout, file: file, line: line)
        closeReaderTip(timeout: timeout, file: file, line: line)
    }

    /// "Start reading": wait until it can be tapped and has stopped sliding up, so the tap isn't lost mid-animation.
    @MainActor
    func tapStartReading(timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let start = buttons["Start reading"]
        guard start.waitForExistence(timeout: timeout) else { return }
        XCTAssertTrue(waitUntilSettled(start, timeout: 5), "Start reading never settled", file: file, line: line)
        start.tap()
        XCTAssertTrue(start.waitForNonExistence(timeout: 5), "Start reading is still showing", file: file, line: line)
    }

    /// "Close tip": tap the real ×. XCTest can report the whole tip card as this button's frame; then the ×
    /// is 32 pt in from the card's top-right corner (a 32 pt button inside 16 pt of padding).
    @MainActor
    func closeReaderTip(timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) {
        let close = buttons["Close tip"]
        guard close.waitForExistence(timeout: timeout) else { return }
        XCTAssertTrue(waitUntilSettled(close, timeout: 5), "The tip never settled", file: file, line: line)
        let frame = close.frame
        if frame.width > 60 || frame.height > 60 {
            close.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: frame.width - 32, dy: 32)).tap()
        } else {
            close.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(close.waitForNonExistence(timeout: 5), "The tip is still showing", file: file, line: line)
    }

    /// Hittable, with the same frame on two reads in a row (a card still moving reports a new frame each time).
    @MainActor
    private func waitUntilSettled(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        let deadline = Date.now.addingTimeInterval(timeout)
        var last: CGRect?
        while Date.now < deadline {
            if element.exists, element.isHittable {
                let frame = element.frame
                if frame == last { return true }
                last = frame
            } else {
                last = nil
            }
            // Let the app draw another few frames before reading again.
            RunLoop.current.run(until: Date.now.addingTimeInterval(0.1))
        }
        return false
    }
}
