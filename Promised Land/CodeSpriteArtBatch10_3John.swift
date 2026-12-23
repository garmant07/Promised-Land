import SwiftUI

extension BatchTenArt {

    func guestHouse() {
        let w = lit
        let p = (red.0, red.1, red.2)
        box(0, 0, 0, 65, 62, 5, rock)
        box(-20, -34, 5, 42, 22, 112, p)
        for z in [74, 94] as [CGFloat] {
            for x in [-48, -28, -8, 10] as [CGFloat] {
                box(x, -12, (z - 2), 6.4, 0.8, 16, wood)
                seven.win(x, -11, z, 4.6, 12, seven.flat(E.goldShine))
            }
        }
        for z in [74, 94] as [CGFloat] {
            for y in [-44, -26] as [CGFloat] {
                box(22, y, (z - 2), 0.8, 6.4, 16, dark)
                seven.winR(23, y, z, 4.6, 12, w)
            }
        }
        box(-20, -34, 117, 45, 25, 5, wood)
        box(-20, -34, 122, 42, 22, 2, rock)
        for (x, y) in [(-58, -52), (18, -52), (-58, -16)] as [(CGFloat, CGFloat)] {
            box(x, y, 124, 2, 2, 28, wood)
        }
        for (x, c) in [(-42, clay), (-12, ripe)] as [(CGFloat, Faces)] {
            box(x, -34, 124, 11, 8, 6, wood)
            box(x, -34, 130, 11, 8, 3, c)
        }
        box(18, -16, 124, 2, 2, 28, wood)
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((-56 + (i * 10.3)), -34, 152, 5.2, 22, 3, (CGFloat(Int(i) % 2) != 0 ? linen : clay))
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((-56 + (i * 10.3)), -11.6, 144, 5.2, 0.8, 8, (CGFloat(Int(i) % 2) != 0 ? linen : clay))
        }
        box(-20, 2, 5, 42, 16, 54, p)
        seven.win(-46, 18, 5, 7, 32, hole)
        box(-14, 18, 5, 16, 1, 40, rock)
        seven.win(-14, 19, 5, 12.6, 35, lit)
        seven.win(-14, 19.8, 5, 7, 27, seven.flat(E.goldShine))
        seven.win(12, 18, 22, 5.4, 16, w)
        seven.winR(22, 2, 24, 6, 16, w)
        for x in [-58, -34, 8] as [CGFloat] {
            box(x, 36, 5, 2.8, 2.8, 54, wood)
        }
        box(-24, 20, 59, 40, 20, 5, woodL)
        for i in stride(from: CGFloat(0), to: 10, by: 1) {
            box((-60 + (i * 8)), 38, 64, 1.3, 1.3, 13, wood)
        }
        box(-24, 38, 77, 38, 1.8, 3, wood)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box(14.6, (8 + (i * 9)), 64, 1.3, 1.3, 13, wood)
        }
        box(14.6, 20, 77, 1.8, 19, 3, wood)
        for x in [-50, -26, 0] as [CGFloat] {
            box(x, 30, 64, 6, 5, 8, clay)
            box(x, 30, 72, 7, 6, 8, leaf)
        }
        box(48, -26, 5, 14, 28, 4, soil)
        box(47, -52, 5, 15, 2.4, 50, p)
        for y in [-24, 2] as [CGFloat] {
            box(62, y, 5, 2.6, 2.6, 46, wood)
        }
        box(34, 2, 5, 2.6, 2.6, 46, wood)
        box(46, -40, 9, 10, 7, 14, gold)
        roofC(46, -24, 51, 20, 32, 16, gold, E.goldShade)
        for x in [-46, -4] as [CGFloat] {
            box(x, 38, 46, 1, 1, 10, dark)
            box(x, 38, 34, 5, 5, 12, lit)
            box(x, 38, 46, 6, 6, 3, clay)
        }
        box(26, 42, 5, 3, 3, 78, wood)
        box(38, 42, 78, 15, 2, 4, wood)
        for x in [31, 47] as [CGFloat] {
            box(x, 42, 72, 1, 1, 6, dark)
        }
        box(39, 42, 54, 12, 2, 18, woodL)
        box(39, 44.2, 58, 3, 0.5, 10, ripe)
        box(36, 44.4, 58, 8, 0.4, 3, seven.flat(E.goldShine))
        box(-14, 48, 5, 16, 9, 1.4, clay)
        box(-14, 48, 6.4, 12, 6, 0.4, linen)
        plant(-44, 50, 5, red)
        plant(52, 26, 5, gold)
        box(56, 48, 5, 7, 7, 14, wood)
        box(56, 48, 19, 8, 8, 2.4, gold)
    }

    func guestRoad() {
        box(0, 0, 0, 18, 65, 1.6, (E.goldShade, E.goldShade, E.goldShine))
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            let y: CGFloat = (-58 + (i * 14.4))
            let o: CGFloat = (CGFloat(Int(i) % 2) != 0 ? -3 : 3)
            box(
                (-9 + (o * 0.6)), y, 1.6, (8.4 - (abs(o) * 0.3)), 6, 0.7,
                seven.flat((CGFloat(Int(i) % 3) != 0 ? E.stone : E.wallTop)))
            box(
                (9 + (o * 0.6)), y, 1.6, (7 - (abs(o) * 0.3)), 6, 0.7,
                seven.flat(((CGFloat(Int(i) % 3) == 1) ? E.wallTop : E.stoneShade)))
        }
        for y in [-52, -20, 14, 46] as [CGFloat] {
            box(-22, y, 0, 3.4, 4, 4, rock)
            box(22, (y + 8), 0, 3.4, 4, 4, rock)
        }
        for (x, y, c) in [(-26, -34, red), (27, 0, gold), (-27, 30, gold), (26, 38, red)]
            as [(CGFloat, CGFloat, Faces)]
        {
            box(x, y, 0, 3, 3, 4, leaf)
            box(x, y, 4, 2.6, 2.6, 3, c)
        }
    }

    func packCamel() {
        let c = (E.goldDome, E.woodLight, E.goldShine)
        for x in [-34, 18] as [CGFloat] {
            for y in [-11, 11] as [CGFloat] {
                box(x, y, 0, 6, 6, 5, dark)
                box(x, y, 5, 4.2, 4.2, 50, c)
            }
        }
        box(-49, 0, 44, 2.4, 2.4, 24, wood)
        box(-8, 0, 52, 40, 16, 26, c)
        box(-10, 0, 78, 26, 17, 3, ripe)
        box(-10, 16.6, 56, 17, 0.8, 25, ripe)
        for z in [60, 69] as [CGFloat] {
            box(-10, 17.6, z, 17, 0.4, 3.4, gold)
        }
        box(-10, 0, 81, 19, 12, 9, c)
        box(-10, 0, 90, 13, 9, 8, c)
        box(-10, 0, 98, 7, 6, 6, c)
        box(-34, 18, 56, 9, 6, 20, woodL)
        box(-34, 24.2, 68, 9, 0.5, 3, dark)
        box(14, 18, 58, 8, 6, 17, clay)
        box(14, 24.2, 62, 8, 0.5, 3, linen)
        box(36, 0, 62, 8, 7, 14, c)
        box(43, 0, 70, 6, 6, 22, c)
        box(48, 0, 90, 6, 6, 34, c)
        box(56, 0, 120, 14, 8, 14, c)
        box(70, 0, 118, 5, 7, 10, linen)
        for y in [-6, 6] as [CGFloat] {
            box(47, y, 133, 2.4, 2.4, 6, c)
        }
        box(57, 8.4, 127, 2, 0.5, 4, hole)
        box(62, 0, 121, 2, 8.6, 3.4, red)
        box(48, 0, 98, 7, 7, 4, red)
        box(48, 7.6, 91, 3, 1, 7, gold)
    }

    func stewPot() {
        seven.rd(0, 0, 0, 50, 5, rock)
        for (x, y) in [(-26, -12), (14, -26), (-12, 20), (22, 12)] as [(CGFloat, CGFloat)] {
            box(x, y, 5, 9, 8, 7, rock)
        }
        for (x, y) in [(-10, -8), (8, 4), (-6, 10)] as [(CGFloat, CGFloat)] {
            box(x, y, 5, 11, 4, 5, dark)
        }
        flame(-4, 0, 8, 1.2)
        flame(10, -6, 8, 0.9)
        for (x, y) in [(-34, -34), (34, -20)] as [(CGFloat, CGFloat)] {
            for i in stride(from: CGFloat(0), to: 8, by: 1) {
                box((x * (1 - (i / 8.6))), (y * (1 - (i / 8.6))), (5 + (i * 14.5)), 2.4, 2.4, 15, wood)
            }
        }
        box(0, 0, 84, 1.4, 1.4, 40, iron)
        seven.rd(0, 0, 36, 17, 6, iron)
        seven.rd(0, 0, 42, 25, 20, iron)
        seven.rd(0, 0, 62, 27, 4, iron)
        seven.rd(0, 0, 66.2, 22, 0, seven.flat(E.roofLight))
        for (x, y, c) in [(-8, -4, leaf), (6, 4, gold), (4, -10, leaf)] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 66.4, 4, 4, 1.4, c)
        }
        box(12, 6, 66, 1.6, 1.6, 30, woodL)
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box(((-16 * (1 - (i / 8.6))) * 1.6), (36 * (1 - (i / 8.6))), (5 + (i * 14.5)), 2.4, 2.4, 15, wood)
        }
        box(0, 0, 119, 5, 5, 5, linen)
        for (x, y) in [(34, 30), (18, 42)] as [(CGFloat, CGFloat)] {
            seven.rd(x, y, 5, 8, 4, tile)
            seven.rd(x, y, 9.2, 6, 0, gold)
        }
    }

    func bunkBeds() {
        for (x, y) in [(-54, -28), (54, -28), (-54, 28)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 4, 4, 112, wood)
        }
        for (z, c, d) in [(14, clay, gold), (64, ripe, linen)] as [(CGFloat, Faces, Faces)] {
            box(0, 0, z, 56, 30, 6, wood)
            box(0, 0, (z + 6), 52, 27, 6, linen)
            box(-38, 0, (z + 12), 11, 20, 6, white)
            box(12, 0, (z + 12), 40, 28, 4, c)
            box(12, 28.2, (z + 2), 40, 0.6, 13, c)
            for x in [-10, 12, 34] as [CGFloat] {
                box(x, 28.9, (z + 2), 3, 0.4, 13, d)
            }
            for x in [-10, 12, 34] as [CGFloat] {
                box(x, 0, (z + 16), 3, 28, 0.3, d)
            }
            box(-27, 0, (z + 12), 3, 28.4, 4.6, linen)
        }
        box(54, 28, 0, 4, 4, 112, wood)
        box(0, -28, 100, 54, 3, 5, wood)
        for x in [26, 42] as [CGFloat] {
            box(x, 34, 0, 2, 2, 84, woodL)
        }
        for i in stride(from: CGFloat(0), to: 6, by: 1) {
            box(34, 34, (10 + (i * 13)), 7, 1.6, 2.4, woodL)
        }
        box(-26, 46, 0, 13, 8, 12, wood)
        box(-26, 46, 12, 14, 9, 3, gold)
    }

    func sendTable() {
        for x in [-48, 48] as [CGFloat] {
            for y in [-20, 20] as [CGFloat] {
                box(x, y, 0, 4, 4, 30, wood)
            }
        }
        box(0, 0, 30, 58, 28, 5, woodL)
        box(0, 0, 35, 20, 28.6, 0.8, clay)
        box(0, 28.8, 18, 20, 0.6, 17, clay)
        for (x, y, z) in [(-44, -12, 35), (-28, -12, 35), (-36, -12, 43)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, z, 7, 9, 8, (E.goldShade, E.woodLight, E.goldDome))
        }
        box(-34, 14, 35, 14, 7, 5, ripe)
        box(-34, 14, 40, 4, 4, 5, linen)
        seven.rd(2, -6, 36, 12, 16, woodL)
        seven.rd(2, -6, 52, 8, 6, wood)
        box(2, -6, 58, 3, 3, 7, dark)
        box(2, 6, 40, 1.4, 1, 14, gold)
        seven.rd(6, 16, 36, 6, 8, linen)
        box(6, 16, 44, 2.6, 2.6, 4, gold)
        box(38, -6, 35, 14, 14, 15, clay)
        box(38, -6, 35, 3, 14.6, 15.6, linen)
        box(38, -6, 50.8, 14.4, 3, 0.4, linen)
        box(38, -6, 51, 4, 4, 5, gold)
        seven.rd(38, 18, 35, 8, 4, gold)
        for (x, y, c) in [(34, 16, red), (42, 16, ripe), (38, 21, red)] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 39, 3.4, 3.4, 5, c)
        }
        box(-26, 42, 0, 16, 9, 14, ripe)
        box(-26, 42, 0, 3, 9.6, 14.6, linen)
        box(16, 44, 0, 13, 8, 11, gold)
        box(16, 44, 0, 2.6, 8.6, 11.6, wood)
    }

    func milestone() {
        seven.rd(0, 0, 0, 40, 6, rock)
        seven.rd(0, 0, 6, 28, 5, wall)
        box(0, 0, 11, 18, 13, 84, rock)
        box(0, 0, 95, 15, 11, 7, rock)
        box(0, 0, 102, 9, 8, 5, rock)
        box(0, 13.2, 74, 11, 0.5, 14, seven.flat(E.wallTop))
        for (x, z, h) in [(-5, 76, 10), (0, 76, 10), (5, 76, 10)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, 13.8, z, 1.2, 0.4, h, seven.flat(E.woodDark))
        }
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box(
                (CGFloat(Int(i) % 2) != 0 ? -2 : 0), 13.2, (60 - (i * 9)), (11 - (CGFloat(Int(i) % 2) * 2)), 0.5,
                3, seven.flat(E.goldShade))
        }
        box(-22, 18, 11, 7, 6, 8, leaf)
        box(-22, 18, 19, 4, 4, 4, red)
        box(22, 14, 11, 6, 6, 6, leaf)
        box(22, 14, 17, 4, 4, 4, gold)
        box(10, 34, 0, 8, 6, 6, rock)
    }

    func staffRack() {
        box(0, 0, 0, 56, 18, 6, wood)
        for x in [-50, 50] as [CGFloat] {
            box(x, 0, 6, 4.4, 4.4, 98, wood)
        }
        box(0, 0, 98, 58, 5, 7, woodL)
        box(0, 0, 40, 48, 4, 5, wood)
        for (x, h, c) in [(-34, 112, woodL), (-22, 124, wood), (-10, 108, gold)] as [(CGFloat, CGFloat, Faces)] {
            box(x, 6, 6, 2, 2, h, c)
            box(x, 6, (6 + h), 3.4, 3.4, 5, ((c == wood) ? gold : wood))
        }
        for x in [12, 34] as [CGFloat] {
            box(x, 6, 92, 2, 4, 4, gold)
        }
        box(12, 8, 50, 8, 3, 42, clay)
        box(12, 8, 40, 10, 3.4, 12, clay)
        box(12, 11.6, 44, 10, 0.4, 3, gold)
        box(12, 11.2, 56, 1, 0.4, 32, seven.flat(E.roofDark))
        box(34, 8, 62, 7, 3, 30, ripe)
        box(34, 8, 52, 8, 3.4, 12, ripe)
        box(34, 11.6, 55, 8, 0.4, 3, linen)
        for x in [-34, -16] as [CGFloat] {
            box((x - 3), 26, 0, 3.4, 8, 2.4, dark)
            box((x + 5), 26, 0, 3.4, 8, 2.4, dark)
            box((x - 3), 28, 2.4, 3.4, 2, 3, clay)
            box((x + 5), 28, 2.4, 3.4, 2, 3, clay)
        }
        seven.rd(24, 30, 0, 15, 3, gold)
        seven.rd(24, 30, 3, 8, 7, gold)
        seven.rd(24, 30, 3.2, 8.4, 2.4, clay)
    }

    func hitchTrough() {
        for x in [-54, 54] as [CGFloat] {
            box(x, -22, 0, 4.4, 4.4, 56, wood)
        }
        box(0, -22, 46, 60, 4, 6, woodL)
        for x in [-22, 20] as [CGFloat] {
            box(x, -22, 45, 3, 5, 8, linen)
            box(x, -17, 26, 1, 1, 20, linen)
        }
        box(-14, 6, 0, 40, 16, 22, rock)
        for x in [-42, -20, 2] as [CGFloat] {
            box(x, 22.2, 7, 6, 0.5, 6, stoneF)
        }
        box(-14, 6, 22, 42, 18, 4, wall)
        box(-14, 6, 26.2, 37, 13, 0, water)
        for x in [-30, -6] as [CGFloat] {
            box(x, 8, 26.4, 8, 1.4, 0.3, seven.flat(E.foam))
        }
        box(44, 10, 0, 15, 15, 20, gold)
        for y in [2, 18] as [CGFloat] {
            box(44, y, 0, 15.6, 1.4, 20.6, wood)
        }
        box(44, 10, 20, 11, 12, 8, (E.goldShade, E.goldShade, E.goldDome))
        seven.rd(4, 42, 0, 9, 11, wood)
        seven.rd(4, 42, 11.2, 7, 0, water)
    }
}
