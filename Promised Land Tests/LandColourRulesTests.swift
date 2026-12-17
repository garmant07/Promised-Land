import Testing
import Foundation
import CoreGraphics
@testable import Promised_Land

struct LandColourRulesTests {
    private func tile(_ x: Int, _ y: Int = 0) -> Island.Tile { Island.Tile(x: x, y: y) }

    private func colours(_ values: [LandColour]) -> [Island.Tile: LandColour] {
        Dictionary(uniqueKeysWithValues: values.enumerated().map { (tile($0.offset), $0.element) })
    }

    @Test("Grass and sand cores are darker while skirts keep the original colours")
    func coreAndSkirtColours() {
        let grassCore = tile(0), sandCore = tile(2)
        let grassSkirt = tile(1), sandSkirt = tile(3)
        let result = LandColourRules.resolve(land: [grassCore, sandCore, grassSkirt, sandSkirt],
                                              grass: [grassCore], sand: [sandCore],
                                              grassSkirt: [grassSkirt], sandSkirt: [sandSkirt])
        #expect(LandColourRules.color(for: result[grassCore]!) == LandColourRules.grassCore)
        #expect(LandColourRules.color(for: result[sandCore]!) == LandColourRules.sandCore)
        #expect(LandColourRules.color(for: result[grassSkirt]!) == LandColourRules.grass)
        #expect(LandColourRules.color(for: result[sandSkirt]!) == LandColourRules.sand)
    }

    @Test("Library and plaza cells are grass when supplied as grass cores")
    func libraryAndPlazaAreGrass() {
        let library = tile(-4, -4), plaza = tile(0, 0)
        let result = LandColourRules.resolve(land: [library, plaza], grass: [library, plaza], sand: [])
        #expect(result[library] == .grassCore)
        #expect(result[plaza] == .grassCore)
    }

    @Test("A grass book skirt is grass")
    func grassSkirtIsGrass() {
        let skirt = tile(1)
        let result = LandColourRules.resolve(land: [skirt], grass: [], sand: [], grassSkirt: [skirt])
        #expect(result[skirt] == .grass)
    }

    @Test("A sand skirt beside a grass skirt is blend")
    func sandSkirtBesideGrassIsBlend() {
        let grassSkirt = tile(0), sandSkirt = tile(1)
        let result = LandColourRules.resolve(land: [grassSkirt, sandSkirt], grass: [], sand: [],
                                              grassSkirt: [grassSkirt], sandSkirt: [sandSkirt])
        #expect(result[sandSkirt] == .blend)
    }

    @Test("A contested skirt cell is blend")
    func contestedSkirtIsBlend() {
        let skirt = tile(1)
        let result = LandColourRules.resolve(land: [skirt], grass: [], sand: [],
                                              grassSkirt: [skirt], sandSkirt: [skirt])
        #expect(result[skirt] == .blend)
    }

    @Test("Grass and sand skirts at a seam leave exactly one blend cell")
    func skirtSeamHasOneBlend() {
        let land = Set((0...2).map { tile($0) })
        let result = LandColourRules.resolve(land: land, grass: [tile(0)], sand: [tile(2)],
                                              grassSkirt: [tile(1)], sandSkirt: [tile(1)])
        #expect(result.values.filter { $0 == .blend }.count == 1)
        #expect(result[tile(1)] == .blend)
    }

    @Test("Colour rules version is 7")
    func versionIsSeven() {
        #expect(LandColourRules.version == 7)
    }

    @Test("One-cell gap is exactly one blend cell")
    func oneCellGap() {
        let land = Set((0...2).map { tile($0) })
        let result = LandColourRules.resolve(land: land, grass: [tile(0)], sand: [tile(2)])
        #expect(result == colours([.grassCore, .blend, .sandCore]))
    }

    @Test("Infill takes the page result from neighbouring footprints")
    func infillFromNeighbours() {
        let land = Set((0...4).map { tile($0) })
        let result = LandColourRules.resolve(land: land, grass: [], sand: [],
                                              grassSkirt: [tile(0), tile(1)], sandSkirt: [tile(3), tile(4)])
        #expect(result[tile(2)] == .blend)
    }

    @Test("Grass and sand meeting across a shared gap leaves one blend cell")
    func meeting() {
        let land = Set((0...2).map { tile($0) })
        let result = LandColourRules.resolve(land: land, grass: [tile(0)], sand: [tile(2)])
        #expect(result.values.filter { $0 == .blend }.count == 1)
    }

    @Test("A book biome changes the cache key")
    @MainActor
    func biomeChangesCacheKey() {
        let date = Date(timeIntervalSince1970: 1_780_000_000)
        let grassIsland = Island.build(chapters: [(book: "psalms", chapter: 1, date: date)], quizzes: [], verses: [])
        let sandIsland = Island.build(chapters: [(book: "obadiah", chapter: 1, date: date)], quizzes: [], verses: [])
        let grassItem = grassIsland.items[grassIsland.placeIndex("psalms")!]
        let sandItem = sandIsland.items[sandIsland.placeIndex("obadiah")!]
        let grassLayout = IslandLayout(island: grassIsland, size: CGSize(width: 402, height: 780))
        let sandLayout = IslandLayout(island: sandIsland, size: CGSize(width: 402, height: 780))
        #expect(IslandRenderCache.shared.cacheKeyForTesting(grassItem, layout: grassLayout) !=
                IslandRenderCache.shared.cacheKeyForTesting(sandItem, layout: sandLayout))
    }

    @Test("Sand cores are never blend and blend is limited to non-core land")
    func blendBoundaries() {
        let land = Set((0...4).map { tile($0) })
        let result = LandColourRules.resolve(land: land, grass: [tile(0)], sand: [tile(4)])
        #expect(result[tile(4)] != .blend)
        #expect(result.allSatisfy { tile, colour in colour != .blend || (![Island.Tile(x: 0, y: 0), Island.Tile(x: 4, y: 0)].contains(tile) && land.contains(tile)) })
    }
}
