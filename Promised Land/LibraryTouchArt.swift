import SwiftUI

extension LibraryStageArt {
    private func fountain(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        BatchEightArt { u, v, z, a, b, h, c, pitch in
            box(x + u * s, y + v * s, z * s, a * s, b * s, h * s, c, pitch * s)
        }.draw(.fountain)
    }

    private func olives(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        BatchFiveArt { u, v, z, a, b, h, c in
            box(x + u * s, y + v * s, z * s, a * s, b * s, h * s, c, 0)
        }.draw(.oliveTree)
    }

    private func bookStack(_ x: CGFloat, _ y: CGFloat) {
        let books: [(CGFloat, CGFloat, Faces)] = [(5, 4, clay), (4.6, 4, gold), (4.8, 3.6, grape), (4, 3.4, leaf)]
        for (index, (a, b, c)) in books.enumerated() {
            let offset = CGFloat(index % 2) * 0.8
            let i = CGFloat(index)
            box(x + offset, y, i * 2.8, a, b, 2.4, c)
            box(x + offset, y + 0.5, i * 2.8 + 0.6, a - 0.8, b, 1.2, linen)
        }
    }

    private func bench(_ x: CGFloat, _ y: CGFloat) {
        for o in [-7, 7] as [CGFloat] { box(x + o, y, 0, 1, 2.6, 4.5, rock) }
        box(x, y, 4.5, 10, 3.2, 1.6, woodL)
        box(x, y - 2.8, 6, 10, 0.7, 6, wood)
        box(x + 4, y, 6.1, 2.4, 1.8, 1.4, clay)
    }

    private func lamp(_ x: CGFloat, _ y: CGFloat) {
        box(x, y, 0, 3, 3, 2.6, rock)
        box(x, y, 2.6, 1, 1, 21, dark)
        box(x, y, 23.6, 3, 3, 1.2, gold)
        box(x, y, 24.8, 2.3, 2.3, 6, lit)
        box(x, y, 30.8, 3.2, 3.2, 1.6, dark)
        box(x, y, 32.4, 1.4, 1.4, 1.6, gold)
    }

    private func pots(_ x: CGFloat, _ y: CGFloat, _ second: Bool) {
        seven.rd(x, y, 0, 4.4, 5, clay)
        seven.rd(x, y, 5, 5, 1.6, red)
        box(x, y, 6.6, 3.8, 3.8, 4, leaf)
        let flowers: [(CGFloat, CGFloat, CGFloat)] = [(-2, 2, 10), (2, -1, 11), (1.8, 2.4, 9.4), (-1.6, -1.8, 11)]
        for (a, b, z) in flowers { box(x + a, y + b, z, 1.7, 1.7, 1.8, second ? grape : clay) }
    }

    private func bookCart(_ x: CGFloat, _ y: CGFloat) {
        for o in [-6, 6] as [CGFloat] { box(x + o, y + 3.6, 0, 2, 0.8, 4, dark) }
        box(x, y, 3, 9, 4, 1.4, wood)
        for r in 0..<2 {
            for i in 0..<7 {
                let height = 4.6 + CGFloat(i * 2 % 3) * 0.8
                box(x - 7.2 + CGFloat(i) * 2.4, y, 4.4 + CGFloat(r) * 7.4, 1.05, 3, height, spines[(i + r * 2) % 5])
            }
            box(x, y, 10.6 + CGFloat(r) * 7.4, 9, 4, 1, wood)
        }
        for o in [-8.4, 8.4] as [CGFloat] { box(x + o, y + 3.6, 4, 0.7, 0.5, 15, wood) }
    }

    private func writingDesk(_ x: CGFloat, _ y: CGFloat, _ ink: Bool) {
        for o in [-7, 7] as [CGFloat] { box(x + o, y, 0, 1, 4.4, 8, dark) }
        box(x, y, 8, 10, 5.6, 1.8, woodL)
        box(x - 1.5, y + 0.4, 9.8, 4.2, 3.6, 0.5, linen)
        for j in [-1.6, 0, 1.6] as [CGFloat] {
            box(x - 1.5, y + 0.4 + j, 10.3, 3, 0.4, 0.2, seven.flat(E.woodDark))
        }
        if ink {
            box(x + 6, y, 9.8, 1.5, 1.5, 2.4, dark)
            box(x + 6, y, 12.2, 0.5, 0.5, 2, linen)
            box(x + 6.6, y - 0.6, 14, 0.8, 0.5, 6.5, linen)
        }
    }

    private func noticeBoard(_ x: CGFloat, _ y: CGFloat) {
        for o in [-9, 9] as [CGFloat] { box(x + o, y, 0, 1, 1, 21, dark) }
        box(x, y + 0.6, 8, 9.4, 0.8, 12.4, wood)
        box(x, y, 20.6, 11, 2, 1.8, clay)
        let notes: [(CGFloat, CGFloat, Faces)] = [
            (-5.6, 10, linen), (0, 9.4, gold), (5.4, 10.4, linen), (-4.8, 15.4, grape), (1, 15, linen),
            (5.8, 16, linen),
        ]
        for (o, z, c) in notes { box(x + o, y + 1.8, z, 2.1, 0.3, 3.8, c) }
    }

    private func noteGarden(_ x: CGFloat, _ y: CGFloat) {
        box(x, y, 0, 17, 4, 1.6, rock)
        box(x, y, 1.6, 16, 3.2, 0.6, eleven.lawn)
        for i in 0..<6 {
            let o = -13 + CGFloat(i) * 5.2
            let j: CGFloat = i % 2 == 1 ? 1.4 : -1.2
            let z = 7 + CGFloat(i * 2 % 3) * 1.5
            box(x + o, y + j, 2, 0.45, 0.45, z, leaf)
            box(x + o, y + j + 0.3, z + 1, 2.1, 0.5, 3.4, i % 3 == 1 ? gold : linen)
        }
    }

    private func doorNote(_ x: CGFloat, _ y: CGFloat) {
        box(x, y, 11, 1.7, 0.3, 4, linen)
        box(x, y + 0.4, 14, 0.5, 0.2, 0.6, clay)
    }

    func drawLibrary(_ stage: LibraryStage, _ t: Set<LibraryTouch>) {
        let si = stage.rawValue
        let half = CGFloat(stage.size) * 25.6 / 2
        let f = LibraryArt.front(stage)
        let dx: CGFloat = [-9, 0, 0, 0, 16, 0][si]
        let m = (f + half) / 2
        let big = si > 2
        if big {
            box(0, m + 1, 0, half - 3, (half - f) / 2 - 3, 0.8, rock)
            let columns = stage.size * 2 - 1
            for i in 0..<columns {
                for j in 0..<3 where (i + j) % 2 == 1 {
                    let w = (half - 4) / CGFloat(columns)
                    let d = ((half - f) / 2 - 4) / 3
                    box(
                        -(half - 4) + w * CGFloat(2 * i + 1), m + 1 + CGFloat(j - 1) * 2 * d, 0.8, w - 0.6, d - 0.6,
                        0.1, seven.flat(E.wallTop))
                }
            }
        }
        if t.contains(.gardenPath) {
            let w: CGFloat = big ? 9 : 6
            let n = ceil((half - f) / 7)
            for i in 0..<Int(n) {
                let odd = i % 2 == 1
                box(
                    dx + (odd ? 0.8 : -0.8), f + (CGFloat(i) + 0.5) * (half - f) / n, big ? 1 : 0,
                    w, (half - f) / n / 2 - 0.7, 0.9, odd ? (E.wallTop, E.stone, E.foam) : rock)
            }
        }
        if t.contains(.olives) { olives(-half + 12, -half + 12, 0.24) }
        building(stage)
        if t.contains(.window) && si < 2 {
            if si == 1 {
                box(42.2, -20, 44.6, 0.6, 5.2, 6, lit)
            } else {
                box(21.6, -13, 27.6, 0.6, 3.4, 5.4, rock)
                box(22.2, -13, 28.4, 0.4, 2.4, 3.8, lit)
            }
        }
        if t.contains(.doorNote) {
            doorNote(dx + [8.5, 10.5, 10.5, 11, 11.6, 12.5][si], [8.4, 6.4, 8.4, 9.4, 8.4, 8.4][si])
        }

        // Queue only the front touches. Equal depths retain the reference order.
        var pieces: [(CGFloat, CGFloat, () -> Void)] = []
        func put(_ x: CGFloat, _ y: CGFloat, _ draw: @escaping (CGFloat, CGFloat) -> Void) {
            pieces.append((x, y, { draw(x, y) }))
        }
        let e = half - 5
        if t.contains(.bookStack) { put(dx + [13, 18, 17, 24, 30, 40][si], f + 5, bookStack) }
        if t.contains(.flowerPots) {
            let o: CGFloat = [13, 15, 17, 22, 28, 38][si]
            put(dx - o, f + 7) { pots($0, $1, false) }
            put(dx + o + (si < 3 ? 4 : 0), f + (si < 3 ? 14 : 12)) { pots($0, $1, true) }
        }
        if t.contains(.bench) {
            let x: [CGFloat] = [-half * 0.6, -half * 0.6, -24, -32, -half * 0.6, -half * 0.6]
            let y: [CGFloat] = [e - 6, f + (half - f) * 0.42, 24, 34, f + (half - f) * 0.5, f + (half - f) * 0.5]
            put(x[si], y[si], bench)
        }
        if t.contains(.noticeBoard) { put(-half + 14, f + 3, noticeBoard) }
        if t.contains(.noteGarden) { put(-half * 0.56, e + (si < 2 ? 1 : -1), noteGarden) }
        if t.contains(.lamp) { put(dx - (big ? 15 : 10), e - 1, lamp) }
        if t.contains(.secondLamp) { put(dx + (big ? 15 : 10), e - 1, lamp) }
        if t.contains(.writingDesk) {
            put(half - 15, si != 0 ? half * 0.78 : e - 6) { writingDesk($0, $1, t.contains(.inkwell)) }
        }
        if t.contains(.bookCart) {
            put(si > 3 ? [-42, -52][si - 4] : half * 0.7, si > 3 ? [30, 34][si - 4] : f + 8, bookCart)
        }
        if t.contains(.fountain) {
            put(half * (si == 4 ? -0.3 : 0.42), (f + half) / 2 + (si > 4 ? 10 : 6)) { fountain($0, $1, 0.24) }
        }
        if t.contains(.olives) { put(half - 12, f + (si > 4 ? 14 : 8)) { olives($0, $1, 0.2) } }
        for piece in eleven.eight.byDepth(pieces, coordinates: { ($0.0, $0.1) }) {
            piece.2()
        }
    }
}
