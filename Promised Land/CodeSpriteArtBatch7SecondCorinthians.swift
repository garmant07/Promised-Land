import SwiftUI

extension BatchSevenArt {
    func light(_ n: CGFloat) {
        box(0, 0, 0, 56, 56, 10, rock)
        box(0, 0, 10, 48, 48, 5, wall)
        bricks(0, 0, 15, 38, 38, 54, 4, 5)
        win(-4, 38, 15, 9, 32)
        winR(38, 0, 42, 6, 14, ((n > 2) ? lit : hole))
        box(0, 0, 69, 42, 42, 6, rock)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box(-4, ((50 + (i * 3)) - 6), max(0, (11 - (i * 3))), 13, 3, 4, rock)
        }
        if (n < 2) {
            for (x, y) in [(-26, -26), (26, -26), (-26, 26)] as [(CGFloat, CGFloat)] {
                box(x, y, 75, 7, 7, 12, wall)
            }
            box(12, 10, 75, 14, 8, 9, rock)
            return
        }
        bricks(0, 0, 75, 27, 27, 56, 4, 4)
        win(0, 27, 90, 5, 16, ((n > 2) ? lit : hole))
        winR(27, 0, 108, 5, 14, ((n > 2) ? lit : hole))
        box(0, 0, 131, 31, 31, 6, rock)
        if (n < 3) {
            for (x, y) in [(-20, -20), (20, -20), (-20, 20)] as [(CGFloat, CGFloat)] {
                box(x, y, 137, 5, 5, 9, wall)
            }
            return
        }
        for (x, y) in [(-17, -17), (17, -17), (-17, 17)] as [(CGFloat, CGFloat)] {
            col(x, y, 137, 38, 3)
        }
        rd(0, 0, 137, 14, 8, clay)
        rd(0, 0, 145, 11, 8, gold)
        rd(0, 0, 153, 8, 9, bronze)
        rd(0, 0, 162, 4, 7, flat(E.goldShine))
        col(17, 17, 137, 38, 3)
        box(0, 0, 175, 24, 24, 5, clay)
        box(0, 0, 180, 18, 18, 6, tile)
        box(0, 0, 186, 11, 11, 6, tile)
        box(0, 0, 192, 3, 3, 12, gold)
    }

    func treasure(_ n: CGFloat) {
        if (n > 1) {
            rd(4, 8, 0, 56, 2, flat(E.goldShade))
        }
        pot(-36, -28, 0, 2.2, tile)
        pot(38, -34, 0, 1.8, peach)
        pot(0, 0, 0, 3.6, tile)
        if (n < 2) {
            rd(0, 0, 118.8, 19, 0, hole)
        }
        if (n > 1) {
            rd(0, 0, 117, 20, 5, gold)
            for (x, y) in [(-12, -6), (4, -12), (12, 4), (-4, 8)] as [(CGFloat, CGFloat)] {
                rd(x, y, 122, 8, 5, bronze)
            }
            rd(2, 0, 128, 8, 5, flat(E.goldShine))
            box(-3, 3, 132, 4, 4, 7, grape)
            for (x, z, a, h) in [(-9, 34, 2, 22), (-5, 52, 5, 3), (-1, 54, 2, 18), (4, 30, 2, 14), (8, 42, 4, 3), (12, 44, 2, 20)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                box(x, 41, z, a, 0.6, h, flat(E.goldShine))
            }
            for (y, z, b, h) in [(-8, 40, 2, 24), (-3, 38, 5, 3), (4, 24, 2, 16), (10, 48, 2, 16)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                box(41, y, z, 0.6, b, h, flat(E.goldShine))
            }
        }
        pot(-40, 38, 0, 1.7, peach)
        if (n > 1) {
            for (x, y) in [(10, 52), (24, 46), (17, 60), (46, 18), (52, 28), (-8, 56)] as [(CGFloat, CGFloat)] {
                rd(x, y, 1, 6, 3, bronze)
            }
            box(36, 42, 1, 5, 5, 6, grape)
            box(-20, 52, 1, 4, 4, 6, water)
        }
    }

    func lighthouse1() {
        light(1)
    }

    func lighthouse2() {
        light(2)
    }

    func lighthouse3() {
        light(3)
    }

    func treasureJars1() {
        treasure(1)
    }

    func treasureJars2() {
        treasure(2)
    }

    func bronzeMirror() {
        rd(0, 0, 0, 34, 8, wood)
        rd(0, 0, 8, 24, 5, woodL)
        box(0, 0, 13, 6, 6, 34, gold)
        box(0, 0, 44, 30, 5, 6, gold)
        for x in [-28, 28] as [CGFloat] {
            box(x, 0, 50, 3.5, 4, 24, gold)
        }
        disc(0, 0, 50, 42, 3, gold)
        disc(0, 3.2, 56, 36, 0.6, water)
        for (x, z, h) in [(-16, 84, 22), (-9, 74, 34), (10, 68, 16)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, 4.2, z, 2.4, 0.3, h, flat(E.foam))
        }
        box(0, 0, 134, 7, 5, 9, gold)
    }

    func giftChest() {
        box(0, -32, 30, 52, 4, 44, wood)
        box(0, -28, 34, 46, 0.6, 36, dark)
        box(0, 0, 0, 54, 34, 34, wood)
        for x in [-40, 0, 40] as [CGFloat] {
            box(x, 34, 0, 4, 1, 34, gold)
        }
        for y in [-20, 20] as [CGFloat] {
            box(54, y, 0, 1, 4, 34, gold)
        }
        box(0, 35, 20, 7, 1.5, 11, bronze)
        box(0, 0, 34, 56, 36, 5, woodL)
        box(0, 0, 39, 48, 28, 1, dark)
        for (x, y, z) in [(-32, -14, 40), (-8, -16, 40), (18, -12, 40), (36, 8, 40), (-24, 10, 40), (4, 10, 40), (-10, -4, 45), (16, 2, 45)] as [(CGFloat, CGFloat, CGFloat)] {
            rd(x, y, z, 12, 6, bronze)
        }
        box(34, -14, 40, 10, 9, 18, linen)
        box(34, -14, 58, 5, 5, 4, clay)
        box(-38, 14, 40, 7, 7, 8, grape)
        box(-46, 50, 0, 11, 10, 18, linen)
        box(-46, 50, 18, 5, 5, 4, clay)
        box(-46, 50, 22, 7, 7, 5, linen)
    }

    func harbourCrane() {
        box(-14, 0, 0, 50, 34, 8, rock)
        for y in [-22, 22] as [CGFloat] {
            box(-50, y, 8, 4, 4, 64, wood)
        }
        disc(-26, -14, 12, 30, 3, dark)
        disc(-26, -10.6, 17, 25, 0.6, wood)
        disc(-26, 14, 12, 30, 3, wood)
        disc(-26, 17.6, 18, 24, 0.6, (E.woodDeep, E.woodDeep, E.wood))
        box(-26, 18.8, 12, 3, 0.6, 60, woodL)
        box(-26, 18.8, 39, 30, 0.6, 6, woodL)
        box(14, 0, 8, 8, 8, 104, wood)
        box(14, 0, 8, 12, 12, 10, dark)
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box((-6 + (i * 9)), 0, (96 + (i * 8)), 7, 5, 9, (i.truncatingRemainder(dividingBy: 2) != 0 ? wood : woodL))
        }
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box((14 + (i * 7)), 0, (82 + (i * 10)), 4, 3.5, 11, dark)
        }
        box(68, 0, 26, 17, 15, 24, wood)
        for x in [60, 76] as [CGFloat] {
            box(x, 15.6, 26, 2, 0.6, 24, dark)
        }
        box(68, 0, 50, 18, 16, 4, gold)
        box(68, 0, 54, 5, 5, 7, gold)
        box(68, 0, 61, 1.3, 1.3, 99, linen)
    }

    func amphoraRack() {
        box(0, 0, 0, 60, 30, 6, wood)
        for y in [-14, 14] as [CGFloat] {
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                amphora((-46 + (i * 23)), y, 6, ((y < 0) ? 84 : 72), (i.truncatingRemainder(dividingBy: 2) != 0 ? peach : tile))
            }
            box(0, (y + 8), 34, 60, 2, 5, woodL)
        }
        for x in [-58, 58] as [CGFloat] {
            box(x, 22, 0, 3, 3, 44, wood)
        }
    }

    func wallBasket() {
        bricks(0, -14, 0, 64, 18, 140, 8, 7)
        box(0, -14, 140, 67, 21, 6, rock)
        for x in [-54, -18, 18, 54] as [CGFloat] {
            box(x, -14, 146, 11, 18, 16, wall)
        }
        win(4, 4.4, 96, 15, 30, rock)
        win(4, 5.2, 98, 11, 25)
        box(4, 9, 98, 16, 5, 4, wood)
        box(-4, 13, 60, 1.2, 1.2, 40, linen)
        box(12, 13, 60, 1.2, 1.2, 40, linen)
        rd(4, 18, 36, 20, 8, wood)
        rd(4, 18, 44, 22, 9, gold)
        rd(4, 18, 53, 23, 7, wood)
        rd(4, 18, 60.2, 18, 0, dark)
        box(4, 18, 60, 11, 9, 6, linen)
        for (x, h) in [(-52, 34), (-44, 22), (50, 26)] as [(CGFloat, CGFloat)] {
            box(x, 5, 0, 5, 2.5, h, leaf)
        }
    }

    func thornBush() {
        box(0, 0, 0, 12, 12, 18, dark)
        box(-20, -16, 12, 28, 26, 40, leaf)
        box(24, -14, 10, 28, 26, 34, leaf)
        box(-14, 26, 8, 28, 22, 32, leaf)
        box(28, 24, 6, 24, 22, 26, leaf)
        box(2, 2, 44, 28, 26, 26, leaf)
        for (x, y, z, h) in [(-40, -20, 52, 22), (-18, -30, 52, 28), (6, -14, 70, 28), (-10, 10, 70, 18), (40, -22, 44, 24), (22, 4, 66, 20), (-32, 36, 40, 18), (36, 30, 32, 20), (8, 38, 38, 16)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, z, 1.8, 1.8, h, dark)
            box((x + 4), y, (z + (h * 0.45)), 4, 1.2, 2.2, dark)
            box((x - 3.5), y, (z + (h * 0.7)), 3.5, 1.2, 2.2, dark)
        }
        for (x, z) in [(-34, 16), (-22, 30), (-4, 20), (12, 14)] as [(CGFloat, CGFloat)] {
            box(x, 48.6, z, 3, 1.6, 6, red)
        }
        for (y, z) in [(-28, 24), (-6, 34), (12, 14), (34, 20)] as [(CGFloat, CGFloat)] {
            box(52.5, y, z, 1.6, 3, 6, red)
        }
        box(-8, 10, 70, 5, 5, 5, red)
    }
}
