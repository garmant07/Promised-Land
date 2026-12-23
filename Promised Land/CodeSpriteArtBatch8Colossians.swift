import SwiftUI

extension BatchEightArt {

    private func hill(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        for (c, a, z) in [
            (0, 64, 0),
            (-10, 53, 14),
            (-20, 41, 28),
            (-30, 28, 42),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(c, c, z, a, a, 14, leaf)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box((6 - (i * 1.4)), (62 - (i * 6.4)), 0, 8, 3.6, min(56, (6 + (i * 6.1))), rock)
        }
        seven.roman(-34, -34, 56, 18, 16, ((n > 1) ? 48 : 34), 14, w)
        if n > 2 {
            box(-34, -34, 104, 12, 11, 26, wall)
            seven.win(-40, -23, 111, 3.4, 12, lit)
            seven.win(-28, -23, 111, 3.4, 12, lit)
            seven.winR(-22, -34, 111, 3.4, 12, lit)
            seven.tiled(-34, -34, 130, 16, 15, 12)
        }
        if n > 1 {
            seven.roman(12, -42, 42, 13, 13, 34, 11, w)
        }
        if n > 1 {
            four.flatHouse(-44, 12, 42, 11, 12, 30)
        }
        if n > 1 {
            seven.roman(35, -20, 28, 12, 13, 32, 11, w)
        } else {
            box(30, -30, 28, 10, 12, 12, rock)
        }
        if n > 2 {
            four.flatHouse(50, -46, 14, 10, 10, 30)
        }
        seven.roman(-32, 34, 28, 13, 12, 30, 11, w)
        if n > 2 {
            four.flatHouse(-48, 50, 14, 9, 9, 26)
            seven.roman(-22, 56, 14, 12, 8, 24, 9, w)
        }
        if n > 2 {
            seven.roman(38, 20, 14, 14, 14, 32, 11, w)
        }
        for (x, y, z)
            in (byDepth(
                [
                    (54, -14, 14),
                    (24, 2, 28),
                    (52, 48, 14),
                    (30, 54, 14),
                    (-54, 30, 28),
                ] as [(CGFloat, CGFloat, CGFloat)]
            ) { ($0.0, $0.1) })
        {
            if ((n < 3) || (z > 14)) || (y > 40) {
                box(x, y, z, 6, 6, 9, leaf)
                box(x, y, (z + 9), 4, 4, 5, ((x > 40) ? clay : gold))
            }
        }
    }

    private func rooted(_ n: CGFloat) {
        let s: CGFloat = ((n > 1) ? 1 : 0.62)
        func r(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat) {
            box((x * s), (y * s), 0, (a * s), (b * s), (h * s), wood)
        }
        for q
            in (byDepth(
                [
                    (-34, -8, 18, 7, 16),
                    (-56, -14, 10, 5, 9),
                    (-6, -34, 7, 18, 16),
                    (-12, -56, 5, 10, 9),
                    (-24, -24, 12, 12, 18),
                ] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]
            ) { ($0.0, $0.1) })
        {
            r(q.0, q.1, q.2, q.3, q.4)
        }
        r(0, 0, 24, 24, 20)
        box(0, 0, (20 * s), (17 * s), (17 * s), (24 * s), wood)
        for q
            in (byDepth(
                [
                    (34, -10, 18, 7, 16),
                    (56, -16, 10, 5, 9),
                    (72, -10, 8, 4, 5),
                    (-10, 34, 7, 18, 16),
                    (-18, 56, 5, 10, 9),
                    (-12, 72, 4, 8, 5),
                    (28, 28, 13, 13, 18),
                    (46, 40, 9, 8, 11),
                    (40, 54, 6, 9, 8),
                    (20, 48, 6, 12, 10),
                    (60, 46, 8, 5, 6),
                ] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]
            ) { ($0.0, $0.1) })
        {
            r(q.0, q.1, q.2, q.3, q.4)
        }
        box(0, 0, (44 * s), (13 * s), (13 * s), (46 * s), wood)
        for (x, z, _) in [
            (-6, 24, 34),
            (5, 30, 40),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box((x * s), (17.4 * s), (z * s), (1.6 * s), 0.5, (14 * s), dark)
        }
        if n > 1 {
            box(-28, 8, 72, 20, 8, 20, wood)
            box(28, 0, 68, 20, 8, 22, wood)
            let k: CGFloat = 0.87
            seven.canopy(
                ([
                    (-34, -34, 90, 38, 36, 44),
                    (34, -36, 86, 36, 34, 42),
                    (-36, 34, 84, 38, 34, 42),
                    (0, 0, 128, 54, 52, 36),
                    (36, 34, 82, 38, 36, 44),
                    (-6, -8, 164, 38, 36, 28),
                    (-8, -10, 192, 20, 18, 14),
                ] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]).map { x, y, z, a, b, h in
                    (x * k, y * k, z, a * k, b * k, h)
                })
            for (x, y, z) in [
                (20, 71, 96),
                (48, 71, 108),
                (-20, 69, 98),
                (-50, 69, 106),
                (0, 53, 140),
                (26, 53, 148),
            ] as [(CGFloat, CGFloat, CGFloat)] {
                box((x * k), (y * k), z, 5, 1.6, 7, gold)
            }
            for (y, z) in [
                (14, 96),
                (36, 110),
                (56, 98),
            ] as [(CGFloat, CGFloat)] {
                box((75 * k), (y * k), z, 1.6, 5, 7, gold)
            }
        } else {
            seven.canopy(
                [
                    (-12, -12, 50, 26, 24, 28),
                    (14, -10, 48, 24, 24, 26),
                    (0, 14, 46, 28, 24, 28),
                    (0, 0, 76, 24, 22, 20),
                ] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)])
        }
    }

    private func robe(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ c: Faces, _ s: Faces) {
        box(x, y, z, 8, 2, 44, c)
        box(x, y, (z + 34), 14, 2.4, 11, c)
        box(x, (y + 2.3), (z + 22), 8, 0.6, 4, s)
        box(x, (y + 2.3), z, 8, 0.6, 4, s)
        box(x, y, (z + 45), 4, 1.6, 2, s)
    }

    func hilltown1() {
        hill(1)
    }

    func hilltown2() {
        hill(2)
    }

    func hilltown3() {
        hill(3)
    }

    func rootedTree1() {
        rooted(1)
    }

    func rootedTree2() {
        rooted(2)
    }

    func robeLine() {
        for x in [-62, 62] as [CGFloat] {
            box(x, -8, 0, 4, 4, 96, wood)
        }
        box(0, -8, 88, 64, 1.4, 2.4, linen)
        for (x, c, s) in [
            (-44, linen, clay),
            (-15, clay, linen),
            (15, ripe, linen),
            (44, gold, clay),
        ] as [(CGFloat, Faces, Faces)] {
            robe(x, -6, 38, c, s)
        }
        box(-16, 28, 0, 22, 15, 14, wood)
        box(-16, 28, 14, 24, 17, 4, gold)
        box(-22, 26, 18, 12, 11, 7, linen)
        box(-6, 30, 18, 9, 10, 8, red)
        for x in [24, 38] as [CGFloat] {
            box(x, 30, 0, 5, 11, 3, dark)
            box(x, 34, 3, 5, 2, 4, clay)
        }
    }

    func woolBaskets() {
        for (x, y, c, s)
            in (byDepth(
                [
                    (-32, -22, linen, 1),
                    (28, -28, red, 0.9),
                    (4, 26, ripe, 1.05),
                ] as [(CGFloat, CGFloat, Faces, CGFloat)]
            ) { ($0.0, $0.1) })
        {
            seven.rd(x, y, 0, (23 * s), (10 * s), wood)
            seven.rd(x, y, (10 * s), (26 * s), (12 * s), gold)
            seven.rd(x, y, (22 * s), (28 * s), (5 * s), wood)
            let z = (27 * s)
            for (i, j) in [
                (-10, -10),
                (10, -10),
                (-10, 10),
                (10, 10),
            ] as [(CGFloat, CGFloat)] {
                seven.rd((x + (i * s)), (y + (j * s)), z, (11 * s), (12 * s), c)
            }
            seven.rd(x, y, (z + (12 * s)), (12 * s), (11 * s), c)
        }
        box(-44, 38, 0, 8, 8, 3, wood)
        box(-44, 38, 3, 2, 2, 40, woodL)
        seven.rd(-44, 38, 12, 9, 14, linen)
        box(46, 20, 0, 10, 9, 8, linen)
        box(46, 20, 8, 7, 6, 5, linen)
    }

    func saltTable() {
        for x in [-44, 44] as [CGFloat] {
            for y in [-24, 24] as [CGFloat] {
                box(x, y, 0, 4, 4, 34, wood)
            }
        }
        box(0, 0, 34, 54, 34, 6, woodL)
        box(0, 0, 40, 40, 34.5, 1, linen)
        box(0, 34.6, 26, 40, 0.6, 14, linen)
        seven.rd(-14, -8, 41, 19, 7, tile)
        seven.rd(-14, -8, 48, 17, 2, rock)
        seven.rd(-14, -8, 50, 14, 6, seven.flat(E.foam))
        seven.rd(-14, -8, 50, 14, 6, linen)
        seven.rd(-14, -8, 56, 9, 6, linen)
        seven.rd(-14, -8, 62, 4, 5, linen)
        box(26, -10, 41, 9, 8, 20, clay)
        box(26, -10, 61, 6, 5, 6, clay)
        box(26, -10, 67, 8, 7, 3, clay)
        box(18, 18, 41, 13, 8, 9, (E.goldShade, E.woodLight, E.goldDome))
        box(18, 18, 50, 8, 5, 4, gold)
        box(-28, 20, 41, 2, 9, 2, wood)
        box(-28, 28, 41, 4, 4, 3, wood)
    }

    func terraceGarden() {
        box(0, 0, 0, 64, 54, 16, rock)
        box(0, 0, 16, 60, 50, 1, soil)
        for x in [-40, -14, 12, 38] as [CGFloat] {
            for y in [28, 42] as [CGFloat] {
                box(x, y, 17, 8, 4, 9, leaf)
                box(x, y, 26, 4, 3, 5, ((x + y).truncatingRemainder(dividingBy: 4) != 0 ? clay : gold))
            }
        }
        for i in stride(from: CGFloat(0), to: 6, by: 1) {
            box((-53 + (i * 21)), 54, (3 + (i.truncatingRemainder(dividingBy: 2) * 6)), 9, 0.6, 5, stoneF)
        }
        box(0, -18, 17, 60, 32, 18, rock)
        box(0, -18, 35, 56, 28, 1, soil)
        for i in stride(from: CGFloat(0), to: 6, by: 1) {
            box((-50 + (i * 20)), 14, (20 + (i.truncatingRemainder(dividingBy: 2) * 7)), 8.5, 0.6, 5, stoneF)
        }
        for x in [-40, -14, 12, 38] as [CGFloat] {
            for y in [-34, -8] as [CGFloat] {
                box(x, y, 36, 2, 2, 30, wood)
                box(x, y, 48, 9, 7, 22, leaf)
                box(x, (y + 7.5), 48, 3, 1, 9, ripe)
                box((x + 9.4), y, 50, 1, 3, 9, ripe)
            }
        }
    }
}
