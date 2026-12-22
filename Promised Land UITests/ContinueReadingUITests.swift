import XCTest

final class ContinueReadingUITests: XCTestCase {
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
    private func launchIsland() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestStore", "-skipOnboarding", "-quiet", "-seed", "john:1-3"]
        app.launch()
        return app
    }

    @MainActor
    private func expectChapter(_ chapter: Int, in app: XCUIApplication) {
        let start = app.buttons["Start reading"]
        if start.waitForExistence(timeout: 3) { start.tap() }
        XCTAssertTrue(app.buttons["John \(chapter). Switch chapter"].waitForExistence(timeout: 8))
    }

    @MainActor
    func testContinueButtonOpensNextChapter() throws {
        let app = launchIsland()
        let button = app.buttons["island-continue-reading"]
        XCTAssertTrue(button.waitForExistence(timeout: 15))
        XCTAssertEqual(button.label, "Continue reading John 4")
        button.tap()
        expectChapter(4, in: app)
    }

    @MainActor
    func testReadLinkOpensRequestedChapter() throws {
        let app = launchIsland()
        XCTAssertTrue(app.buttons["island-continue-reading"].waitForExistence(timeout: 15))
        app.open(try XCTUnwrap(URL(string: "promisedland://read/john/3")))
        expectChapter(3, in: app)
    }

    @MainActor
    func testContinueWaitsUntilGrowthCaptionClears() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-uiTestStore", "-skipOnboarding", "-quiet",
            "-gardenSeenChapters", "0", "-islandProgressSeen", "",
            "-seed", "genesis:1", "exodus:1", "leviticus:1", "numbers:1",
            "deuteronomy:1", "joshua:1", "judges:1", "john:1-3"
        ]
        app.launch()
        let skip = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Skip'")).firstMatch
        XCTAssertTrue(skip.waitForExistence(timeout: 15))
        XCTAssertFalse(app.buttons["island-continue-reading"].exists)
        skip.tap()
        XCTAssertTrue(app.buttons["island-continue-reading"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.buttons["island-continue-reading"].label, "Continue reading John 4")
    }

    @MainActor
    func testLinkClosesEditorAndKeepsDraft() throws {
        let app = launchIsland()
        XCTAssertTrue(app.buttons["island-continue-reading"].waitForExistence(timeout: 15))
        XCUIDevice.shared.system.open(try XCTUnwrap(URL(string: "promisedland://journal/new")))
        let title = app.textFields["journal-editor-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        title.tap()
        title.typeText("Kept when opening a chapter")
        XCTAssertEqual(title.value as? String, "Kept when opening a chapter")
        // XCUIApplication.open launches a clean instance; the system opens a link in this running app.
        XCUIDevice.shared.system.open(try XCTUnwrap(URL(string: "promisedland://read/john/3")))
        expectChapter(3, in: app)
        app.buttons["Back to Library"].tap()
        let journals = app.buttons["Your journals"]
        XCTAssertTrue(journals.waitForExistence(timeout: 5))
        journals.tap()
        XCTAssertTrue(app.staticTexts["Kept when opening a chapter"].waitForExistence(timeout: 5))
    }
}
