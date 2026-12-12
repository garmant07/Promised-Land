import Foundation
import Testing
import SwiftUI
@testable import Promised_Land

/// Keyboard handling for iPad (DESIGN_SPEC §11): plain names, no clashing keys, hold-to-finish by key.
struct KeyboardShortcutTests {
    private func clashes(_ group: [ShortcutSpec]) -> Bool {
        for (index, spec) in group.enumerated() {
            for other in group[(index + 1)...] where spec.key == other.key && spec.modifiers == other.modifiers { return true }
        }
        return false
    }

    @Test("No two shortcuts in one place share a key")
    func noClashes() {
        #expect(!clashes(Shortcuts.reader))
        #expect(!clashes(Shortcuts.questions))
        #expect(!clashes(Shortcuts.searchResults))
    }

    @Test("Every shortcut has a plain name for the ⌘-hold overlay")
    func plainNames() {
        let all = Shortcuts.reader + Shortcuts.questions + Shortcuts.searchResults + Shortcuts.note
        for spec in all {
            #expect(!spec.title.isEmpty)
            #expect(spec.title.first?.isUppercase == true)
            #expect(!spec.title.contains("⌘") && !spec.title.contains("⇧"))
        }
    }

    @Test("The reader has the keys the spec lists")
    func readerKeys() {
        #expect(Shortcuts.pageDown.key == .space && Shortcuts.pageDown.modifiers.isEmpty)
        #expect(Shortcuts.pageUp.key == .space && Shortcuts.pageUp.modifiers == .shift)
        #expect(Shortcuts.previousChapter.key == .leftArrow && Shortcuts.nextChapter.key == .rightArrow)
        #expect(Shortcuts.search.key == "f" && Shortcuts.search.modifiers == .command)
        #expect(Shortcuts.back.key == "[" && Shortcuts.back.modifiers == .command)
        #expect(Shortcuts.escapeBack.key == .escape)
        #expect(Shortcuts.saveNote.key == .return && Shortcuts.saveNote.modifiers == .command)
        #expect(Shortcuts.answers.map(\.key) == [KeyEquivalent("1"), "2", "3", "4"])
    }

    @Test("Scrolling by a key stays inside the text")
    func scrollClamps() {
        let top = KeyScroll.target(offset: -50, delta: -400, contentHeight: 5000, viewportHeight: 800, insetTop: 50, insetBottom: 0)
        #expect(top == -50)
        let bottom = KeyScroll.target(offset: 4100, delta: 700, contentHeight: 5000, viewportHeight: 800, insetTop: 50, insetBottom: 0)
        #expect(bottom == 4200)
        let middle = KeyScroll.target(offset: 1000, delta: KeyScroll.pageDelta(viewportHeight: 800), contentHeight: 5000,
                                      viewportHeight: 800, insetTop: 50, insetBottom: 0)
        #expect(middle == 1704)
        // A short chapter that fits does not move.
        #expect(KeyScroll.target(offset: -50, delta: 300, contentHeight: 300, viewportHeight: 800, insetTop: 50, insetBottom: 0) == -50)
    }

    @Test("← and → step through chapters and on into the next or earlier book")
    func chapterStepping() {
        let step = ChapterStepper.step(bookID: "genesis", chapter: 5, by: 1)
        #expect(step?.bookID == "genesis" && step?.chapter == 6)
        let last = BibleCatalog.book(id: "genesis")!.chapterCount
        let across = ChapterStepper.step(bookID: "genesis", chapter: last, by: 1)
        #expect(across?.bookID == "exodus" && across?.chapter == 1)
        let back = ChapterStepper.step(bookID: "exodus", chapter: 1, by: -1)
        #expect(back?.bookID == "genesis" && back?.chapter == last)
        #expect(ChapterStepper.step(bookID: "genesis", chapter: 1, by: -1) == nil)
        let books = BibleCatalog.books
        #expect(ChapterStepper.step(bookID: books.last!.id, chapter: books.last!.chapterCount, by: 1) == nil)
    }

    @Test("↑ ↓ in search results stop at both ends")
    func searchMove() {
        #expect(SearchKeyMove.index(current: nil, delta: 1, count: 5) == 0)
        #expect(SearchKeyMove.index(current: nil, delta: -1, count: 5) == 4)
        #expect(SearchKeyMove.index(current: 4, delta: 1, count: 5) == 4)
        #expect(SearchKeyMove.index(current: 0, delta: -1, count: 5) == 0)
        #expect(SearchKeyMove.index(current: 2, delta: 1, count: 5) == 3)
    }

    @Test("Holding a key finishes once")
    func keyHoldFinishesOnce() {
        var hold = KeyHoldTracker()
        let r39084 = hold.keyDown()
        #expect(r39084)
        let r99943 = hold.keyDown()
        #expect(!r99943)          // key repeat or a second key does not start another hold
        let r51279 = hold.complete()
        #expect(r51279)
        let r95406 = hold.complete()
        #expect(!r95406)         // never twice
        let r12184 = hold.keyDown()
        #expect(!r12184)          // and no new hold after finishing
    }

    @Test("Letting go, losing focus or leaving the app cancels the hold with no finish")
    func keyHoldCancels() {
        var hold = KeyHoldTracker()
        let r39084 = hold.keyDown()
        #expect(r39084)
        let r27973 = hold.cancel()
        #expect(r27973)
        let r3337 = hold.complete()
        #expect(!r3337)
        let r16028 = hold.keyDown()
        #expect(r16028)           // a fresh hold can start again
        let r51279 = hold.complete()
        #expect(r51279)
        var idle = KeyHoldTracker()
        let r11936 = idle.cancel()
        #expect(!r11936)
        let r87473 = idle.complete()
        #expect(!r87473)
    }

    @Test("A key hold and the existing touch hold share one finish")
    func keyAndTouchShareOneFinish() {
        var touch = HoldToFinishState()
        var key = KeyHoldTracker()
        let r24324 = touch.begin(readingTimerEnabled: false, canFinish: true)
        #expect(r24324)
        let r56426 = key.keyDown()
        #expect(r56426)
        let r57791 = touch.complete()
        #expect(r57791)         // the finger finishes first
        let r30131 = touch.complete()
        #expect(!r30131)        // the key's timer cannot finish again
        let r26364 = touch.begin(readingTimerEnabled: false, canFinish: true)
        #expect(!r26364)
    }

    @Test("A held key cannot finish a chapter that is not ready")
    func notReady() {
        var touch = HoldToFinishState()
        let r22602 = touch.begin(readingTimerEnabled: true, canFinish: false)
        #expect(!r22602)
    }
}
