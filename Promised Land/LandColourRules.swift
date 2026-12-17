import SwiftUI

/// The in-memory colour of one land cell. It is derived from the current island and is never saved.
nonisolated enum LandColour: String, Hashable, Sendable {
    case grass
    case sand
    case grassCore
    case sandCore
    case blend
}

/// Pure rules for resolving the island's top colours from its land and biome cores.
nonisolated enum LandColourRules {
    static let version = 7
    static let grass = Color(hex: "E3DCA6")
    static let sand = Color(hex: "F3DFB5")
    static let grassCore = Color(hex: "DCD5A1")
    static let sandCore = Color(hex: "ECD8B0")
    static let blend = Color(hex: "EDDAAA")

    /// Resolves every ground cell using the tile builder's full footprint and four-neighbour rules.
    static func resolve(land: Set<Island.Tile>, grass grassCells: Set<Island.Tile>,
                        sand sandCells: Set<Island.Tile>,
                        grassSkirt: Set<Island.Tile> = [], sandSkirt: Set<Island.Tile> = []) -> [Island.Tile: LandColour] {
        let grassFootprint = grassCells.union(grassSkirt)
        let sandFootprint = sandCells.union(sandSkirt)
        let neighbours = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        var result: [Island.Tile: LandColour] = [:]

        for tile in land {
            if grassCells.contains(tile) {
                result[tile] = .grassCore
                continue
            } else if sandCells.contains(tile) {
                result[tile] = .sandCore
                continue
            }
            let inGrass = grassFootprint.contains(tile)
            let inSand = sandFootprint.contains(tile)
            if inGrass && inSand {
                result[tile] = .blend
                continue
            }
            let nearGrass = neighbours.contains { grassFootprint.contains(Island.Tile(x: tile.x + $0.0, y: tile.y + $0.1)) }
            let nearSand = neighbours.contains { sandFootprint.contains(Island.Tile(x: tile.x + $0.0, y: tile.y + $0.1)) }
            if inSand {
                result[tile] = nearGrass ? .blend : .sand
            } else if inGrass {
                result[tile] = .grass
            } else if nearGrass && nearSand {
                result[tile] = .blend
            } else {
                result[tile] = nearSand && !nearGrass ? .sand : .grass
            }
        }

        return result
    }

    static func color(for colour: LandColour) -> Color {
        switch colour {
        case .grass: grass
        case .sand: sand
        case .grassCore: grassCore
        case .sandCore: sandCore
        case .blend: blend
        }
    }
}
