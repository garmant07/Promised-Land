import Foundation

/// Which of the two viewer-facing edges a land cell owns.
nonisolated enum IslandWallFace: String, Hashable, Sendable {
    case plusI
    case plusJ
}

/// The inherited colour of a wall, based on its owning land cell.
nonisolated enum IslandWallColour: String, Hashable, Sendable {
    case dirt
    case sand
    case blend
}

/// One derived wall on a land cell's front edge. Walls are never persisted.
nonisolated struct IslandWall: Hashable, Sendable {
    let tile: Island.Tile
    let face: IslandWallFace
    let colour: IslandWallColour
}

/// Pure rules for deriving the front-facing terrain walls.
nonisolated enum IslandWallRules {
    /// The tuned wall depth in layout units.
    static func depth(forUnit unit: CGFloat) -> CGFloat {
        14 * unit
    }

    /// Returns the +i and +j faces whose neighbouring cell is not land.
    static func walls(for tiles: [Island.Tile]) -> [IslandWall] {
        let land = Set(tiles)
        let colours = Dictionary(uniqueKeysWithValues: tiles.map { ($0, $0.colour) })

        var result: [IslandWall] = []
        result.reserveCapacity(tiles.count * 2)

        for tile in tiles {
            if !land.contains(Island.Tile(x: tile.x + 1, y: tile.y)) {
                result.append(IslandWall(tile: tile, face: .plusI, colour: wallColour(for: colours[tile, default: .sand])))
            }
            if !land.contains(Island.Tile(x: tile.x, y: tile.y + 1)) {
                result.append(IslandWall(tile: tile, face: .plusJ, colour: wallColour(for: colours[tile, default: .sand])))
            }
        }

        return result
    }

    static func wallColour(for landColour: LandColour) -> IslandWallColour {
        switch landColour {
        case .grass, .grassCore: .dirt
        case .sand, .sandCore: .sand
        case .blend: .blend
        }
    }

    /// Palette hex values for the left (+i) and right (+j) faces.
    static func hex(for colour: IslandWallColour, face: IslandWallFace) -> String {
        switch (colour, face) {
        case (.dirt, .plusI): "#8C6A48"
        case (.dirt, .plusJ): "#A88764"
        case (.sand, .plusI): "#D9B07E"
        case (.sand, .plusJ): "#E8C89E"
        case (.blend, .plusI): "#C6A777"
        case (.blend, .plusJ): "#D9BF94"
        }
    }
}
