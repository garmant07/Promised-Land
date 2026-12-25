import Testing
import SwiftData
import Foundation
import CoreGraphics
@testable import Promised_Land

@MainActor
struct PlaceGrowthTests {
    let day: TimeInterval = 86_400
    let start = Date(timeIntervalSince1970: 1_780_000_000)

    func reads(_ book: String, _ chapters: ClosedRange<Int>, times: Int = 1, from offset: Double = 0) -> [(book: String, chapter: Int, date: Date)] {
        (0..<times).flatMap { t in chapters.map { (book, $0, start.addingTimeInterval((offset + Double(t * 200 + $0)) * day)) } }
    }

    @Test("All 66 books have one Place, founded by its first piece, with captions and unique spots")
    func specs() {
        #expect(PlaceData.specs.count == 66)
        #expect(Set(PlaceData.specs.map(\.bookID)) == Set(BibleCatalog.books.map(\.id)))
        for spec in PlaceData.all {
            #expect(!spec.reviewed && !spec.reference.isEmpty && !spec.source.isEmpty)
            #expect(spec.pieces.first?.at == 0, "\(spec.bookID) is founded by its first piece")
            #expect(spec.pieces.allSatisfy { !$0.caption.isEmpty })
            #expect(spec.pieces.allSatisfy { !$0.isGrowable || $0.growCaption != nil || $0.cap == 1 })
            let spots = spec.pieces.map(\.spot).filter { $0 != .centre }
            #expect(Set(spots).count == spots.count, "\(spec.bookID) has two pieces on one spot")
        }
    }

    @Test("Every chapter of every book visibly adds to its Place (no chapter adds nothing)")
    func everyChapterGrows() {
        for book in BibleCatalog.books {
            let spec = PlaceData.spec(for: book.id)
            #expect(!PlaceGrowth.after(0, spec: spec, chapters: book.chapterCount).isFounded)
            var previous = PlaceGrowth.after(0, spec: spec, chapters: book.chapterCount)
            for n in 1...book.chapterCount {
                let now = PlaceGrowth.after(n, spec: spec, chapters: book.chapterCount)
                #expect(now.isFounded)
                #expect(now != previous, "\(book.name) \(n) added nothing")
                let grewPiece = now.pieces.indices.contains { i in (now.pieces[i] ?? 0) > (previous.pieces[i] ?? 0) }
                let flourished = now.flourish > previous.flourish && now.flourish <= PlaceGrowth.flourishCap
                #expect(grewPiece || flourished, "\(book.name) \(n): nothing visible changed")
                for (i, g) in now.pieces.enumerated() { if let g { #expect(g <= spec.pieces[i].cap) } }
                previous = now
            }
            // Every piece is built by the time the book is finished.
            #expect(previous.pieces.allSatisfy { $0 != nil }, "\(book.name) leaves a piece unbuilt")
        }
    }

    @Test("Ruth: the farmstead founds at chapter 1 and the barn comes at chapter 2")
    func ruthSteps() {
        let spec = PlaceData.spec(for: "ruth")
        let one = PlaceGrowth.after(1, spec: spec, chapters: 4)
        #expect(one.pieces[0] == 1 && one.pieces[1] == 1) // farmhouse and the wheat patch
        let two = PlaceGrowth.after(2, spec: spec, chapters: 4)
        #expect(two.lastPieces.map { spec.pieces[$0].kind } == [.barn])
    }

    @Test("Rereads raise richness without adding land or moving anything")
    func rereads() {
        let once = Island.build(chapters: reads("ruth", 1...4), quizzes: [], verses: [])
        let thrice = Island.build(chapters: reads("ruth", 1...4, times: 3), quizzes: [], verses: [])
        #expect(once.tiles.count == thrice.tiles.count && once.plots == thrice.plots)
        #expect(once.items.map { "\($0.gx),\($0.gy)" } == thrice.items.map { "\($0.gx),\($0.gy)" })
        #expect(once.items.first { if case .piece = $0.kind { true } else { false } }?.level == 1)
        #expect(thrice.items.first { if case .piece = $0.kind { true } else { false } }?.level == 3)
        #expect(PlaceGrowth.richness(totalReads: 99, chapters: 4) == 5)
    }

    @Test("Reads waiting for their reading check don't build yet")
    func unchecked() {
        let r = reads("ruth", 1...4)
        let waiting = Island.build(chapters: r, quizzes: [], verses: [], unchecked: [("ruth", 4)])
        #expect(waiting.growth["ruth"]?.pieces.last == nil || waiting.growth["ruth"]?.pieces.last! == nil)
        let checked = Island.build(chapters: r, quizzes: [], verses: [])
        #expect(checked.growth["ruth"]?.pieces.allSatisfy { $0 != nil } == true)
    }

    @Test("A passed quiz raises a banner, a memorised verse a lantern or fruit tree")
    func rewards() {
        let island = Island.build(chapters: reads("ruth", 1...1), quizzes: [("ruth", start)], verses: [("ruth", start)])
        let kinds = island.items.map(\.kind)
        #expect(kinds.contains(.reward(.banner)))
        #expect(kinds.contains(.reward(RewardData.verse(for: "ruth"))))
    }

    @Test("A Place's card says how far it has grown")
    func placeText() {
        #expect(InsightSubject.placeText(bookID: "ruth", read: 2, total: 4, richness: 1).contains("2 of 4"))
        #expect(InsightSubject.placeText(bookID: "ruth", read: 4, total: 4, richness: 1).hasPrefix("Complete"))
        #expect(InsightSubject.placeText(bookID: "ruth", read: 4, total: 4, richness: 3).contains("richness 3"))
    }

    @Test("Completing a Place and each richer level are announced; growing ones aren't")
    func notices() {
        let partial = Island.build(chapters: reads("ruth", 1...2), quizzes: [], verses: [])
        #expect(UnlockNotices.all(island: partial).isEmpty)
        let done = Island.build(chapters: reads("ruth", 1...4, times: 3), quizzes: [("ruth", start)], verses: [], features: [.library])
        let ids = Set(UnlockNotices.all(island: done).map(\.id))
        #expect(ids.isSuperset(of: ["floor:ruth:2", "floor:ruth:3", "reward:ruth:banner", "library"]))
        #expect(!ids.contains("built:ruth"))
        for n in UnlockNotices.all(island: done) { if let i = n.itemIndex { #expect(done.items.indices.contains(i)) } }
    }

    @Test("What can I build? lists what grows in a Place")
    func catalogue() {
        #expect(BuildPreview.artifactLine("ruth").contains("the barn is built"))
        #expect(BuildPreview.characterLine("exodus") == "Counts toward Moses's journey")
    }

    @Test("A scene book is drawn as one scene")
    func single() throws {
        let island = Island.single(bookID: "psalms", distinct: 150, totalReads: 150)
        #expect(island.items.count == 1)
        let item = try #require(island.items.first)
        #expect(item.kind == .piece(.soil))
        #expect(item.source == .place(book: "psalms", piece: 0))
        #expect(item.progress == 150)
        #expect(item.total == 150)
    }

    @Test("Psalm 1 starts with the tree by the water, then the pavilion")
    func psalmsFirstPieceOrder() {
        let pieces = PlaceData.spec(for: "psalms").pieces
        #expect(pieces.map(\.kind).prefix(3) == [.streamTree, .pavilion, .terraces])
        #expect(pieces[0].caption == "a tree is planted beside the stream")
        #expect(PlaceData.spec(for: "psalms").imageName(piece: 0, level: 1) == "place_psalms_streamtree_1")
    }

    @Test("Books without scenes keep their existing piece layout")
    func nonGenesisPlacesRemainUnchanged() throws {
        let oldScenesEnabled = SceneSystem.scenesEnabled
        defer { SceneSystem.scenesEnabled = oldScenesEnabled }
        SceneSystem.scenesEnabled = false
        let island = Island.single(bookID: "revelation", distinct: 22, totalReads: 22)
        let pieces = island.items.filter { item in
            if case .piece = item.kind { return true }
            return false
        }
        #expect(pieces.count == PlaceData.spec(for: "revelation").pieces.count)
        #expect(island.items.allSatisfy { $0.source.bookID == "revelation" })
        #expect(!island.items.contains { $0.kind == .piece(.soil) })
    }
}

@MainActor
struct PlacementTests {
    let start = Date(timeIntervalSince1970: 1_780_000_000)

    func island(_ books: [String], placements: [String: IslandPlacement] = [:]) -> Island {
        Island.build(chapters: books.enumerated().map { ($1, 1, start.addingTimeInterval(Double($0) * 3600)) },
                     quizzes: [], verses: [], features: [.library], placements: placements)
    }

    func connected(_ i: Island) -> Bool {
        let land = Set(i.tiles)
        var seen: Set<Island.Tile> = [i.tiles[0]]
        var queue = [i.tiles[0]]
        while let t = queue.popLast() {
            for n in [Island.Tile(x: t.x + 1, y: t.y), Island.Tile(x: t.x - 1, y: t.y), Island.Tile(x: t.x, y: t.y + 1), Island.Tile(x: t.x, y: t.y - 1)]
            where land.contains(n) && seen.insert(n).inserted { queue.append(n) }
        }
        return seen.count == land.count
    }

    @Test("All 66 Places: deterministic, never overlapping, with breathing room, on one piece of land")
    func wholeBible() {
        let ids = BibleCatalog.books.map(\.id)
        let a = island(ids), b = island(ids)
        #expect(a.plots == b.plots && a.roads == b.roads)
        #expect(a.plots.count == 66)
        let rects = a.allPlots.map(\.rect)
        for x in rects.indices { for y in rects.indices where x < y { #expect(!rects[x].insetBy(dx: -0.5, dy: -0.5).intersects(rects[y])) } }
        #expect(connected(a))
        let land = Set(a.tiles)
        for plot in a.allPlots {
            for ty in plot.y..<(plot.y + plot.size) { for tx in plot.x..<(plot.x + plot.size) { #expect(land.contains(Island.Tile(x: tx, y: ty))) } }
        }
    }

    @Test("Places stay put as more is read")
    func stable() {
        let first = island(["ruth", "john"])
        let later = island(["ruth", "john", "genesis", "acts", "psalms", "jonah"])
        for plot in first.plots { #expect(later.plots.contains(plot)) }
    }

    @Test("Old Testament Places lean left, New Testament Places lean right")
    func lean() {
        let i = island(["genesis", "matthew", "exodus", "mark", "psalms", "luke", "isaiah", "romans"])
        func mean(_ t: Testament) -> CGFloat {
            let ps = i.plots.filter { BibleCatalog.book(id: $0.bookID)?.testament == t }.map { $0.centre.y - $0.centre.x }
            return ps.reduce(0, +) / CGFloat(ps.count)
        }
        #expect(mean(.old) > mean(.new))
    }

    @Test("Each coastal book adds only its core and skirt beyond the joining strip")
    func waterside() {
        let books = BibleCatalog.books.filter {
            [.harbour, .fishingVillage, .coastTown].contains(PlaceData.spec(for: $0.id).style)
        }
        #expect(books.count == 20)
        let expected = Set((19...25).flatMap { x in (-3...3).map { Island.Tile(x: x, y: $0) } })
        for book in books {
            let built = island([book.id], placements: [book.id: IslandPlacement(x: 20, y: -2, moved: true)])
            let patch = Set(built.tiles.filter { $0.x >= 19 })
            #expect(patch == expected, "\(book.id)")
        }
    }

    @Test("Roads join every Place to the island, over land")
    func roads() {
        let i = island(["genesis", "john", "ruth", "jonah", "acts", "psalms", "romans"])
        #expect(i.roads.count == i.allPlots.count) // each Place, plus the Library to the start
        let land = Set(i.tiles)
        for road in i.roads {
            #expect(road.count >= 2)
            #expect(road.allSatisfy { land.contains($0) })
            for (a, b) in zip(road, road.dropFirst()) { #expect(abs(a.x - b.x) + abs(a.y - b.y) <= 1) }
        }
    }

    @Test("All the roads are one connected network, and every walk to the Library steps tile by tile")
    func roadsConnect() {
        for island in [island(["genesis", "john", "ruth", "jonah", "acts", "psalms", "romans"]),
                       Island.build(chapters: BibleProgressFixture.reads, quizzes: [], verses: [], features: [.library, .throne],
                                    richnessOverride: 5)] {
            // Road tiles form a single piece (4-way neighbours).
            let tiles = Set(island.roads.flatMap { $0 })
            var seen: Set<Island.Tile> = [], pieces = 0
            for t in tiles where !seen.contains(t) {
                pieces += 1
                var stack = [t]
                seen.insert(t)
                while let c = stack.popLast() {
                    for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                        let n = Island.Tile(x: c.x + dx, y: c.y + dy)
                        if tiles.contains(n), seen.insert(n).inserted { stack.append(n) }
                    }
                }
            }
            #expect(pieces == 1)
            // Every Place's walk to the Library exists and never jumps (no gliding through buildings).
            for plot in island.plots {
                let walk = island.routeToLibrary(from: plot.bookID)
                #expect(!walk.isEmpty, "\(plot.bookID) has no road to the Library")
                for (a, b) in zip(walk, walk.dropFirst()) { #expect(abs(a.x - b.x) + abs(a.y - b.y) == 1, "\(plot.bookID)") }
                if let library = island.library { #expect(library.rect.contains(CGPoint(x: CGFloat(walk.last!.x) + 0.5, y: CGFloat(walk.last!.y) + 0.5))) }
            }
            // Travellers' roads never jump either.
            for t in Traveller.make(island: island) {
                for (a, b) in zip(t.road, t.road.dropFirst()) { #expect(abs(a.x - b.x) + abs(a.y - b.y) <= 1) }
            }
        }
    }

    @Test("A Place you moved stays exactly there; others avoid it and roads follow it")
    func moved() {
        let auto = island(["ruth", "john", "jonah", "acts"])
        let moved = island(["ruth", "john", "jonah", "acts", "genesis"], placements: ["ruth": IslandPlacement(x: 14, y: -12, moved: true)])
        let ruth = moved.plots.first { $0.bookID == "ruth" }!
        #expect(ruth.x == 14 && ruth.y == -12)
        #expect(moved.conflicts.isEmpty)
        for p in moved.plots where p.bookID != "ruth" { #expect(!p.rect.insetBy(dx: -0.5, dy: -0.5).intersects(ruth.rect)) }
        #expect(moved.roads != auto.roads)
        // Ruth's pieces moved with her Place.
        let piece = moved.items.first { $0.source == .place(book: "ruth", piece: 0) }!
        #expect(ruth.rect.contains(CGPoint(x: piece.gx, y: piece.gy)))
    }

    @Test("Overlapping a saved place is flagged, so it can't be dropped there")
    func overlap() {
        let auto = island(["ruth", "john"])
        let john = auto.plots.first { $0.bookID == "john" }!
        var frozen = auto.placements
        frozen["ruth"] = IslandPlacement(x: john.x + 1, y: john.y, moved: true)
        #expect(!island(["ruth", "john"], placements: frozen).conflicts.isEmpty)
    }

    @Test("Tidy up re-places only unmoved Places")
    func tidy() {
        let auto = island(["ruth", "john", "acts"])
        var frozen = auto.placements
        frozen["ruth"] = IslandPlacement(x: 16, y: 16, moved: true)
        let tidied = island(["ruth", "john", "acts"], placements: frozen.filter { $0.value.moved })
        #expect(tidied.plots.first { $0.bookID == "ruth" }.map { $0.x == 16 && $0.y == 16 } == true)
        #expect(tidied.conflicts.isEmpty)
    }

    @Test("Saved Place rotation is ignored while its position and pieces remain stable")
    func savedRotationIsIgnored() throws {
        do {
            let oldScenesEnabled = SceneSystem.scenesEnabled
            defer { SceneSystem.scenesEnabled = oldScenesEnabled }
            SceneSystem.scenesEnabled = false
            let chapterOne = Island.build(chapters: [("revelation", 1, start)], quizzes: [], verses: [])
            #expect(chapterOne.items.contains { $0.kind == .piece(.goldGate) })
            #expect(!chapterOne.items.contains { $0.kind == .piece(.wall) })

            let chapters = [("revelation", 1, start), ("revelation", 2, start.addingTimeInterval(86_400))]
            let plain = Island.build(chapters: chapters, quizzes: [], verses: [],
                                     placements: ["revelation": IslandPlacement(x: 20, y: 20, rotation: 0, moved: true)])
            let i = Island.build(chapters: chapters, quizzes: [], verses: [],
                                 placements: ["revelation": IslandPlacement(x: 20, y: 20, rotation: 3, moved: true)])
            #expect(i.signature == plain.signature)
            #expect(i.plots.map { "\($0.x),\($0.y)" } == plain.plots.map { "\($0.x),\($0.y)" })
            #expect(i.items.map { "\($0.gx)|\($0.gy)|\($0.turned)" } == plain.items.map { "\($0.gx)|\($0.gy)|\($0.turned)" })
            let layout = IslandLayout(island: i, size: CGSize(width: 390, height: 844), zoom: 3)
            let index = try #require(i.items.firstIndex { $0.kind == .piece(.wall) })
            #expect(i.items[index].source == .place(book: "revelation", piece: 1))
            let b = i.items[index]
            let hit = IslandHitTester.hit(point: layout.point(b.gx, b.gy), layout: layout, items: i.items)
            #expect(hit.map { i.items[$0].source.bookID } == "revelation")
        }

        do {
            let chapters = [("psalms", 1, start), ("psalms", 2, start.addingTimeInterval(86_400))]
            let plain = Island.build(chapters: chapters, quizzes: [], verses: [],
                                     placements: ["psalms": IslandPlacement(x: 20, y: 20, rotation: 0, moved: true)])
            let i = Island.build(chapters: chapters, quizzes: [], verses: [],
                                 placements: ["psalms": IslandPlacement(x: 20, y: 20, rotation: 3, moved: true)])
            #expect(i.signature == plain.signature)
            #expect(i.plots.map { "\($0.x),\($0.y)" } == plain.plots.map { "\($0.x),\($0.y)" })
            #expect(i.items.map { "\($0.gx)|\($0.gy)|\($0.turned)" } == plain.items.map { "\($0.gx)|\($0.gy)|\($0.turned)" })
        }
    }
}

extension PlacementTests {
    @Test func formerFringe() throws {
        try checkLaunch(moved: true, checkExtra: true)
    }

    @Test(arguments: [false, true])
    func savedRows(moved: Bool) throws {
        try checkLaunch(moved: moved, checkExtra: false)
    }

    private func checkLaunch(moved: Bool, checkExtra: Bool) throws {
        let container = try ModelContainer(for: Schema(AppSchema.models),
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        defer { withExtendedLifetime(container) {} }
        let context = container.mainContext
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(true, forKey: "island.decorationsRepaired")
        defaults.set(IslandMigration.current, forKey: IslandMigration.versionKey)
        let saved = ["feature:forest": IslandPlacement(x: 18, y: 0, moved: moved),
                     "genesis": IslandPlacement(x: -10, y: 0, rotation: 2, moved: true),
                     IslandPlacement.libraryKey: IslandPlacement(x: 4, y: -4)]
        for (key, spot) in saved {
            context.insert(PlacedItem(key: key, x: spot.x, y: spot.y, rotation: spot.rotation, moved: spot.moved))
        }
        context.insert(ChapterRead(bookID: "genesis", chapterNumber: 2, date: start))
        // East border of the old five-cell forest.
        let tree = PlacedExtra(kind: .tree, x: 23.5, y: 2.5)
        context.insert(tree)
        try context.save()
        func snapshot() throws -> [String] {
            let fresh = ModelContext(container)
            let plots = try fresh.fetch(FetchDescriptor<PlacedItem>()).map {
                "\($0.persistentModelID) \($0.key) \($0.x) \($0.y) \($0.rotation) \($0.moved) \($0.date.timeIntervalSince1970)"
            }
            let reads = try fresh.fetch(FetchDescriptor<ChapterRead>()).map {
                "\($0.persistentModelID) \($0.bookID) \($0.chapterNumber) \($0.checked) \($0.date.timeIntervalSince1970)"
            }
            return (plots + reads).sorted()
        }
        let before = try snapshot()
        IslandBackfill.run(context, defaults: defaults)
        let after = try snapshot()
        #expect(before == after)
        guard checkExtra else { return }
        let home = Island.build(chapters: [("genesis", 2, start)], quizzes: [], verses: [], features: [.library], placements: saved)
        let point = CGPoint(x: tree.x, y: tree.y)
        #expect(point != CGPoint(x: 23.5, y: 2.5))
        #expect(home.isOpenLand(.init(x: Int(floor(point.x)), y: Int(floor(point.y)))))
        #expect(defaults.bool(forKey: "island.decorationsRepaired.forestRemoved"))
        let fresh = ModelContext(container)
        IslandBackfill.run(fresh, defaults: defaults)
        let rows = try fresh.fetch(FetchDescriptor<PlacedExtra>())
        #expect(rows.count == 1)
        let again = try #require(rows.first)
        #expect(again.uid == tree.uid && CGPoint(x: again.x, y: again.y) == point)
    }

    @Test func ordinaryLand() {
        func home(_ genesis: Int, _ psalm: Int) -> Island {
            Island.build(chapters: [("genesis", genesis, start), ("psalms", psalm, start.addingTimeInterval(1))],
                         quizzes: [], verses: [], features: [.library])
        }
        let trees = home(2, 1)
        let ordinary = home(4, 2)
        #expect(trees.allPlots.count == 3)
        #expect(Set(trees.tiles) == Set(ordinary.tiles))
        #expect(trees.roads.count == ordinary.roads.count)
        #expect(!UnlockNotices.all(island: trees).contains { $0.id == "forest" })
    }

    @Test func manyForestGaps() {
        checkForestGap([3] + Array(stride(from: 23, through: 323, by: 15)))
    }

    @Test func singleForestGap() {
        checkForestGap([3, 23])
    }

    private func checkForestGap(_ positions: [Int]) {
        let ids = BibleCatalog.books.prefix(positions.count).map(\.id)
        var saved = ["feature:forest": IslandPlacement(x: 13, y: 0, moved: true)]
        for (id, x) in zip(ids, positions) {
            saved[id] = IslandPlacement(x: x, y: 0, moved: true)
        }
        let result = island(ids, placements: saved)
        #expect(connected(result))
        let placements = result.placements
        for (id, x) in zip(ids, positions) {
            #expect(placements[id]?.x == x, "\(id)")
            #expect(placements[id]?.y == 0, "\(id)")
            #expect(!result.routeToLibrary(from: id).isEmpty, "\(id)")
        }
    }

    @Test func legacyRoads() {
        let chapters = BibleCatalog.books.flatMap { book in
            (1...book.chapterCount).map { (book.id, $0, start.addingTimeInterval(Double($0))) }
        }
        func home(_ saved: [String: IslandPlacement]) -> Island {
            Island.build(chapters: chapters, quizzes: [], verses: [], features: [.library, .throne], placements: saved)
        }
        var saved = home(["feature:forest": IslandPlacement(x: 18, y: 0, moved: true)]).placements
        saved["feature:forest"] = IslandPlacement(x: 18, y: 0, moved: true)
        let result = home(saved)
        #expect(connected(result))
        #expect(result.plots.count == 66)
        for book in BibleCatalog.books {
            #expect(!result.routeToLibrary(from: book.id).isEmpty, "\(book.id)")
        }
    }
}
