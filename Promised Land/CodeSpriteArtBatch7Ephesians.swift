import SwiftUI

extension BatchSevenArt {
    func armHome(_ n: CGFloat) {
        let w: Faces = ((n > 2) ? lit : hole)
        box(0, -4, 0, 64, 56, 6, rock)
        roman(-14, -30, 6, 38, 24, 60, 20, w, 0)
        win(-14, -6, 10, 9, 36)
        for x in [-40, 12] as [CGFloat] {
            win(x, -6, 38, 5, 15, w)
        }
        if (n > 2) {
            box(-14, -30, 66, 28, 18, 42, wall)
            for x in [-32, -14, 4] as [CGFloat] {
                win(x, -12, 84, 5, 16, lit)
            }
            winR(14, -30, 84, 5, 16, lit)
            tiled(-14, -30, 108, 33, 22, 18)
        }
        if (n > 1) {
            roman(45, -34, 6, 16, 20, 62, 14, w)
            roman(-46, 22, 6, 15, 24, 46, 16, w, 0)
        }
        for x in ((n > 1) ? [-22, 2, 26, 50] : [-46, -22, 2, 18]) as [CGFloat] {
            col(x, 24, 6, 46, 3.4)
        }
        box(((n > 1) ? 14 : -14), 18, 52, ((n > 1) ? 42 : 38), 13, 5, rock)
        box(((n > 1) ? 14 : -14), 18, 57, ((n > 1) ? 39 : 35), 10, 4, clay)
        if (n > 2) {
            for x in [-10, 38] as [CGFloat] {
                box(x, 32, 22, 7, 0.8, 28, ((x < 0) ? clay : grape))
                box(x, 33, 30, 3, 0.6, 10, gold)
            }
        }
        for i in stride(from: CGFloat(0), to: 2, by: 1) {
            box(4, (54 + (i * 4)), 0, 26, 3, (4 - (i * 2)), wall)
        }
    }

    func stand(_ top: CGFloat = 1) {
        box(0, 0, 0, 30, 24, 7, wood)
        box(0, 0, 7, 24, 19, 4, woodL)
        box(0, 0, 11, 5, 5, (top != 0 ? 45 : 99), wood)
        if top != 0 {
            box(0, 0, 52, 17, 11, 16, woodL)
            box(0, 0, 68, 23, 14, 24, woodL)
            box(0, 0, 92, 18, 11, 6, woodL)
            box(0, 0, 98, 6, 6, 8, wood)
            box(0, 0, 106, 9, 9, 14, woodL)
        }
    }

    func armouryHome1() {
        armHome(1)
    }

    func armouryHome2() {
        armHome(2)
    }

    func armouryHome3() {
        armHome(3)
    }

    func armourStand() {
        stand()
    }

    func armourBelt() {
        stand()
        box(0, 0, 58, 20, 13, 30, linen)
        box(0, 0, 52, 23, 16, 12, clay)
        for x in [-15, 15] as [CGFloat] {
            box(x, 16.4, 54, 3, 0.6, 8, gold)
        }
        box(0, 17, 51, 8, 2, 14, bronze)
        for i in stride(from: CGFloat(0), to: 6, by: 1) {
            box((-19 + (i * 7.6)), 16, 26, 3, 1.4, 26, (i.truncatingRemainder(dividingBy: 2) != 0 ? clay : dark))
            box((-19 + (i * 7.6)), 17.6, 27, 1.8, 0.5, 4, gold)
        }
        for i in stride(from: CGFloat(0), to: 3, by: 1) {
            box(23, (-10 + (i * 9)), 26, 1.4, 3.4, 26, (i.truncatingRemainder(dividingBy: 2) != 0 ? clay : dark))
        }
    }

    func armourBreastplate() {
        stand()
        box(0, 0, 40, 27, 17, 16, bronze)
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-24 + (i * 8)), 18, 26, 3.4, 1.4, 16, (i.truncatingRemainder(dividingBy: 2) != 0 ? clay : dark))
        }
        for i in stride(from: CGFloat(0), to: 3, by: 1) {
            box(28, (-10 + (i * 10)), 26, 1.4, 4, 16, clay)
        }
        box(0, 0, 56, 31, 19, 40, bronze)
        box(0, 0, 96, 24, 16, 9, bronze)
        for x in [-13, 13] as [CGFloat] {
            box(x, 19.5, 74, 11, 1.4, 18, gold)
            box(x, 20.4, 78, 8, 0.6, 11, flat(E.goldShine))
        }
        box(0, 19.5, 58, 1.2, 0.8, 34, flat(E.goldShade))
        for x in [-9, 9] as [CGFloat] {
            box(x, 19.5, 58, 6, 0.8, 12, flat(E.goldShine))
        }
        for x in [-27, 27] as [CGFloat] {
            box(x, 0, 92, 9, 14, 14, clay)
        }
        box(0, 0, 105, 10, 9, 5, linen)
        box(0, 0, 110, 9, 9, 12, woodL)
    }

    func armourShoes() {
        for x in [-40, 40] as [CGFloat] {
            box(x, 0, 0, 6, 24, 26, wood)
        }
        box(0, 0, 26, 54, 28, 7, woodL)
        for x in [-23, 23] as [CGFloat] {
            box(x, 2, 33, 14, 25, 6, dark)
            box(x, -12, 39, 13, 11, 34, clay)
            for z in [46, 56, 66] as [CGFloat] {
                box(x, -0.8, z, 13, 0.6, 4, flat(E.goldShine))
            }
            box(x, 14, 39, 13, 4, 9, clay)
            box(x, 22, 39, 13, 3, 6, clay)
            box(x, -12, 73, 14, 12, 4, gold)
            box(x, -12, 77, 9, 8, 0.5, hole)
        }
    }

    func armourShield() {
        box(0, -6, 0, 38, 26, 7, wood)
        for x in [-22, 22] as [CGFloat] {
            box(x, -14, 7, 4, 4, 80, wood)
        }
        box(0, -14, 84, 30, 4, 6, wood)
        box(0, 14, 7, 34, 6, 6, woodL)
        box(0, 4, 13, 36, 5, 104, gold)
        box(0, 9.4, 18, 31, 0.8, 94, clay)
        box(0, 10.4, 20, 3, 0.6, 90, gold)
        box(0, 10.4, 62, 29, 0.6, 6, gold)
        disc(0, 11, 50, 15, 2, bronze)
        disc(0, 13.4, 58, 7, 2.4, flat(E.goldShine))
        for x in [-20, 20] as [CGFloat] {
            for z in [34, 92] as [CGFloat] {
                box(x, 10.6, z, 5, 0.6, 5, gold)
            }
        }
    }

    func armourHelmet() {
        box(0, 0, 0, 30, 24, 7, wood)
        box(0, 0, 7, 24, 19, 4, woodL)
        box(0, 0, 11, 5, 5, 34, wood)
        box(0, 0, 45, 17, 15, 8, woodL)
        box(-24, 2, 49, 4, 22, 42, gold)
        box(-2, -6, 53, 22, 18, 38, gold)
        box(0, 12.5, 53, 20, 1, 36, hole)
        box(24, 2, 49, 4, 22, 42, gold)
        box(-19, 21, 49, 7, 3.5, 30, gold)
        box(19, 21, 49, 7, 3.5, 30, gold)
        box(0, 21, 66, 3, 3.5, 22, gold)
        box(0, 0, 85, 31, 27, 9, bronze)
        box(0, 0, 94, 28, 24, 14, gold)
        box(0, 0, 108, 23, 20, 8, gold)
        box(0, 0, 116, 15, 14, 5, bronze)
        box(0, -2, 121, 4, 24, 5, bronze)
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box(0, (-29 + (i * 9)), [108, 124, 126, 126, 126, 120, 110][Int(i)], 6, 4.7, [34, 24, 27, 28, 26, 24, 20][Int(i)], (i.truncatingRemainder(dividingBy: 2) != 0 ? tile : clay))
        }
    }

    func armourSword() {
        box(0, 0, 0, 40, 24, 9, wood)
        box(0, 0, 9, 34, 18, 5, woodL)
        for x in [-26, 26] as [CGFloat] {
            box(x, -4, 14, 4, 5, 62, wood)
        }
        box(0, -4, 72, 34, 5, 6, wood)
        box(0, -4, 30, 34, 4, 5, wood)
        box(0, 5, 14, 3, 2, 10, water)
        box(0, 5, 24, 7, 3, 70, (E.waterShine, E.water, E.foam))
        box(0, 8.2, 26, 1.2, 0.4, 66, flat(E.sea))
        box(0, 5, 94, 24, 6, 7, gold)
        box(0, 5, 101, 5, 5, 24, clay)
        for z in [106, 113, 120] as [CGFloat] {
            box(0, 5, z, 5.6, 5.6, 2, gold)
        }
        rd(0, 5, 125, 9, 9, bronze)
        box(24, 12, 14, 6, 4, 46, dark)
        box(24, 16.4, 18, 6, 0.6, 4, gold)
        box(24, 16.4, 50, 6, 0.6, 6, gold)
    }

    func cornerstone() {
        for (x, y) in [(36, -38), (36, -8)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 20, 14, 16, wall)
        }
        for (x, y) in [(-48, -24), (-18, -24)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 14, 20, 16, wall)
        }
        box(22, -22, 0, 38, 34, 26, rock)
        box(22, -22, 26, 34, 30, 20, wall)
        box(22, 8.4, 31, 22, 0.6, 10, rock)
        box(56.4, -22, 31, 0.6, 20, 10, flat(E.stoneShade))
        box(22, -22, 46, 30, 26, 2, rock)
        for (x, y) in [(-48, 32), (-20, 38)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 13, 11, 14, rock)
        }
        box(24, 38, 0, 17, 2.5, 3, wood)
        box(8, 46, 0, 2.5, 14, 3, wood)
    }

    func armourBench() {
        for x in [-48, 48] as [CGFloat] {
            for y in [-18, 14] as [CGFloat] {
                box(x, y, 0, 4, 4, 34, wood)
            }
        }
        box(0, 0, 12, 46, 16, 4, wood)
        box(-22, 0, 16, 12, 10, 12, clay)
        box(12, 0, 16, 16, 9, 6, dark)
        box(0, 0, 34, 58, 26, 7, woodL)
        box(-34, -4, 41, 12, 9, 6, dark)
        box(-34, -4, 47, 7, 6, 8, dark)
        box(-34, -4, 55, 18, 9, 8, rock)
        box(6, 4, 41, 14, 12, 2, bronze)
        disc(6, 0, 43, 13, 2, bronze)
        box(36, -10, 41, 3, 3, 20, wood)
        box(36, -10, 61, 9, 5, 8, rock)
        for (x, c) in [(30, clay), (44, dark)] as [(CGFloat, Faces)] {
            box(x, 14, 41, 5, 8, 3, c)
        }
        rd(-36, 44, 0, 13, 16, wood)
        rd(-36, 44, 16.2, 9.5, 0, water)
    }
}
