import CoreGraphics
import Foundation

/// One beat of the "see it built" moment: the camera glides to a Place, the new piece rises
/// (or a field or village spreads), and a caption says what the chapter built.
struct RevealStep: Equatable, Identifiable {
    enum Kind: Equatable { case found, grow, complete, combined, library, starter }

    /// An island item changing during this step: its growth goes from `from` to `to`
    /// (0 = not there yet, so it pops up; otherwise it spreads).
    struct Change: Equatable {
        let index: Int
        let from: CGFloat
        let to: CGFloat
    }

    let id: String
    let bookID: String
    let kind: Kind
    /// "Ruth 2: the barn is built".
    let caption: String
    /// "The Farmstead · 2 of 4 chapters".
    let progressLabel: String
    let progress: Double
    let changes: [Change]
    /// The item the camera looks at and the sparkles burst from.
    let focus: Int
    let moment: GrowthMoment?

    var playLength: Double? { moment?.playLength }

    var originalBeatDuration: Double { duration - 0.75 }

    func beatDuration(reduceMotion: Bool) -> Double {
        if reduceMotion { return kind == .library ? 1.6 : originalBeatDuration }
        guard let playLength else { return originalBeatDuration }
        return max(originalBeatDuration, playLength + 0.6)
    }

    /// Seconds this beat lasts (founding and completing are a little bigger).
    var duration: Double {
        switch kind {
        case .grow: 2.8
        case .found, .complete: 3.4
        case .combined: 3.4
        case .library: 3.8
        case .starter: 3.4
        }
    }
}

/// Works out the reveal after reading. Pure, so it's testable.
enum RevealPlanner {
    static func starterStep(island: Island) -> RevealStep? {
        guard let index = island.index(of: .starter) else { return nil }
        return RevealStep(id: "starter-psalm-1", bookID: "psalms", kind: .starter,
                          caption: "Psalm 1: a tree grows by the water",
                          progressLabel: "The tree by the water", progress: 1,
                          changes: [.init(index: index, from: 0, to: 1)], focus: index, moment: .starter())
    }
    /// The Library growing to a new stage: the new wing or floor rises where the old one stood.
    /// - Parameter seen: the stage it had when the island was last seen.
    static func libraryStep(island: Island, seen: LibraryStage) -> RevealStep? {
        guard let index = island.index(of: .library) else { return nil }
        let item = island.items[index]
        let now = LibraryArt.stage(of: item)
        guard now > seen else { return nil }
        let g = island.libraryGrowth
        let label = "The Library · \(g.volumes) \(g.volumes == 1 ? "volume" : "volumes"), \(g.notes) \(g.notes == 1 ? "note" : "notes")"
        return RevealStep(id: "library-\(now.rawValue)", bookID: "library", kind: .library, caption: now.caption,
                          progressLabel: label, progress: g.progressToNext,
                          changes: [.init(index: index, from: CGFloat(seen.rawValue + 1), to: CGFloat(now.rawValue + 1))], focus: index, moment: nil)
    }

    /// More than this many chapters at once play as one combined reveal.
    static let maxSequence = 3

    /// - Parameters:
    ///   - island: the island as it is now (with the new chapters built).
    ///   - before: distinct chapters per book when the island was last seen.
    ///   - chapterOrder: each book's distinct (checked) chapters, in the order first read.
    /// - Returns: the beats to play, and the growth every changing item should show before they start.
    static func plan(island: Island, before: [String: Int], chapterOrder: [String: [Int]]) -> (steps: [RevealStep], initial: [Int: CGFloat]) {
        var raw: [(book: String, step: Int, founding: Bool)] = []
        for (bookID, growth) in island.growth.sorted(by: { $0.key < $1.key }) where growth.isFounded {
            let now = chapterOrder[bookID]?.count ?? 0
            let old = before[bookID] ?? 0
            guard now > old else { continue }
            let foundingPsalms = bookID == "psalms" && before[bookID] == nil && now >= 2
            if foundingPsalms {
                raw.append((bookID, 2, true))
                if now >= 3 {
                    for k in 3...now { raw.append((bookID, k, false)) }
                }
            } else {
                for k in (old + 1)...now { raw.append((bookID, k, false)) }
            }
        }
        guard !raw.isEmpty else { return ([], [:]) }
        // Steps play book by book, each book's chapters in the order they were read.
        var initial: [Int: CGFloat] = [:]
        for book in Set(raw.map(\.book)) {
            let first = raw.filter { $0.book == book }.map(\.step).min()!
            let startsAtFounding = raw.contains { $0.book == book && $0.founding }
            let from = startsAtFounding ? 0 : first - 1
            for change in changes(island: island, bookID: book, from: from, to: chapterOrder[book]?.count ?? 0) {
                initial[change.index] = change.from
            }
        }
        if raw.count > maxSequence {
            return ([combined(island: island, raw: raw, chapterOrder: chapterOrder)], initial)
        }
        let steps = raw.compactMap { step(island: island, bookID: $0.book, k: $0.step,
                                          foundingPsalm: $0.founding, chapterOrder: chapterOrder) }
        return (steps, initial)
    }

    #if DEBUG
    static func debugStep(island: Island, request: DebugGrowthRequest) -> RevealStep? {
        guard let book = BibleCatalog.book(id: request.bookID), (1...book.chapterCount).contains(request.chapter),
              let focus = island.placeIndex(book.id), SceneSystem.isSceneBook(book.id) else { return nil }
        let change = RevealStep.Change(index: focus, from: CGFloat(request.chapter - 1), to: CGFloat(request.chapter))
        return step(island: island, bookID: book.id, k: request.chapter, chapterOrder: [:], only: change)
    }
    #endif

    private static func step(island: Island, bookID: String, k: Int, foundingPsalm: Bool = false,
                             chapterOrder: [String: [Int]], only change: RevealStep.Change? = nil) -> RevealStep? {
        guard let book = BibleCatalog.book(id: bookID) else { return nil }
        let spec = PlaceData.spec(for: bookID)
        let diff = change.map { [$0] } ?? changes(island: island, bookID: bookID, from: foundingPsalm ? 0 : k - 1, to: k)
        let arriving: Int? = diff.first(where: { $0.from == 0 })?.index
        let growing: Int? = diff.first?.index
        guard let focus = arriving ?? growing ?? island.placeIndex(bookID) else { return nil }
        let chapter = chapterOrder[bookID].flatMap { k - 1 < $0.count ? $0[k - 1] : nil } ?? k
        let kind: RevealStep.Kind = k == 1 || foundingPsalm ? .found : k == book.chapterCount ? .complete : .grow
        let caption = "\(book.name) \(chapter): \(ChapterGrowthStep(book: book, step: k).caption)"
        return RevealStep(id: "\(bookID)-\(k)", bookID: bookID, kind: kind, caption: caption,
                          progressLabel: "\(spec.name) · \(k) of \(book.chapterCount) \(book.chapterCount == 1 ? "chapter" : "chapters")",
                          progress: Double(k) / Double(book.chapterCount), changes: diff, focus: focus,
                          moment: growthMoment(island: island, changes: diff, focus: focus))
    }

    private static func combined(island: Island, raw: [(book: String, step: Int, founding: Bool)], chapterOrder: [String: [Int]]) -> RevealStep {
        var all: [RevealStep.Change] = []
        let books = Array(Set(raw.map(\.book))).sorted()
        for book in books {
            let first = raw.filter { $0.book == book }.map(\.step).min()!
            let startsAtFounding = raw.contains { $0.book == book && $0.founding }
            all += changes(island: island, bookID: book,
                           from: startsAtFounding ? 0 : first - 1,
                           to: chapterOrder[book]?.count ?? 0)
        }
        // Focus on the Place that grew the most.
        let main = books.max { a, b in raw.filter { $0.book == a }.count < raw.filter { $0.book == b }.count }!
        let book = BibleCatalog.book(id: main)
        let k = chapterOrder[main]?.count ?? 0
        let n = book?.chapterCount ?? 1
        let spec = PlaceData.spec(for: main)
        let focus = all.first { island.items.indices.contains($0.index) && island.items[$0.index].source.bookID == main }?.index
            ?? island.placeIndex(main) ?? 0
        let built = raw.reduce(0) { $0 + ($1.founding ? 2 : 1) }
        let places = books.count == 1 ? spec.name : "\(books.count) Places"
        return RevealStep(id: "combined-\(raw.count)-\(main)", bookID: main, kind: .combined,
                          caption: "\(built) chapters built: \(places) grew", progressLabel: "\(spec.name) · \(k) of \(n) chapters",
                          progress: Double(k) / Double(n), changes: all, focus: focus,
                          moment: growthMoment(island: island, changes: all, focus: focus))
    }

    private static func growthMoment(island: Island, changes: [RevealStep.Change], focus: Int) -> GrowthMoment? {
        guard island.items.indices.contains(focus),
              let change = changes.first(where: { $0.index == focus }) else { return nil }
        let item = island.items[focus]
        guard item.source.bookID.map(SceneSystem.isSceneBook) == true else { return nil }
        return .scene(item: item, from: Int(change.from), to: Int(change.to))
    }

    /// The items of a book's Place whose growth differs between `from` and `to` chapters read.
    static func changes(island: Island, bookID: String, from a: Int, to b: Int) -> [RevealStep.Change] {
        guard let book = BibleCatalog.book(id: bookID) else { return [] }
        let spec = PlaceData.spec(for: bookID)
        let old = PlaceGrowth.after(max(0, a), spec: spec, chapters: book.chapterCount)
        let new = PlaceGrowth.after(b, spec: spec, chapters: book.chapterCount)
        var out: [RevealStep.Change] = []
        for (index, item) in island.items.enumerated() {
            if SceneSystem.isSceneBook(bookID), item.source.bookID == bookID {
                let chapters = BibleCatalog.book(id: bookID)?.chapterCount ?? 0
                let f = CGFloat(max(0, min(a, chapters))), t = CGFloat(max(0, min(b, chapters)))
                if f != t { out.append(.init(index: index, from: f, to: t)) }
                continue
            }
            switch item.source {
            case .place(bookID, let piece):
                let f = CGFloat(old.pieces[piece] ?? 0), t = CGFloat(new.pieces[piece] ?? 0)
                if f != t { out.append(.init(index: index, from: f, to: t)) }
            case .flourish(bookID):
                let f = CGFloat(min(PlaceGrowth.flourishCap, old.flourish)), t = CGFloat(min(PlaceGrowth.flourishCap, new.flourish))
                if f != t { out.append(.init(index: index, from: f, to: t)) }
            default:
                continue
            }
        }
        return out
    }
}
