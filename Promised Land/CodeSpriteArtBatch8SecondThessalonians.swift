import SwiftUI

extension BatchEightArt {

    private func sack(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        box(x, y, z, 12, 11, 22, linen)
        box(x, y, z + 22, 6, 6, 4, wood)
        box(x, y, z + 26, 8, 8, 5, linen)
    }

    private func shop(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        box(0, 0, 0, 66, 60, 6, rock)
        box(-12, -54, 6, 50, 5, 72, wall)
        box(-58, -26, 6, 4, 28, 72, wall)
        for x in [-44, 18] as [CGFloat] {
            seven.win(x, -49, 52, 6, 14, w)
        }
        if n > 1 {
            box(-12, -48, 40, 34, 1, 3, wood)
            box(-34, -46, 24, 1.6, 1, 18, wood)
            box(-34, -46, 20, 6, 1.6, 6, rock)
            box(-20, -46, 20, 1.6, 1, 22, wood)
            box(-17, -46, 18, 5, 1.2, 9, rock)
            box(-4, -46, 34, 12, 1, 4, rock)
            box(-14, -46, 32, 3, 1.4, 8, wood)
            box(14, -46, 20, 1.8, 1, 22, wood)
            box(14, -46, 18, 7, 1, 3, wood)
        }
        box(-14, -26, 24, 32, 12, 5, wood)
        for x in [-42, 14] as [CGFloat] {
            box(x, -24, 6, 3.5, 10, 18, wood)
        }
        if n > 1 {
            box(-32, -26, 29, 9, 7, 9, clay)
            box(-10, -26, 29, 14, 5, 5, woodL)
            box(10, -26, 29, 5, 5, 10, gold)
        }
        if n > 1 {
            box(50, -32, 6, 14, 26, 56, wall)
            seven.win(50, -6, 6, 7, 30)
            seven.winR(64, -40, 34, 5, 12, w)
            seven.winR(64, -20, 34, 5, 12, w)
            if n < 3 {
                box(50, -32, 62, 16, 29, 6, clay)
                box(50, -32, 67, 12, 25, 2, rock)
            } else {
                box(50, -32, 62, 14, 26, 32, wall)
                seven.win(50, -6, 74, 6, 13, lit)
                seven.winR(64, -40, 74, 5, 13, lit)
                seven.winR(64, -20, 74, 5, 13, lit)
                seven.tiled(50, -32, 94, 16, 28, 18)
            }
        }
        for x in [-56, -26, 4, 32] as [CGFloat] {
            box(x, 2, 6, 3.5, 3.5, 72, wood)
        }
        box(-12, 2, 74, 50, 5, 7, wood)
        if n < 2 {
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box((-54 + (i * 21)), -26, 81, 3, 32, 5, woodL)
            }
        } else {
            box(-12, -26, 79, 50, 30, 3, wall)
            seven.tiled(-12, -26, 82, 54, 34, 26)
        }
        if n > 2 {
            for x in [-41, -11, 18] as [CGFloat] {
                box(x, 4, 64, 1, 1, 10, wood)
                box(x, 4, 54, 5, 5, 10, lit)
            }
            box(30, 38, 6, 20, 12, 4, wood)
            box(24, 36, 10, 10, 9, 12, woodL)
            box(42, 40, 10, 7, 7, 8, gold)
        }
        box(-44, 38, 6, 12, 12, 14, wood)
        box(-44, 38, 20, 10, 10, 6, gold)
        if n > 1 {
            box(-14, 42, 6, 14, 5, 5, woodL)
            box(-10, 42, 11, 14, 5, 5, wood)
        }
    }

    func workshop1() {
        shop(1)
    }

    func workshop2() {
        shop(2)
    }

    func workshop3() {
        shop(3)
    }

    func carpenterBench() {
        for x in [-52, 52] as [CGFloat] {
            for y in [-20, 16] as [CGFloat] {
                box(x, y, 0, 5, 5, 38, wood)
            }
        }
        box(0, 0, 12, 50, 18, 4, wood)
        box(-28, 0, 16, 16, 10, 8, woodL)
        box(20, 0, 16, 14, 11, 14, clay)
        box(0, 0, 38, 62, 28, 8, woodL)
        box(-58, 30, 34, 4, 4, 14, dark)
        box(8, -14, 46, 48, 6, 5, (E.goldShade, E.woodLight, E.goldDome))
        box(-26, 8, 46, 17, 6, 5, wood)
        box(-34, 8, 51, 3, 3, 8, dark)
        box(-20, 8, 51, 4, 4, 4, wood)
        box(-40, 8, 46, 4, 4, 3, rock)
        box(16, 12, 46, 15, 2, 2, wood)
        box(33, 12, 46, 5, 5, 8, dark)
        for (x, y) in [
            (-6, 16),
            (2, 20),
            (-2, 10),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 46, 4, 3, 3, linen)
        }
        for (x, y) in [
            (-22, 44),
            (-10, 40),
            (-14, 48),
            (2, 44),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 5, 4, 3, linen)
        }
        box(44, 8, 46, 9, 9, 1, rock)
        box(50, 8, 47, 2, 8, 6, rock)
    }

    func toolRack() {
        box(0, -6, 0, 60, 20, 6, wood)
        for x in [-54, 54] as [CGFloat] {
            box(x, -10, 6, 4, 4, 104, wood)
        }
        box(0, -11, 14, 50, 2, 88, woodL)
        box(0, -10, 108, 60, 6, 6, wood)
        box(-36, -8, 42, 3, 1, 42, rock)
        box(-41, -8, 42, 2, 1, 38, rock)
        box(-38, -7.6, 84, 6, 1.6, 9, wood)
        box(-16, -8, 36, 2, 1.4, 44, wood)
        box(-16, -8, 78, 9, 2.6, 10, rock)
        box(8, -8, 30, 2, 1.4, 60, wood)
        box(14, -8, 74, 7, 1.6, 16, rock)
        box(20, -8, 72, 2, 1.4, 20, seven.flat(E.foam))
        box(34, -8, 46, 2, 1.2, 44, gold)
        box(41, -8, 46, 8, 1.2, 4, gold)
        for (x, h) in [
            (-6, 16),
            (26, 20),
        ] as [(CGFloat, CGFloat)] {
            box(x, -8, 34, 1.6, 1.2, h, rock)
            box(x, -8, (34 + h), 2.4, 1.8, 12, clay)
        }
        box(-28, 6, 6, 20, 8, 14, wood)
        box(-28, 6, 20, 17, 6, 0.5, dark)
        for (x, h) in [
            (-40, 18),
            (-32, 24),
            (-24, 16),
            (-16, 22),
        ] as [(CGFloat, CGFloat)] {
            box(x, 6, 18, 1.6, 1.6, h, wood)
            box(x, 6, (18 + h), 3, 2.4, 5, rock)
        }
        seven.rd(30, 6, 6, 11, 12, clay)
        seven.rd(30, 6, 18.2, 7.5, 0, hole)
    }

    func sawHorse() {
        for x in [-34, 34] as [CGFloat] {
            for y in [-22, 22] as [CGFloat] {
                box(x, y, 0, 4, 5, 18, wood)
            }
            for y in [-12, 12] as [CGFloat] {
                box(x, y, 16, 4, 5, 20, wood)
            }
            box(x, 0, 34, 5, 10, 6, woodL)
        }
        for x in [-34, 34] as [CGFloat] {
            for y in [-13, 13] as [CGFloat] {
                box(x, y, 38, 3.4, 3, 14, wood)
            }
        }
        box(0, 0, 40, 72, 11, 20, (E.window, E.woodDeep, E.wood))
        box(72.4, 0, 42, 0.5, 9, 16, woodL)
        box(73, 0, 46, 0.4, 5, 8, wood)
        box(73.4, 0, 48.5, 0.3, 2, 3, dark)
        box(12, 4, 46, 1, 28, 20, rock)
        box(12, 34, 48, 2.6, 5, 22, wood)
        box(12, 11.6, 40, 1.8, 0.6, 14, hole)
        for (x, y) in [
            (6, 34),
            (18, 40),
            (4, 46),
            (22, 28),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 5, 4, 2.4, gold)
        }
        box(-24, 44, 0, 20, 6, 10, wood)
        box(-3.6, 44, 1, 0.5, 5, 8, woodL)
    }

    func grindstone() {
        box(0, 0, 0, 48, 30, 5, wood)
        for x in [-26, 26] as [CGFloat] {
            box(x, -18, 5, 5, 4, 50, wood)
        }
        box(0, -18, 20, 30, 3, 5, wood)
        seven.disc(0, -4, 20, 38, 7, rock)
        seven.disc(0, 3.4, 32, 26, 0.5, stoneF)
        seven.disc(0, 4, 50, 8, 4, wood)
        box(0, 12, 55, 3, 10, 6, dark)
        for x in [-26, 26] as [CGFloat] {
            box(x, 16, 5, 5, 4, 50, wood)
        }
        box(0, 16, 20, 30, 3, 6, wood)
        box(0, 24, 55, 3, 3, 6, dark)
        box(0, 24, 38, 3, 3, 18, dark)
        box(0, 30, 38, 3, 6, 5, woodL)
        box(38, 24, 5, 8, 8, 14, wood)
        box(38, 24, 19, 6, 6, 0.4, water)
    }

    func forge() {
        box(0, 0, 0, 64, 54, 6, rock)
        seven.bricks(-20, -20, 6, 36, 28, 34, 4, 4)
        box(-20, -20, 40, 39, 31, 5, clay)
        box(-20, -20, 45, 28, 20, 0.5, dark)
        box(-20, -44, 45, 32, 6, 48, wall)
        box(-50, -22, 45, 5, 26, 48, wall)
        for (x, y, c, h) in [
            (-32, -26, clay, 16),
            (-14, -28, gold, 22),
            (-26, -12, gold, 14),
            (-8, -14, clay, 18),
            (-20, -20, seven.flat(E.goldShine), 28),
        ] as [(CGFloat, CGFloat, Faces, CGFloat)] {
            box(x, y, 45.5, 6, 6, h, c)
        }
        for (x, y) in [
            (-38, -6),
            (-22, -4),
            (-6, -6),
            (4, -24),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 45.5, 6, 5, 6, dark)
        }
        box(-20, -24, 93, 38, 28, 6, clay)
        box(-20, -24, 99, 28, 20, 12, wall)
        box(-20, -24, 111, 18, 14, 22, wall)
        box(-20, -24, 133, 21, 17, 5, clay)
        for x in [-20] as [CGFloat] {
            seven.win(x, 8, 10, 13, 18, lit)
            seven.win(x, 8.8, 10, 8, 12, seven.flat(E.goldShine))
        }
        box(38, -26, 6, 14, 16, 8, wood)
        box(38, -26, 14, 12, 14, 4, clay)
        box(38, -26, 18, 13, 15, 3, dark)
        box(38, -26, 21, 12, 14, 5, clay)
        box(38, -26, 26, 14, 16, 4, wood)
        seven.rd(26, 30, 6, 14, 20, wood)
        box(26, 30, 26, 9, 7, 6, rock)
        box(26, 30, 32, 7, 5, 6, stoneF)
        box(26, 30, 38, 19, 8, 9, rock)
        box(48, 30, 40, 5, 5, 5, rock)
        box(20, 30, 47, 2, 10, 3, wood)
        box(20, 38, 47, 6, 4, 7, dark)
        seven.rd(-34, 34, 6, 14, 16, wood)
        seven.rd(-34, 34, 22.2, 10, 0, water)
    }

    func loom() {
        for x in [-52, 52] as [CGFloat] {
            box(x, 0, 0, 6, 24, 7, wood)
            box(x, 0, 7, 5, 5, 122, wood)
        }
        box(0, 0, 122, 60, 6, 8, woodL)
        box(0, 0, 114, 52, 7, 7, clay)
        box(0, 0, 24, 50, 4, 5, wood)
        for i in stride(from: CGFloat(0), to: 16, by: 1) {
            box((-41 + (i * 5.5)), 2, 29, 0.9, 0.8, 86, linen)
        }
        box(0, 3, 74, 43, 1.6, 40, linen)
        for (z, h, c) in [
            (78, 5, clay),
            (88, 8, ripe),
            (101, 5, gold),
        ] as [(CGFloat, CGFloat, Faces)] {
            box(0, 4.8, z, 43, 0.4, h, c)
        }
        box(4, 5, 68, 30, 2, 4, wood)
        box(0, 7, 52, 54, 3, 4, wood)
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((-38.5 + (i * 11)), 3, 14, 4, 3, 11, (i.truncatingRemainder(dividingBy: 2) != 0 ? clay : red))
        }
        box(-26, 34, 0, 18, 12, 10, wood)
        for (x, c) in [
            (-36, clay),
            (-26, ripe),
            (-16, gold),
        ] as [(CGFloat, Faces)] {
            seven.rd(x, 34, 10, 5.6, 9, c)
        }
    }

    func lumberRack() {
        for x in [-46, 46] as [CGFloat] {
            box(x, -26, 0, 4, 4, 84, wood)
            box(x, 0, 0, 4, 30, 5, wood)
        }
        let L: [Faces] = [woodL, wood, (E.goldShade, E.woodLight, E.goldDome)]
        for r in stride(from: CGFloat(0), to: 4, by: 1) {
            for j in stride(from: CGFloat(0), to: 4, by: 1) {
                box(
                    (((r * 3) + (j * 5)).truncatingRemainder(dividingBy: 7) - 3), (-18 + (j * 11.4)), (5 + (r * 10)),
                    66, 5.3, 9.4, L[Int((r + (j * 2)).truncatingRemainder(dividingBy: 3))])
            }
        }
        for j in stride(from: CGFloat(0), to: 3, by: 1) {
            box(((j * 3) - 4), (-16 + (j * 11.4)), 45, 60, 5.3, 8, L[Int((j + 1).truncatingRemainder(dividingBy: 3))])
        }
        for x in [-46, 46] as [CGFloat] {
            box(x, 28, 0, 4, 4, 62, wood)
        }
        for (y, z) in [
            (42, 0)
        ] as [(CGFloat, CGFloat)] {
            box(-14, y, z, 40, 8, 15, (E.window, E.woodDeep, E.wood))
            box(26.4, y, (z + 1.5), 0.5, 6.4, 12, woodL)
            box(27, y, (z + 4.5), 0.4, 3, 6, wood)
        }
    }

    func handCart() {
        seven.disc(-10, -28, 0, 24, 3, dark)
        box(-10, 0, 20, 3, 32, 5, wood)
        box(-6, 0, 28, 46, 24, 6, wood)
        box(-6, -23, 34, 46, 2, 20, woodL)
        box(-51, 0, 34, 2, 24, 20, woodL)
        sack(-34, -8, 34)
        sack(-10, -10, 34)
        box(18, -8, 34, 14, 12, 26, clay)
        box(18, -8, 60, 10, 8, 5, clay)
        sack(-22, 10, 34)
        box(8, 12, 34, 12, 8, 14, wood)
        box(8, 12, 48, 10, 6, 7, gold)
        box(-6, 23, 34, 46, 2, 14, woodL)
        box(39, 0, 34, 2, 24, 14, woodL)
        for x in [-36, -6, 24] as [CGFloat] {
            box(x, 25.2, 34, 2, 0.5, 14, wood)
        }
        seven.disc(-10, 28, 0, 24, 3, wood)
        seven.disc(-10, 31.4, 5, 19, 0.5, (E.woodDeep, E.woodDeep, E.wood))
        box(-10, 32, 3, 2.6, 0.6, 42, woodL)
        box(-10, 32, 21.4, 20, 0.6, 5, woodL)
        seven.disc(-10, 33, 18, 6, 2, gold)
        for y in [-14, 14] as [CGFloat] {
            box(60, y, 30, 24, 2.4, 4, wood)
        }
        box(84, 0, 30, 2.4, 18, 4, wood)
        box(66, 14, 0, 2.4, 2.4, 30, wood)
    }
}
