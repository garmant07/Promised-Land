import Testing
import SwiftUI
@testable import Promised_Land

/// Round 4: the reader's back always lands on the Library. The Library is the root of every
/// reading stack; a chapter opened straight from the island, a Place or the Library's Continue
/// card is pushed on top of it, so popping to the root reveals the Library.
@MainActor
struct ReaderBackTests {
    @Test func libraryOpenedNormallyHasNothingPushed() {
        #expect(LibraryHubView.initialPath(startAt: nil).isEmpty)
    }

    @Test func chapterOpenedFromTheIslandSitsOnTopOfTheLibrary() {
        // Island Next/Continue card, a Place, an Insight "Read" link and the -openChapter route
        // all open `.chapter(ref)`, which is now the Library with exactly one screen pushed.
        let path = LibraryHubView.initialPath(startAt: ChapterRef(bookID: "psalms", chapter: 1))
        #expect(path.count == 1)
    }

    @Test func everyEntryPointOpensTheSameChapterOnTheLibrary() {
        for book in BibleCatalog.books.prefix(5) {
            let path = LibraryHubView.initialPath(startAt: ChapterRef(bookID: book.id, chapter: 1))
            #expect(path.count == 1, "\(book.id) should open over the Library, not a book page")
        }
    }
}
