import Testing
import Foundation
import CoreGraphics
import SwiftUI
@testable import Promised_Land

@MainActor
struct GenesisSceneTests {
    private let sceneBookIDs = [
        "genesis", "exodus", "leviticus", "numbers", "deuteronomy", "joshua", "judges",
        "ruth", "1samuel", "2samuel", "1kings", "2kings", "1chronicles", "2chronicles",
        "ezra", "nehemiah", "esther", "job"
    ]

    @Test("Every scene's land selects its own Place")
    func sceneLandSelectsBook() {
        for bookID in sceneBookIDs {
            let book = BibleCatalog.book(id: bookID)!
            let island = Island.single(bookID: bookID, distinct: book.chapterCount, totalReads: book.chapterCount)
            let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 4)
            let plot = island.plots[0]
            let point = layout.point(CGFloat(plot.x) + 0.5, CGFloat(plot.y) + 0.5)
            guard let hit = IslandHitTester.hit(point: point, layout: layout, items: island.items, plots: island.plots) else {
                Issue.record("\(bookID) land did not select an item")
                continue
            }
            #expect(island.items[hit].source.bookID == bookID)
            if case .place = island.items[hit].source {
                // Scene books use their ordinary Place pieces for land selection.
            } else {
                Issue.record("\(bookID) land selected a non-Place item")
            }
        }
    }
}
