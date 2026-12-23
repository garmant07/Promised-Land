import SwiftUI

struct BatchThirteenArt {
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

    typealias G = CGFloat
    var twelve: BatchTwelveArt { BatchTwelveArt(drawBox: drawBox) }
    var leaf: Faces { twelve.leaf }
    var wood: Faces { twelve.wood }
    var rock: Faces { twelve.rock }
    var gold: Faces { twelve.gold }
    var clay: Faces { twelve.clay }
    var linen: Faces { twelve.linen }
    var wall: Faces { twelve.wall }
    var dark: Faces { twelve.dark }
    var hole: Faces { twelve.hole }
    var water: Faces { twelve.water }
    var grape: Faces { twelve.grape }
    var red: Faces { twelve.red }
    var lit: Faces { twelve.lit }
    var young: Faces { twelve.young }
    var soil: Faces { twelve.soil }
    var ripe: Faces { twelve.ripe }
    var stoneF: Faces { twelve.stoneF }
    var lawn: Faces { twelve.lawn }
    var shine: Faces { twelve.shine }
    var pearl: Faces { twelve.pearl }
    var sandy: Faces { twelve.sandy }
    var blue: Faces { twelve.blue }
    var granite: Faces { twelve.granite }
    func lyre(_ x: G, _ y: G, _ z: G, _ s: G, _ lit13: Bool) {
        let c = gold
        box(x, y, z, 17 * s, 7 * s, 5 * s, wood)
        box(x, y, z + 5 * s, 21 * s, 6 * s, 20 * s, c)
        box(x, y, z + 25 * s, 17 * s, 5 * s, 4 * s, c)
        box(x, y + 6 * s, z + 11 * s, 6 * s, 0.5, 8 * s, dark)
        for (o, h) in [(-20, 27), (-24, 34), (-27, 42), (-28, 50), (-27, 58), (-25, 66), (-26, 74)]
            as [(G, G)]
        { box(x + o * s, y, z + h * s, 3.6 * s, 4 * s, 8.4 * s, c) }
        for i in 0..<10 {
            box(x + (-15.7 + G(i) * 3.5) * s, y, z + 29 * s, 0.55 * s, 0.6, 49 * s, seven.flat(E.foam))
        }
        for (o, h) in [(20, 27), (24, 34), (27, 42), (28, 50), (27, 58), (25, 66), (26, 74)] as [(G, G)] {
            box(x + o * s, y, z + h * s, 3.6 * s, 4 * s, 8.4 * s, c)
        }
        box(x, y, z + 78 * s, 32 * s, 4 * s, 5 * s, wood)
        for o in [-32, 32] as [G] { box(x + o * s, y, z + 77 * s, 3 * s, 5 * s, 7 * s, c) }
        if lit13 {
            for (o, w) in [(-16, ripe), (0, red), (16, ripe)] as [(G, Faces)] {
                box(x + o * s, y + 4 * s, z + (o != 0 ? 74 : 71) * s, 4 * s, 2 * s, 7 * s, leaf)
                box(x + o * s, y + 6 * s, z + (o != 0 ? 75 : 72) * s, 2.6 * s, 0.6, 4 * s, w)
            }
        }
    }

    func songHill(_ n: Int) {
        seven.rd(0, 0, 0, 84, 12, rock)
        for x in [-28, -8, 12, 30] as [G] { box(x - 3, 84, 4, 5, 0.4, 4, stoneF) }
        for y in [-26, -4, 16] as [G] { box(84, y, 5, 0.4, 5, 4, stoneF) }
        seven.rd(0, 0, 12, 81, 4, lawn)
        if n < 2 {
            for (x, y) in [(-30, -30), (-44, 10), (12, -44), (4, 6), (30, 30), (-10, 48), (50, -6)]
                as [(G, G)]
            {
                box(x - 3, y, 16, 2, 2, 6, leaf)
                box(x + 3, y, 16, 2, 2, 9, leaf)
            }
            return
        }
        func tuft(_ x: G, _ y: G, _ z: G, _ c: Faces) {
            box(x, y, z, 6, 6, 6, leaf)
            box(x, y, z + 6, 4, 4, 4, c)
        }
        if n > 7 {
            for (x, y, c) in eight.byDepth(
                [(70, -28, gold), (-28, 70, ripe)] as [(G, G, Faces)], coordinates: { ($0.0, $0.1) })
            { tuft(x, y, 16, c) }
        }
        seven.rd(-8, -8, 16, 62, 14, wall)
        for x in [-26, 8] as [G] { box(x, 54.2, 21, 5, 0.4, 4, stoneF) }
        for y in [-26, 6] as [G] { box(54.2, y, 22, 0.4, 5, 4, stoneF) }
        seven.rd(-8, -8, 30, 59, 4, lawn)
        if n > 7 {
            for (x, y, c) in eight.byDepth(
                [(43, -32, red), (-34, 43, red)] as [(G, G, Faces)], coordinates: { ($0.0, $0.1) })
            { tuft(x, y, 34, c) }
        }
        if n > 2 {
            seven.rd(-16, -16, 34, 42, 12, rock)
            seven.rd(-16, -16, 46, 40, 4, linen)
            var col: [(G, G, Int)] = []
            let radius: G = 33
            for i in 0..<9 {
                let t = G(225 - 88 + i * 22) * G.pi / 180
                col.append((-16 + cos(t) * radius, -16 + sin(t) * radius, i))
            }
            if n > 5 {
                let h: G = n > 6 ? 64 : 26
                for (x, y, _) in eight.byDepth(col, coordinates: { ($0.0, $0.1) }) {
                    box(x, y, 50, 5, 5, 4, rock)
                    box(x, y, 54, 3.2, 3.2, h, linen)
                    if n > 6 { box(x, y, 54 + h, 5, 5, 3, gold) }
                }
                if n > 6 {
                    var ring: [(G, G, Int)] = []
                    for i in 0..<25 {
                        let t = (225 - 92 + G(i) * 7.66) * G.pi / 180
                        ring.append((-16 + cos(t) * radius, -16 + sin(t) * radius, i))
                    }
                    for (x, y, _) in eight.byDepth(ring, coordinates: { ($0.0, $0.1) }) {
                        box(x, y, 121, 5.4, 5.4, 6, linen)
                    }
                    if n > 9 {
                        for (x, y, _) in eight.byDepth(ring, coordinates: { ($0.0, $0.1) }) {
                            box(x, y, 127, 5, 5, 3, gold)
                        }
                    }
                    if n > 7 {
                        for (x, y, i) in eight.byDepth(ring, coordinates: { ($0.0, $0.1) }) where i % 2 == 1 {
                            box(x + 2, y + 2, 115 - (i % 4 == 1 ? 3 : 0), 4, 4, 7, i % 4 == 1 ? ripe : leaf)
                        }
                    }
                }
            }
            if n > 3 { lyre(-10, -10, 50, n > 8 ? 1.02 : 0.94, n > 9) }
            if n > 8 {
                for (x, y) in eight.byDepth([(18, -22), (-24, 18)] as [(G, G)], coordinates: { $0 }) {
                    box(x, y, 50, 4, 4, 10, rock)
                    twelve.ten.flame(x, y, 60, 0.8)
                }
            }
        }
        if n > 4 {
            let w = seven.flat(E.water)
            func fall(_ y: G, _ z: G, _ h: G) {
                box(-8, y, z, 9, 1.4, h, water)
                box(-11, y + 1.6, z + 1, 1.4, 0.3, h - 2, pearl)
                box(-4, y + 1.6, z + 3, 1.2, 0.3, h - 5, pearl)
            }
            fall(26.4, 34, 14)
            box(-8, 40, 34, 9, 13.6, 0.5, w)
            box(-5, 44, 34.6, 1, 4, 0.2, pearl)
            fall(54.4, 16, 18.4)
            box(-8, 69, 16, 9, 14.6, 0.5, w)
            box(-11, 72, 16.6, 1, 4, 0.2, pearl)
            fall(84.4, 0, 16.4)
            for i in 0..<3 { box(29 + G(i) * 5, -16, 34, 3, 11, 12 - G(i) * 4, rock) }
            for i in 0..<4 { box(57 + G(i) * 5, -10, 16, 3, 12, 14.4 - G(i) * 3.6, rock) }
            for i in 0..<4 { box(87 + G(i) * 4.4, -4, 0, 2.6, 13, 12.8 - G(i) * 3.2, rock) }
        }
        if n > 7 {
            let tufts: [(G, G, G, Faces)] = [
                (36, 24, 34, gold), (20, 38, 34, ripe), (60, 34, 16, red), (34, 60, 16, gold),
                (62, 62, 16, ripe),
            ]
            for (x, y, z, c) in eight.byDepth(
                tufts.filter { $0.0 + $0.1 < 110 }, coordinates: { ($0.0, $0.1) })
            { tuft(x, y, z, c) }
        }
        if n > 8 {
            for (x, y) in eight.byDepth([(48, 48), (72, 16), (16, 72)] as [(G, G)], coordinates: { $0 }) {
                box(x, y, 16, 3.4, 3.4, 12, rock)
                twelve.ten.flame(x, y, 28, 0.62)
            }
        }
    }

    func clump(_ k: Int, _ a: Faces, _ b: Faces, _ third: Faces? = nil) {
        let flowers: [(G, G, G, Int)] = [
            (-24, -20, 30, 0), (16, -28, 36, 1), (-32, 18, 26, 2), (0, 0, 40, 3), (30, 8, 28, 4),
            (2, 32, 30, 5),
        ]
        for (x, y, h, i) in eight.byDepth(flowers, coordinates: { ($0.0, $0.1) }) {
            let q = k != 0 ? h : h * 0.5
            box(x, y, 0, 4, 4, q, leaf)
            if k == 0 {
                box(x + 5, y, 0, 3, 3, q * 0.6, young)
                continue
            }
            if k < 2 {
                box(x, y, q, 6, 6, 8, i % 2 == 1 ? young : a)
            } else {
                let c = (i % 3 == 1 ? third : nil) ?? (i % 3 == 2 ? b : a)
                box(x, y, q, 15, 15, 10, c)
                box(x, y, q + 10, 6.5, 6.5, 4, c == gold ? linen : gold)
            }
        }
    }

    func flowAlong(_ points: [[G]], _ r: G, _ edge: Faces, _ c: Color, _ deep: Bool = false) {
        for p in points {
            let k: G = p.count > 2 ? p[2] : 1
            seven.rd(p[0], p[1], 0, (r + 3.4) * k, 1, edge)
        }
        for p in points {
            let k: G = p.count > 2 ? p[2] : 1
            seven.rd(p[0], p[1], 1.2, r * k, 0.3, seven.flat(c))
        }
        if deep {
            for p in points {
                let k: G = p.count > 2 ? p[2] : 1
                if k > 1 { seven.rd(p[0], p[1], 1.6, r * k * 0.55, 0.1, seven.flat(E.waterShine)) }
            }
        }
    }

    func cedar(_ s: G, _ n: Int) {
        box(0, 0, 0, 6 * s, 6 * s, 24 * s, wood)
        for i in 0..<n {
            let t = G(i) / G(n)
            let r = (46 - 38 * t) * s
            seven.rd(0, 0, (20 + G(i) * 15) * s, r, 6 * s, leaf)
            seven.rd(0, 0, (26 + G(i) * 15) * s, r * 0.68, 9 * s, leaf)
        }
    }

    func drawPsalms(_ sprite: CodeSprite) {
        switch sprite {
        case .songHill1: songHill(1)
        case .songHill2: songHill(2)
        case .songHill3: songHill(3)
        case .songHill4: songHill(4)
        case .songHill5: songHill(5)
        case .songHill6: songHill(6)
        case .songHill7: songHill(7)
        case .songHill8: songHill(8)
        case .songHill9: songHill(9)
        case .songHill10: songHill(10)
        case .songBed:
            seven.rd(0, 0, 0, 84, 3, rock)
            seven.rd(0, 0, 3, 75, 1.4, lawn)
        case .songStream:
            let points =
                [
                    [-34, -62], [-32, -50], [-27, -38], [-20, -26], [-11, -15], [-2, -4], [6, 8], [13, 21],
                    [18, 34], [22, 47], [25, 60],
                ] as [[G]]
            flowAlong(points, 12, lawn, E.water)
            for (i, p) in points.enumerated() where i % 2 == 1 { box(p[0], p[1], 1.7, 0.9, 4, 0.2, pearl) }
        case .songShoots: clump(0, linen, linen)
        case .songBuds: clump(1, linen, linen)
        case .songRed: clump(2, clay, red)
        case .songGold: clump(2, gold, linen)
        case .songPurple: clump(2, ripe, grape)
        case .songWhite: clump(2, linen, gold)
        case .songMixed: clump(2, red, gold, ripe)
        case .smallHarp:
            box(0, 0, 0, 24, 12, 8, rock)
            lyre(0, 0, 8, 1, false)
        case .cedarYoung: cedar(0.62, 3)
        case .cedarTall: cedar(1.15, 6)
        default: break
        }
    }
}
