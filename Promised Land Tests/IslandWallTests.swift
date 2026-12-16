import Testing
import CoreGraphics
@testable import Promised_Land

struct IslandWallTests {
    private func tile(_ x: Int, _ y: Int = 0, _ colour: LandColour = .grass) -> Island.Tile {
        Island.Tile(x: x, y: y, colour: colour)
    }

    @Test("Walls are only on +i and +j edges facing non-land")
    func frontFacesFaceWater() {
        let walls = Set(IslandWallRules.walls(for: [
            tile(0, 0), tile(1, 0), tile(0, 1)
        ]))

        #expect(walls.contains(IslandWall(tile: tile(0, 0), face: .plusJ, colour: .dirt)) == false)
        #expect(walls.contains(IslandWall(tile: tile(0, 0), face: .plusI, colour: .dirt)) == false)
        #expect(walls.contains(IslandWall(tile: tile(1, 0), face: .plusI, colour: .dirt)))
        #expect(walls.contains(IslandWall(tile: tile(1, 0), face: .plusJ, colour: .dirt)))
        #expect(walls.contains(IslandWall(tile: tile(0, 1), face: .plusI, colour: .dirt)))
        #expect(walls.contains(IslandWall(tile: tile(0, 1), face: .plusJ, colour: .dirt)))
        #expect(walls.count == 4)
    }

    @Test("Walls inherit grass, sand and blend colours")
    func colourInheritance() {
        let walls = IslandWallRules.walls(for: [
            tile(0, 0, .grass), tile(1, 0, .sand), tile(2, 0, .blend)
        ])

        #expect(walls.filter { $0.tile.x == 0 }.allSatisfy { $0.colour == .dirt })
        #expect(walls.filter { $0.tile.x == 1 }.allSatisfy { $0.colour == .sand })
        #expect(walls.filter { $0.tile.x == 2 }.allSatisfy { $0.colour == .blend })
    }

    @Test("A wall is absent between two land cells")
    func noInternalWalls() {
        let walls = IslandWallRules.walls(for: [tile(0), tile(1)])
        #expect(walls.contains { $0.tile == tile(0) && $0.face == .plusI } == false)
    }

    @Test("Any non-land neighbour is water")
    func explicitAndOuterWaterAreEquivalent() {
        let explicitBay = IslandWallRules.walls(for: [tile(0), tile(1)])
        let outerSea = IslandWallRules.walls(for: [tile(10, 10)])
        #expect(explicitBay.contains { $0.tile == tile(1) && $0.face == .plusI })
        #expect(outerSea.contains { $0.tile == tile(10, 10) && $0.face == .plusI })
    }

    @Test("Wall depth is fourteen layout units")
    func depth() {
        #expect(IslandWallRules.depth(forUnit: 2.5) == 35)
    }

    @Test("Palette matches the Stage 5 specification")
    func palette() {
        #expect(IslandWallRules.hex(for: .dirt, face: .plusI) == "#8C6A48")
        #expect(IslandWallRules.hex(for: .dirt, face: .plusJ) == "#A88764")
        #expect(IslandWallRules.hex(for: .sand, face: .plusI) == "#D9B07E")
        #expect(IslandWallRules.hex(for: .sand, face: .plusJ) == "#E8C89E")
        #expect(IslandWallRules.hex(for: .blend, face: .plusI) == "#C6A777")
        #expect(IslandWallRules.hex(for: .blend, face: .plusJ) == "#D9BF94")
    }
}
