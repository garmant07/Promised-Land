import SwiftUI

extension BatchNineArt {

    func cube(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat, _ w: Faces, _ d: Faces = (E.water, E.sea, E.waterShine)) {
        box(x, y, z, a, b, h, white)
        seven.win((x - (a * 0.35)), (y + b), z, 4.4, min(20, (h * 0.62)), (E.dome, E.domeShade, E.dome))
        seven.win((x + (a * 0.45)), (y + b), (z + (h * 0.5)), 3, 8, w)
        seven.winR((x + a), y, (z + (h * 0.45)), 3.4, 9, w)
        box(x, y, (z + h), (a + 1.6), (b + 1.6), 4, white)
        box(x, y, ((z + h) + 4), (a - 1.6), (b - 1.6), 0.6, rock)
    }

    func crete(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        for (c, a, z) in [(0, 62, 0), (-14, 46, 14), (-28, 31, 28)] as [(CGFloat, CGFloat, CGFloat)] {
            box(c, c, z, a, a, 14, rock)
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                let s: CGFloat = (a / 4.6)
                box((((c - a) + (s * 0.8)) + (((i * 2.3) * s) * 0.92)), ((c + a) + 0.1), ((z + 3) + (CGFloat(Int(i) % 2) * 5)), (s * 0.6), 0.5, 4, stoneF)
                box(((c + a) + 0.1), (((c - a) + (s * 0.8)) + (((i * 2.3) * s) * 0.92)), ((z + 3) + (CGFloat(Int((i + 1)) % 2) * 5)), 0.5, (s * 0.6), 4, seven.flat(E.goldShade))
            }
        }
        let L = [(-36, -36, 42, 18, 17, ((n > 1) ? 46 : 32), 1), (18, -42, 28, 12, 13, 30, 2), (-42, 18, 28, 13, 12, 28, 1), (18, -10, 28, 12, 13, 34, 3), (-10, 18, 28, 13, 12, 34, 2), (48, -44, 14, 11, 13, 26, 3), (-44, 48, 14, 13, 11, 24, 3), (48, -10, 14, 11, 14, 30, 2), (-10, 48, 14, 13, 11, 28, 3), (47, 42, 14, 12, 12, 24, 1)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]
        for (x, y, z, a, b, h, k) in eight.byDepth(L.filter { $0.6 <= n }, coordinates: { ($0.0, $0.1) }) {
            cube(x, y, z, a, b, h, w)
            if ((z > 40) && (n > 2)) {
                cube((x - 4), (y - 4), ((z + h) + 4), 11, 10, 22, lit)
                box((x + 13), (y + 8), ((z + h) + 4), 3.6, 3.6, 6, clay)
                box((x + 13), (y + 8), ((z + h) + 10), 4.6, 4.6, 6, leaf)
            }
            if ((n > 2) && (k == 2)) {
                box(x, ((y + b) + 4), (z + (h * 0.68)), a, 5, 2.4, grape)
                box(x, ((y + b) + 9.2), (z + (h * 0.55)), a, 0.6, 4, linen)
            }
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box(24, (62 - (i * 4.2)), 0, 6.5, 2.2, (14 + (i * 2.1)), white)
        }
        for (x, y, z, c) in eight.byDepth([(36, 14, 14, ripe), (10, 40, 14, gold), (4, 6, 28, ripe), (56, 20, 14, clay)] as [(CGFloat, CGFloat, CGFloat, Faces)], coordinates: { ($0.0, $0.1) }) {
            if ((n > 1) || (x > 30)) {
                box(x, y, z, 4, 4, 6, clay)
                box(x, y, (z + 6), 5, 5, 6, leaf)
                box(x, y, (z + 12), 3.4, 3.4, 4, c)
            }
        }
    }

    func creteVillage1() {
        crete(1)
    }

    func creteVillage2() {
        crete(2)
    }

    func creteVillage3() {
        crete(3)
    }

    func creteBay() {
        let L = [34, 54, 64, 70, 72, 70, 60, 46] as [CGFloat]
        let o = [-10, -6, -2, 2, 4, 4, 0, -6] as [CGFloat]
        for (index, w) in (L).enumerated() {
            let i = CGFloat(index)
            box(o[Int(i)], ((i * 16) - 56), 0, w, 8.2, 2, (E.goldShade, E.goldShade, E.goldShine))
        }
        for (index, w) in (L).enumerated() {
            let i = CGFloat(index)
            if (i != 0 && (i < 7)) {
                box(o[Int(i)], ((i * 16) - 56), 2, (w - 9), 8.2, 0.3, seven.flat(E.foam))
            }
        }
        for (index, w) in (L).enumerated() {
            let i = CGFloat(index)
            if (i != 0 && (i < 7)) {
                box(o[Int(i)], ((i * 16) - 56), 2.3, (w - 13), (8.2 - (((i == 1) || (i == 6)) ? 2 : 0)), 0.3, seven.flat(E.water))
            }
        }
        for (x, y, l) in [(-30, -32, 12), (14, -26, 14), (-44, -8, 10), (6, -4, 16), (44, -10, 10), (-24, 14, 14), (36, 18, 13), (-6, 34, 12)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 2.6, (l * 0.6), 1.2, 0.3, seven.flat(E.waterShine))
            box((x + (l * 0.6)), (y + 3.6), 2.6, (l * 0.4), 1.2, 0.3, seven.flat(E.waterShine))
        }
        for (x, y, a, h) in [(-62, -20, 7, 8), (-60, -6, 5, 5), (58, 34, 8, 9), (46, 48, 5, 5), (-46, 46, 6, 6)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, 2, a, (a * 0.8), h, rock)
        }
    }

    func stonePier() {
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box(0, (-66 + (i * 20)), 0, 22, 10.2, 18, (CGFloat(Int(i) % 2) != 0 ? rock : wall))
            for z in [4, 11] as [CGFloat] {
                box(22.1, ((-66 + (i * 20)) + ((z > 5) ? 4 : -3)), z, 0.5, 4, 4, stoneF)
            }
        }
        box(0, -6, 18, 24, 71, 3, rock)
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((CGFloat(Int(i) % 2) != 0 ? -9 : 9), (-66 + (i * 17)), 21, 8, 6, 0.4, wall)
        }
        for y in [-60, -16, 28] as [CGFloat] {
            box(19, y, 21, 4, 4, 13, wood)
        }
        box(-12, -52, 21, 9, 9, 14, wood)
        box(-12, -52, 35, 10, 10, 3, gold)
        seven.amphora(-14, -28, 21, 30, tile)
        seven.amphora(-4, -22, 21, 26, peach)
        sack(-10, 2, 21)
        box(0, 52, 21, 8, 8, 6, rock)
        box(0, 52, 27, 3, 3, 36, wood)
        box(0, 52, 63, 8, 8, 4, clay)
        box(0, 52, 67, 6, 6, 13, lit)
        box(0, 52, 80, 8, 8, 4, clay)
    }

    func elderChairs() {
        box(0, 0, 0, 66, 40, 6, rock)
        box(0, -4, 6, 62, 32, 5, wall)
        for (x, c, h) in [(-40, clay, 44), (0, ripe, 56), (40, gold, 44)] as [(CGFloat, Faces, CGFloat)] {
            box(x, -24, 11, 15, 3, (h + 14), wood)
            box(x, -21, (h - 6), 10, 0.6, 18, woodL)
            box(x, -24, (h + 25), 17, 4, 4, woodL)
            box(x, -6, 11, 15, 16, 16, wood)
            box(x, -6, 27, 13, 14, 5, c)
            for i in [-14, 14] as [CGFloat] {
                box((x + i), -6, 27, 2.4, 15, 12, wood)
                box((x + i), -5, 39, 3, 17, 3, woodL)
            }
        }
        box(0, 26, 11, 13, 6, 1.4, clay)
        box(-20, 26, 11, 3, 3, 3, rock)
        box(20, 26, 11, 3, 3, 3, rock)
        for x in [-20, 20] as [CGFloat] {
            box(x, 26, 14, 1.8, 1.8, 66, wood)
            box((x + 3), 26, 80, 5, 1.8, 4, wood)
            box((x + 7), 26, 74, 1.8, 1.8, 8, wood)
        }
    }

    func olivePress() {
        seven.rd(0, 0, 0, 60, 5, rock)
        seven.rd(-4, -6, 5, 42, 14, wall)
        seven.rd(-4, -6, 19, 46, 6, rock)
        seven.rd(-4, -6, 25.2, 38, 0, seven.flat(E.leafShade))
        for (x, y) in [(-28, -10), (-16, 14), (8, 18), (20, -4), (14, -24)] as [(CGFloat, CGFloat)] {
            box(x, y, 25.4, 4, 4, 3.4, hole)
        }
        box(-4, -6, 25, 5, 5, 50, wood)
        seven.disc(-4, 8, 25, 22, 7, flatTop)
        seven.disc(-4, 15.4, 41, 6, 0.6, dark)
        box(2, 2, 68, 58, 3.4, 6, wood)
        box(-4, 12, 46, 2.6, 8, 3, wood)
        box(58, 2, 56, 3, 3, 14, wood)
        box(36, 24, 8, 4, 10, 4, wood)
        seven.rd(34, 42, 5, 12, 13, tile)
        seven.rd(34, 42, 18.2, 9, 0, gold)
        basket(-38, 40, 0.62, E.leafShade)
        for (x, y) in [(-44, 36), (-34, 37), (-38, 46)] as [(CGFloat, CGFloat)] {
            box(x, y, 14, 3.6, 3.6, 4, hole)
        }
    }

    func creteJars() {
        jarTall(-32, -20, 1.45, tile, gold)
        jarTall(30, -26, 1.2, peach, ripe)
        jarTall(14, 30, 1.05, tile, linen)
        seven.rd(-30, 40, 0, 13, 8, peach)
        seven.rd(-30, 40, 8.2, 10, 0, hole)
    }

    func goat() {
        let c = (E.woodLight, E.wood, E.goldDome)
        for x in [-30, 18] as [CGFloat] {
            for y in [-11, 11] as [CGFloat] {
                box(x, y, 0, 4.6, 4.6, 7, dark)
                box(x, y, 7, 4.4, 4.4, 34, c)
            }
        }
        box(-6, 0, 38, 36, 16, 30, c)
        box(-8, 0, 68, 24, 12, 4, linen)
        box(-10, 16.3, 38, 18, 0.5, 14, seven.flat(E.foam))
        box(-43, 0, 58, 3, 4, 14, dark)
        box(32, 0, 56, 9, 10, 34, c)
        box(38, -9, 102, 3.4, 3.4, 12, iron)
        box(34, -9, 112, 3.4, 3.4, 12, iron)
        box(28, -9, 120, 5, 3, 6, iron)
        box(42, 0, 80, 13, 10, 22, c)
        box(58, 0, 80, 6, 7, 13, linen)
        box(56, 0, 66, 3, 4, 14, linen)
        box(48, 10.3, 92, 2.2, 0.5, 4.6, hole)
        box(64.2, 0, 87, 0.5, 3, 4, dark)
        box(32, 14, 92, 4, 6, 5, c)
        box(38, 9, 102, 3.4, 3.4, 12, iron)
        box(34, 9, 112, 3.4, 3.4, 12, iron)
        box(28, 9, 120, 5, 3, 6, iron)
    }

    func washPool() {
        box(0, 0, 0, 64, 58, 6, rock)
        box(0, -44, 6, 54, 8, 66, wall)
        box(0, -44, 72, 58, 11, 6, clay)
        box(0, -44, 78, 50, 7, 3, rock)
        for x in [-36, 36] as [CGFloat] {
            seven.win(x, -36, 24, 9, 30, (E.stone, E.stoneShade, E.stone))
        }
        box(0, -35, 20, 16, 2, 38, rock)
        seven.rd(0, -33, 48, 8, 6, gold)
        box(0, 4, 6, 52, 36, 16, wall)
        box(0, 4, 22, 55, 39, 4, rock)
        box(0, 4, 26, 45, 29, 0.4, water)
        for x in [-3.4, 3.4] as [CGFloat] {
            box(x, -24, 26, 2.4, 1.8, 26, seven.flat(E.waterShine))
        }
        box(0, -22, 26.4, 13, 5, 0.5, seven.flat(E.foam))
        for (x, y, l) in [(-28, 4, 8), (24, -6, 9), (-6, 18, 10), (30, 20, 7)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 26.4, l, 1.2, 0.3, seven.flat(E.waterShine))
        }
        box(-30, 48, 6, 18, 6, 8, rock)
        box(30, 48, 6, 14, 7, 6, wood)
        for (z, c) in [(12, linen), (17, ripe), (22, linen)] as [(CGFloat, Faces)] {
            box(30, 48, z, 12, 6.4, 5, c)
        }
        seven.pot(-52, 42, 6, 0.7, tile)
    }
}
