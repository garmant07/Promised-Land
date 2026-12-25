import SwiftUI

struct LibraryStageArt {
    typealias Faces = BatchSevenArt.Faces
    typealias E = Earthy
    let drawBox: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces, CGFloat) -> Void

    var seven: BatchSevenArt { BatchSevenArt(drawBox: drawBox) }
    var eleven: BatchElevenArt { BatchElevenArt(drawBox: drawBox) }
    var wood: Faces { seven.wood }
    var rock: Faces { seven.rock }
    var gold: Faces { seven.gold }
    var clay: Faces { seven.clay }
    var linen: Faces { seven.linen }
    var dark: Faces { seven.dark }
    var hole: Faces { seven.hole }
    var grape: Faces { seven.grape }
    var leaf: Faces { seven.leaf }
    var red: Faces { seven.red }
    var lit: Faces { seven.lit }
    var woodL: Faces { seven.woodL }
    var shine: Faces { eleven.shine }
    var stoneWall: Faces { (E.foam, E.clothShade, E.foam) }
    var spines: [Faces] { [clay, grape, leaf, gold, linen] }

    func box(
        _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
        _ h: CGFloat, _ c: Faces, _ pitch: CGFloat = 0
    ) {
        drawBox(x, y, z, a, b, h, c, pitch)
    }

    static func render(in context: CGContext, stage: LibraryStage, touches: Set<LibraryTouch>) {
        func box(
            _ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
            _ h: CGFloat, _ colors: Faces, pitch: CGFloat = 0
        ) {
            func point(_ x: CGFloat, _ y: CGFloat, _ elevation: CGFloat) -> CGPoint {
                CGPoint(x: 128 + u + x - v - y, y: 300 + (u + x + v + y) / 2 - z - elevation)
            }
            func face(_ color: Color, _ points: CGPoint...) {
                context.setFillColor(UIColor(color).cgColor)
                context.addLines(between: points)
                context.closePath()
                context.fillPath()
            }
            let back = point(-a, -b, h)
            let left = point(-a, b, h)
            let front = point(a, b, h)
            let right = point(a, -b, h)
            let near = point(a, b, 0)
            face(colors.0, left, front, near, point(-a, b, 0))
            face(colors.1, front, right, point(a, -b, 0), near)
            if pitch > 0 {
                let start = point(-a, 0, h + pitch)
                let end = point(a, 0, h + pitch)
                face(colors.1, front, end, right)
                face(colors.2, left, start, end, front)
            } else {
                face(colors.2, back, right, front, left)
            }
        }
        LibraryStageArt(drawBox: box).drawLibrary(stage, touches)
    }

    // Stepped hip roof and round dome.
    func hip(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat, _ n: Int) {
        box(x, y, z, a + 3, b + 3, 4, linen)
        for i in 0..<n {
            let t = CGFloat(i) / CGFloat(n)
            box(x, y, z + 4 + CGFloat(i) * h / CGFloat(n), a * (1 - t) + 1.5, b * (1 - t) + 1.5, h / CGFloat(n), grape)
        }
    }

    func domed(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ r: CGFloat, _ c: Faces? = nil) {
        let tiers: [(CGFloat, CGFloat, CGFloat)] = [
            (1, 0.34, 0), (0.94, 0.24, 0.34), (0.8, 0.2, 0.58), (0.6, 0.15, 0.78), (0.34, 0.1, 0.93),
        ]
        for (s, h, d) in tiers {
            seven.rd(x, y, z + d * r, s * r, h * r, c ?? grape)
        }
        box(x, y, z + 1.03 * r, 1.8, 1.8, r * 0.28, gold)
        box(x, y, z + 1.31 * r, 3, 3, 3.5, shine)
    }

    func ridge(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ p: CGFloat) {
        belt(x, y, z, a + 2, b + 2, 4, linen)
        box(x, y, z + 4, a + 1.5, b + 1.5, 1, grape, p)
        for i in 1..<4 {
            let t = CGFloat(i) / 4
            box(x, y + (b + 1.5) * (1 - t) + 0.4, z + 5 + p * t - 1, a + 1.5, 0.6, 1.2, seven.flat(E.domeShade))
        }
        box(x, y, z + 4 + p, a + 2, 1.6, 2.4, gold)
    }

    func bookWinL(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ h: CGFloat, _ on: Bool) {
        let glass = on ? seven.flat(E.goldShade) : hole
        box(x, y, z - 1.6, w + 1.8, 1, h + 3, rock)
        box(x, y + 0.3, z + h, w * 0.6, 0.8, 3.4, rock)
        box(x, y + 0.9, z, w, 0.4, h, glass)
        box(x, y + 0.9, z + h, w * 0.55, 0.4, 2, glass)
        let n = max(2, Int((w / 1.5).rounded()))
        for i in 0..<n {
            let height = h * (0.36 + 0.09 * CGFloat((i * 2 + Int(x) + 40) % 3))
            let offset = (CGFloat(i) + 0.5) * 2 * w / CGFloat(n)
            box(x - w + offset, y + 1.4, z, w / CGFloat(n) - 0.25, 0.4, height, spines[(i + Int(z)) % 5])
        }
    }

    func bookWinR(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ h: CGFloat, _ on: Bool) {
        let glass = on ? seven.flat(E.goldShade) : hole
        box(x, y, z - 1.6, 1, w + 1.8, h + 3, rock)
        box(x + 0.3, y, z + h, 0.8, w * 0.6, 3.4, rock)
        box(x + 0.9, y, z, 0.4, w, h, glass)
        box(x + 0.9, y, z + h, 0.4, w * 0.55, 2, glass)
        let n = max(2, Int((w / 1.5).rounded()))
        for i in 0..<n {
            let height = h * (0.36 + 0.09 * CGFloat((i * 2 + Int(z)) % 3))
            let offset = (CGFloat(i) + 0.5) * 2 * w / CGFloat(n)
            box(x + 1.4, y + w - offset, z, 0.4, w / CGFloat(n) - 0.25, height, spines[(i + Int(y) + 200) % 5])
        }
    }

    enum Face { case left, right }

    func winRow(
        _ face: Face, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ span: CGFloat,
        _ n: Int, _ w: CGFloat, _ h: CGFloat, _ on: Bool, _ skip: Int = -1
    ) {
        for i in 0..<n where i != skip {
            let o = (CGFloat(i) - CGFloat(n - 1) / 2) * 2 * span / CGFloat(n)
            if face == .left {
                bookWinL(x + o, y, z, w, h, on)
            } else {
                bookWinR(x, y - o, z, w, h, on)
            }
        }
    }

    // Only the two visible faces, so the band never covers the wall above.
    func belt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat, _ c: Faces? = nil) {
        box(x, y + b, z, a + 1, 1, h, c ?? rock)
        box(x + a, y, z, 1, b + 1, h, c ?? rock)
    }

    func block(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat) {
        box(x, y, z, a, b, h, (E.cloth, E.clothShade, E.foam))
        belt(x, y, z, a, b, 4)
        for i in 0..<Int(floor(a * h / 420)) {
            let q = CGFloat(i * 37 % 17) / 17
            let r = CGFloat(i * 23 % 13) / 13
            box(x - a + 5 + q * (2 * a - 10), y + b, z + 7 + r * (h - 14), 3.4, 0.3, 2.6, seven.flat(E.wallTop))
        }
    }

    func door(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ h: CGFloat) {
        box(x, y, z, w + 2.4, 1, h + 2, rock)
        box(x, y + 0.3, z + h, w * 0.75, 1, 5, rock)
        box(x, y + 1, z, w, 0.5, h, hole)
        box(x, y + 1, z + h, w * 0.6, 0.5, 3, hole)
        box(x, y + 1.6, z, 0.4, 0.2, h, seven.flat(E.goldDome))
        box(x + 1.8, y + 1.6, z + h * 0.45, 0.7, 0.3, 1.6, shine)
    }

    func openBook(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        box(x, y, z, 9 * s, 0.8, 6.4 * s, wood)
        box(x - 4 * s, y + 1, z + 1 * s, 3.6 * s, 0.5, 4.6 * s, linen)
        box(x + 4 * s, y + 1, z + 1 * s, 3.6 * s, 0.5, 4.6 * s, linen)
        box(x, y + 1.6, z + 0.6 * s, 0.5 * s, 0.3, 5.4 * s, gold)
        for k in [-4, 4] as [CGFloat] {
            for j in [2.1, 3.5] as [CGFloat] {
                box(x + k * s, y + 1.6, z + j * s, 2.4 * s, 0.2, 0.5 * s, seven.flat(E.woodLight))
            }
        }
    }

    func pillar(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ h: CGFloat, _ r: CGFloat = 2.4) {
        box(x, y, z, r + 1.4, r + 1.4, 2.6, rock)
        box(x, y, z + 2.6, r, r, h - 5.2, stoneWall)
        box(x, y, z + h - 2.6, r + 1.4, r + 1.4, 2.6, rock)
    }

    func stair(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ n: Int, _ d: CGFloat, _ r: CGFloat) {
        for i in (1...n).reversed() {
            box(x, y + CGFloat(n - i) * d * 2, 0, w + CGFloat(n - i) * 1.5, d, CGFloat(i) * r, rock)
        }
    }

    func spire(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ h: CGFloat, _ n: Int, _ r: CGFloat) {
        block(x, y, z, s, s, h)
        for i in 0..<n {
            let q = z + 14 + CGFloat(i) * (h - 22) / CGFloat(n)
            bookWinL(x, y + s, q, s * 0.36, 13, true)
            bookWinR(x + s, y, q, s * 0.36, 13, true)
            if i != 0 { belt(x, y, q - 5, s, s, 1.6) }
        }
        box(x, y, z + h, s + 3.5, s + 3.5, 4, rock)
        box(x, y, z + h + 4, s, s, 3, linen)
        domed(x, y, z + h + 7, r)
    }

    func building(_ stage: LibraryStage) {
        switch stage {
        case .hut:
            block(-3, -13, 0, 24, 21, 34)
            door(-9, 8, 0, 5.4, 18)
            bookWinL(9, 8, 12, 4.6, 11, false)
            bookWinR(21, -13, 12, 5, 11, false)
            hip(-3, -13, 34, 24, 21, 24, 6)
            box(-3, -13, 62, 2, 2, 5, gold)
            box(-9, 8.5, 25.5, 9, 1, 1, wood)
            openBook(-9, 9, 25, 0.95)
        case .room:
            block(0, -20, 0, 41, 26, 38)
            door(0, 6, 0, 6.4, 20)
            for x in [-29, -15.5, 15.5, 29] as [CGFloat] {
                bookWinL(x, 6, 12, 4.4, 13, false)
            }
            winRow(.right, 41, -20, 12, 26, 3, 4.4, 13, false)
            ridge(0, -20, 38, 41, 26, 24)
            box(41.5, -20, 44, 0.6, 7, 7, rock)
            box(42, -20, 45, 0.5, 4.6, 5, hole)
            box(-24, -31, 50, 4.5, 4.5, 24, rock)
            box(-24, -31, 74, 6, 6, 3, clay)
            openBook(0, 7, 28, 1)
        case .wings:
            block(-42, -27, 0, 18, 24, 32)
            winRow(.left, -42, -3, 10, 18, 3, 3.6, 12, true)
            ridge(-42, -27, 32, 18, 24, 17)
            block(0, -26, 0, 25, 34, 56)
            winRow(.right, 25, -2, 38, 9, 1, 4, 10, true)
            for x in [-15, 15] as [CGFloat] {
                bookWinL(x, 8, 12, 4.4, 14, true)
                bookWinL(x, 8, 37, 4, 10, true)
            }
            door(0, 8, 0, 6.6, 22)
            openBook(0, 9, 38, 1.15)
            hip(0, -26, 56, 25, 34, 22, 5)
            seven.rd(0, -26, 80, 12, 7, stoneWall)
            domed(0, -26, 87, 11)
            block(42, -27, 0, 18, 24, 32)
            winRow(.left, 42, -3, 10, 18, 3, 3.6, 12, true)
            winRow(.right, 60, -27, 10, 24, 3, 4, 12, true)
            ridge(42, -27, 32, 18, 24, 17)
        case .upperFloor:
            block(-51, -32, 0, 21, 28, 40)
            winRow(.left, -51, -4, 12, 21, 3, 4.2, 15, true)
            ridge(-51, -32, 40, 21, 28, 20)
            block(0, -31, 0, 31, 40, 84)
            belt(0, -31, 43, 31, 40, 3)
            winRow(.right, 31, -7, 56, 14, 2, 4, 14, true)
            for x in [-20, 20] as [CGFloat] {
                bookWinL(x, 9, 12, 4.6, 17, true)
                bookWinL(x, 9, 56, 4.6, 15, true)
            }
            bookWinL(0, 9, 56, 4.6, 15, true)
            door(0, 9, 3, 7, 23)
            box(0, 13, 0, 15, 6, 3, rock)
            for x in [-11, 11] as [CGFloat] {
                pillar(x, 16, 3, 34)
            }
            box(0, 14, 37, 15, 6, 4, rock)
            for x in [-14, -7, 0, 7, 14] as [CGFloat] {
                box(x, 19, 41, 0.9, 0.9, 6, linen)
            }
            box(0, 19, 47, 15, 1.1, 1.6, gold)
            openBook(0, 20.2, 37.4, 0.5)
            hip(0, -31, 84, 31, 40, 24, 6)
            seven.rd(0, -31, 110, 14, 8, stoneWall)
            domed(0, -31, 118, 13)
            block(51, -32, 0, 21, 28, 40)
            winRow(.left, 51, -4, 12, 21, 3, 4.2, 15, true)
            winRow(.right, 72, -32, 12, 28, 3, 4.6, 15, true)
            ridge(51, -32, 40, 21, 28, 20)
        case .tower:
            spire(-71, -24, 0, 15, 138, 5, 15)
            block(-37, -38, 0, 20, 30, 46)
            winRow(.left, -37, -8, 13, 20, 3, 4, 17, true)
            ridge(-37, -38, 46, 20, 30, 20)
            block(16, -38, 0, 34, 46, 90)
            belt(16, -38, 46, 34, 46, 3)
            winRow(.right, 50, -12, 60, 16, 2, 4.4, 15, true)
            for x in [-7, 39] as [CGFloat] {
                bookWinL(x, 8, 13, 4.8, 18, true)
            }
            winRow(.left, 16, 8, 60, 34, 5, 4, 16, true)
            door(16, 8, 5, 7.6, 25)
            stair(16, 17, 21, 2, 2.2, 2.5)
            box(16, 13, 0, 21, 6, 5, rock)
            for x in [-17, -6, 6, 17] as [CGFloat] {
                pillar(16 + x, 16, 5, 36)
            }
            box(16, 13.5, 41, 22, 7, 5, rock)
            box(16, 13.5, 46, 18, 5, 4, linen)
            box(16, 13.5, 50, 11, 4, 4, linen)
            openBook(16, 20.6, 41, 0.75)
            hip(16, -38, 90, 34, 46, 20, 5)
            seven.rd(16, -38, 112, 18, 10, stoneWall)
            for (i, j) in [(-7, 17), (7, 17)] as [(CGFloat, CGFloat)] {
                box(16 + i, -38 + j, 114, 2, 1.2, 6, lit)
            }
            for j in [-7, 7] as [CGFloat] {
                box(33, -38 + j, 114, 1.2, 2, 6, lit)
            }
            domed(16, -38, 122, 17)
            block(68, -39, 0, 18, 30, 46)
            winRow(.left, 68, -9, 13, 18, 3, 3.6, 17, true)
            winRow(.right, 86, -39, 13, 30, 4, 4, 17, true)
            ridge(68, -39, 46, 18, 30, 20)
        case .grand:
            spire(-85, -30, 0, 13, 146, 5, 13)
            block(-54, -44, 0, 20, 34, 58)
            belt(-54, -44, 31, 20, 34, 2.4)
            for z in [10, 38] as [CGFloat] {
                winRow(.left, -54, -10, z, 20, 3, 4, 14, true)
            }
            hip(-54, -44, 58, 20, 34, 12, 3)
            domed(-54, -44, 74, 12)
            block(0, -44, 0, 36, 52, 98)
            belt(0, -44, 52, 36, 52, 3)
            belt(0, -44, 92, 36, 52, 4, gold)
            winRow(.right, 36, -14, 66, 20, 2, 5, 17, true)
            for x in [-27, 27] as [CGFloat] {
                bookWinL(x, 8, 16, 4.6, 18, true)
            }
            winRow(.left, 0, 8, 66, 36, 5, 4.4, 17, true)
            door(0, 8, 8, 8.4, 26)
            box(0, 14, 0, 31, 8, 8, rock)
            stair(0, 24.5, 29, 3, 2.2, 2.6)
            for x in [-27, -16.5, -9, 9, 16.5, 27] as [CGFloat] {
                pillar(x, 18, 8, 40, 2.6)
            }
            box(0, 14.5, 48, 32, 8.5, 6, rock)
            box(0, 23.2, 49.4, 29, 0.4, 3, gold)
            for i in [0, 1, 2, 3] as [CGFloat] {
                box(0, 14.5, 54 + i * 4, 28 - i * 7, 6, 4, linen)
            }
            openBook(0, 21, 55, 1.15)
            box(0, -44, 98, 30, 42, 8, rock)
            seven.rd(0, -44, 106, 34, 20, stoneWall)
            seven.rd(0, -44, 125, 36, 4, gold)
            for i in [-11, 0, 11] as [CGFloat] {
                box(i, -10.4, 109, 2.6, 1.2, 11, lit)
            }
            for j in [-11, 0, 11] as [CGFloat] {
                box(33.6, -44 + j, 109, 1.2, 2.6, 11, lit)
            }
            for i in [-17, 17] as [CGFloat] {
                box(i, -10.2, 108, 1.2, 1.6, 15, linen)
            }
            domed(0, -44, 129, 33, gold)
            block(54, -44, 0, 20, 34, 58)
            belt(54, -44, 31, 20, 34, 2.4)
            for z in [10, 38] as [CGFloat] {
                winRow(.left, 54, -10, z, 20, 3, 4, 14, true)
                winRow(.right, 74, -44, z, 34, 4, 4.6, 14, true)
            }
            hip(54, -44, 58, 20, 34, 12, 3)
            domed(54, -44, 74, 12)
            spire(87, -30, 0, 13, 146, 5, 13)
        }
    }
}
