import XCTest

final class JournalHomeUITests: XCTestCase {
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
    private func launchJournal(fiveHundred: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-uiTestStore", "-openLibrary", "-journalHomeFixture"]
        if fiveHundred { app.launchArguments.append("-journalHome500") }
        app.launch()
        XCTAssertTrue(app.staticTexts["Journal"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 8))
        return app
    }

    @MainActor
    func testRowsPinSelectionAndBookShelfUseTheSameEntries() throws {
        let app = launchJournal()
        app.staticTexts["Light in the dark"].tap()
        XCTAssertTrue(app.textFields["journal-editor-title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.textFields["journal-editor-title"].value as? String, "Light in the dark")
        app.buttons["journal-editor-done"].tap()
        let prayer = app.staticTexts["Prayer list"]
        XCTAssertTrue(prayer.waitForExistence(timeout: 5))
        app.cells.containing(.staticText, identifier: "Prayer list").firstMatch.swipeLeft()
        let unpin = app.buttons["Unpin"]
        XCTAssertTrue(unpin.waitForExistence(timeout: 3))
        unpin.tap()
        app.buttons["Pinned"].tap()
        XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Prayer list"].exists)
        app.buttons["All"].tap()
        app.buttons["Sort and view options"].tap()
        app.buttons["Select entries"].tap()
        app.staticTexts["Light in the dark"].tap()
        XCTAssertTrue(app.staticTexts["1 selected"].waitForExistence(timeout: 3))
        app.buttons["Delete"].tap()
        XCTAssertTrue(app.buttons["Delete"].exists)
        if app.buttons["Cancel"].exists {
            app.buttons["Cancel"].tap()
        } else {
            // iOS 27 presents this confirmation as a popover; tapping outside cancels it.
            app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.15)).tap()
        }
        app.buttons["Done"].tap()
        XCTAssertTrue(app.staticTexts["Light in the dark"].exists)
        app.buttons["Sort and view options"].tap()
        app.buttons["Shelves"].tap()
        XCTAssertTrue(app.staticTexts["By book"].waitForExistence(timeout: 5))
        // By book is the first shelf; a real notebook may have the same name/count.
        app.buttons["Genesis, 1 entry"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 5))
        app.buttons["Journals and shelves"].tap()
        let notebook = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'journal-folder-' AND label CONTAINS 'My notes'")).firstMatch
        for _ in 0..<4 {
            if notebook.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(notebook.exists)
        notebook.tap()
        XCTAssertTrue(app.staticTexts["10 entries"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["A quiet moment 1"].exists)
    }

    @MainActor
    func testFiveHundredEntryHomeAndFiltersRemainInteractive() throws {
        let start = Date()
        let app = launchJournal(fiveHundred: true)
        XCTAssertTrue(app.staticTexts["500 entries"].waitForExistence(timeout: 5))
        print("STAGE41 UI launch and visible 500-entry home: \(Date().timeIntervalSince(start)) seconds")
        for title in ["Recently edited", "Pinned", "All"] {
            let began = Date()
            app.buttons[title].tap()
            XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 3))
            print("STAGE41 UI filter \(title), including automation tap: \(Date().timeIntervalSince(began)) seconds")
        }
    }
}
