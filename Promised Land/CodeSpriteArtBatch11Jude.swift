import SwiftUI

extension BatchElevenArt {

    func keepersTower() {
        seven.rd(0, 0, 0, 84, 8, rock)
        seven.rd(-4, -4, 8, 74, 9, wall)
        seven.rd(-8, -8, 17, 60, 8, rock)
        let o: CGFloat = -10
        var z: CGFloat = 25
        for (i, (r, h)) in ([(42, 44), (38, 44), (34, 42)] as [(CGFloat, CGFloat)]).enumerated() {
            seven.rd(o, o, z, r, h, (Int(i) % 2 != 0 ? wall : linen))
            for indexk in 0..<4 {
                let k = CGFloat(indexk)
                for q in [-0.28, 0.05, 0.3] as [CGFloat] {
                    if Int(k + (q > 0 ? 1 : 0)) % 2 != 0 {
                        box(o + q * r, o + r, z + 3 + k * 10, 4, 0.4, 5, stoneF)
                        box(o + r, o + q * r, z + 5 + k * 10, 0.4, 4, 5, seven.flat(E.clothShade))
                    }
                }
            }
            seven.rd(o, o, z + h - 3, r + 3, 4, clay)
            z += h
        }
        box(o, 33, 25, 10, 1.4, 34, rock)
        seven.win(o, 34.6, 25, 7, 28, wood)
        seven.win(o, 34.8, 53, 5, 4, wood)
        box(o + 4, 35.6, 37, 1, 0.5, 3, gold)
        for (r, k) in [(38, 84), (34, 126)] as [(CGFloat, CGFloat)] {
            box(o, o + r + 0.4, k, 5.6, 0.8, 16, wood)
            seven.win(o, o + r + 1.2, k + 2, 4, 12, shine)
            box(o + r + 0.4, o, k, 0.8, 5.6, 16, dark)
            seven.winR(o + r + 1.2, o, k + 2, 4, 12, lit)
        }
        seven.rd(o, o, z, 48, 5, woodL)
        for (x, y) in [(-46, -18), (-18, -46)] as [(CGFloat, CGFloat)] {
            box(o + x, o + y, z + 5, 1.6, 1.6, 14, wood)
        }
        seven.rd(o, o, z + 5, 22, 5, rock)
        seven.rd(o, o, z + 10, 17, 30, lit)
        for k in [-7, 0, 7] as [CGFloat] {
            box(o + k, o + 17, z + 12, 1, 1, 26, wood)
            box(o + 17, o + k, z + 12, 1, 1, 26, dark)
        }
        box(o, o + 17.6, z + 15, 5, 0.4, 20, pearl)
        box(o + 17.6, o, z + 15, 0.4, 5, 20, shine)
        seven.rd(o, o, z + 40, 24, 4, gold)
        seven.rd(o, o, z + 44, 20, 8, clay)
        seven.rd(o, o, z + 52, 14, 7, clay)
        seven.rd(o, o, z + 59, 7, 6, clay)
        star(o, o, z + 65, 1.3)
        for k in [-18, -6, 6, 18] as [CGFloat] {
            box(o + k, o + 46, z + 5, 1.6, 1.6, 14, wood)
            box(o + 46, o + k, z + 5, 1.6, 1.6, 14, dark)
        }
        box(o - 32, o + 34, z + 5, 1.6, 1.6, 14, wood)
        box(o + 34, o - 32, z + 5, 1.6, 1.6, 14, dark)
        box(o + 32, o + 34, z + 5, 1.6, 1.6, 14, wood)
        box(o, o + 46, z + 18, 20, 1.8, 2.6, woodL)
        box(o + 46, o, z + 18, 1.8, 20, 2.6, wood)
        box(o + 26, o + 35, z + 18, 9, 1.8, 2.6, woodL)
        box(o + 35, o + 26, z + 18, 1.8, 9, 2.6, wood)
        box(o - 26, o + 35, z + 18, 9, 1.8, 2.6, woodL)
        box(o + 35, o - 26, z + 18, 1.8, 9, 2.6, wood)
        for indexi in 0..<4 {
            let i = CGFloat(indexi)
            box(o, 57 + i * 7, 0, 13, 3.8, 23 - i * 4.6, (Int(i) % 2 != 0 ? wall : linen))
        }
        for x in [-16, 16] as [CGFloat] {
            for indexi in 0..<4 {
                let i = CGFloat(indexi)
                box(o + x, 57 + i * 7, 0, 1.6, 1.6, 38 - i * 4.6, wood)
                box(o + x, 57 + i * 7, 37 - i * 4.6, 1.8, 4, 2.6, woodL)
            }
        }
        for (x, y, c) in [
            (44, 38, red), (58, 20, gold), (-52, 46, ripe), (-40, 58, red), (30, 54, gold),
        ] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 8, 4, 4, 6, leaf)
            box(x, y, 14, 5, 5, 4, c)
        }
    }

    func wildWaves() {
        seven.rd(0, 0, 0, 84, 1.4, seven.flat(E.goldShade))
        seven.rd(0, 0, 1.6, 82, 1.4, seven.flat(E.water))
        seven.rd(4, 4, 3.2, 60, 0.3, seven.flat(E.sea))
        for (x, y, l) in [
            (-50, -20, 14), (-20, -48, 12), (-26, 4, 16), (14, -22, 14), (46, -30, 12), (-46, 40, 10),
            (-2, 34, 16), (36, 12, 14), (14, 62, 12), (58, 34, 8),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 3.5, l, 3, 2.4, seven.flat(E.waterShine))
            box(x + 3, y + 1, 5.9, l * 0.7, 1.8, 1.6, pearl)
        }
    }

    func wanderStars() {
        seven.rd(0, 0, 0, 48, 6, rock)
        seven.rd(0, 0, 6, 34, 6, night)
        box(0, 0, 12, 4, 4, 70, wood)
        box(0, 0, 60, 34, 3, 4, wood)
        box(-20, 0, 84, 16, 3, 4, wood)
        for (x, z, l, s) in [(-32, 34, 26, 1.5), (-8, 20, 40, 1.2), (20, 36, 24, 1.7), (34, 14, 46, 1)]
            as [(CGFloat, CGFloat, CGFloat, CGFloat)]
        {
            box(x, 0, z + 15 * s, 0.8, 0.8, l + 4, linen)
            star(x, 0, z, s)
        }
        star(-34, 0, 68, 1)
        star(0, 0, 86, 2.4)
        for (x, y) in [(-20, 28), (24, 20)] as [(CGFloat, CGFloat)] {
            star(x, y, 12, 0.7, ripe)
        }
    }

    func dryCloud() {
        seven.rd(0, 0, 0, 56, 5, (E.goldShade, E.goldShade, E.wallTop))
        for (x, y, a, b) in [(-10, 10, 18, 1), (6, -8, 1, 18), (20, 22, 14, 1), (-24, -14, 1, 12)]
            as [(CGFloat, CGFloat, CGFloat, CGFloat)]
        {
            box(x, y, 5.2, a, b, 0.2, seven.flat(E.woodDark))
        }
        box(-20, 24, 5, 14, 8, 5, wood)
        box(-20, 24, 10, 11, 5.6, 0.2, hole)
        cloud(0, 0, 86, 1.75, (E.cloth, E.clothShade, E.foam))
        for (x, z) in [(-32, 64), (-8, 56), (18, 62)] as [(CGFloat, CGFloat)] {
            box(x, 8, z, 1.2, 1.2, 8, seven.flat(E.clothShade))
        }
    }

    func bareTrees() {
        seven.rd(0, 0, 0, 66, 5, soil)
        func t(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
            func b(_ i: CGFloat, _ z: CGFloat, _ a: CGFloat, _ h: CGFloat, _ c: Faces? = nil) {
                let c = c ?? dark
                box(x + i * s, y, 5 + z * s, a * s, 3.6 * s, h * s, c)
            }
            box(x, y, 5, 9 * s, 9 * s, 5 * s, dark)
            for (i, z) in [(-9, 46), (-15, 54), (-21, 62), (-27, 70)] as [(CGFloat, CGFloat)] {
                b(i, z, 4, 9)
            }
            b(-31, 78, 2.4, 18)
            b(-20, 70, 2.2, 20)
            b(0, 0, 6, 64)
            b(0, 64, 4.4, 26)
            b(-3, 90, 2.6, 20)
            for (i, z) in [(7, 52), (13, 60), (19, 68)] as [(CGFloat, CGFloat)] {
                b(i, z, 4, 9)
            }
            b(23, 76, 2.6, 20)
            b(12, 68, 2.2, 16)
            b(6, 84, 2.4, 16)
        }
        t(-20, -22, 1.05)
        t(24, 22, 0.8)
        for (x, y, c) in [
            (-34, 28, clay), (-10, 40, gold), (38, -20, clay), (2, 2, gold), (52, 6, clay),
            (-50, 4, gold),
        ] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 5, 4, 3, 1.4, c)
        }
    }

    func fireRescue() {
        seven.rd(0, 0, 0, 68, 5, rock)
        seven.rd(-20, -20, 5, 34, 5, dark)
        for (x, y) in [(-30, -14), (-12, -30), (-16, -12)] as [(CGFloat, CGFloat)] {
            box(x, y, 10, 13, 4, 6, wood)
        }
        ten.flame(-28, -28, 12, 2)
        ten.flame(-6, -26, 12, 1.5)
        ten.flame(-26, -4, 12, 1.5)
        ten.flame(-14, -14, 14, 2.5)
        for x in [14, 34] as [CGFloat] {
            box(x, 34, 5, 2.4, 2.4, 86, woodL)
        }
        for indexi in 0..<7 {
            let i = CGFloat(indexi)
            box(24, 34, 14 + i * 11, 9, 1.8, 3, wood)
        }
        for (x, y) in [(-34, 40), (-14, 50)] as [(CGFloat, CGFloat)] {
            seven.rd(x, y, 5, 9, 14, wood)
            seven.rd(x, y, 12, 9.6, 3, iron)
            seven.rd(x, y, 19.2, 7, 0, water)
        }
        box(50, -10, 5, 3, 3, 60, wood)
        box(50, 8, 54, 2, 18, 3, wood)
        box(50, 18, 14, 3, 9, 40, ripe)
        box(50, 18, 20, 3.4, 9.4, 4, gold)
    }

    func gloryDoor() {
        seven.rd(0, 0, 0, 74, 5, rock)
        for indexi in 0..<6 {
            let i = CGFloat(indexi)
            box(-16, 42 - i * 9, 5, 26, 5, 6 + i * 7, (Int(i) % 2 != 0 ? linen : wall))
        }
        for x in [-44, 12] as [CGFloat] {
            for indexi in 0..<6 {
                let i = CGFloat(indexi)
                if Int(i) % 2 == 0 {
                    box(x, 42 - i * 9, 5, 2, 2, 26 + i * 7, gold)
                }
            }
        }
        box(-16, -24, 5, 32, 16, 42, wall)
        for x in [-40, 8] as [CGFloat] {
            box(x, -12, 47, 6, 6, 70, white)
            box(x, -12, 117, 8, 8, 5, gold)
        }
        box(-16, -14, 47, 18, 2, 66, shine)
        box(-16, -11.8, 47, 11, 0.6, 56, pearl)
        box(-16, -12, 117, 34, 8, 7, gold)
        box(-16, -12, 124, 26, 6, 6, white)
        star(-16, -12, 132, 2.4)
        for (x, z) in [(-52, 112), (24, 104)] as [(CGFloat, CGFloat)] {
            star(x, -12, z, 1)
        }
        for (x, y, c) in [(36, 20, red), (44, 2, gold), (30, 38, ripe), (-54, 34, gold)]
            as [(CGFloat, CGFloat, Faces)]
        {
            ten.plant(x, y, 5, c)
        }
    }

    func faithShields() {
        box(0, 0, 0, 58, 20, 6, wood)
        for x in [-52, 52] as [CGFloat] {
            box(x, -6, 6, 4, 4, 76, wood)
        }
        for z in [28, 70] as [CGFloat] {
            box(0, -6, z, 54, 3, 5, woodL)
        }
        for (x, c, d) in [(-30, ripe, gold), (4, clay, linen), (36, gold, red)]
            as [(CGFloat, Faces, Faces)]
        {
            _ = ([(6, 8), (11, 8), (14, 24), (11, 8), (6, 6)] as [(CGFloat, CGFloat)]).reduce(CGFloat(18)) { z, pair in
                let (w, h) = pair
                box(x, 2, z, w, 3, h, c)
                return z + h
            }
            box(x, 5.6, 24, 2, 0.6, 38, d)
            box(x, 5.6, 42, 9, 0.6, 4, d)
            box(x, 6.4, 40, 3, 1, 8, shine)
        }
        box(-20, 32, 0, 22, 7, 3, clay)
        nine.roll(-20, 32, 3, 16, ripe)
    }

    func watchBell() {
        seven.rd(0, 0, 0, 50, 6, rock)
        for x in [-32, 32] as [CGFloat] {
            box(x, 0, 6, 4.6, 4.6, 92, wood)
        }
        ten.roofC(0, 0, 98, 44, 20, 20, clay, E.goldDome)
        box(0, 0, 88, 30, 3, 5, woodL)
        box(0, 0, 82, 2, 2, 8, iron)
        _ = ([(8, 6), (11, 8), (13, 12), (17, 5)] as [(CGFloat, CGFloat)]).reduce(CGFloat(82)) {
            z, pair in
            let (r, h) = pair
            seven.rd(0, 0, z - h, r, h, bronze)
            return z - h
        }
        box(0, 0, 44, 3, 3, 8, iron)
        box(0, 0, 26, 0.8, 0.8, 20, linen)
        box(-18, 30, 6, 16, 7, 8, wood)
        box(-18, 30, 14, 18, 8, 3, ripe)
    }
}
