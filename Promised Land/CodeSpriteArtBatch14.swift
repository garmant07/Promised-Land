import SwiftUI

struct BatchFourteenArt {
    typealias Faces = BatchSevenArt.Faces
    typealias E = Earthy
    let drawBox: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces, CGFloat) -> Void
    var seven: BatchSevenArt { BatchSevenArt(drawBox: drawBox) }
    var eight: BatchEightArt { BatchEightArt(drawBox: drawBox) }

    func box(
        _ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
        _ h: CGFloat, _ colors: Faces, _ pitch: CGFloat = 0
    ) {
        drawBox(u, v, z, a, b, h, colors, pitch)
    }

    var leaf: Faces { seven.leaf }
    var wood: Faces { seven.wood }
    var rock: Faces { seven.rock }
    var gold: Faces { seven.gold }
    var clay: Faces { seven.clay }
    var linen: Faces { seven.linen }
    var wall: Faces { seven.wall }
    var dark: Faces { seven.dark }
    var hole: Faces { seven.hole }
    var water: Faces { seven.water }
    var grape: Faces { seven.grape }
    var red: Faces { seven.red }
    var lit: Faces { seven.lit }
    var woodL: Faces { seven.woodL }
    var young: Faces { seven.young }
    var bronze: Faces { seven.bronze }
    var soil: Faces { seven.soil }
    var nine: BatchNineArt { BatchNineArt(drawBox: drawBox) }
    var peach: Faces { seven.peach }
    var white: Faces { nine.white }
    var iron: Faces { nine.iron }
    var ripe: Faces { nine.ripe }
    var stoneF: Faces { nine.stoneF }

    var ten: BatchTenArt { BatchTenArt(drawBox: drawBox) }
    var six: BatchSixArt { BatchSixArt(drawBox: drawBox) }
    var eleven: BatchElevenArt { BatchElevenArt(drawBox: drawBox) }
    var lawn: Faces { eleven.lawn }
    var shine: Faces { eleven.shine }
    var pearl: Faces { eleven.pearl }
    var silver: Faces { nine.silver }
    var tile: Faces { seven.tile }
    typealias G = CGFloat
    var twelve: BatchTwelveArt { BatchTwelveArt(drawBox: drawBox) }
    var ash: Faces { twelve.ash }
    var sandy: Faces { twelve.sandy }
    var blue: Faces { twelve.blue }
    var granite: Faces { twelve.granite }
    typealias Piece = (G, G, () -> Void)
    func pile(_ pieces: [Piece]) {
        for (_, _, draw) in eight.byDepth(pieces, coordinates: { ($0.0, $0.1) }) { draw() }
    }
    func tinyTent(_ x: G, _ y: G, _ z: G, _ c: Faces, _ s: Faces) {
        box(x, y, z, 11, 9, 3, c)
        box(x, y, (z + 3), 11, 9, 1, (c.0, c.1, c.0), 17)
        box(x, (y + 4.8), (z + 11), 11, 0.6, 1.8, s)
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            box((x + 11.3), y, (z + (i * 4)), 0.5, (4.4 * (1 - (i / 3))), 4, hole)
        }
    }
    func standard(_ x: G, _ y: G, _ z: G, _ h: G, _ c: Faces, _ on: Bool) {
        box(x, y, z, 1.8, 1.8, h, wood)
        box((x + 10), y, ((z + h) - 24), 9, 1, 20, c)
        box((x + 10), (y + 1.2), ((z + h) - 24), 9, 0.3, 3, gold)
        if on {
            box((x + 10), (y + 1.2), ((z + h) - 15), 3.4, 0.3, 6, ((c == gold) ? clay : gold))
        }
        box(x, y, (z + h), 3, 3, 3.4, gold)
    }
    func tribeCamp(_ n: G) {
        box(0, 0, 0, 63, 63, 5, sandy)
        box(0, 0, 5, 60, 60, 0.4, seven.flat(E.wallTop))
        for (x, y) in ([(-54, -54), (54, -52), (-52, 54), (20, 54)] as [(G, G)]) {
            box(x, y, 5.4, 4, 3, 2, rock)
        }
        func lanes() {
            box(0, 0, 5.4, 7, 58, 0.3, seven.flat(E.stone))
            box(0, 0, 5.4, 58, 7, 0.3, seven.flat(E.stone))
        }
        if n > 7 {
            lanes()
        }
        typealias Point = (G, G)
        let sides: [(Point, Point, Point, Faces, Faces, Faces)] = [
            ((44, -30), (44, 0), (44, 30), gold, (E.goldDome, E.goldShade, E.goldShine), seven.flat(E.woodLight)),
            ((-30, 46), (0, 46), (30, 46), clay, linen, seven.flat(E.roofLight)),
            ((-47, -24), (-47, 6), (-47, 34), ripe, (E.woodLight, E.wood, E.goldDome), seven.flat(E.goldShine)),
            ((-24, -47), (6, -47), (34, -47), leaf, linen, seven.flat(E.leaf)),
        ]
        var L: [Piece] = []
        func put(_ x: G, _ y: G, _ f: @escaping () -> Void) { L.append((x, y, f)) }
        for (k, (a, b, d, c, cloth, st)) in sides.enumerated() {
            if n < G(k + 3) {
                if k == 0 { put(44, 0) { tinyTent(44, 0, 5, cloth, st) } }
                continue
            }
            for (x, y) in [a, b, d] { put(x, y) { tinyTent(x, y, 5, cloth, st) } }
            let p = ([(58, 46), (-52, 58), (-58, -44), (46, -58)] as [Point])[k]
            let q: Point = (p.0 - (k % 3 != 0 ? 0 : 6), p.1)
            put(q.0, q.1) { standard(q.0, q.1, 5, n > 7 ? (k == 2 ? 96 : 66) : 46, c, n > 7) }
            if n > 7 {
                for (x, y) in [a, b, d] {
                    put(x - 8, y + 13) {
                        box(x - 8, y + 13, 5, 1, 1, 22, wood)
                        box(x - 4, y + 13, 18, 4, 0.7, 8, c)
                    }
                }
            }
        }
        put(
            0, 0,
            {
                if n < 2 {
                    box(-4, 8, 5.4, 9, 2.4, 3, dark)
                    box(-4, 8, 5.4, 2.4, 9, 3, wood)
                    ten.flame(-4, 8, 8, 0.9)
                    return
                }
                box(0, 0, 5.4, 30, 24, 3, rock)
                box(0, 0, 8.4, 28, 22, 0.4, seven.flat(E.goldShine))
                box(0, -22, 8.4, 29, 1, 15, linen)
                box(-28, 0, 8.4, 1, 22, 15, linen)
                for o in ([-28, -9, 9, 28] as [G]) {
                    box(o, -22, 8.4, 1.4, 1.4, 18, gold)
                }
                let h: G = ((n > 4) ? 30 : 24)
                box(-10, -4, 8.8, 16, 12, h, ((n > 4) ? gold : linen))
                box(-10, -4, (8.8 + h), 17.4, 13.4, 4, ((n > 5) ? dark : linen))
                if n > 5 {
                    box(-10, -4, (12.8 + h), 15.4, 11.4, 1.6, wood)
                }
                if n > 4 {
                    for o in ([-19, -1] as [G]) {
                        box(((-10 + o) + 10), 8.2, 8.8, 2, 0.6, h, linen)
                    }
                }
                box(6.4, -4, 8.8, 0.7, 8, (h - 3), ripe)
                for y in ([-12, 4] as [G]) {
                    box(8, y, 8.8, 1.6, 1.6, h, gold)
                }
                if n > 8 {
                    box(17, 8, 8.8, 6, 6, 7, bronze)
                    ten.flame(17, 8, 15.8, 0.8)
                }
                box(0, 22, 8.4, 29, 1, 9, linen)
                for o in ([-28, -9, 9, 28] as [G]) {
                    box(o, 22, 8.4, 1.4, 1.4, 11, gold)
                }
                for s in ([-14, 14] as [G]) {
                    box(28, s, 8.4, 1, 8, 9, linen)
                }
            })
        if n < 7 {
            return pile(L)
        }
        pile(L)
        func cl(_ x: G, _ y: G, _ z: G, _ s: G) { eleven.cloud(x, y, z, s) }
        if n < 8 {
            cl(-10, -4, 54, 0.72)
            return
        }
        if n < 9 {
            cl(-22, 4, 54, 0.78)
            cl(4, -12, 56, 0.86)
            return
        }
        if n > 9 {
            seven.rd(-10, -4, 50, 27, 5, gold)
        }
        cl(-28, 8, ((n > 9) ? 56 : 54), 0.72)
        cl(10, -24, ((n > 9) ? 56 : 54), 0.72)
        cl(-10, -6, ((n > 9) ? 62 : 58), 0.98)
        if n > 9 {
            eleven.star(-8, 8, 86, 0.9)
        }
    }
    var snakeC: Faces { (E.roofLight, E.roofDark, E.walls(.clay).top) }
    func serpent(_ on: Bool) {
        seven.rd(0, 0, 0, 48, 4, sandy)
        seven.rd(0, 0, 4, 32, 6, rock)
        seven.rd(0, 0, 10, 20, 6, wall)
        box(0, 0, 16, 5, 5, (on ? 122 : 60), wood)
        if !on {
            box(26, 20, 4, 20, 4, 5, woodL)
            box(-24, 28, 4, 9, 7, 6, clay)
            box(-24, 28, 10, 6, 4, 4, gold)
            return
        }
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            let z: G = (34 + (i * 18))
            box(-9, 1, (z + 6), 4, 8, 8, snakeC)
            box(0, 9, z, 13, 4, 8, snakeC)
            box(9, 1, (z + 9), 4, 8, 8, snakeC)
            box(0, 9, (z + 3), 11, 4.4, 1.6, gold)
        }
        box(-9, 4, 124, 4, 6, 14, snakeC)
        box(-4, 6, 136, 9, 6, 9, snakeC)
        box(5, 6, 143, 5, 6, 18, snakeC)
        box(14, 6, 158, 15, 8, 12, snakeC)
        box(12, 6, 170, 10, 6, 3, gold)
        box(20, 14.2, 163, 2, 0.5, 3.6, hole)
        box(29.2, 9, 163, 0.5, 2, 3.6, hole)
        box(34, 6, 160, 5, 1.4, 2, clay)
        box(14, 10, 30, 9, 3.4, 5, snakeC)
        box(24, 10, 28, 4, 2.4, 4, snakeC)
    }
    func drawNumbers(_ sprite: CodeSprite) {
        switch sprite {
        case .tribeCamp1:
            tribeCamp(1)
        case .tribeCamp2:
            tribeCamp(2)
        case .tribeCamp3:
            tribeCamp(3)
        case .tribeCamp4:
            tribeCamp(4)
        case .tribeCamp5:
            tribeCamp(5)
        case .tribeCamp6:
            tribeCamp(6)
        case .tribeCamp7:
            tribeCamp(7)
        case .tribeCamp8:
            tribeCamp(8)
        case .tribeCamp9:
            tribeCamp(9)
        case .tribeCamp10:
            tribeCamp(10)
        case .snakePole1:
            serpent(false)
        case .snakePole2:
            serpent(true)
        case .spyGrapes:
            seven.rd(0, 0, 0, 50, 3, sandy)
            for x in ([-44, 44] as [G]) {
                box(x, 0, 3, 3, 3, 62, wood)
                box(x, 0, 3, 8, 6, 4, rock)
            }
            box(0, 0, 62, 54, 3, 5, woodL)
            let g = [(3, 7), (4, 8), (4, 8), (3, 8), (2, 8), (1, 8)]
            for (r, (m, q)) in g.enumerated() {
                for i in 0..<m {
                    for y in [-6, 5] as [G] {
                        box(
                            (G(i) - G(m - 1) / 2) * 9.4, y, 48 - G(r) * 8, 4.4, 5, G(q),
                            (i + r + (y > 0 ? 1 : 0)) % 3 != 0 ? ripe : grape)
                    }
                }
            }
            box(-4, 4, 56, 15, 8, 5, leaf)
            box(12, 6, 60, 7, 6, 4, young)
            for (x, c) in ([(-28, clay), (28, gold)] as [(G, Faces)]) {
                box(x, 2, 46, 1, 1, 14, wood)
                seven.rd(x, 2, 36, 8, 11, c)
                box(x, 2, 47, 3, 3, 3, leaf)
            }
        case .buddingStaff:
            seven.rd(0, 0, 0, 42, 4, rock)
            seven.rd(0, 0, 4, 30, 5, ripe)
            seven.rd(0, 0, 9, 14, 8, gold)
            box(0, 0, 17, 3.4, 3.4, 96, wood)
            for (x, y, z, c)
                in ([(-9, 0, 50, leaf), (9, 2, 64, leaf), (-8, 3, 82, leaf), (7, 0, 96, leaf)] as [(G, G, G, Faces)])
            {
                box((x * 0.6), y, z, 5, 1.8, 3, wood)
                box((x * 1.3), y, z, 5, 5, 6, c)
            }
            for (x, y, z) in ([(-15, 2, 60), (16, 4, 74), (-14, 5, 92), (13, 2, 106), (0, 2, 114)] as [(G, G, G)]) {
                box(x, y, z, 6, 6, 6, white)
                box(x, (y + 1), (z + 6), 2.6, 2.6, 2, gold)
            }
            box(16, 8, 40, 4, 4, 7, gold)
            box(-14, 8, 34, 4, 4, 7, gold)
        case .silverTrumpets:
            box(0, 0, 0, 40, 26, 5, wood)
            box(0, 0, 5, 36, 22, 3, ripe)
            for x in ([-28, 28] as [G]) {
                box(x, 0, 8, 3, 3, 38, wood)
                box(x, 0, 46, 4.4, 4.4, 4, gold)
            }
            for (y, z) in ([(-8, 42), (10, 24)] as [(G, G)]) {
                box(-6, y, z, 34, 2.4, 4.4, silver)
                for iIndex in 0..<Int(4) {
                    let i = G(iIndex)
                    box((29 + (i * 4)), y, ((z - 1) - (i * 1.6)), 2.4, (3 + (i * 1.6)), (6.4 + (i * 3.2)), silver)
                }
                box(-41, y, (z - 0.6), 2, 3, 5.6, gold)
                box(6, y, (z - 1), 2, 3.4, 6.4, gold)
            }
        case .quailFlock:
            func q(_ x: G, _ y: G, _ z: G, _ s: G) {
                for o in ([-2, 3] as [G]) {
                    box((x + (o * s)), y, z, (0.9 * s), (0.9 * s), (4 * s), gold)
                }
                box(x, y, (z + (4 * s)), (9 * s), (6 * s), (8 * s), dark)
                box((x - (9 * s)), y, (z + (7 * s)), (4 * s), (4 * s), (4 * s), wood)
                box((x - (1 * s)), (y + (6 * s)), (z + (6 * s)), (6 * s), 0.6, (4 * s), woodL)
                box((x + (8 * s)), y, (z + (10 * s)), (4.4 * s), (4.4 * s), (7 * s), woodL)
                box((x + (13 * s)), y, (z + (12 * s)), (2 * s), (1.4 * s), (2 * s), gold)
            }
            for (x, y, s) in eight.byDepth(
                ([(-34, -26, 1.1), (10, -36, 1), (-12, 0, 1.2), (36, -8, 1), (-36, 24, 1), (14, 30, 1.15)]
                    as [(G, G, G)]), coordinates: { ($0.0, $0.1) })
            {
                q(x, y, 0, s)
            }
        default: break
        }
    }
}
