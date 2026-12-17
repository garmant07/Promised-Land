import XCTest

final class JournalSearchUITests: XCTestCase {
    override func setUpWithError() throws {
        #if !targetEnvironment(simulator)
        throw XCTSkip("UI tests run only on a Simulator to protect device data.")
        #endif
        #if !DEBUG
        throw XCTSkip("UI tests require DEBUG isolated storage.")
        #endif
        continueAfterFailure = false
    }

    /// Writes two verse notes (Genesis 1:1 and 1:2) in the reader, then searches a reference, pins from the swipe,
    /// and finds the entry again under its By book spine.
    @MainActor
    func testTwoNotesSearchReferencePinThenShelvesByBook() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-uiTestStore", "-resetTips", "-openChapter", "genesis:1", "-exposeVerseTargets"]
        app.launch()
        let start = app.buttons["Start reading"]
        if start.waitForExistence(timeout: 5) { start.tap() }
        let close = app.buttons["Close tip"]
        if close.waitForExistence(timeout: 5) { close.tap() }

        writeNote("Beginning words", onVerse: 1, in: app)
        writeNote("Formless words", onVerse: 2, in: app)

        // The note sheet is still closing for a moment; try the reader's Back a few times.
        let journals = app.buttons["Your journals"]
        for _ in 0..<4 where !journals.exists {
            let back = app.buttons["Back to Library"]
            if back.waitForExistence(timeout: 2) {
                back.tap()
            } else {
                let window = app.windows.firstMatch
                window.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.45))
                    .press(forDuration: 0.1, thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.45)))
            }
            _ = journals.waitForExistence(timeout: 3)
        }
        XCTAssertTrue(journals.exists)
        journals.tap()
        XCTAssertTrue(app.staticTexts["2 entries"].waitForExistence(timeout: 8))

        app.buttons["journal-search-open"].tap()
        let field = app.textFields["journal-search-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.typeText("gen 1:2")
        let count = app.staticTexts["journal-search-count"]
        XCTAssertTrue(count.waitForExistence(timeout: 5))
        XCTAssertEqual(count.label, "1 entry")
        XCTAssertTrue(app.staticTexts["Formless words"].exists)
        XCTAssertFalse(app.staticTexts["Beginning words"].exists)
        app.buttons["journal-search-cancel"].tap()

        let cell = app.cells.containing(.staticText, identifier: "Formless words").firstMatch
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        cell.swipeLeft()
        app.buttons["Pin"].tap()
        app.buttons["Pinned"].tap()
        XCTAssertTrue(app.staticTexts["Formless words"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Beginning words"].exists)
        app.buttons["All"].tap()

        app.buttons["Sort and view options"].tap()
        app.buttons["Shelves"].tap()
        XCTAssertTrue(app.staticTexts["By book"].waitForExistence(timeout: 5))
        app.buttons["Genesis, 2 entries"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Formless words"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func writeNote(_ words: String, onVerse verse: Int, in app: XCUIApplication) {
        let marker = app.descendants(matching: .any)["verse-\(verse)"]
        XCTAssertTrue(marker.waitForExistence(timeout: 8))
        marker.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let noteButton = app.buttons["action-bar-Note"]
        XCTAssertTrue(noteButton.waitForExistence(timeout: 5))
        noteButton.tap()
        let note = app.textViews["Your note"]
        XCTAssertTrue(note.waitForExistence(timeout: 5))
        note.tap()
        note.typeText(words)
        app.buttons["Save note"].tap()
        XCTAssertFalse(note.waitForExistence(timeout: 2))
    }
}
