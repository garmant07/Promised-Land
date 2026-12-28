import Foundation
import CoreGraphics
import SwiftData
import SwiftUI
import Testing
@testable import Promised_Land

@MainActor
struct StarterTileTests {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)

    private func psalm(_ chapter: Int = 1) -> [(book: String, chapter: Int, date: Date)] {
        [("psalms", chapter, start)]
    }

    @Test("Psalm 1 fills the starter without founding the Psalms Place")
    func psalmOneOwnsStarter() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        #expect(island.hasFilledStarter)
        #expect(island.plots.first(where: { $0.bookID == "psalms" }) == nil)
        #expect(island.starterPlot.size == 3)
        #expect(island.tiles.contains { $0.x == 2 && $0.y == 2 })
        for y in -1...3 {
            for x in -1...3 { #expect(island.tiles.contains { $0.x == x && $0.y == y }) }
        }
    }

    @Test("The unfilled starter stays 2 by 2 and Psalm 2 keeps the automatic book spot")
    func unfilledStarterKeepsAutomaticLayout() throws {
        let before = Island.build(chapters: [], quizzes: [], verses: [], features: [.library])
        let psalmTwo = Island.build(chapters: psalm(2), quizzes: [], verses: [], features: [.library])
        #expect(before.starterPlot.size == IslandPlacer.start.size)
        let plot = try #require(psalmTwo.plots.first { $0.bookID == "psalms" })
        #expect((plot.x, plot.y) == (-2, 3))
        let bench = Island.build(chapters: [], quizzes: [], verses: [], features: [.library],
                                 extras: [PlacedExtraInfo(id: "bench", kind: .bench, x: 0.5, y: 0.5)])
        #expect(!bench.conflicts.contains("extra:bench"))
    }

    @Test("A moved starter rectangle drives land, roads, art and the saved placement key")
    func movedStarterUsesOneRectangle() throws {
        let saved = [Island.starterKey: IslandPlacement(x: 6, y: 7, moved: true)]
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library], placements: saved)
        #expect((island.starterPlot.x, island.starterPlot.y, island.starterPlot.size) == (6, 7, 3))
        #expect(island.placements[Island.starterKey]?.x == 6)
        #expect(island.tiles.contains { $0.x == 8 && $0.y == 9 })
        let item = try #require(island.items.first { $0.kind == .starter })
        #expect(item.gx == 7.5 && item.gy == 8.5)
    }

    @Test("A draft starter origin drives the complete island while saved occupancy only checks filled")
    func draftStarterOriginIsUsedEverywhere() throws {
        let saved = [Island.starterKey: IslandPlacement(x: 0, y: 0, moved: true)]
        let draft = [Island.starterKey: IslandPlacement(x: 4, y: 6, moved: true)]
        for chapters in [psalm(), [(book: "genesis", chapter: 1, date: start)]] {
            let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library],
                                      placements: draft, libraryAvoid: saved)
            #expect((island.starterPlot.x, island.starterPlot.y) == (4, 6))
            #expect(island.placements[Island.starterKey]?.x == 4 && island.placements[Island.starterKey]?.y == 6)
            #expect(island.tiles.contains { $0.x == 4 && $0.y == 6 })
            #expect(!island.routes.isEmpty)
        }
    }

    @Test("A draft starter dropped on the Library or a Place is a conflict")
    func draftStarterConflictsWithSavedPlots() {
        let chapters = psalm() + [(book: "genesis", chapter: 1, date: start.addingTimeInterval(1))]
        let saved = [Island.starterKey: IslandPlacement(x: 0, y: 0, moved: true),
                     IslandPlacement.libraryKey: IslandPlacement(x: -4, y: -4, moved: true),
                     "genesis": IslandPlacement(x: 4, y: 6, moved: true)]
        for target in [(x: -4, y: -4), (x: 4, y: 6)] {
            var draft = saved
            draft[Island.starterKey] = IslandPlacement(x: target.x, y: target.y, moved: true)
            let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library],
                                      placements: draft, libraryAvoid: saved)
            #expect(island.conflicts.contains(Island.starterKey))
        }
    }

    @Test("The cached starter picture uses the same full frame as direct drawing")
    func cachedStarterPictureIsNotCropped() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let size = CGSize(width: 402, height: 780)
        let layout = IslandLayout(island: island, size: size, zoom: 4)
        let expected = IslandWorld.pictureRect(try #require(island.items.first { $0.kind == .starter }), layout: layout)
        let frame = try #require(IslandRenderCache.shared.frame(island: island, size: size, insets: EdgeInsets(), zoom: 4,
                                                                 pan: .zero, overrides: [:], hidden: [], bake: false))
        let pictures = frame.layers.compactMap { layer -> CGRect? in
            if case .picture(_, let rect) = layer { return rect }
            return nil
        }
        #expect(pictures.contains { $0.contains(expected) })
    }

    @Test("A tree leaf hit uses the bonsai alpha mask, not the whole picture rectangle")
    func starterTreeHitUsesAlphaMask() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let layout = IslandLayout(island: island, size: CGSize(width: 402, height: 780))
        let item = try #require(island.items.first { $0.kind == .starter })
        let base = layout.point(item.gx, item.gy)
        let region = StarterTileArt.hitRegion(base: base, tileWidth: layout.scale * 2)
        #expect(region.contains(CGPoint(x: base.x, y: base.y - layout.scale * 2.1)))
        #expect(!region.contains(CGPoint(x: base.x, y: base.y + layout.scale * 2.0)))
    }

    @Test("New books reserve the filled starter, across many seeds")
    func newBooksAvoidMovedFilledStarter() {
        let placements = [Island.starterKey: IslandPlacement(x: 4, y: 5, moved: true)]
        let occupied = IslandPlacer(placements: placements, starterSize: 3, shownStarterSize: 3).core
        let started = Date()
        _ = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: 0)
        print(String(format: "findSpot one call: %.4f s", Date().timeIntervalSince(started)))
        for seed in 0..<20 {
            let spot = IslandPlacer.findSpot(occupied: occupied, footprintSize: 5, seed: UInt64(seed))
            if let spot {
                #expect(spot.x >= 7 || spot.x + 5 <= 4 || spot.y >= 8 || spot.y + 5 <= 5)
            }
        }
    }

    @Test("Starter art uses the mockup widths and flower offset")
    func starterArtMeasurements() {
        #expect(StarterTileArt.poolAndTreeWidth == 2.4)
        #expect(StarterTileArt.flowersWidth == 0.3)
        #expect(StarterTileArt.flowersOffset.0 == -1.185)
        #expect(StarterTileArt.flowersOffset.1 == -0.0225)
    }

    @Test("Unchecked Psalm 1 leaves the starting square empty")
    func uncheckedPsalmDoesNotFill() {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                  unchecked: [("psalms", 1)])
        #expect(!island.hasFilledStarter)
    }

    @Test("An unchecked reread does not hide a checked starter")
    func uncheckedRereadKeepsStarter() {
        let island = Island.build(chapters: psalm() + [("psalms", 1, start.addingTimeInterval(1))],
                                  quizzes: [], verses: [], features: [.library],
                                  unchecked: [("psalms", 1)])
        #expect(island.hasFilledStarter)
    }

    @Test("Psalm 1 alone never creates the ordinary Psalms Place")
    func psalmOneDoesNotCreatePsalmsPlace() {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                  placements: ["genesis": IslandPlacement(x: 3, y: 0)])
        #expect(island.plots.allSatisfy { $0.bookID != "psalms" })
    }

    @Test("Psalm 2 uses one founding reveal for both chapters")
    func psalmTwoUsesOneReveal() {
        let island = Island.build(chapters: psalm() + [("psalms", 2, start.addingTimeInterval(1))],
                                  quizzes: [], verses: [], features: [.library])
        let plan = RevealPlanner.plan(island: island, before: [:], chapterOrder: ["psalms": [1, 2]])
        #expect(plan.steps.count == 1)
        #expect(plan.steps.first?.kind == .found)
        #expect(plan.steps.first?.changes.contains { $0.from == 0 && $0.to == 2 } == true)
    }

    @Test("Psalms reveal founding depends on what was seen, not on step number")
    func psalmsRevealCases() throws {
        func island(_ chapters: [Int], placements: [String: IslandPlacement] = [:]) -> Island {
            Island.build(chapters: chapters.map { ("psalms", $0, start) }, quizzes: [], verses: [],
                         features: [.library], placements: placements)
        }
        func plan(_ chapters: [Int], before: Int, order: [Int], placements: [String: IslandPlacement] = [:]) -> [RevealStep] {
            RevealPlanner.plan(island: island(chapters, placements: placements),
                               before: before == 0 ? [:] : ["psalms": before],
                               chapterOrder: ["psalms": order]).steps
        }

        let new = plan([1, 2], before: 0, order: [1, 2])
        #expect(new.count == 1 && new[0].kind == .found)
        #expect(new[0].changes.contains { $0.from == 0 && $0.to == 2 })

        let reread = plan([2, 5], before: 1, order: [2, 5])
        #expect(reread.count == 1 && reread[0].kind == .grow)
        #expect(reread[0].changes.contains { $0.from == 1 && $0.to == 2 })

        let existing = plan([1, 2], before: 1, order: [1, 2],
                            placements: ["psalms": IslandPlacement(x: -2, y: 3)])
        #expect(existing.count == 1 && existing[0].kind == .grow)
        #expect(existing[0].changes.contains { $0.from == 1 && $0.to == 2 })

        let three = plan([1, 2, 3], before: 0, order: [1, 2, 3])
        #expect(three.map(\.kind) == [.found, .grow])
        #expect(three[0].changes.contains { $0.from == 0 && $0.to == 2 })
        #expect(three[1].changes.contains { $0.from == 2 && $0.to == 3 })

        let five = plan([1, 2, 3, 4, 5], before: 0, order: [1, 2, 3, 4, 5])
        #expect(five.count == 1 && five[0].kind == .combined)
        #expect(five[0].changes.contains { $0.from == 0 && $0.to == 5 })
    }

    @Test("Saved occupancy on the new edge keeps the square empty")
    func savedOccupancy() {
        let edge = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                placements: ["genesis": IslandPlacement(x: 2, y: 0)])
        let beside = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                 placements: ["genesis": IslandPlacement(x: 3, y: 0)])
        let diagonal = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library],
                                    placements: ["genesis": IslandPlacement(x: -2, y: 3)])
        #expect(!edge.hasFilledStarter)
        #expect(beside.hasFilledStarter)
        #expect(diagonal.hasFilledStarter)
    }

    @Test("Extras on the filled starter are conflicts and open land avoids them")
    func extrasAreClosed() {
        let extra = PlacedExtraInfo(id: "bench", kind: .bench, x: 0.5, y: 0.5)
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library], extras: [extra])
        #expect(island.conflicts.contains("extra:bench"))
        let spot = island.openLand(near: CGPoint(x: 0.5, y: 0.5), taken: [])
        #expect(spot != nil)
        #expect(spot?.x != 0 || spot?.y != 0)
    }

    @Test("A draft drop checks against the filled starter")
    func draftDropConflicts() {
        let saved = ["genesis": IslandPlacement(x: 6, y: 0, moved: true)]
        let draft = ["genesis": IslandPlacement(x: 0, y: 0, moved: true)]
        let island = Island.build(chapters: psalm() + [("genesis", 1, start.addingTimeInterval(1))], quizzes: [], verses: [], features: [.library],
                                  placements: draft, libraryAvoid: saved)
        #expect(island.hasFilledStarter)
        #expect(island.conflicts.contains("genesis"))
    }

    @Test("Starter reveal precedes the ordinary Psalms reveal")
    func starterReveal() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let step = try #require(RevealPlanner.starterStep(island: island))
        #expect(step.caption == "Psalm 1: a tree grows by the water")
        #expect(step.progressLabel == "The tree by the water")
        #expect(step.changes.count == 1)
    }

    @Test("Starter insight card uses the approved copy")
    func starterInsight() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let item = try #require(island.items.first { $0.source == .feature(.starter) })
        let subject = try #require(InsightSubject.island(item))
        #expect(subject.title == "The tree by the water")
        #expect(subject.description == "Psalm 1 says that someone who loves God's teaching is like a tree planted by streams of water.")
        #expect(subject.bookID == "psalms" && subject.chapters == [1])
    }

    @Test("The Library door does not hit the starter")
    func libraryDoorDoesNotHitStarter() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let library = try #require(island.library)
        let layout = IslandLayout(island: island, size: CGSize(width: 402, height: 780))
        let point = layout.point(library.centre.x, library.centre.y)
        let hit = IslandHitTester.directHit(point: point, layout: layout, items: island.items, plots: island.allPlots)
        #expect(hit != island.index(of: .starter))
    }

    @Test("Psalm 1 preserves the legacy Psalms placement across two launches")
    func legacyPlacementRunsOnce() throws {
        let container = try ModelContainer(for: Schema(AppSchema.models),
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(ChapterRead(bookID: "psalms", chapterNumber: 1, date: start, checked: true))
        context.insert(PlacedItem(key: "psalms", x: 4, y: 5))
        try context.save()
        let defaults = UserDefaults(suiteName: "StarterTileTests.\(UUID().uuidString)")!
        IslandBackfill.run(context, defaults: defaults)
        let first = try context.fetch(FetchDescriptor<PlacedItem>())
        IslandBackfill.run(context, defaults: defaults)
        let second = try context.fetch(FetchDescriptor<PlacedItem>())
        #expect(first.count == 1 && first[0].key == "psalms" && first[0].x == 4 && first[0].y == 5)
        #expect(second.count == 1 && second[0].key == "psalms" && second[0].x == 4 && second[0].y == 5)
        #expect(!second.contains { $0.key == Island.starterKey })
        #expect(defaults.bool(forKey: IslandBackfill.starterPlacementKey))
        #expect(defaults.bool(forKey: StorageKeys.starterTileSeen))
        withExtendedLifetime(container) {}
    }

    @Test("Psalm 1 without a legacy row creates the automatic Psalms row and keeps the tile")
    func missingLegacyPlacementIsBackfilled() throws {
        let container = try ModelContainer(for: Schema(AppSchema.models),
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(ChapterRead(bookID: "psalms", chapterNumber: 1, date: start, checked: true))
        try context.save()
        let defaults = UserDefaults(suiteName: "StarterTileTests.\(UUID().uuidString)")!
        IslandBackfill.run(context, defaults: defaults)
        let rows = try context.fetch(FetchDescriptor<PlacedItem>())
        #expect(rows.contains { $0.key == "psalms" })
        #expect(!rows.contains { $0.key == Island.starterKey })
        #expect(defaults.bool(forKey: StorageKeys.starterTileSeen))
        withExtendedLifetime(container) {}
    }

    @Test("Filled-starter walking never crosses it, while an empty starter does not block")
    func walkingRules() {
        let rect = CGRect(x: 0, y: 0, width: 3, height: 3)
        var seed: UInt64 = 37
        func next() -> CGFloat {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1
            return CGFloat(seed % 240) / 10 - 12
        }
        for _ in 0..<500 {
            let a = CGPoint(x: next(), y: next())
            let b = CGPoint(x: next(), y: next())
            if !StarterTileRules.walkCrossesStarter(from: a, to: b, rect: rect) {
                for i in 0...200 {
                    let t = CGFloat(i) / 200
                    let p = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                    #expect(!rect.contains(p))
                }
            }
        }
        #expect(!StarterTileRules.walkCrossesStarter(from: CGPoint(x: 0, y: 0), to: CGPoint(x: 2, y: 2), rect: .zero))
    }

    @Test("Starter drop decisions reject conflicts, distance and reserved cells, but accept a normal drop")
    func dropRules() {
        #expect(StarterTileRules.dropResult(conflict: false, tooFar: false, starterWasFree: true,
                                            starterIsNowBlocked: true) == .starterReserved)
        #expect(StarterTileRules.dropResult(conflict: true, tooFar: false, starterWasFree: false,
                                            starterIsNowBlocked: false) == .conflict)
        #expect(StarterTileRules.dropResult(conflict: false, tooFar: true, starterWasFree: false,
                                            starterIsNowBlocked: false) == .tooFar)
        #expect(StarterTileRules.dropResult(conflict: false, tooFar: false, starterWasFree: false,
                                            starterIsNowBlocked: false) == .accepted)
    }

    @Test("A starter that becomes filled during editing is marked seen quietly")
    func fillsQuietly() {
        #expect(!StarterTileRules.fillsQuietly(wasFilled: false, isFilled: false))
        #expect(StarterTileRules.fillsQuietly(wasFilled: false, isFilled: true))
        #expect(!StarterTileRules.fillsQuietly(wasFilled: true, isFilled: false))
        #expect(!StarterTileRules.fillsQuietly(wasFilled: true, isFilled: true))
    }

    @Test("Starter flowers lie fully inside the picture frame")
    func flowersFitInsidePictureFrame() {
        let flowers = CGRect(x: StarterTileArt.flowersOffset.0 - StarterTileArt.flowersWidth / 2,
                             y: StarterTileArt.flowersOffset.1 - StarterTileArt.flowersWidth / 2,
                             width: StarterTileArt.flowersWidth,
                             height: StarterTileArt.flowersWidth)
        #expect(StarterTileArt.pictureFrame(tileWidth: 1).contains(flowers))
    }

    @Test("Extra placement stays on open land outside the moved starter's 3 by 3")
    func extraPlacementRules() {
        for chapters in [[], psalm(), psalm(2)] {
            let island = Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library],
                                      placements: [Island.starterKey: IslandPlacement(x: 5, y: 6, moved: true)])
            let starter = CGRect(x: 5, y: 6, width: 3, height: 3)
            let spot = StarterTileRules.extraCell(tiles: island.tiles, openLand: Set(island.tiles.filter(island.isOpenLand)),
                                                  taken: [], starter: starter, reference: CGPoint(x: 6.5, y: 7.5))
            #expect(spot != nil)
            if let spot {
                #expect(island.isOpenLand(spot))
                #expect(!starter.contains(CGPoint(x: CGFloat(spot.x) + 0.5, y: CGFloat(spot.y) + 0.5)))
            }
        }
    }

    @Test("Starter reveal is quiet on first look, plays once after Psalm 1, and never replays after a move")
    func starterRevealRules() {
        #expect(StarterTileRules.revealDecision(gardenSeen: -1, starterSeen: false, starterFilled: false) == .neither)
        #expect(StarterTileRules.revealDecision(gardenSeen: -1, starterSeen: false, starterFilled: true) == .markSeen)
        #expect(StarterTileRules.revealDecision(gardenSeen: 0, starterSeen: false, starterFilled: false) == .neither)
        #expect(StarterTileRules.revealDecision(gardenSeen: 0, starterSeen: false, starterFilled: true) == .play)
        #expect(StarterTileRules.revealDecision(gardenSeen: 0, starterSeen: true, starterFilled: true) == .neither)
        #expect(StarterTileRules.revealDecision(gardenSeen: 1, starterSeen: false, starterFilled: true) == .play)
    }

    @Test("Walk-around chooses a corner only when the straight path crosses the starter")
    func walkAroundCorner() {
        let rect = CGRect(x: 0, y: 0, width: 3, height: 3)
        #expect(StarterTileRules.cornerToWalkAround(from: CGPoint(x: -4, y: -4),
                                                    to: CGPoint(x: 1, y: 4), rect: rect) != nil)
        #expect(StarterTileRules.cornerToWalkAround(from: CGPoint(x: -2, y: -2),
                                                    to: CGPoint(x: -1, y: -1), rect: rect) == nil)
    }

    @Test("New book placement never touches the reserved starter across 12 seeds")
    func placeBookBeforePsalmOneAvoidsStarter() throws {
        let container = try ModelContainer(for: Schema(AppSchema.models),
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(ChapterRead(bookID: "genesis", chapterNumber: 1, date: start))
        for seed in 0..<12 {
            context.placeBookIfNeeded("genesis", seed: UInt64(seed))
            let row = try #require(try context.fetch(FetchDescriptor<PlacedItem>()).first { $0.key == "genesis" })
            let book = Set((row.y..<row.y + PlaceData.spec(for: "genesis").size).flatMap { y in
                (row.x..<row.x + PlaceData.spec(for: "genesis").size).map { Island.Tile(x: $0, y: y) }
            })
            let starter = Set((0..<3).flatMap { y in (0..<3).map { x in Island.Tile(x: x, y: y) } })
            let besideStarter = starter.flatMap { tile in
                [Island.Tile(x: tile.x - 1, y: tile.y), Island.Tile(x: tile.x + 1, y: tile.y),
                 Island.Tile(x: tile.x, y: tile.y - 1), Island.Tile(x: tile.x, y: tile.y + 1)]
            }
            #expect(book.isDisjoint(with: starter))
            #expect(book.isDisjoint(with: Set(besideStarter)))
            context.delete(row)
            try context.save()
        }
        withExtendedLifetime(container) {}
    }

    @Test("Cached and direct starter drawing stay within geometry and pixel-count tolerance at zoom one and four")
    func cachedAndDirectStarterPixelsMatch() throws {
        let island = Island.build(chapters: psalm(), quizzes: [], verses: [], features: [.library])
        let item = try #require(island.items.first { $0.kind == .starter })
        let size = CGSize(width: 390, height: 844)
        func pixels(_ zoom: CGFloat, _ draw: @escaping (inout GraphicsContext, IslandLayout) -> Void) -> (bounds: CGRect, count: Int) {
            let layout = IslandLayout(island: island, size: size, zoom: zoom)
            let renderer = ImageRenderer(content: Canvas { context, _ in draw(&context, layout) }
                .frame(width: size.width, height: size.height))
            renderer.scale = 1
            let image = renderer.cgImage!
            var bytes = [UInt8](repeating: 0, count: Int(size.width) * Int(size.height) * 4)
            let context = CGContext(data: &bytes, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8,
                                    bytesPerRow: Int(size.width) * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(origin: .zero, size: size))
            var minX = Int(size.width), minY = Int(size.height), maxX = -1, maxY = -1, count = 0
            for y in 0..<Int(size.height) {
                for x in 0..<Int(size.width) where bytes[(y * Int(size.width) + x) * 4 + 3] > 0 {
                    minX = min(minX, x); minY = min(minY, y); maxX = max(maxX, x); maxY = max(maxY, y); count += 1
                }
            }
            return (CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1), count)
        }
        for zoom in [CGFloat(1), 4] {
            let direct = pixels(zoom) { context, layout in IslandPainter.drawItem(&context, item, layout: layout) }
            let cached = pixels(zoom) { context, layout in IslandRenderCache.shared.drawItem(&context, item, layout: layout) }
            #expect(abs(direct.bounds.minX - cached.bounds.minX) <= 2)
            #expect(abs(direct.bounds.minY - cached.bounds.minY) <= 2)
            #expect(abs(direct.bounds.maxX - cached.bounds.maxX) <= 2)
            #expect(abs(direct.bounds.maxY - cached.bounds.maxY) <= 2)
            #expect(abs(Double(direct.count - cached.count)) / Double(max(direct.count, cached.count)) <= 0.03)
        }
    }

    @Test("Starter area rejects real overlaps and accepts a moved book away from it")
    func starterAreaIsFreeWithRealPositions() {
        let starter = [Island.starterKey: IslandPlacement(x: 0, y: 0, moved: true)]
        #expect(!Island.starterCellsAreFree(starter.merging(["genesis": IslandPlacement(x: 2, y: 0, moved: true)]) { $1 }, size: 3))
        #expect(!Island.starterCellsAreFree(starter.merging([IslandPlacement.libraryKey: IslandPlacement(x: -2, y: -2, moved: true)]) { $1 }, size: 3))
        #expect(Island.starterCellsAreFree(starter.merging(["genesis": IslandPlacement(x: 8, y: 0, moved: true)]) { $1 }, size: 3))
    }

    @Test("Starter extras repair once and leave safe extras alone")
    func repairStarterExtras() throws {
        let container = try ModelContainer(for: Schema(AppSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(ChapterRead(bookID: "psalms", chapterNumber: 1, date: start))
        let bench = PlacedExtra(kind: .bench, x: 0.5, y: 0.5)
        let safe = PlacedExtra(kind: .bench, x: -2.5, y: -0.5)
        context.insert(bench); context.insert(safe); try context.save()
        try IslandBackfill.repairStarterExtras(context)
        let first = (bench.x, bench.y)
        #expect(first != (0.5, 0.5))
        #expect((safe.x, safe.y) == (-2.5, -0.5))
        try IslandBackfill.repairStarterExtras(context)
        #expect((bench.x, bench.y) == first)
        #expect((safe.x, safe.y) == (-2.5, -0.5))
        withExtendedLifetime(container) {}
    }

    @Test("Tidy-up keeps Psalm 1 legacy placement and moved items only")
    func tidyUpPlacements() {
        let placements = ["psalms": IslandPlacement(x: 1, y: 1),
                           Island.starterKey: IslandPlacement(x: 2, y: 2, moved: true),
                           "genesis": IslandPlacement(x: 3, y: 3)]
        let tidy = Island.placementsAfterTidyUp(placements, keepLegacyPsalms: true)
        #expect(tidy.keys.sorted() == [Island.starterKey, "psalms"] .sorted())
    }
}
