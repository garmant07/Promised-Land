import XCTest

final class JourneyMeetUITests: XCTestCase {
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
    private func element(_ id: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    /// Paul opens with Meet the first time; Next, Next, Start journey shows the map; reopening skips Meet;
    /// the person button brings it back.
    @MainActor
    func testMeetShowsOnceAndReturnsFromPersonButton() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestStore", "-skipOnboarding", "-quiet", "-openJourneys"]
        app.launch()

        // Paul is far down the list; scroll until his row exists.
        let paulRow = element("journey-row-paul", in: app)
        var tries = 0
        while !paulRow.exists && tries < 8 { app.swipeUp(); tries += 1 }
        XCTAssertTrue(paulRow.waitForExistence(timeout: 10))
        paulRow.tap()

        XCTAssertTrue(element("journey-meet", in: app).waitForExistence(timeout: 8), "Meet should open by itself")
        XCTAssertTrue(app.buttons["journey-meet-next"].waitForExistence(timeout: 5))
        app.buttons["journey-meet-next"].tap()
        app.buttons["journey-meet-next"].tap()
        let start = app.buttons["journey-meet-start"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()

        let person = app.buttons["journey-person"]
        XCTAssertTrue(person.waitForExistence(timeout: 8), "the map shows, with the person button")
        XCTAssertFalse(app.buttons["journey-meet-start"].exists)

        // Back to the list and open Paul again: no Meet.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(paulRow.waitForExistence(timeout: 8))
        paulRow.tap()
        XCTAssertTrue(app.buttons["journey-person"].waitForExistence(timeout: 8))
        XCTAssertFalse(element("journey-meet", in: app).exists, "Meet must not reappear")

        app.buttons["journey-person"].tap()
        XCTAssertTrue(element("journey-meet", in: app).waitForExistence(timeout: 8))
        app.buttons["journey-meet-back"].tap()
        XCTAssertTrue(app.buttons["journey-person"].waitForExistence(timeout: 8))
    }

    /// Ruth has no Meet cards: straight to the map, no person button.
    @MainActor
    func testRuthOpensStraightToTheMap() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestStore", "-skipOnboarding", "-quiet", "-openJourneys"]
        app.launch()
        let ruth = element("journey-row-ruth", in: app)
        XCTAssertTrue(ruth.waitForExistence(timeout: 15))
        ruth.tap()
        XCTAssertTrue(app.staticTexts["Ruth's journey"].waitForExistence(timeout: 8))
        XCTAssertFalse(element("journey-meet", in: app).exists)
        XCTAssertFalse(app.buttons["journey-person"].exists)
    }
}
