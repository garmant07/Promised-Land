import SwiftUI

struct GrowthMoment: Equatable {
    struct Piece: Equatable {
        let slot: String
        let sprite: CodeSprite
        let previous: CodeSprite?
        let move: SpriteMove
        let startMilliseconds: Double
        let durationMilliseconds: Int

        func progress(at elapsed: Double) -> CGFloat {
            CGFloat(min(1, max(0, (elapsed * 1000 - startMilliseconds) / Double(durationMilliseconds))))
        }
    }

    let pieces: [Piece]

    var playLength: Double {
        (pieces.map { $0.startMilliseconds + Double($0.durationMilliseconds) }.max() ?? 0) / 1000
    }

    static func scene(item: Island.Item, from: Int, to: Int) -> Self {
        let old = Dictionary(uniqueKeysWithValues: SceneSystem.revealOrder(for: item, at: from).map { ($0.slot, $0) })
        let changed = SceneSystem.revealOrder(for: item, at: to).compactMap { event -> (String, String, String?)? in
            let previous = old[event.slot]
            if let previous, SceneSystem.sameAppearance(previous, event) { return nil }
            return (event.slot, event.sprite, previous?.sprite)
        }
        return schedule(changed)
    }

    static func starter() -> Self {
        schedule(StarterTileArt.sprites.map { ($0.name, $0.name, nil) })
    }

    private static func schedule(_ changed: [(slot: String, sprite: String, previous: String?)]) -> Self {
        guard !changed.isEmpty, let moves = SpriteMoves.shared else { return Self(pieces: []) }
        let gap = min(230, 1700 / Double(changed.count))
        let pieces = changed.enumerated().compactMap { index, event -> Piece? in
            guard let sprite = CodeSprite(rawValue: event.sprite),
                  let move = moves.move(for: event.sprite),
                  let duration = moves.durationMilliseconds(for: move), duration > 0 else { return nil }
            return Piece(slot: event.slot, sprite: sprite, previous: event.previous.flatMap(CodeSprite.init(rawValue:)),
                         move: move, startMilliseconds: 60 + Double(index) * gap, durationMilliseconds: duration)
        }
        return Self(pieces: pieces)
    }
}

extension GrowthMoment {
    static func prepare(moment: GrowthMoment?, scenes: [Int: SceneDrawing], reduceMotion: Bool,
                        duringGlide: Bool, isCurrent: () -> Bool) async {
        let pieces = (reduceMotion ? nil : moment)?.pieces ?? []
        let sceneNames = scenes.keys.sorted().flatMap { index in
            scenes[index].map { ($0.old + $0.new).map(\.sprite) } ?? []
        }
        let pieceNames = pieces.flatMap { [$0.sprite.rawValue] + ($0.previous.map { [$0.rawValue] } ?? []) }
        var loaded: Set<String> = []
        var timing = PerfProbe.GrowthPreparation()
        defer { timing.report() }
        for name in sceneNames + pieceNames where loaded.insert(name).inserted {
            guard isCurrent() else { return }
            timing.measure {
                _ = ArtAssets.image(name)
            }
            if duringGlide { await Task.yield() }
        }
        for piece in pieces {
            guard isCurrent() else { return }
            timing.measure {
                SpriteMotion.prepare(piece.move, piece.sprite, replacing: piece.previous)
            }
            if duringGlide { await Task.yield() }
        }
    }

    struct SceneDrawing {
        struct Entry {
            let new: SceneEvent
            let old: SceneEvent?
            let motion: Piece?
            let changed: Bool

            func moving(at elapsed: Double, reduceMotion: Bool) -> Piece? {
                guard !reduceMotion, let motion else { return nil }
                let progress = motion.progress(at: elapsed)
                return progress > 0 && progress < 1 ? motion : nil
            }
        }

        let old: [SceneEvent]
        let new: [SceneEvent]
        let entries: [Entry]
        let moment: GrowthMoment?
        private let fadeOrder: [SceneEvent]
        private let changedSlots: Set<String>
        private let newBySlot: [String: SceneEvent]

        init(item: Island.Item, from: Int, to: Int, moment: GrowthMoment?) {
            self.moment = moment
            old = SceneSystem.revealOrder(for: item, at: from)
            new = SceneSystem.revealOrder(for: item, at: to)
            let oldBySlot = Dictionary(uniqueKeysWithValues: old.map { ($0.slot, $0) })
            let motionBySlot = Dictionary(uniqueKeysWithValues: (moment?.pieces ?? []).map { ($0.slot, $0) })
            entries = new.map { event in
                let previous = oldBySlot[event.slot]
                return Entry(new: event, old: previous, motion: motionBySlot[event.slot],
                             changed: previous.map { !SceneSystem.sameAppearance($0, event) } ?? true)
            }
            let changed = Set(entries.filter(\.changed).map { $0.new.slot })
            changedSlots = changed
            newBySlot = Dictionary(uniqueKeysWithValues: new.map { ($0.slot, $0) })
            fadeOrder = SceneSystem.drawOrder(
                for: (old.filter { changed.contains($0.slot) } + new).sorted { $0.slot < $1.slot },
                bookID: item.source.bookID, cache: false
            )
        }

        func draw(_ context: inout GraphicsContext, item: Island.Item, u: CGFloat,
                  elapsed: Double, fade: CGFloat, reduceMotion: Bool,
                  picture: (inout GraphicsContext, [SceneEvent], CGFloat) -> Void) {
            if reduceMotion || moment == nil {
                if fade <= 0 {
                    picture(&context, old, 1)
                } else if fade >= 1 {
                    picture(&context, new, 1)
                } else {
                    for event in fadeOrder {
                        let opacity = changedSlots.contains(event.slot)
                            ? (newBySlot[event.slot] == event ? fade : 1 - fade)
                            : 1
                        picture(&context, [event], opacity)
                    }
                }
                return
            }
            for entry in entries {
                guard entry.changed else {
                    picture(&context, [entry.new], 1)
                    continue
                }
                let progress = entry.motion?.progress(at: elapsed) ?? fade
                if let motion = entry.moving(at: elapsed, reduceMotion: reduceMotion) {
                    motion.draw(&context, event: entry.new, replacing: entry.old, span: item.span, u: u, progress: progress)
                } else if progress == 1 {
                    picture(&context, [entry.new], 1)
                } else {
                    if let old = entry.old { picture(&context, [old], 1 - progress) }
                    if progress > 0 { picture(&context, [entry.new], progress) }
                }
            }
        }
    }
}

extension GrowthMoment.Piece {
    func draw(_ context: inout GraphicsContext, event: SceneEvent, replacing old: SceneEvent?,
              span: CGFloat, u: CGFloat, progress: CGFloat) {
        let m = 1 - pow(1 - progress, 3)
        var positionU = event.u
        var positionV = event.v
        var width = event.width
        if let old {
            positionU = old.u + (event.u - old.u) * m
            positionV = old.v + (event.v - old.v) * m
            width = old.width + (event.width - old.width) * m
            if sprite == previous { width *= 1 + sin(.pi * progress) * 0.05 }
        }
        let ground = CGPoint(x: (positionU - positionV) * span * 22 * u,
                             y: (positionU + positionV - 1) * span * 11 * u)
        draw(&context, ground: ground, width: span * 44 * u * width, mirrored: event.mirror, progress: progress)
    }

    func draw(_ context: inout GraphicsContext, ground: CGPoint, width: CGFloat, mirrored: Bool = false, progress: CGFloat) {
        var canvas = context
        let scale = width / 256
        canvas.translateBy(x: ground.x, y: ground.y)
        canvas.scaleBy(x: mirrored ? -scale : scale, y: scale)
        for shape in SpriteMotion.shapes(sprite, replacing: previous, t: progress, kind: move) {
            switch shape {
            case .face(let points, let color, let opacity):
                let path = Path { path in
                    path.addLines(points)
                    path.closeSubpath()
                }
                canvas.fill(path, with: .color(color.opacity(Double(opacity))))
            case .glow(let center, let edge, let opacity):
                let radius = hypot(edge.x - center.x, edge.y - center.y)
                let stops: [Gradient.Stop] = [
                    .init(color: Color(red: 1, green: 226.0 / 255, blue: 140.0 / 255).opacity(0.85 * Double(opacity)), location: 0),
                    .init(color: Color(red: 1, green: 205.0 / 255, blue: 110.0 / 255).opacity(0.35 * Double(opacity)), location: 0.4),
                    .init(color: Color(red: 1, green: 205.0 / 255, blue: 110.0 / 255).opacity(0), location: 1)
                ]
                let bounds = CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)
                canvas.fill(Path(ellipseIn: bounds), with: .radialGradient(Gradient(stops: stops), center: center,
                                                                         startRadius: 0, endRadius: radius))
            }
        }
    }
}

extension GrowthMoment {
    static func sceneDrawings(for step: RevealStep, in island: Island) -> [Int: SceneDrawing] {
        var drawings: [Int: SceneDrawing] = [:]
        for change in step.changes where island.items.indices.contains(change.index) {
            let item = island.items[change.index]
            guard item.source.bookID.map(SceneSystem.isSceneBook) == true else { continue }
            drawings[change.index] = SceneDrawing(item: item, from: Int(change.from), to: Int(change.to),
                                                  moment: change.index == step.focus ? step.moment : nil)
        }
        return drawings
    }

    static func crossfade(_ context: inout GraphicsContext, item: Island.Item, change: RevealStep.Change,
                          layout: IslandLayout, progress: CGFloat) {
        for (growth, opacity) in [(change.from, 1 - progress), (change.to, progress)] where growth > 0 && opacity > 0 {
            var tile = item
            tile.growth = growth
            var faded = context
            faded.opacity *= opacity
            faded.drawLayer { layer in
                IslandPainter.drawItem(&layer, tile, layout: layout)
            }
        }
    }
}
