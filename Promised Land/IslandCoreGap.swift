import Foundation

/// Measures the empty-cell gap between one core square and the nearest other core.
nonisolated enum IslandCoreGap {
    /// Returns nil when the candidate overlaps the occupied core or has no neighbour.
    ///
    /// The distance is Manhattan distance between every candidate tile and every occupied
    /// tile, minus one, clamped at zero. Diagonal cores therefore use the same Manhattan
    /// distance as horizontal and vertical cores.
    static func gap(from spot: (x: Int, y: Int), size: Int, to occupied: Set<Island.Tile>) -> Int? {
        let candidate = square(x: spot.x, y: spot.y, size: size)
        guard candidate.isDisjoint(with: occupied), !occupied.isEmpty else { return nil }
        let distances = candidate.flatMap { tile in
            occupied.map { other in abs(tile.x - other.x) + abs(tile.y - other.y) }
        }
        return distances.min().map { max(0, $0 - 1) }
    }

    /// Returns the nearest-other-core gap for a placed item.
    static func gap(for key: String, in placements: [String: IslandPlacement]) -> Int? {
        guard let candidate = placements[key], let size = IslandPlacer.size(of: key) else { return nil }
        let occupied = placements.compactMap { otherKey, placement -> (placement: IslandPlacement, size: Int)? in
            guard otherKey != key, let otherSize = IslandPlacer.size(of: otherKey) else { return nil }
            return (placement, otherSize)
        }.reduce(into: Set<Island.Tile>()) { result, other in
            result.formUnion(square(x: other.placement.x, y: other.placement.y, size: other.size))
        }
        return gap(from: (candidate.x, candidate.y), size: size, to: occupied)
    }

    private static func square(x: Int, y: Int, size: Int) -> Set<Island.Tile> {
        Set((y..<y + size).flatMap { row in
            (x..<x + size).map { Island.Tile(x: $0, y: row) }
        })
    }
}
