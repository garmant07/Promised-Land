import SwiftUI

extension BatchSevenArt {
    func gather(_ n: CGFloat) {
        let w: Faces = ((n > 2) ? lit : hole)
        box(0, 0, 0, 66, 62, 5, rock)
        roman(-14, -32, 5, 38, 24, 58, 20, w, 0)
        win(-14, -8, 9, 9, 34)
        for x in [-40, 12] as [CGFloat] {
            win(x, -8, 37, 5, 14, w)
        }
        if (n > 2) {
            box(-14, -32, 63, 26, 18, 40, wall)
            for x in [-30, -14, 2] as [CGFloat] {
                win(x, -14, 80, 5, 16, lit)
            }
            winR(12, -32, 80, 5, 16, lit)
            tiled(-14, -32, 103, 31, 22, 18)
        }
        if (n > 1) {
            roman(46, -36, 5, 16, 20, 60, 14, w)
            roman(-46, 24, 5, 15, 26, 44, 17, w, 0)
            winR(-31, 36, 9, 7, 24)
        }
        lowWall(-46, 56, 14, "u", 18)
        for (x, y) in ((n > 1) ? [(-20, 14), (10, 14), (40, 14)] : [(-20, 14), (10, 14)]) as [(CGFloat, CGFloat)] {
            col(x, y, 5, 34)
        }
        if (n > 1) {
            box(10, 14, 39, 36, 5, 4, clay)
        }
        box(10, 36, 5, 20, 12, 1, clay)
        box(10, 36, 6, 16, 8.5, 0.5, gold)
        if (n > 2) {
            box(10, 36, 6.5, 13, 6, 9, wood)
            box(10, 36, 15.5, 14.5, 7.5, 2, linen)
            for x in [2, 16] as [CGFloat] {
                box(x, 36, 17.5, 4, 4, 5, (E.goldShade, E.woodLight, E.goldDome))
            }
            box(9, 36, 17.5, 2, 2, 8, gold)
        }
        for x in [-22, 42] as [CGFloat] {
            col(x, 56, 5, 30)
            if (n > 2) {
                box(x, 56, 35, 5, 5, 4, clay)
                box(x, 56, 39, 3.5, 3.5, 9, lit)
            }
        }
    }

    func tentShop() {
        box(0, 0, 0, 64, 52, 6, rock)
        box(0, -40, 6, 60, 8, 78, wall)
        box(-54, 0, 6, 7, 42, 78, wall)
        winR(-47, -8, 40, 8, 16)
        for (x, c) in [(-34, clay), (-14, linen), (6, gold), (26, grape)] as [(CGFloat, Faces)] {
            box(x, -30, 34, 8.5, 2, 40, c)
            box(x, -27.8, 44, 8.5, 0.3, 4, flat(E.foam))
        }
        box(-4, -30, 74, 46, 2.5, 3, wood)
        box(56, -44, 6, 3.5, 3.5, 78, wood)
        for (y, z, c) in [(-14, 6, linen), (-2, 6, clay), (-8, 15, gold)] as [(CGFloat, CGFloat, Faces)] {
            box(42, y, z, 15, 5.5, 9, c)
        }
        for x in [-34, 14] as [CGFloat] {
            box(x, 14, 6, 4, 12, 26, wood)
        }
        box(-10, 14, 32, 34, 16, 5, woodL)
        box(-14, 14, 37, 24, 13, 2, linen)
        box(-14, 14, 39, 24, 4, 0.5, clay)
        box(-14, 29.6, 20, 24, 0.8, 18, linen)
        box(14, 10, 37, 5, 5, 8, dark)
        box(14, 10, 45, 2, 2, 7, wood)
        box(36, 34, 6, 17, 12, 2, linen, 28)
        box(53.3, 34, 6, 0.5, 4, 1, dark, 16)
        for x in [-58, 58] as [CGFloat] {
            box(x, 46, 6, 3, 3.5, 78, wood)
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((-56 + (i * 16)), -2, 84, 8, 52, 5, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : clay))
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((-56 + (i * 16)), 51, 73, 8, 1.5, 12, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : clay))
        }
    }

    func clothRack() {
        for x in [-58, 58] as [CGFloat] {
            box(x, -14, 0, 4, 4, 104, wood)
        }
        box(0, -14, 100, 64, 3.5, 6, wood)
        for (x, c, s) in [(-37, dark, gold), (0, linen, clay), (37, clay, linen)] as [(CGFloat, Faces, Faces)] {
            box(x, -12, 26, 16, 2, 78, c)
            for z in [36, 46, 84] as [CGFloat] {
                box(x, -9.8, z, 16, 0.4, 4, s)
            }
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box(((x - 12) + (i * 6)), -12, 20, 1.2, 1.2, 6, c)
            }
        }
        box(-24, 30, 0, 26, 12, 12, wood)
        for (x, z, c) in [(-36, 12, clay), (-14, 12, linen), (-25, 24, gold)] as [(CGFloat, CGFloat, Faces)] {
            box(x, 30, z, 10, 11, 12, c)
        }
        rd(30, 30, 0, 15, 16, wood)
        rd(30, 30, 16.2, 11, 0, grape)
    }

    func gatheringHouse1() {
        gather(1)
    }

    func gatheringHouse2() {
        gather(2)
    }

    func gatheringHouse3() {
        gather(3)
    }

    func breadOven() {
        box(0, 0, 0, 58, 50, 14, rock)
        for (q, z, h) in [(42, 14, 22), (40, 36, 8), (36, 44, 7), (31, 51, 6), (24, 57, 5), (15, 62, 4)] as [(CGFloat, CGFloat, CGFloat)] {
            rd(-8, -10, z, q, h, tile)
        }
        box(-8, -10, 70, 7, 7, 18, dark)
        box(-8, 32, 14, 18, 1.5, 30, rock)
        win(-8, 33.5, 14, 13, 24)
        win(-8, 34.6, 14, 10, 9, lit)
        win(-8, 35.6, 14, 5, 14, flat(E.goldShine))
        box(44, 14, 14, 11, 30, 3, woodL)
        for y in [-4, 12, 28] as [CGFloat] {
            rd(44, y, 17, 9, 3, gold)
            rd(44, y, 20.2, 5, 0, flat(E.goldShade))
        }
        for (x, z) in [(-46, 14), (-38, 14), (-42, 20)] as [(CGFloat, CGFloat)] {
            box(x, 42, z, 4, 7, 6, wood)
        }
    }

    func wreathStand() {
        rd(0, 0, 0, 38, 9, rock)
        rd(0, 0, 9, 30, 7, wall)
        box(0, 0, 16, 20, 20, 52, wall)
        for x in [-10, 0, 10] as [CGFloat] {
            box(x, 20, 22, 2.4, 0.6, 40, rock)
        }
        for y in [-10, 0, 10] as [CGFloat] {
            box(20, y, 22, 0.6, 2.4, 40, flat(E.stoneShade))
        }
        box(0, 0, 68, 26, 26, 7, rock)
        box(0, 0, 75, 10, 8, 6, gold)
        ringXZ(0, 0, 118, 30, 22, 6.5, [leaf, young])
        box(-7, 3, 78, 3, 2, 14, clay)
        box(7, 3, 78, 3, 2, 14, clay)
        box(0, 4, 82, 6, 3, 8, gold)
    }

    func stoa() {
        box(0, 0, 0, 68, 44, 7, rock)
        box(0, 3, 7, 65, 40, 3, wall)
        box(0, -34, 10, 62, 6, 74, wall)
        for x in [-42, -14, 14, 42] as [CGFloat] {
            win(x, -28, 10, 10, 46)
        }
        for (x, c, d) in [(-42, clay, gold), (-14, linen, clay), (14, gold, leaf), (42, grape, linen)] as [(CGFloat, Faces, Faces)] {
            box(x, -12, 10, 11, 8, 18, wood)
            for i in [-5, 5] as [CGFloat] {
                box((x + i), -14, 28, 4.4, 4.4, 9, c)
                box((x + i), -6, 28, 4.4, 3, 6, d)
            }
        }
        for x in [-60, -30, 0, 30, 60] as [CGFloat] {
            col(x, 32, 10, 72, 4)
        }
        box(0, 32, 82, 66, 7, 7, rock)
        box(0, -2, 89, 68, 42, 4, wall)
        tiled(0, -2, 93, 70, 44, 30)
    }

    func breadCup() {
        rd(0, 0, 0, 30, 8, wood)
        box(0, 0, 8, 9, 9, 30, wood)
        rd(0, 0, 38, 58, 7, wood)
        rd(0, 0, 45, 52, 1.5, linen)
        box(-18, -6, 46.5, 24, 17, 5, wood)
        box(-18, -6, 51.5, 20, 13, 16, (E.goldShade, E.woodLight, E.goldDome))
        box(-18, -6, 67.5, 14, 8, 5, gold)
        for x in [-28, -18, -8] as [CGFloat] {
            box(x, -6, 72.5, 1.5, 7, 0.6, flat(E.goldShade))
        }
        rd(28, 4, 46.5, 9, 4, gold)
        box(28, 4, 50.5, 3, 3, 12, gold)
        rd(28, 4, 62.5, 13, 16, gold)
        rd(28, 4, 78.7, 9, 0, grape)
        box(-2, 30, 46.5, 10, 8, 1.5, clay)
    }

    func gong() {
        for x in [-54, 54] as [CGFloat] {
            box(x, 0, 0, 9, 22, 8, wood)
            box(x, 0, 8, 5, 5, 116, wood)
        }
        box(0, 0, 118, 66, 6, 9, wood)
        for x in [-66, 66] as [CGFloat] {
            box(x, 0, 120, 4, 7, 13, gold)
        }
        for x in [-22, 22] as [CGFloat] {
            box(x, 0, 100, 1.4, 1.4, 18, linen)
        }
        disc(0, 0, 28, 40, 4, gold)
        disc(0, 4.2, 38, 30, 0.6, (E.goldShade, E.goldShade, E.goldDome))
        disc(0, 5, 46, 22, 0.8, gold)
        disc(0, 6, 58, 10, 3, bronze)
        box(38, 26, 0, 4, 4, 46, wood)
        box(38, 26, 46, 9, 9, 16, linen)
    }
}
