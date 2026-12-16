import Foundation
import Testing

struct ReadPlacementTests {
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
        #expect(IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 42).map { ($0.x, $0.y) }
                == IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 42).map { ($0.x, $0.y) })
    }

    @Test("No spot is returned when no neighbour can share an edge")
    func noResult() {
        #expect(IslandPlacer.findSpot(occupied: [Island.Tile(x: 0, y: 0)], footprintSize: 5, seed: 5) == nil)
    }
}
