import SwiftUI

extension BatchNineArt {

    func welcomeHouse() {
        box(0, 0, 0, 65, 62, 6, rock)
        seven.roman(-8, -28, 6, 40, 26, 60, 20, lit, 0)
        box(-8, -2, 6, 17, 1.4, 46, rock)
        seven.win(-8, -0.6, 6, 13, 42, lit)
        seven.win(-8, 0.4, 6, 8, 34, seven.flat(E.goldShine))
        box(-22, 12, 6, 1.8, 13, 40, wood)
        for z in [14, 34] as [CGFloat] {
            box(-20, 12, z, 0.5, 13, 3, dark)
        }
        box(-20, 21, 26, 1.2, 1.6, 4, gold)
        box(-8, 18, 6, 14, 20, 0.5, seven.flat(E.goldShine))
        for x in [-38, 20] as [CGFloat] {
            seven.win(x, -2, 34, 6, 18, lit)
        }
        box(-8, -28, 66, 30, 20, 42, wall)
        for x in [-28, -8, 12] as [CGFloat] {
            seven.win(x, -8, 82, 5.4, 18, lit)
        }
        seven.winR(22, -28, 82, 5.4, 18, lit)
        seven.tiled(-8, -28, 108, 35, 25, 22)
        box(-8, 0, 60, 20, 8, 4, wood)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box((-24 + (i * 8)), 6.6, 64, 1.2, 1.2, 11, wood)
        }
        box(-8, 6.6, 75, 20, 1.6, 3, woodL)
        for x in [-22, 6] as [CGFloat] {
            box(x, 3, 64, 5, 3, 8, leaf)
            box(x, 3, 72, 3.4, 2.6, 4, ripe)
        }
        seven.garland(-8, 2.4, 54, 24, 9)
        seven.roman(47, -34, 6, 14, 20, 58, 14, lit)
        for x in [-60, -30] as [CGFloat] {
            box(x, 14, 6, 2.6, 2.6, 46, wood)
        }
        box(-46, 30, 6, 12, 10, 9, wood)
        box(-46, 30, 15, 13, 11, 4, grape)
        for x in [-60, -30] as [CGFloat] {
            box(x, 46, 6, 2.6, 2.6, 46, wood)
        }
        for y in [14, 46] as [CGFloat] {
            box(-45, y, 52, 20, 2.4, 3, wood)
        }
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box((-61 + (i * 8)), 30, 55, 2, 20, 3, woodL)
        }
        for (x, y, a) in [(-54, 22, 11), (-38, 36, 12), (-52, 42, 9)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 58, a, 9, 7, leaf)
        }
        for x in [-58, -46, -34] as [CGFloat] {
            box(x, 50, 42, 3.4, 2, 10, ripe)
        }
        for i in stride(from: CGFloat(0), to: 2, by: 1) {
            box(-6, (58 + (i * 4)), 0, 20, 3, (6 - (i * 3)), wall)
        }
        box(28, 10, 6, 6, 6, 9, clay)
        box(28, 10, 15, 7.4, 7.4, 11, leaf)
        box(28, 10, 26, 4.6, 4.6, 5, red)
        box(30, 50, 6, 6, 6, 9, clay)
        box(30, 50, 15, 7.4, 7.4, 11, leaf)
        box(30, 50, 26, 4.6, 4.6, 5, gold)
        box(54, 18, 6, 7, 20, 10, wood)
        box(54, 18, 16, 8, 21, 3, clay)
    }

    func welcomePath() {
        for (index, (x, y, r)) in ([(-4, -74, 13), (5, -52, 12), (-5, -30, 14), (4, -7, 13), (-4, 16, 14), (5, 39, 13), (-3, 62, 14)] as [(CGFloat, CGFloat, CGFloat)]).enumerated() {
            let i = CGFloat(index)
            seven.rd(x, y, 0, r, 2.4, (CGFloat(Int(i) % 2) != 0 ? rock : wall))
        }
        for (x, y, c) in [(-22, -62, gold), (22, -40, clay), (-24, -14, ripe), (22, 8, gold), (-23, 34, clay), (23, 54, ripe)] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 0, 5, 4, 4, leaf)
            box(x, y, 4, 3, 3, 3, c)
        }
    }

    func guestBed() {
        for (x, y) in [(-54, -34), (54, -34), (-54, 34)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 4, 4, 98, wood)
        }
        box(0, 0, 8, 54, 34, 12, wood)
        box(-55, 0, 20, 3, 34, 26, wood)
        box(0, 0, 20, 50, 31, 9, linen)
        box(-34, 0, 29, 13, 24, 9, linen)
        box(-30, 0, 38, 10, 20, 4, white)
        box(16, 0, 29, 34, 32, 6, grape)
        box(-15, 0, 29, 5, 32.4, 7.4, linen)
        box(16, 32.4, 14, 34, 0.8, 18, grape)
        for x in [0, 16, 32] as [CGFloat] {
            box(x, 33.4, 14, 2, 0.4, 18, seven.flat(E.foam))
        }
        for x in [0, 16, 32] as [CGFloat] {
            box(x, 0, 35, 2, 32, 0.4, seven.flat(E.foam))
        }
        box(54, 34, 0, 4, 4, 98, wood)
        for (x, y, a, b) in [(0, -34, 56, 3), (-54, 0, 3, 36), (54, 0, 3, 36), (0, 34, 56, 3)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, 94, a, b, 4, wood)
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-48 + (i * 16)), 0, 98, 8, 38, 3, (CGFloat(Int(i) % 2) != 0 ? linen : grape))
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-48 + (i * 16)), 38.4, 90, 8, 0.8, 9, (CGFloat(Int(i) % 2) != 0 ? linen : grape))
        }
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box(56.8, (-30 + (i * 15)), 90, 0.8, 7.5, 9, (CGFloat(Int(i) % 2) != 0 ? grape : linen))
        }
    }

    func footWash() {
        seven.rd(-2, 2, 0, 52, 3, rock)
        box(-24, -26, 3, 20, 14, 20, wood)
        box(-24, -26, 23, 22, 16, 4, woodL)
        box(-24, -26, 27, 18, 13, 4, ripe)
        seven.pot(28, -30, 3, 1.35, tile)
        seven.rd(4, 18, 3, 23, 8, peach)
        seven.rd(4, 18, 11, 28, 8, tile)
        seven.rd(4, 18, 19.2, 23, 0, water)
        for (x, y) in [(-4, 12), (10, 22)] as [(CGFloat, CGFloat)] {
            box(x, y, 19.4, 6, 1.2, 0.3, seven.flat(E.foam))
        }
        box(44, 8, 3, 8, 8, 16, wood)
        box(44, 8, 19, 10, 12, 5, linen)
        box(44, 20.4, 8, 8, 0.8, 14, linen)
        box(44, 21.4, 11, 8, 0.3, 3, ripe)
        for x in [-40, -29] as [CGFloat] {
            box(x, 26, 3, 4.4, 10, 3, dark)
            box(x, 29, 6, 4.4, 2, 4, clay)
        }
    }

    func welcomeTable() {
        box(0, 0, 0, 64, 50, 1.6, red)
        box(0, 0, 1.6, 58, 44, 0.5, linen)
        for x in [-22, 22] as [CGFloat] {
            box(x, -34, 2, 15, 8, 8, wood)
            box(x, -34, 10, 16, 9, 5, ripe)
        }
        for x in [-38, 38] as [CGFloat] {
            for y in [-14, 14] as [CGFloat] {
                box(x, y, 2, 4, 4, 24, wood)
            }
        }
        box(0, 0, 26, 46, 20, 5, woodL)
        box(0, 0, 31, 22, 20.6, 1, linen)
        box(0, 20.8, 18, 22, 0.6, 13, linen)
        seven.rd(0, 0, 32, 13, 3, gold)
        box(-3, -2, 35, 7, 5, 7, woodL)
        box(5, 3, 35, 6, 5, 6, (E.goldShade, E.woodLight, E.goldDome))
        for x in [-32, 30] as [CGFloat] {
            seven.rd(x, -6, 31, 8, 3, peach)
            box((x - 2), -6, 34, 3, 3, 3, ripe)
            box((x + 3), -5, 34, 3, 3, 3, gold)
            seven.rd(x, 10, 31, 4.4, 9, bronze)
        }
        seven.pot(18, -10, 32, 0.5, tile)
        for x in [-22, 22] as [CGFloat] {
            box(x, 34, 2, 15, 8, 8, wood)
            box(x, 34, 10, 16, 9, 5, ((x < 0) ? clay : gold))
        }
    }

    func sealedLetter() {
        seven.rd(0, 0, 0, 42, 6, rock)
        seven.rd(0, 0, 6, 28, 5, wall)
        seven.rd(0, 0, 11, 15, 42, wall)
        for x in [-8, 0, 8] as [CGFloat] {
            box(x, 15.2, 14, 1.4, 0.4, 36, stoneF)
        }
        seven.rd(0, 0, 53, 24, 5, rock)
        box(0, 0, 58, 46, 30, 6, woodL)
        box(0, 0, 64, 40, 24, 2, grape)
        box(0, 0, 66, 32, 18, 3, linen)
        box(0, -6, 69, 32, 0.8, 0.5, seven.flat(E.clothShade))
        box(0, 6, 69, 32, 0.8, 0.5, seven.flat(E.clothShade))
        for x in [-16, 16] as [CGFloat] {
            box(x, 0, 69, 1.4, 18, 0.7, seven.flat(E.wood))
        }
        seven.rd(0, 1, 69, 7.5, 2.4, clay)
        seven.rd(0, 1, 71.4, 4, 1.2, red)
    }

    func brotherBench() {
        for x in [-46, 46] as [CGFloat] {
            box(x, 0, 0, 6, 16, 20, rock)
        }
        box(0, 0, 20, 60, 20, 6, woodL)
        box(0, -18, 26, 60, 3, 34, wood)
        for z in [34, 46] as [CGFloat] {
            box(0, -14.8, z, 54, 0.5, 5, woodL)
        }
        for (x, c) in [(-30, clay), (30, ripe)] as [(CGFloat, Faces)] {
            box(x, 1, 26, 20, 16, 6, c)
            box(x, -12, 32, 15, 4, 20, c)
            box(x, -7.6, 38, 15, 0.5, 5, linen)
        }
        box(0, 3, 26, 8, 11, 7, wood)
        for y in [-2, 8] as [CGFloat] {
            seven.rd(0, y, 33, 4, 8, bronze)
        }
        for x in [-52, 52] as [CGFloat] {
            box(x, 28, 0, 7, 7, 11, clay)
            box(x, 28, 11, 9, 9, 12, leaf)
            box(x, 28, 23, 5.4, 5.4, 6, ((x < 0) ? gold : red))
        }
    }
}
