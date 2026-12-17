import XCTest

/// Every way to make a journal entry must keep what was typed: title only, text only, or both.
final class JournalCreationUITests: XCTestCase {
    override func setUpWithError() throws {
        #if !targetEnvironment(simulator)
        throw XCTSkip("UI tests run only on a Simulator to protect device data.")
        #endif
        #if !DEBUG
        throw XCTSkip("UI tests require DEBUG isolated storage.")
        #endif
        continueAfterFailure = false
    }

    @MainActor
    private func launchEmptyJournal() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-uiTestStore", "-openLibrary"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Journal"].waitForExistence(timeout: 8))
        return app
    }

    /// Opens the editor from the home's New entry button, types, and taps Done.
    @MainActor
    private func newEntry(_ app: XCUIApplication, title: String?, text: String?) {
        app.buttons["New entry"].tap()
        let titleField = app.textFields["journal-editor-title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5))
        if let title { titleField.tap(); titleField.typeText(title) }
        if let text {
            let body = app.textViews["journal-editor-text"]
            body.tap(); body.typeText(text)
        }
        app.buttons["journal-editor-done"].tap()
        XCTAssertFalse(titleField.waitForExistence(timeout: 2))
    }

    @MainActor
    func testHomeNewEntryKeepsTitleOnlyTextOnlyAndBoth() throws {
        let app = launchEmptyJournal()
        newEntry(app, title: "Zebra crossing", text: nil)
        XCTAssertTrue(app.staticTexts["1 entry"].waitForExistence(timeout: 5), "Title-only entry was dropped")
        XCTAssertTrue(app.staticTexts["Zebra crossing"].exists)
        newEntry(app, title: nil, text: "Only words here")
        XCTAssertTrue(app.staticTexts["2 entries"].waitForExistence(timeout: 5), "Text-only entry was dropped")
        XCTAssertTrue(app.staticTexts["Only words here"].exists)
        newEntry(app, title: "Both title", text: "And both words")
        XCTAssertTrue(app.staticTexts["3 entries"].waitForExistence(timeout: 5), "Title+text entry was dropped")
        XCTAssertTrue(app.staticTexts["Both title"].exists)
    }

    @MainActor
    func testNewEntryInsideAJournalKeepsTitleOnlyTextOnlyAndBoth() throws {
        let app = launchEmptyJournal()
        newEntry(app, title: "Seed", text: "first")
        XCTAssertTrue(app.staticTexts["1 entry"].waitForExistence(timeout: 5))
        app.buttons["Journals and shelves"].tap()
        let notebook = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'journal-folder-' AND label CONTAINS 'My notes'")).firstMatch
        XCTAssertTrue(notebook.waitForExistence(timeout: 5))
        notebook.tap()
        XCTAssertTrue(app.staticTexts["1 entry"].waitForExistence(timeout: 5))
        newEntry(app, title: "Inside title only", text: nil)
        XCTAssertTrue(app.staticTexts["2 entries"].waitForExistence(timeout: 5), "Title-only entry in a journal was dropped")
        newEntry(app, title: nil, text: "Inside text only")
        XCTAssertTrue(app.staticTexts["3 entries"].waitForExistence(timeout: 5), "Text-only entry in a journal was dropped")
        newEntry(app, title: "Inside both", text: "Inside both words")
        XCTAssertTrue(app.staticTexts["4 entries"].waitForExistence(timeout: 5), "Title+text entry in a journal was dropped")
    }

    @MainActor
    func testContinueOnANewPageKeepsThePage() throws {
        let app = launchEmptyJournal()
        newEntry(app, title: "Page one", text: "First page words")
        XCTAssertTrue(app.staticTexts["Page one"].waitForExistence(timeout: 5))
        app.staticTexts["Page one"].tap()
        XCTAssertTrue(app.textFields["journal-editor-title"].waitForExistence(timeout: 5))
        app.descendants(matching: .any).matching(NSPredicate(format: "label == 'More page options'")).firstMatch.tap()
        app.buttons["Continue on a new page"].tap()
        let page = app.textViews.matching(NSPredicate(
            format: "label == 'Journal text' AND identifier != 'journal-editor-text'")).firstMatch
        XCTAssertTrue(page.waitForExistence(timeout: 5))
        page.tap(); page.typeText("Second page words")
        app.buttons["Save page"].tap()
        XCTAssertTrue(app.staticTexts["2 entries"].waitForExistence(timeout: 8), "The continued page was dropped")
    }

    /// The reader title survives saving and reopening in the journal editor.
    @MainActor
    func testReaderNoteAppearsInTheJournal() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-uiTestStore", "-resetTips", "-openChapter", "genesis:1", "-exposeVerseTargets"]
        app.launch()
        let start = app.buttons["Start reading"]
        if start.waitForExistence(timeout: 5) { start.tap() }
        let close = app.buttons["Close tip"]
        if close.waitForExistence(timeout: 5) { close.tap() }
        let marker = app.descendants(matching: .any)["verse-1"]
        XCTAssertTrue(marker.waitForExistence(timeout: 8))
        marker.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        app.buttons["action-bar-Note"].tap()
        let note = app.textViews["Your note"]
        XCTAssertTrue(note.waitForExistence(timeout: 5))
        let save = app.buttons["Save note"]
        XCTAssertFalse(save.isEnabled)
        note.tap(); note.typeText("x")
        XCTAssertFalse(save.isEnabled)
        let title = app.textFields["reader-note-title"]
        title.tap(); title.typeText("Light in the dark")
        XCTAssertTrue(save.isEnabled)
        app.buttons["Save note"].tap()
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
        XCTAssertTrue(app.staticTexts["1 entry"].waitForExistence(timeout: 8), "The reader note was dropped")
        app.staticTexts["Light in the dark"].tap()
        let savedTitle = app.textFields["journal-editor-title"]
        XCTAssertTrue(savedTitle.waitForExistence(timeout: 5))
        XCTAssertEqual(savedTitle.value as? String, "Light in the dark")
        XCTAssertEqual(app.textViews["journal-editor-text"].value as? String, "x")
    }
}

extension JournalCreationUITests {
    /// The search screen must stay open until Cancel is tapped.
    @MainActor
    func testSearchStaysOpenUntilCancel() throws {
        let app = launchEmptyJournal()
        newEntry(app, title: "Light in the dark", text: "words")
        app.buttons["journal-search-open"].tap()
        let field = app.textFields["journal-search-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.typeText("light")
        XCTAssertTrue(app.staticTexts["journal-search-count"].waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 30)
        XCTAssertTrue(field.exists, "Search closed by itself")
        XCTAssertTrue(app.staticTexts["journal-search-count"].exists)
        app.buttons["journal-search-cancel"].tap()
        XCTAssertTrue(app.buttons["journal-search-open"].waitForExistence(timeout: 5))
    }
}
