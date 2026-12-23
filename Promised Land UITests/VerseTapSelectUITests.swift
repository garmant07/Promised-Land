import XCTest

/// Tap-to-select with real touches. `-selectVerses` would skip the tap rules, so this test never uses it.
/// The app (DEBUG only, "-exposeVerseTargets") puts an invisible marker over the first words of each verse
/// so the test knows where to tap; the markers take no touches, so the tap lands on the real text.
final class VerseTapSelectUITests: XCTestCase {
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
    func testTappingVersesSelectsThemAndTheBarShowsTheReference() throws {
        let app = launchReader()

        let reference = app.staticTexts["action-bar-reference"]
        let expected = ["Genesis 1:1", "Genesis 1:1, 3", "Genesis 1:1, 3, 12", "Genesis 1:1, 3, 12, 31"]

        for (verse, wanted) in zip([1, 3, 12, 31], expected) {
            tapVerse(verse, in: app)
            XCTAssertTrue(reference.waitForExistence(timeout: 5), "The action bar should show after tapping verse \(verse)")
            XCTAssertEqual(reference.label, wanted, "Action bar reference after tapping verse \(verse)")
        }

        // Tapping a selected verse again deselects it.
        tapVerse(12, in: app)
        XCTAssertEqual(reference.label, "Genesis 1:1, 3, 31")
    }

    @MainActor
    private func launchReader() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-uiTestStore", "-resetTips", "-openChapter", "genesis:1", "-exposeVerseTargets"]
        app.launch()
        let start = app.buttons["Start reading"]
        if start.waitForExistence(timeout: 5) { start.tap() }
        // The first-time tip sits over the first lines (as in the mockup); close it like a reader would.
        let close = app.buttons["Close tip"]
        if close.waitForExistence(timeout: 5) { close.tap() }
        return app
    }

    /// Press and hold a verse: Apple's menu opens with Copy, Share…, Note and a Deep Dive row.
    /// A hold on an unselected verse acts on that verse only; a hold on a selected verse acts on the whole selection.
    @MainActor
    func testHoldMenuActsOnTheVerseOrOnTheSelection() throws {
        let app = launchReader()
        let reference = app.staticTexts["action-bar-reference"]

        // XCTest can finish waiting for idle after the two-second toast is gone.
        // Wait for dismissal and verify the actual clipboard through the DEBUG marker.
        func copyFromMenu(_ expected: String) {
            let menuCopy = app.buttons.matching(NSPredicate(format: "label == 'Copy' AND identifier != 'action-bar-Copy'")).firstMatch
            XCTAssertTrue(menuCopy.wait(for: \.isHittable, toEqual: true, timeout: 5))
            menuCopy.tap()
            XCTAssertTrue(menuCopy.waitForNonExistence(timeout: 5))
            let copied = app.descendants(matching: .any).matching(
                NSPredicate(format: "identifier == 'copied-verse-text' AND label CONTAINS %@", " — \(expected) ")
            ).firstMatch
            XCTAssertTrue(copied.waitForExistence(timeout: 5), "Copy should include \(expected)")
        }

        // Hold verse 3 with nothing selected: the menu is for verse 3 alone, and nothing becomes selected.
        holdVerse(3, in: app)
        XCTAssertTrue(app.buttons["Copy"].waitForExistence(timeout: 5), "The hold should open the menu")
        XCTAssertTrue(app.buttons["Share…"].exists)
        XCTAssertTrue(app.buttons["Note"].exists)
        // Genesis 1:3 has no Deep Dive entry, so the row is there but greyed out ("Coming soon").
        let dive = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Deep Dive'")).firstMatch
        XCTAssertTrue(dive.exists, "The menu should end with a Deep Dive row")
        XCTAssertFalse(dive.isEnabled, "Deep Dive should be disabled where there is nothing to open")
        copyFromMenu("Genesis 1:3")
        XCTAssertFalse(reference.exists, "Holding an unselected verse must not select it")

        // Select verses 1 and 3, then hold verse 3: the menu is for the whole selection.
        tapVerse(1, in: app)
        tapVerse(3, in: app)
        XCTAssertEqual(reference.label, "Genesis 1:1, 3")
        holdVerse(3, in: app)
        copyFromMenu("Genesis 1:1, 3")
    }

    @MainActor
    func testHoldingSecondPoetryLineCopiesWholeVerse() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-skipOnboarding", "-uiTestStore", "-resetTips", "-openChapter", "psalms:6",
                               "-exposeVerseTargets", "-bible.translation", "ASV", "-reader.layout", "paragraphs"]
        app.launch()
        let start = app.buttons["Start reading"]
        if start.waitForExistence(timeout: 5) { start.tap() }
        let close = app.buttons["Close tip"]
        if close.waitForExistence(timeout: 5) { close.tap() }
        let continuation = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'verse-1-continuation-'")).firstMatch
        XCTAssertTrue(continuation.waitForExistence(timeout: 10))
        continuation.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["Copy"].waitForExistence(timeout: 5))
        app.buttons["Copy"].tap()
        let copied = app.descendants(matching: .any)["copied-verse-text"]
        XCTAssertTrue(copied.waitForExistence(timeout: 5))
        let expected = "O Jehovah, rebuke me not in thine anger, Neither chasten me in thy hot displeasure. — Psalm 6:1 ASV"
        XCTAssertEqual(copied.label, expected)
        tapVerse(1, in: app)
        app.buttons["action-bar-Copy"].tap()
        XCTAssertTrue(copied.waitForExistence(timeout: 5))
        XCTAssertEqual(copied.label, expected)
    }

    @MainActor
    private func holdVerse(_ verse: Int, in app: XCUIApplication) {
        scrollToVerse(verse, in: app)
        app.descendants(matching: .any)["verse-\(verse)"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 1.2)
    }

    @MainActor
    func testNoteMarkShowsExactGappedReferenceAndOpensJournalEditor() throws {
        let app = launchReader()
        tapVerse(3, in: app)
        tapVerse(5, in: app)
        app.buttons["action-bar-Note"].tap()
        let note = app.textViews["Your note"]
        XCTAssertTrue(note.waitForExistence(timeout: 5))
        note.tap()
        note.typeText("Words from the reader")
        app.buttons["Save note"].tap()
        scrollToVerse(5, in: app)
        let mark = app.descendants(matching: .any)["note-mark-5"]
        XCTAssertTrue(mark.waitForExistence(timeout: 5))
        XCTAssertEqual(app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'note-mark-'")).count, 1)
        mark.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let header = app.staticTexts["verse-notes-reference"]
        XCTAssertTrue(header.waitForExistence(timeout: 5))
        XCTAssertEqual(header.label, "NOTES · GENESIS 1:3, 5")
        XCTAssertTrue(app.staticTexts["journal-quote-reference"].exists)
        let page = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'verse-note-'")).firstMatch
        XCTAssertTrue(page.waitForExistence(timeout: 5))
        page.tap()
        let title = app.textFields["journal-editor-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        title.tap()
        title.typeText("Light in the dark")
        let text = app.textViews["journal-editor-text"]
        text.tap()
        text.typeText(" More thoughts")
        app.buttons["journal-editor-done"].tap()
        XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 5))
        page.tap()
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.value as? String, "Light in the dark")
        XCTAssertTrue((text.value as? String ?? "").contains("More thoughts"))
        XCTAssertTrue(app.staticTexts["journal-edited"].exists)
    }

    @MainActor
    func testGappedVerseNoteCanBeTitledEditedAndReopenedFromJournal() throws {
        let app = launchReader()
        tapVerse(3, in: app)
        tapVerse(5, in: app)
        app.buttons["action-bar-Note"].tap()
        let note = app.textViews["Your note"]
        XCTAssertTrue(note.waitForExistence(timeout: 5))
        note.tap()
        note.typeText("My first words")
        app.buttons["Save note"].tap()
        let back = app.buttons["Back to Library"]
        if back.waitForExistence(timeout: 2) {
            back.tap()
        } else {
            // Scrolling to verse 5 can hide the reader's bars; its edge swipe still goes back.
            let window = app.windows.firstMatch
            window.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.45))
                .press(forDuration: 0.1, thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.45)))
        }
        let journals = app.buttons["Your journals"]
        XCTAssertTrue(journals.waitForExistence(timeout: 5))
        journals.tap()
        let entry = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'journal-entry-'")).firstMatch
        XCTAssertTrue(entry.waitForExistence(timeout: 5))
        entry.tap()
        let reference = app.staticTexts["journal-editor-quote-reference"]
        XCTAssertTrue(reference.waitForExistence(timeout: 5))
        XCTAssertEqual(reference.label, "GENESIS 1:3, 5 · ASV")
        let title = app.textFields["journal-editor-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        title.tap()
        title.typeText("Light in the dark")
        let text = app.textViews["journal-editor-text"]
        text.tap()
        text.typeText(" More thoughts")
        app.buttons["journal-editor-done"].tap()
        XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 5))
        entry.tap()
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.value as? String, "Light in the dark")
        XCTAssertTrue((text.value as? String ?? "").contains("More thoughts"))
        XCTAssertTrue(app.staticTexts["journal-edited"].exists)
        text.tap()
        text.typeText(" Saved in background")
        // Background saves use the same draft and cannot create a duplicate page.
        XCUIDevice.shared.press(.home)
        app.activate()
        app.buttons["journal-editor-done"].tap()
        XCTAssertTrue(app.staticTexts["1 entry"].waitForExistence(timeout: 5), "Background saves must not create duplicate entries")
        XCTAssertTrue(app.staticTexts["Light in the dark"].waitForExistence(timeout: 5))
        entry.tap()
        XCTAssertTrue(text.waitForExistence(timeout: 5))
        XCTAssertTrue((text.value as? String ?? "").contains("Saved in background"))
        text.tap()
        text.typeText(" Saved on dismissal")
        let window = app.windows.firstMatch
        window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08))
            .press(forDuration: 0.1, thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85)))
        let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: title)
        XCTAssertEqual(XCTWaiter.wait(for: [dismissed], timeout: 5), .completed, "The swipe must actually dismiss the editor")
        XCTAssertTrue(entry.waitForExistence(timeout: 5))
        entry.tap()
        XCTAssertTrue(text.waitForExistence(timeout: 5))
        XCTAssertTrue((text.value as? String ?? "").contains("Saved on dismissal"))
    }

    /// Scrolls until the verse's marker is in the upper part of the window (clear of the action bar), then taps it.
    /// Rows load lazily, so when the marker isn't there the loaded markers say which way to go.
    @MainActor
    private func tapVerse(_ verse: Int, in app: XCUIApplication) {
        scrollToVerse(verse, in: app)
        app.descendants(matching: .any)["verse-\(verse)"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    @MainActor
    private func scrollToVerse(_ verse: Int, in app: XCUIApplication) {
        let marker = app.descendants(matching: .any)["verse-\(verse)"]
        let window = app.windows.firstMatch
        let height = window.frame.height
        for _ in 0..<40 {
            if marker.exists, marker.frame.midY > height * 0.12, marker.frame.midY < height * 0.5 { break }
            let towardsTop: Bool   // true: the text has to move up (read on); false: back towards the start
            if marker.exists {
                towardsTop = marker.frame.midY >= height * 0.5
            } else {
                let loaded = loadedVerses(in: app)
                towardsTop = (loaded.max() ?? 0) < verse
            }
            // Drag above the action bar (it doesn't scroll), slowly and with a hold, so nothing flings on.
            let from = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: towardsTop ? 0.55 : 0.2))
            let to = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: towardsTop ? 0.2 : 0.55))
            from.press(forDuration: 0.1, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.4)
        }
        XCTAssertTrue(marker.exists, "Verse \(verse) never came on screen. Markers: \(loadedVerses(in: app)), window height \(height)")
    }

    @MainActor
    private func loadedVerses(in app: XCUIApplication) -> [Int] {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'verse-'"))
            .allElementsBoundByIndex.compactMap { Int($0.identifier.dropFirst(6)) }
    }
}
