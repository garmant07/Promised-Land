import SwiftUI

extension BatchTenArt {

    func thatched(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ n: CGFloat, _ h: CGFloat)
    {
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            let t: CGFloat = (i / n)
            box(
                x, y, (z + (i * h)), (a * (1 - (t * 0.62))), (b * (1 - (t * 0.8))), (h + 0.4),
                (CGFloat(Int(i) % 2) != 0 ? (E.goldShade, E.woodLight, E.goldDome) : gold))
        }
        box(x, y, (z + (n * h)), (a * 0.42), (b * 0.2), 4, wood)
    }

    func dove(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        box(x, y, z, (7 * s), (4 * s), (6 * s), white)
        box((x - (8 * s)), y, (z + (3 * s)), (4 * s), (3 * s), (2 * s), linen)
        box((x + (7 * s)), y, (z + (5 * s)), (3.2 * s), (3.2 * s), (8 * s), white)
        box((x + (11.4 * s)), y, (z + (8 * s)), (1.6 * s), (1.2 * s), (1.6 * s), gold)
        box((x - (1 * s)), (y + (4.2 * s)), (z + (2.4 * s)), (5 * s), (0.5 * s), (3 * s), seven.flat(E.clothShade))
    }

    func ladyCottage() {
        box(0, 0, 0, 64, 60, 5, rock)
        box(-6, -14, 5, 42, 32, 48, linen)
        for x in [-46, -22, 14, 34] as [CGFloat] {
            box(x, 18.2, 5, 2, 0.6, 48, woodL)
        }
        for y in [-42, -14, 14] as [CGFloat] {
            box(36.2, y, 5, 0.6, 2, 48, wood)
        }
        box(-4, 19, 5, 13, 1, 38, rock)
        seven.win(-4, 20, 5, 9.6, 30, ripe)
        seven.win(-4, 20, 35, 6.6, 4, ripe)
        box(2, 20.8, 19, 1.2, 0.6, 2.4, gold)
        for x in [-34, 24] as [CGFloat] {
            seven.win(x, 18.8, 24, 6.4, 16, lit)
            box(x, 19.6, 31, 6.4, 0.4, 1.6, wood)
            box(x, 22, 17, 9, 4, 6, wood)
            for i in [-6, 0, 6] as [CGFloat] {
                box((x + i), 22, 23, 2.8, 3.4, 5, (i != 0 ? red : gold))
            }
        }
        seven.winR(36.8, -28, 24, 6.4, 16, lit)
        seven.winR(36.8, 2, 24, 6.4, 16, lit)
        box(-32, -32, 53, 8, 8, 72, rock)
        box(-32, -32, 125, 10, 10, 4, clay)
        thatched(-6, -14, 51, 54, 44, 9, 6.4)
        box(6, 16, 74, 11, 11, 18, linen)
        seven.win(6, 27, 77, 5, 11, lit)
        thatched(6, 16, 92, 16, 16, 4, 5)
        for (x, z, a) in [
            (-19, 5, 3.4), (-20, 16, 3), (-18, 27, 3.6), (-14, 38, 4), (-4, 43, 8), (7, 40, 4), (12, 29, 3.4),
            (12, 17, 3),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, 22, z, a, 2.4, 10, leaf)
        }
        for (x, z, c) in [
            (-20, 12, red), (-17, 24, clay), (-17, 37, red), (-8, 46, clay), (2, 47, red), (9, 42, clay),
            (12, 27, red),
        ] as [(CGFloat, CGFloat, Faces)] {
            box(x, 25, z, 2.8, 1.4, 5, c)
        }
        box(-4, 30, 5, 13, 7, 3, wall)
        box(48, -20, 5, 9, 24, 8, soil)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box(48, (-36 + (i * 11)), 13, 6, 4, 7, leaf)
            box(48, (-36 + (i * 11)), 20, 4.4, 3, 5, [red, gold, ripe, clay][Int(i)])
        }
        for (x, c) in [(-46, red), (-32, gold), (-20, ripe), (14, clay), (28, gold), (42, red)]
            as [(CGFloat, Faces)]
        {
            box(x, 38, 5, 5.4, 5, 8, leaf)
            box(x, 38, 13, 4, 4, 5, c)
        }
        box(-44, 52, 5, 12, 5, 9, wood)
        box(-44, 52, 14, 13, 6, 2.4, woodL)
    }

    func flowerLawn() {
        seven.rd(0, 0, 0, 82, 2, (E.leafShade, E.leafShade, E.bush))
        seven.rd(0, 0, 2.2, 70, 0.4, seven.flat(E.leaf))
        for (index, (x, y))
            in ([(-40, -54), (-34, -36), (-24, -18), (-8, -4), (8, 10), (18, 28), (26, 46), (40, 60)]
            as [(CGFloat, CGFloat)]).enumerated()
        {
            let i = CGFloat(index)
            seven.rd(x, y, 2.8, 12, 0.8, (CGFloat(Int(i) % 2) != 0 ? seven.flat(E.wallTop) : seven.flat(E.stone)))
        }

        let C = [red, gold, ripe, linen, clay] as [Faces]
        for i in stride(from: CGFloat(0), to: 34, by: 1) {
            let x: CGFloat = (CGFloat(Int((i * 37)) % 121) - 60)
            let y: CGFloat = (CGFloat(Int((i * 53)) % 117) - 58)
            if (abs((((x * 1.25) - y) + 2)) < 30) || (((x * x) + (y * y)) > 4600) {
                continue
            }
            box(x, y, 2.6, 2.6, 2.6, 2, leaf)
            box(x, y, 4.6, 3.4, 3.4, 1.6, C[Int(CGFloat(Int(i) % 5))])
        }
    }

    func roseArch() {
        for x in [-44, 44] as [CGFloat] {
            box(x, 0, 0, 9, 9, 6, rock)
            box(x, 0, 6, 4, 8, 92, white)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            let t: CGFloat = ((i / 8) * CGFloat.pi)
            box((cos((CGFloat.pi - t)) * 44), 0, (92 + (sin(t) * 34)), 10, 11, 13, leaf)
        }
        for (x, z) in [(-50, 14), (-40, 34), (-50, 54), (-42, 74), (50, 20), (40, 42), (50, 62), (42, 80)]
            as [(CGFloat, CGFloat)]
        {
            box(x, 8, z, 6, 4, 14, leaf)
        }
        for (index, (x, z))
            in ([
                (-50, 22), (-40, 44), (-48, 64), (-42, 86), (-46, 102), (-36, 118), (-20, 130), (0, 134),
                (20, 130), (36, 118), (46, 102), (42, 86), (50, 68), (40, 50), (50, 28),
            ] as [(CGFloat, CGFloat)]).enumerated()
        {
            let i = CGFloat(index)
            box(x, 12.4, z, 4, 1.6, 7, (CGFloat(Int(i) % 3) != 0 ? red : clay))
        }

        for x in [-32, -22, -12, 12, 22, 32] as [CGFloat] {
            box(x, 2, 6, 2.4, 1.6, ((abs(x) > 25) ? 40 : ((abs(x) > 15) ? 36 : 33)), white)
        }
        for x in [-22, 22] as [CGFloat] {
            for z in [14, 30] as [CGFloat] {
                box(x, 4, z, 13, 1, 3.4, linen)
            }
        }
        box(9, 5, 24, 2, 1, 3, gold)
    }

    func toyYard() {
        box(0, 0, 0, 60, 46, 1.6, ripe)
        box(0, 0, 1.6, 54, 40, 0.5, linen)
        box(0, 0, 2.2, 46, 32, 0.4, gold)
        box(-22, -14, 8, 24, 10, 4, clay)
        for x in [-38, -6] as [CGFloat] {
            seven.disc(x, -3, 2, 6.6, 2, flatTop)
        }
        for x in [-34, -10] as [CGFloat] {
            for y in [-19, -9] as [CGFloat] {
                box(x, y, 12, 2.6, 2.6, 14, woodL)
            }
        }
        box(-22, -14, 26, 17, 7, 13, woodL)
        box(-22, -14, 39, 7, 7.6, 3, ripe)
        box(-8, -14, 34, 5, 5, 20, woodL)
        box(-2, -14, 46, 9, 5, 9, woodL)
        box(-12, -14, 38, 2, 3, 18, dark)
        box(-1, -8.8, 50, 1.2, 0.4, 2.4, hole)
        box(-40, -14, 30, 2, 2, 10, dark)
        for (x, y, z, c) in [(30, -18, 2, red), (44, -16, 2, gold), (36, -17, 14, ripe), (36, -17, 26, clay)]
            as [(CGFloat, CGFloat, CGFloat, Faces)]
        {
            box(x, y, z, 6, 6, 12, c)
        }
        seven.rd(30, 22, 2, 8, 5, ripe)
        seven.rd(30, 22, 7, 11, 8, linen)
        seven.rd(30, 22, 15, 8, 5, ripe)
        box(-20, 26, 2, 8, 6, 14, red)
        box(-20, 26, 16, 5, 4, 9, peach)
        box(-20, 25, 24, 6, 5, 4, wood)
        box(4, 28, 2, 5, 5, 9, gold)
        box(12, 34, 2, 4, 4, 8, clay)
    }

    func inkTable() {
        for x in [-44, 44] as [CGFloat] {
            for y in [-22, 22] as [CGFloat] {
                box(x, y, 0, 4, 4, 36, wood)
            }
        }
        box(0, 0, 28, 46, 24, 4, wood)
        box(0, 0, 36, 54, 30, 5, woodL)
        box(-8, 2, 41, 26, 18, 1, linen)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box(-10, (-9 + (i * 6)), 42.2, (18 - ((i == 3) ? 8 : 0)), 0.9, 0.3, seven.flat(E.woodDark))
        }
        box(36, -12, 41, 8, 8, 3, rock)
        box(36, -12, 44, 6, 6, 11, dark)
        box(36, -12, 55, 4, 4, 0.3, hole)
        box(36, -12, 55, 1.2, 1.2, 26, gold)
        box(38, -12, 72, 3, 1, 14, white)
        nine.roll(-36, -20, 41, 14, clay)
        nine.roll(-34, -20, 48, 12, gold)
        box(38, 14, 41, 8, 8, 3, gold)
        box(38, 14, 44, 3.4, 3.4, 15, linen)
        flame(38, 14, 59, 0.55)
        box(4, 48, 0, 16, 9, 18, wood)
        box(4, 48, 18, 18, 11, 4, ripe)
    }

    func faceChairs() {
        box(0, 0, 0, 64, 42, 1.6, ripe)
        box(0, 0, 1.6, 58, 36, 0.5, linen)
        func seat(_ x: CGFloat, _ s: CGFloat, _ c: Faces) {
            if s > 0 {
                box((x - 13), 0, 2, 3, 15, 62, wood)
            }
            for i in [-10, 10] as [CGFloat] {
                for j in [-11, 11] as [CGFloat] {
                    box((x + i), j, 2, 2.4, 2.4, 18, wood)
                }
            }
            box(x, 0, 20, 14, 15, 5, woodL)
            box(x, 0, 25, 12, 13, 4, c)
            if s > 0 {
                box((x - 9.6), 0, 34, 0.6, 11, 20, c)
            } else {
                box((x + 13), 0, 2, 3, 15, 62, wood)
                for z in [34, 46] as [CGFloat] {
                    box((x + 16.2), 0, z, 0.5, 11, 5, woodL)
                }
            }
        }
        seat(-38, 1, red)
        seven.rd(0, 0, 2, 12, 4, wood)
        box(0, 0, 6, 4, 4, 22, wood)
        seven.rd(0, 0, 28, 18, 4, woodL)
        for x in [-7, 7] as [CGFloat] {
            seven.rd(x, 3, 32, 4, 7, bronze)
        }
        seven.pot(0, -8, 32, 0.55, tile)
        seat(38, -1, gold)
    }

    func doveCote() {
        seven.rd(0, 0, 0, 40, 6, rock)
        box(0, 0, 6, 8, 8, 56, wood)
        for (x, y) in [(16, 0), (0, 16)] as [(CGFloat, CGFloat)] {
            box(x, y, 48, (x != 0 ? 10 : 3), (y != 0 ? 10 : 3), 5, wood)
        }
        seven.rd(0, 0, 62, 34, 6, woodL)
        seven.rd(0, 0, 68, 27, 48, white)
        for z in [74, 96] as [CGFloat] {
            for x in [-10, 10] as [CGFloat] {
                seven.win(x, 27, z, 4.4, 12)
                box(x, 29, (z - 2), 5.4, 3, 2, wood)
            }
        }
        for z in [74, 96] as [CGFloat] {
            seven.winR(27, 0, z, 4.4, 12)
        }
        seven.rd(0, 0, 116, 35, 6, clay)
        seven.rd(0, 0, 122, 28, 8, tile)
        seven.rd(0, 0, 130, 20, 8, tile)
        seven.rd(0, 0, 138, 11, 8, tile)
        box(0, 0, 146, 3, 3, 8, gold)
        dove(-14, 34, 68, 0.9)
        dove(18, 26, 68, 0.9)
        dove(0, 0, 154, 1)
        dove(-14, 42, 0, 1)
    }

    func watchGate() {
        for x in [-58, 58] as [CGFloat] {
            box(x, 0, 0, 8, 8, 64, rock)
        }
        for x in [-58, 58] as [CGFloat] {
            box(x, 0, 64, 10, 10, 5, clay)
        }
        for z in [14, 42] as [CGFloat] {
            box(0, -1, z, 50, 2, 5, wood)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            let h: CGFloat = (((i == 0) || (i == 8)) ? 48 : (CGFloat(Int(i) % 2) != 0 ? 56 : 60))
            box((-46 + (i * 11.5)), 1.6, 4, 4.6, 2, h, (CGFloat(Int(i) % 2) != 0 ? woodL : wood))
        }
        box(0, 4.4, 30, 14, 1.4, 5, iron)
        box(0, 5.8, 26, 5, 1.6, 13, gold)
        box(0, 7.6, 30, 1.4, 0.4, 5, hole)
        box(58, 0, 69, 3, 3, 34, wood)
        box(50, 0, 100, 12, 3, 4, wood)
        box(42, 0, 94, 1, 1, 6, dark)
        seven.rd(42, 0, 84, 6, 9, bronze)
        box(-58, 0, 69, 6, 6, 4, clay)
        flame(-58, 0, 73, 0.8)
        for x in [-30, 26] as [CGFloat] {
            box(x, 14, 0, 9, 6, 9, leaf)
            box(x, 14, 9, 6, 4, 5, ((x < 0) ? red : gold))
        }
    }

    func flowerBarrow() {
        seven.disc(-34, -14, 0, 15, 3, flatTop)
        box(-6, 0, 16, 34, 20, 4, wood)
        box(-6, 0, 20, 38, 23, 14, woodL)
        box(-6, 23.2, 24, 34, 0.5, 3, dark)
        box(-6, 0, 34, 35, 20, 0.4, soil)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            for j in stride(from: CGFloat(0), to: 3, by: 1) {
                let x: CGFloat = (-34 + (i * 14))
                let y: CGFloat = (-13 + (j * 13))
                let h: CGFloat = (9 + (CGFloat(Int(((i * 2) + j)) % 3) * 5))
                box(x, y, 34, 5, 4.6, h, leaf)
                box(
                    x, y, (34 + h), 6, 5.4, 7,
                    [red, gold, ripe, clay, linen][Int(CGFloat(Int((i + (j * 2))) % 5))])
            }
        }
        seven.disc(-26, 25, 0, 15, 3, flatTop)
        seven.disc(-26, 28.4, 10, 4.6, 0.6, dark)
        box(26, 18, 0, 3, 3, 17, wood)
        for y in [-16, 16] as [CGFloat] {
            box(50, y, 24, 20, 2.4, 4, wood)
        }
    }
}
