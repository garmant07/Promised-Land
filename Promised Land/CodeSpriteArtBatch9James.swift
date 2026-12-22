import SwiftUI

extension BatchNineArt {

    func well(_ n: CGFloat) {
        if (n > 2) {
            box(0, 0, 0, 64, 60, 4, rock)
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                for j in stride(from: CGFloat(0), to: 5, by: 1) {
                    if (CGFloat(Int(((i * 2) + j)) % 3) == 0) {
                        box((-50 + (i * 25)), (-46 + (j * 23)), 4, 11, 10, 0.4, wall)
                    }
                }
            }
        }
        let z: CGFloat = ((n > 2) ? 4 : 0)
        seven.rd(0, -6, z, 46, 6, rock)
        if (n > 1) {
            for (x, y) in [(-34, -36), (34, -36)] as [(CGFloat, CGFloat)] {
                box(x, y, (z + 6), 4, 4, 88, wood)
            }
        } else {
            for x in [-32] as [CGFloat] {
                box(x, -6, (z + 6), 4, 4, 70, wood)
            }
        }
        seven.rd(0, -6, (z + 6), 27, 22, wall)
        for (x, q) in [(-14, 10), (4, 18), (16, 9)] as [(CGFloat, CGFloat)] {
            box(x, 14.6, (z + q), 5, 0.6, 5, stoneF)
        }
        seven.rd(0, -6, (z + 28), 31, 6, rock)
        seven.rd(0, -6, (z + 34.2), 22, 0, ((n > 1) ? water : hole))
        if (n < 2) {
            box(32, -6, (z + 6), 4, 4, 70, wood)
            box(0, -6, (z + 74), 38, 4, 6, wood)
            box(0, -6, (z + 44), 1, 1, 30, linen)
            seven.rd(0, -6, (z + 34.4), 9, 11, wood)
            seven.rd(0, -6, (z + 45.6), 6.5, 0, water)
            box(-20, 42, 0, 12, 8, 9, rock)
            box(6, 46, 0, 9, 8, 7, rock)
            return
        }
        box(0, -6, (z + 66), 34, 4, 5, woodL)
        box(0, -6, (z + 48), 1, 1, 20, linen)
        seven.rd(0, -6, (z + 38), 9, 11, wood)
        seven.rd(0, -6, (z + 49.2), 6.5, 0, water)
        box(-6, 42, z, 30, 9, 14, rock)
        box(-6, 42, (z + 14), 26, 5.6, 0.5, water)
        for (x, y) in [(-34, 24), (34, 24)] as [(CGFloat, CGFloat)] {
            box(x, y, (z + 6), 4, 4, 88, wood)
        }
        box(0, -6, (z + 92), 40, 36, 5, wood)
        seven.tiled(0, -6, (z + 97), 48, 44, 34)
        if (n > 2) {
            for (x, q, a) in [(-34, 60, 8), (-32, 74, 11), (-24, 84, 9), (-12, 87, 8), (4, 86, 9)] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, 30, (z + q), a, 4, 10, leaf)
            }
            for x in [-30, -16, 2] as [CGFloat] {
                box(x, 34.5, (z + 80), 3, 1.6, 9, ripe)
            }
            box(20, 30, (z + 76), 1, 1, 14, wood)
            box(20, 30, (z + 64), 5, 5, 12, lit)
            box(20, 30, (z + 76), 6, 6, 3, clay)
            seven.pot(46, 30, z, 0.95, tile)
            seven.pot(46, 8, z, 0.7, peach)
            box(48, -36, z, 9, 14, 14, wood)
            box(48, -36, (z + 14), 10, 15, 3, gold)
            box(-48, 40, z, 7, 7, 9, clay)
            box(-48, 40, (z + 9), 9, 9, 12, leaf)
            box(-48, 40, (z + 21), 5, 5, 5, gold)
        }
    }

    func beds(_ n: CGFloat) {
        let c = [(-34, -34), (34, -34), (-34, 34), (34, 34)] as [(CGFloat, CGFloat)]
        for (index, (x, y)) in (c).enumerated() {
            let k = CGFloat(index)
            box(x, y, 0, 24, 22, 6, wood)
            box(x, y, 6, 25, 23, 2, woodL)
            box(x, y, 8, 22, 20, 0.6, soil)
            for j in stride(from: CGFloat(0), to: 3, by: 1) {
                for i in stride(from: CGFloat(0), to: 4, by: 1) {
                    let a: CGFloat = ((x - 16.5) + (i * 11))
                    let b: CGFloat = ((y - 12) + (j * 12))
                    if (n < 2) {
                        box(a, b, 8.6, 2, 2, 5, leaf)
                        box(a, b, 13, 3.4, 3.4, 2, young)
                        continue
                    }
                    if (k == 0) {
                        box(a, b, 8.6, 1.6, 1.6, 13, leaf)
                        box(a, b, 20, 3, 3, 10, gold)
                    }
                    if (k == 1) {
                        box(a, b, 8.6, 5, 5, 9, leaf)
                        box(a, b, 17, 3.4, 3.4, 5, (CGFloat(Int(i) % 2) != 0 ? clay : red))
                    }
                    if (k == 2) {
                        seven.rd(a, b, 8.6, 5.8, 7, young)
                        seven.rd(a, b, 15.8, 3.6, 4, leaf)
                    }
                    if (k == 3) {
                        box(a, b, 8.6, 4.6, 4.6, 14, leaf)
                        box((a + 1), (b + 4.8), 11, 2.6, 0.8, 7, ripe)
                    }
                }
            }
        }
    }

    func wellHouse1() {
        well(1)
    }

    func wellHouse2() {
        well(2)
    }

    func wellHouse3() {
        well(3)
    }

    func gardenChannels() {
        box(0, 0, 0, 63, 63, 2, (E.leafShade, E.leafShade, E.stone))
        for x in [-1, 1] as [CGFloat] {
            for y in [-1, 1] as [CGFloat] {
                box((x * 34), (y * 34), 2, 24, 24, 0.6, soil)
                for i in stride(from: CGFloat(0), to: 4, by: 1) {
                    box((x * 34), (((y * 34) - 17) + (i * 11.4)), 2.6, 21, 2.4, 0.6, seven.flat(E.wood))
                }
            }
        }
        for s in [-61, 61] as [CGFloat] {
            box(0, s, 2, 61, 1.6, 2, rock)
            box(s, 0, 2, 1.6, 61, 2, rock)
        }
        box(0, 0, 2, 59, 8, 0.4, rock)
        box(0, 0, 2, 8, 59, 0.4, rock)
        box(0, 0, 2.5, 59, 4.6, 0.3, seven.flat(E.water))
        box(0, 0, 2.5, 4.6, 59, 0.3, seven.flat(E.water))
        seven.rd(0, 0, 2.4, 15, 0.4, rock)
        seven.rd(0, 0, 3, 11, 0, seven.flat(E.water))
        for (x, y) in [(-40, 0), (-22, 1), (28, -1), (46, 1)] as [(CGFloat, CGFloat)] {
            box(x, y, 2.9, 5, 1, 0.3, seven.flat(E.waterShine))
        }
        for (x, y) in [(0, -44), (1, -26), (-1, 26), (1, 44)] as [(CGFloat, CGFloat)] {
            box(x, y, 2.9, 1, 5, 0.3, seven.flat(E.waterShine))
        }
    }

    func herbBeds1() {
        beds(1)
    }

    func herbBeds2() {
        beds(2)
    }

    func careBaskets() {
        for x in [-48, 48] as [CGFloat] {
            box(x, -24, 0, 4, 10, 24, wood)
        }
        box(0, -24, 24, 58, 16, 5, woodL)
        for (x, z, c) in [(-38, 29, ripe), (-38, 36, linen), (-38, 43, clay), (-38, 50, linen)] as [(CGFloat, CGFloat, Faces)] {
            box(x, -24, z, 15, 12, 7, c)
        }
        box(4, -24, 29, 17, 12, 3, wood)
        for (x, z) in [(-6, 32), (6, 32), (16, 32), (0, 40), (11, 40)] as [(CGFloat, CGFloat)] {
            box(x, -24, z, 5.4, 8, 8, ((z > 35) ? gold : (E.goldShade, E.woodLight, E.goldDome)))
        }
        seven.pot(42, -24, 29, 0.9, tile)
        basket(-26, 26, 0.95, E.woodDark)
        for (x, y, c) in [(-36, 18, linen), (-18, 18, clay), (-34, 34, grape), (-16, 34, linen)] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 21, 8, 7, 10, c)
        }
        basket(30, 28, 0.9, E.leafShade)
        for (x, y, z, c) in [(22, 20, 20, clay), (38, 20, 20, leaf), (22, 36, 20, gold), (38, 36, 20, ripe), (30, 28, 28, clay)] as [(CGFloat, CGFloat, CGFloat, Faces)] {
            seven.rd(x, y, z, 7.4, 9, c)
        }
    }

    func shipRudder() {
        box(0, 0, 0, 58, 34, 6, wood)
        box(0, 0, 6, 52, 28, 3, woodL)
        for x in [-44, 8] as [CGFloat] {
            box(x, -12, 9, 4, 5, 66, dark)
        }
        box(-18, -12, 75, 34, 6, 6, dark)
        box(-18, -2, 12, 20, 3, 52, gold)
        box(-18, -2, 64, 14, 3, 7, gold)
        box(-18, 1.2, 14, 2, 0.5, 54, seven.flat(E.woodLight))
        for z in [22, 50] as [CGFloat] {
            box(-18, 1.6, z, 20.4, 0.6, 4, iron)
        }
        box(-18, -2, 71, 4.4, 4.4, 72, woodL)
        box(-18, -2, 80, 6, 6, 7, clay)
        box(-18, -2, 134, 6, 6, 6, clay)
        box(1, -2, 127, 22, 3, 5.4, wood)
        box(24, -2, 126, 3.6, 4, 7.6, gold)
        box(32, 14, 9, 3, 8, 7, wood)
        box(32, 14, 16, 18, 6, 4, dark)
        box(32, 14, 20, 22, 8, 6, wood)
        box(32, 14, 26, 24, 9, 2.6, gold)
        box(54, 14, 28, 3, 5, 9, gold)
        box(12, 14, 28, 4, 7, 7, wood)
        box(32, 14, 28, 1.4, 1.4, 42, wood)
        box(32, 16, 38, 15, 0.8, 26, linen)
        box(32, 17, 48, 15, 0.3, 6, grape)
        box(32, 15.4, 64, 16, 1.6, 2.4, wood)
    }

    func rainCistern() {
        box(-6, -6, 0, 58, 52, 6, rock)
        box(-14, -26, 6, 38, 24, 54, wall)
        seven.win(-36, -2, 18, 6, 28)
        seven.tiled(-14, -26, 60, 44, 30, 20)
        box(-14, 6, 60, 46, 3, 4, wood)
        box(-14, 6, 64, 46, 1.6, 0.5, water)
        box(34, 6, 24, 3, 3, 38, clay)
        seven.rd(26, 24, 6, 28, 30, wall)
        seven.rd(26, 24, 36, 31, 5, rock)
        seven.rd(26, 24, 41.2, 24, 0, water)
        for (x, y) in [(18, 20), (34, 30)] as [(CGFloat, CGFloat)] {
            box(x, y, 41.4, 6, 1.2, 0.3, seven.flat(E.foam))
        }
        box(33, 10, 41, 2, 2, 12, seven.flat(E.waterShine))
        for (x, z) in [(12, 14), (32, 24), (40, 12)] as [(CGFloat, CGFloat)] {
            box(x, 51.8, z, 4, 0.5, 5, stoneF)
        }
        seven.pot(-22, 32, 6, 0.9, tile)
        seven.rd(-44, 34, 6, 11, 12, wood)
        seven.rd(-44, 34, 18.2, 8, 0, water)
    }

    func gardenArbor() {
        for (x, y) in [(-46, -26), (46, -26)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 4.4, 4.4, 90, wood)
        }
        box(0, -20, 0, 34, 9, 16, rock)
        box(0, -20, 16, 36, 11, 5, woodL)
        box(-16, -20, 21, 13, 9, 4, clay)
        box(16, -20, 21, 13, 9, 4, ripe)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box((-36 + (i * 18)), -26, 26, 1.2, 1.2, 60, woodL)
        }
        for (x, y) in [(-46, 26), (46, 26)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 4.4, 4.4, 90, wood)
        }
        for y in [-26, 26] as [CGFloat] {
            box(0, y, 88, 58, 3.4, 5, wood)
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-48 + (i * 16)), 0, 93, 2.4, 36, 4, woodL)
        }
        for (x, y, a, b, h) in [(-32, -16, 24, 18, 10), (26, -16, 28, 18, 12), (-4, 0, 24, 20, 15), (-34, 18, 20, 16, 11), (30, 20, 24, 16, 11)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, 97, a, b, h, leaf)
        }
        for (x, h) in [(-50, 34), (-42, 22), (42, 26), (50, 40)] as [(CGFloat, CGFloat)] {
            box(x, 31, (88 - h), 4.6, 2, h, leaf)
        }
        for (x, z) in [(-30, 72), (-12, 76), (8, 72), (26, 76)] as [(CGFloat, CGFloat)] {
            box(x, 31, z, 5, 3.4, 13, ripe)
            box(x, 31, (z - 5), 2.6, 2, 5, ripe)
        }
        for x in [-46, 46] as [CGFloat] {
            box(x, 34, 0, 8, 6, 8, leaf)
            box(x, 34, 8, 5, 4, 5, ((x < 0) ? gold : clay))
        }
    }
}
