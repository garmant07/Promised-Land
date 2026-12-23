import SwiftUI

extension BatchEightArt {

    private func teach(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        box(0, 0, 0, 66, 62, 6, rock)
        box(-14, -54, 6, 48, 5, 68, wall)
        box(-58, -27, 6, 4, 28, 68, wall)
        box(-14, -46, 6, 38, 4, 56, wood)
        for r in stride(from: CGFloat(0), to: ((n > 1) ? 3 : 2), by: 1) {
            for i in stride(from: CGFloat(0), to: 6, by: 1) {
                let x = (-45 + (i * 12.4))
                let z = (12 + (r * 17))
                seven.win(x, -42, z, 5, 13)
                if (n > 1) || (i + r).truncatingRemainder(dividingBy: 2) != 0 {
                    box((x - 2), -41, (z + 1), 2, 0.8, 5, linen)
                    box((x + 2.4), -41, (z + 1), 2, 0.8, 5, gold)
                    if n > 1 {
                        box(
                            x, -41, (z + 6), 2, 0.8, 5, ((i + r).truncatingRemainder(dividingBy: 2) != 0 ? linen : clay)
                        )
                    }
                }
            }
        }
        box(-14, -16, 6, 34, 14, 1.4, clay)
        box(-14, -16, 7.4, 29, 10, 0.5, gold)
        box(-14, -20, 8, 20, 8, 16, wood)
        box(-14, -20, 24, 23, 10, 3, woodL)
        box(-14, -20, 27, 15, 7, 1.4, linen)
        for x in [-30, 2] as [CGFloat] {
            box(x, -20, 27, 2.4, 8, 5, linen)
        }
        if n > 1 {
            seven.roman(50, -30, 6, 14, 26, 58, 15, w)
        }
        for x in [-54, -27, 0, 27] as [CGFloat] {
            seven.col(x, 4, 6, 68, 3.6)
        }
        box(-14, 4, 74, 48, 7, 7, rock)
        box(-14, -26, 81, 48, 30, 3, wall)
        seven.tiled(-14, -26, 84, 54, 36, 24)
        if n > 2 {
            box(-14, -28, 100, 30, 18, 36, wall)
            for x in [-34, -14, 6] as [CGFloat] {
                seven.win(x, -10, 115, 5.5, 16, lit)
            }
            seven.winR(16, -28, 115, 6, 16, lit)
            seven.tiled(-14, -28, 136, 35, 23, 18)
        }
        if n > 2 {
            for x in [-40, -13, 14] as [CGFloat] {
                box(x, 6, 64, 1, 1, 10, wood)
                box(x, 6, 54, 5, 5, 10, lit)
            }
        }
        for i in stride(from: CGFloat(0), to: 2, by: 1) {
            box(-14, (18 + (i * 6)), 0, 30, 4, ((6 - (i * 3)) + 3), wall)
        }
        if n > 1 {
            for x in [-46, -14, 18] as [CGFloat] {
                box(x, 44, 6, 12, 6, 9, wood)
                box(x, 44, 15, 13, 7, 3, ((x == -14) ? linen : clay))
            }
        }
        if n > 2 {
            box(50, 24, 6, 8, 8, 13, clay)
            box(50, 24, 19, 10, 10, 14, leaf)
            box(50, 24, 33, 6, 6, 8, leaf)
            box(52, 50, 6, 6, 6, 10, clay)
            box(52, 50, 16, 8, 8, 8, ripe)
        }
    }

    func teacherHouse1() {
        teach(1)
    }

    func teacherHouse2() {
        teach(2)
    }

    func teacherHouse3() {
        teach(3)
    }

    func scrollTable() {
        box(0, 0, 0, 66, 46, 2, clay)
        box(0, 0, 2, 61, 41, 0.6, gold)
        box(0, 0, 2.6, 57, 37, 0.5, clay)
        for x in [-42, 42] as [CGFloat] {
            box(x, 0, 3, 6, 22, 7, wood)
            box(x, 0, 10, 5, 8, 30, wood)
            box(x, 0, 36, 6, 22, 6, wood)
        }
        box(0, 0, 18, 38, 4, 6, wood)
        box(0, 0, 42, 60, 30, 8, woodL)
        box(0, 0, 50, 40, 21, 1.4, linen)
        for c in stride(from: CGFloat(0), to: 3, by: 1) {
            for i in stride(from: CGFloat(0), to: 6, by: 1) {
                box(
                    (-25 + (c * 25)), (-14 + (i * 5.4)), 51.4, (9 - (i * c).truncatingRemainder(dividingBy: 3)), 1, 0.4,
                    seven.flat(E.woodDark))
            }
        }
        for x in [-44, 44] as [CGFloat] {
            for y in [-27, 27] as [CGFloat] {
                if y < 0 {
                    box(x, y, 53, 2.4, 5, 5, gold)
                }
            }
            box(x, 0, 50, 5.6, 23, 11, linen)
            box(x, 27, 53, 2.4, 5, 5, gold)
        }
        box(-6, -26, 50, 5, 3.5, 8, dark)
        box(-6, -26, 58, 1, 1, 18, linen)
        box(14, -26, 50, 5, 3.5, 6, clay)
        box(14, -26, 56, 2, 2, 7, lit)
        box(26, -26, 50, 5, 3.5, 6, clay)
        box(26, -26, 56, 2, 2, 7, lit)
    }

    func scrollShelf() {
        box(0, 0, 0, 52, 24, 7, wood)
        box(0, -6, 7, 46, 15, 112, wood)
        for r in stride(from: CGFloat(0), to: 4, by: 1) {
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                let x = (-33 + (i * 22))
                let z = (13 + (r * 26))
                seven.win(x, 9, z, 9, 21)
                for (a, b, c) in [
                    (-5, 0, linen),
                    (1, 0, gold),
                    (6, 0, linen),
                    (-2, 7, clay),
                    (4, 7, linen),
                    (1, 14, gold),
                ] as [(CGFloat, CGFloat, Faces)] {
                    if ((((r * 5) + (i * 3)) + a) + b).truncatingRemainder(dividingBy: 4) != 0 {
                        box((x + a), 10, (z + b), 2.6, 1, 6, c)
                    }
                }
            }
        }
        for z in [18, 46, 74] as [CGFloat] {
            seven.winR(46, -6, z, 9, 20, (E.woodDeep, E.woodDeep, E.woodDeep))
        }
        box(0, -6, 119, 50, 19, 6, woodL)
        box(-24, -6, 125, 10, 9, 16, clay)
        box(-24, -6, 141, 6, 6, 5, clay)
        for (x, z) in [
            (8, 125),
            (24, 125),
            (16, 133),
        ] as [(CGFloat, CGFloat)] {
            box(x, -6, z, 7, 12, 8, linen)
        }
        seven.rd(30, 34, 0, 14, 22, tile)
        seven.rd(30, 34, 22, 11, 4, clay)
        for (x, y, h) in [
            (25, 31, 20),
            (34, 31, 26),
            (28, 39, 16),
            (36, 38, 18),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 24, 3, 3, h, linen)
        }
    }

    func readingBench() {
        for y in [-34, 26] as [CGFloat] {
            for x in [-46, 46] as [CGFloat] {
                box(x, y, 0, 5, 11, 18, wood)
            }
            box(0, y, 18, 58, 14, 6, woodL)
            for (x, c)
                in ((y < 0)
                ? [
                    (-36, clay),
                    (0, ripe),
                    (36, gold),
                ] as [(CGFloat, Faces)]
                : [
                    (-36, gold),
                    (36, clay),
                ] as [(CGFloat, Faces)])
            {
                box(x, y, 24, 13, 11, 5, c)
            }
        }
        box(0, 26, 24, 14, 9, 1.4, linen)
        for x in [-14, 14] as [CGFloat] {
            box(x, 26, 24, 3, 10, 6, linen)
        }
        for i in stride(from: CGFloat(0), to: 3, by: 1) {
            box(0, (21 + (i * 5)), 25.4, 9, 0.8, 0.4, seven.flat(E.woodDark))
        }
    }

    func prayerMats() {
        for (x, y, c, d)
            in (byDepth(
                [
                    (-34, -34, clay, gold),
                    (30, -34, ripe, linen),
                    (-34, 30, gold, clay),
                    (30, 30, linen, ripe),
                ] as [(CGFloat, CGFloat, Faces, Faces)]
            ) { ($0.0, $0.1) })
        {
            box(x, y, 0, 26, 19, 2, c)
            box(x, y, 2, 21, 14, 0.5, d)
            box(x, y, 2.5, 15, 8.5, 0.5, c)
            for i in stride(from: CGFloat(0), to: 6, by: 1) {
                box((x + 27.5), ((y - 15) + (i * 6)), 0, 2, 1.2, 1.2, linen)
            }
            box((x - 17), y, 3, 5, 10, 5, d)
        }
        seven.rd(0, -2, 0, 9, 6, rock)
        seven.rd(0, -2, 6, 6.5, 5, clay)
        box(0, -2, 11, 2.6, 2.6, 9, lit)
    }

    func truthPillar() {
        box(0, 0, 0, 50, 50, 12, rock)
        for (x, y) in [
            (-25, 50),
            (25, 50),
        ] as [(CGFloat, CGFloat)] {
            box(x, (y + 0.2), 2, 22, 0.6, 8, wall)
        }
        for y in [-25, 25] as [CGFloat] {
            box(50.2, y, 2, 0.6, 22, 8, stoneF)
        }
        box(0, 0, 12, 40, 40, 9, wall)
        box(0, 0, 21, 31, 31, 8, rock)
        seven.rd(0, 0, 29, 24, 7, wall)
        seven.rd(0, 0, 36, 20, 112, wall)
        for x in [-10, 0, 10] as [CGFloat] {
            box(x, 20.2, 40, 1.6, 0.5, 104, stoneF)
        }
        for y in [-10, 0, 10] as [CGFloat] {
            box(20.2, y, 40, 0.5, 1.6, 104, seven.flat(E.goldShade))
        }
        seven.rd(0, 0, 148, 23, 5, gold)
        seven.rd(0, 0, 153, 26, 8, wall)
        box(0, 0, 161, 30, 30, 8, rock)
        box(0, 0, 169, 34, 34, 6, wall)
        seven.rd(0, 0, 175, 17, 5, clay)
        seven.rd(0, 0, 180, 13, 8, bronze)
        seven.rd(0, 0, 188, 8, 9, gold)
        box(0, 0, 197, 3.5, 3.5, 11, seven.flat(E.goldShine))
    }

    func threshingOx() {
        let c = (E.cloth, E.clothShade, E.foam)
        let p = wood
        seven.rd(-4, 0, 0, 66, 3, rock)
        seven.rd(-4, 0, 3, 58, 3, gold)
        for (x, y) in [
            (-44, -20),
            (-20, -44),
            (26, -40),
            (-46, 14),
            (44, 10),
            (-24, 44),
            (10, 46),
            (32, 34),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 6, 9, 2, 1.4, bronze)
            box((x + 3), (y + 4), 6, 2, 7, 1.2, seven.flat(E.goldShade))
        }
        for x in [-38, 18] as [CGFloat] {
            for y in [-13, 13] as [CGFloat] {
                box(x, y, 5, 6, 6, 6, dark)
                box(x, y, 11, 6, 6, 30, c)
            }
        }
        box(-53, 0, 30, 2.4, 2.4, 42, c)
        box(-53, 0, 22, 4, 4, 10, dark)
        box(-10, 0, 38, 42, 20, 36, c)
        box(-26, 20.2, 46, 14, 0.5, 22, seven.flat(E.wood))
        box(4, 20.2, 38, 8, 0.5, 14, seven.flat(E.wood))
        box(-26, 0, 74, 14, 14, 0.4, seven.flat(E.woodLight))
        box(20, 0, 74, 13, 14, 9, c)
        box(20, 0, 83, 8, 9, 0.4, seven.flat(E.woodLight))
        box(38, 0, 58, 9, 12, 28, c)
        box(50, -19, 84, 4, 7, 5, p)
        box(48, -15, 92, 3.4, 4, 5, woodL)
        box(48, -20, 95, 3, 3, 14, woodL)
        box(54, 0, 66, 13, 12, 28, c)
        box(70, 0, 64, 7, 10, 16, red)
        for y in [-5, 5] as [CGFloat] {
            box(77.2, y, 71, 0.4, 2, 3, hole)
        }
        box(67.2, 0, 82, 0.4, 5, 12, seven.flat(E.wood))
        box(57, 12.3, 80, 2.6, 0.5, 5, hole)
        box(67.4, -9, 82, 0.4, 1.8, 5, hole)
        box(67.4, 9, 82, 0.4, 1.8, 5, hole)
        box(50, 19, 84, 4, 7, 5, p)
        box(48, 15, 92, 3.4, 4, 5, woodL)
        box(48, 20, 95, 3, 3, 14, woodL)
        box(-38, 50, 6, 6, 6, 14, gold)
        box(-38, 50, 20, 3.4, 3.4, 3, clay)
        box(-38, 50, 23, 8, 8, 12, bronze)
    }

    func scrollChest() {
        box(0, -30, 36, 54, 4, 46, wood)
        box(0, -25.8, 40, 47, 0.5, 38, dark)
        for x in [-34, 34] as [CGFloat] {
            box(x, -25, 36, 4, 0.6, 46, gold)
        }
        box(0, 0, 0, 56, 32, 36, wood)
        for x in [-42, 42] as [CGFloat] {
            box(x, 32.2, 0, 5, 0.8, 36, gold)
        }
        for y in [-20, 20] as [CGFloat] {
            box(56.2, y, 0, 0.8, 5, 36, gold)
        }
        box(0, 0, 36, 58, 34, 5, woodL)
        box(0, 0, 41, 50, 27, 0.6, dark)
        for (x, y, z, c) in [
            (-34, 0, 41, linen),
            (-20, 0, 41, linen),
            (-6, 0, 41, gold),
            (8, 0, 41, linen),
            (22, 0, 41, clay),
            (36, 0, 41, linen),
            (-26, 0, 52, linen),
            (-10, 0, 52, ripe),
            (6, 0, 52, linen),
            (24, 0, 52, linen),
        ] as [(CGFloat, CGFloat, CGFloat, Faces)] {
            box(x, y, z, 6, 22, 11, c)
            box(x, (y + 22.2), (z + 3), 2.6, 3, 5, gold)
            box(x, (y + 8), (z + 11), 6.2, 2, 0.4, clay)
        }
        box(0, 33, 16, 10, 2, 16, bronze)
        box(0, 35.2, 21, 2, 0.4, 6, hole)
    }
}
