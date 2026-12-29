import SwiftUI
import Testing
@testable import Promised_Land

@MainActor
struct GrowthMomentTests {
    @Test func timing() throws {
        try check("genesis", 1, slots: ["06_LN", "01_ED"], starts: [60, 290], length: 1.44)
        try check("joel", 2, slots: ["10_ST", "01_JF", "02_T1", "03_VY", "04_LC", "05_T2", "08_T3", "09_B1", "11_LB", "12_F1"],
                  starts: [60, 230, 400, 570, 740, 910, 1080, 1250, 1420, 1590], length: 2.74)
        try check("lamentations", 3, slots: ["01_MW", "02_T1", "06_T3", "08_F1", "09_MD", "15_T2", "16_PS", "21_HL"],
                  starts: [60, 272.5, 485, 697.5, 910, 1122.5, 1335, 1547.5], length: 2.9475)

        let joel = try #require(Island.single(bookID: "joel", distinct: 2, totalReads: 2).items.first)
        let replaced = try #require(GrowthMoment.scene(item: joel, from: 1, to: 2).pieces.first)
        #expect(replaced.previous?.rawValue == "code_dry_stream")

        let starter = GrowthMoment.starter()
        #expect(starter.pieces.map(\.slot) == ["code_bonsai_pool", "code_flowers", "code_bonsai"])
        #expect(starter.pieces.map(\.startMilliseconds) == [60, 290, 520])
        #expect(starter.playLength == 1.67)
    }

    @Test func beatDuration() throws {
        let island = Island.single(bookID: "joel", distinct: 2, totalReads: 2)
        let step = try #require(RevealPlanner.plan(island: island, before: ["joel": 1], chapterOrder: ["joel": [1, 2]]).steps.first)
        #expect(step.playLength == 2.74)
        #expect(abs(step.beatDuration(reduceMotion: false) - 3.34) < 0.0001)
        #expect(step.beatDuration(reduceMotion: true) == step.duration - 0.75)

        let library = RevealStep(id: "library", bookID: "library", kind: .library, caption: "", progressLabel: "",
                                 progress: 0, changes: [], focus: 0, moment: nil)
        #expect(library.duration == 3.8)
        #expect(library.beatDuration(reduceMotion: false) == 3.05)
        #expect(library.beatDuration(reduceMotion: true) == 1.6)
    }

    private func check(_ book: String, _ stage: Int, slots: [String], starts: [Double], length: Double) throws {
        let item = try #require(Island.single(bookID: book, distinct: stage, totalReads: stage).items.first)
        let moment = GrowthMoment.scene(item: item, from: stage - 1, to: stage)
        #expect(moment.pieces.map(\.slot) == slots)
        #expect(moment.pieces.map(\.startMilliseconds) == starts)
        #expect(abs(moment.playLength - length) < 0.0001)
    }
}

extension GrowthMomentTests {
    @Test func genesisTenKeepsAnUnchangedPixelOpaqueDuringFade() throws {
        let item = try #require(Island.single(bookID: "genesis", distinct: 10, totalReads: 10).items.first)
        let moment = GrowthMoment.scene(item: item, from: 9, to: 10)
        let drawing = GrowthMoment.SceneDrawing(item: item, from: 9, to: 10, moment: moment)
        let unchanged = try #require(drawing.entries.first { !$0.changed }).new.slot

        // Isolate a pixel covered only by this unchanged piece.
        func pixel(_ drawing: GrowthMoment.SceneDrawing, fade: CGFloat, reduceMotion: Bool) throws -> Data {
            try render { context in
                drawing.draw(&context, item: item, u: 1, elapsed: 0, fade: fade, reduceMotion: reduceMotion) { canvas, events, opacity in
                    guard events.contains(where: { $0.slot == unchanged }) else { return }
                    var piece = canvas
                    piece.opacity *= opacity
                    piece.fill(Path(CGRect(x: 0, y: 0, width: 1, height: 1)), with: .color(.black))
                }
            }
        }

        let normal = try render {
            $0.fill(Path(CGRect(x: 0, y: 0, width: 1, height: 1)), with: .color(.black))
        }
        #expect(try pixel(drawing, fade: 1, reduceMotion: true) == normal)
        #expect(try pixel(drawing, fade: 0.5, reduceMotion: true) == normal)
        let combined = GrowthMoment.SceneDrawing(item: item, from: 9, to: 10, moment: nil)
        #expect(try pixel(combined, fade: 0.5, reduceMotion: false) == normal)
    }

    @Test func motionEndMatchesNormalScene() throws {
        for book in ["genesis", "joshua", "daniel"] {
            for stage in [1, 3, 6] {
                let item = try #require(Island.single(bookID: book, distinct: stage, totalReads: stage).items.first)
                let moment = GrowthMoment.scene(item: item, from: stage - 1, to: stage)
                let drawing = GrowthMoment.SceneDrawing(item: item, from: stage - 1, to: stage, moment: moment)
                let normal = try render { SceneSystem.draw(&$0, item: item, u: 1) }
                let reveal = try render {
                    SceneSystem.drawReveal(&$0, item: item, u: 1, drawing: drawing,
                                           elapsed: moment.playLength + 0.6, fade: 1, reduceMotion: false)
                }
                #expect(normal == reveal, "\(book) \(stage)")
            }
        }
    }

    @Test func replacedPieceAndReduceMotion() throws {
        let item = try #require(Island.single(bookID: "joel", distinct: 2, totalReads: 2).items.first)
        let moment = GrowthMoment.scene(item: item, from: 1, to: 2)
        let drawing = GrowthMoment.SceneDrawing(item: item, from: 1, to: 2, moment: moment)
        let replaced = try #require(drawing.entries.first { $0.new.slot == "02_T1" })
        let old = try #require(replaced.old)
        var stored: [SceneEvent] = []
        _ = try render { context in
            drawing.draw(&context, item: item, u: 1, elapsed: 0.3, fade: 0.15, reduceMotion: false) { _, events, _ in
                stored += events
            }
        }
        #expect(stored.contains(old))
        #expect(!stored.contains(replaced.new))
        #expect(replaced.moving(at: 0.6, reduceMotion: false) != nil)
        #expect(replaced.moving(at: 0.6, reduceMotion: true) == nil)
        let fadeOnly = GrowthMoment.SceneDrawing(item: item, from: 1, to: 2, moment: nil)
        let expected = try render {
            SceneSystem.drawReveal(&$0, item: item, u: 1, drawing: fadeOnly,
                                   elapsed: 0.6, fade: 0.3, reduceMotion: false)
        }
        let reduced = try render {
            SceneSystem.drawReveal(&$0, item: item, u: 1, drawing: drawing,
                                   elapsed: 0.6, fade: 0.3, reduceMotion: true)
        }
        #expect(reduced == expected)
    }

    private func render(_ draw: @escaping (inout GraphicsContext) -> Void) throws -> Data {
        let renderer = ImageRenderer(content: Canvas { context, _ in
            context.translateBy(x: 180, y: 210)
            draw(&context)
        }.frame(width: 360, height: 280))
        renderer.scale = 1
        let image = try #require(renderer.uiImage)
        return try #require(image.pngData())
    }
}

#if DEBUG
extension GrowthMomentTests {
    @Test func debugPlaybackTargetsOnlyAnExistingTile() throws {
        let island = Island.single(bookID: "joshua", distinct: 2, totalReads: 2)
        let request = try #require(DebugGrowthRequest(argument: "joshua:6"))
        let step = try #require(RevealPlanner.debugStep(island: island, request: request))
        #expect(step.changes == [.init(index: step.focus, from: 5, to: 6)])
        #expect(island.items[step.focus].progress == 2)
        #expect(RevealPlanner.debugStep(island: island, request: .init(bookID: "genesis", chapter: 6)) == nil)
        #expect(RevealPlanner.debugStep(island: island, request: .init(bookID: "joshua", chapter: 25)) == nil)
        #expect(DebugGrowthRequest(argument: "joshua::6") == nil)
    }
}
#endif
