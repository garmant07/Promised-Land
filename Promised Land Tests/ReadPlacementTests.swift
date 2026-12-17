import Foundation
import SwiftData
import Testing
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct ReadPlacementTests {
    private func memoryContainer() throws -> ModelContainer {
        try ModelContainer(for: Schema(AppSchema.models),
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func square(x: Int, y: Int, size: Int) -> Set<Island.Tile> {
        Set((y..<y + size).flatMap { row in
            (x..<x + size).map { Island.Tile(x: $0, y: row) }
        })
    }

    private func gap(from spot: (x: Int, y: Int), size: Int, to occupied: Set<Island.Tile>) -> Int? {
        let candidate = square(x: spot.x, y: spot.y, size: size)
        guard candidate.isDisjoint(with: occupied) else { return nil }
        let distances = candidate.flatMap { tile in
            occupied.map { other in abs(tile.x - other.x) + abs(tile.y - other.y) }
        }
        return distances.min().map { max(0, $0 - 1) }
    }

    private func edgeShare(from spot: (x: Int, y: Int), size: Int, occupied: Set<Island.Tile>) -> Int {
        let rows = (spot.y - 4...spot.y + size + 3).map { row in
            (spot.x..<spot.x + size).filter { occupied.contains(Island.Tile(x: $0, y: row)) }.count
        }
        let columns = (spot.x - 4...spot.x + size + 3).map { column in
            (spot.y..<spot.y + size).filter { occupied.contains(Island.Tile(x: column, y: $0)) }.count
        }
        return max(rows.max() ?? 0, columns.max() ?? 0)
    }

    @Test("Nearest core gap uses the existing Manhattan edge formula")
    func nearestCoreGapFormula() {
        let occupied = square(x: 0, y: 0, size: 5)
        #expect(IslandCoreGap.gap(from: (x: 5, y: 0), size: 5, to: occupied) == 0)
        #expect(IslandCoreGap.gap(from: (x: 6, y: 0), size: 5, to: occupied) == 1)
        #expect(IslandCoreGap.gap(from: (x: 10, y: 0), size: 5, to: occupied) == 5)
        #expect(IslandCoreGap.gap(from: (x: 11, y: 0), size: 5, to: occupied) == 6)
    }

    @Test("Nearest core gap covers Library and book footprints")
    func nearestCoreGapFootprints() {
        let library = square(x: 0, y: 0, size: 3)
        let book = square(x: 4, y: 0, size: 5)
        #expect(IslandCoreGap.gap(from: (x: 3, y: 0), size: 3, to: library) == 0)
        #expect(IslandCoreGap.gap(from: (x: 8, y: 0), size: 5, to: library) == 5)
        #expect(IslandCoreGap.gap(from: (x: 9, y: 0), size: 5, to: book) == 0)
    }

    @Test("Nearest core gap returns nil without another tile")
    func nearestCoreGapWithoutNeighbour() {
        #expect(IslandCoreGap.gap(from: (x: 0, y: 0), size: 5, to: []) == nil)
    }

    @Test("Nearest core gap uses Manhattan distance for diagonal cores")
    func nearestCoreGapDiagonal() {
        let occupied = square(x: 0, y: 0, size: 1)
        #expect(IslandCoreGap.gap(from: (x: 2, y: 2), size: 1, to: occupied) == 3)
    }

    @Test("Dragged draft gap flag is true above five and false at five")
    func draggedDraftGapFlag() {
        let sizes = ["genesis": 5, IslandPlacement.libraryKey: 3]
        let gapSixDraft = [
            "genesis": IslandPlacement(x: 0, y: 0),
            IslandPlacement.libraryKey: IslandPlacement(x: 11, y: 0)
        ]
        let gapFiveDraft = [
            "genesis": IslandPlacement(x: 0, y: 0),
            IslandPlacement.libraryKey: IslandPlacement(x: 10, y: 0)
        ]

        let gapSixFlag = IslandCoreGap.gap(for: "genesis", in: gapSixDraft, sizes: sizes).map { $0 > 5 } ?? false
        let gapFiveFlag = IslandCoreGap.gap(for: "genesis", in: gapFiveDraft, sizes: sizes).map { $0 > 5 } ?? false

        #expect(gapSixFlag)
        #expect(!gapFiveFlag)
    }

    @Test("Tidy-up saves a result even when its gap is beyond five cells")
    func tidyUpResultBeyondLimitIsSaved() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let placements = [
            "genesis": IslandPlacement(x: 0, y: 0, moved: true),
            IslandPlacement.libraryKey: IslandPlacement(x: 11, y: 0)
        ]
        let sizes = ["genesis": 5, IslandPlacement.libraryKey: 3]
        #expect(IslandCoreGap.gap(for: "genesis", in: placements, sizes: sizes) == 6)
        context.savePlacements(placements)
        let saved = try context.fetch(FetchDescriptor<PlacedItem>())
        #expect(saved.first { $0.key == "genesis" }?.x == 0)
        #expect(saved.first { $0.key == "genesis" }?.y == 0)
        #expect(saved.first { $0.key == IslandPlacement.libraryKey }?.x == 11)
    }

    @Test("New spots keep a one-to-three-cell gap")
    func gapRules() {
        let occupied = square(x: 0, y: 0, size: 5)
        let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 1)
        #expect(spot != nil)
        #expect(spot.flatMap { gap(from: $0, size: 5, to: occupied) }.map { (1...3).contains($0) } == true)
    }

    @Test("Close placements do not use zero-offset alignment")
    func sameLineRule() {
        let occupied = square(x: 0, y: 0, size: 5)
        guard let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 2),
              let distance = gap(from: spot, size: 5, to: occupied) else {
            Issue.record("expected a placement")
            return
        }
        if distance < 3 {
            #expect(spot.x != 0 && spot.y != 0)
        }
    }

    @Test("New spots share at least three edge cells")
    func edgeSharing() {
        let occupied = square(x: 0, y: 0, size: 5)
        guard let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 3) else {
            Issue.record("expected a placement")
            return
        }
        #expect(edgeShare(from: spot, size: 5, occupied: occupied) >= 3)
    }

    @Test("Saved occupied cores are not overlapped")
    func savedTilesAreOccupied() {
        let occupied = square(x: 0, y: 0, size: 5).union(square(x: 12, y: 0, size: 5))
        guard let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 4) else {
            Issue.record("expected a placement")
            return
        }
        #expect(square(x: spot.x, y: spot.y, size: 5).isDisjoint(with: occupied))
    }

    @Test("A seed makes placement repeatable")
    func seededPlacementRepeats() {
        let occupied = square(x: 0, y: 0, size: 5)
        let first = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 42)
        let second = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 42)
        #expect(first?.x == second?.x)
        #expect(first?.y == second?.y)
    }

    @Test("No spot is returned when no neighbour can share an edge")
    func noResult() {
        #expect(IslandPlacer.findSpot(occupied: [Island.Tile(x: 0, y: 0)], footprintSize: 5, seed: 5) == nil)
    }

    @Test("The first counted chapter saves one tile and later chapters do not duplicate it")
    func firstReadCreatesOneSavedTile() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        context.recordRead("genesis", 1, checked: true)
        context.placeBookIfNeeded("genesis", seed: 11)
        let first = try #require(try context.fetch(FetchDescriptor<PlacedItem>()).first { $0.key == "genesis" })
        let position = (first.x, first.y)

        context.recordRead("genesis", 2, checked: true)
        context.placeBookIfNeeded("genesis", seed: 12)
        let items = try context.fetch(FetchDescriptor<PlacedItem>()).filter { $0.key == "genesis" }
        #expect(items.count == 1)
        #expect(items[0].x == position.0)
        #expect(items[0].y == position.1)
    }

    @Test("Backfill saves missing books in read order and is idempotent")
    func backfillIsIdempotent() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        context.insert(ChapterRead(bookID: "genesis", chapterNumber: 1, date: Date(timeIntervalSince1970: 1)))
        context.insert(ChapterRead(bookID: "exodus", chapterNumber: 1, date: Date(timeIntervalSince1970: 2)))
        context.insert(ChapterRead(bookID: "leviticus", chapterNumber: 1, date: Date(timeIntervalSince1970: 3)))
        context.insert(PlacedItem(key: "exodus", x: 100, y: 101, moved: true))
        try context.save()

        IslandBackfill.run(context)
        let first = try context.fetch(FetchDescriptor<PlacedItem>()).sorted { $0.key < $1.key }
        #expect(first.map(\.key) == ["exodus", "genesis", "leviticus"])
        #expect(first.first(where: { $0.key == "exodus" }).map { ($0.x, $0.y) }.map { $0.0 } == 100)
        let snapshot = first.map { ($0.key, $0.x, $0.y) }

        IslandBackfill.run(context)
        let second = try context.fetch(FetchDescriptor<PlacedItem>()).sorted { $0.key < $1.key }
        #expect(second.map { ($0.key, $0.x, $0.y) }.map { $0.0 } == snapshot.map(\.0))
        #expect(second.map { ($0.key, $0.x, $0.y) }.map { $0.1 } == snapshot.map(\.1))
        #expect(second.map { ($0.key, $0.x, $0.y) }.map { $0.2 } == snapshot.map(\.2))
    }
}
