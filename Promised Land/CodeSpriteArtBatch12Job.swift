import SwiftUI

extension BatchTwelveArt {

    func jobHouse(_ n: CGFloat) {
        box(0, 0, 0, 63.4, 63, 5, ((n > 1) ? rock : sandy))
        if (n < 3) {
            for (x, y, a, b, h) in ([(-30, -56, 26, 5, 34), (14, -56, 14, 5, 18), (42, -56, 10, 5, 40), (-56, -30, 5, 22, 26), (-56, 8, 5, 12, 14), (-56, 40, 5, 16, 30)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]) {
                box(x, y, 5, a, b, (h * ((n > 1) ? 1.1 : 1)), wall)
            }
            if (n < 2) {
                for (x, y, a, b, h) in eight.byDepth(([(-30, -26, 16, 12, 12), (-4, -34, 10, 12, 18), (20, -20, 14, 12, 9), (-34, 8, 12, 12, 16), (2, 6, 16, 14, 13), (34, 10, 12, 12, 8), (-12, 36, 14, 11, 9), (26, 40, 10, 10, 6)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]), coordinates: { ($0.0, $0.1) }) {
                    box(x, y, 5, a, b, h, ((x + y).truncatingRemainder(dividingBy: 4) != 0 ? wall : rock))
                }
                for (x, y, z, a, b) in ([(-10, -10, 22, 34, 3), (10, 14, 19, 3, 30), (-24, 24, 17, 26, 3)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]) {
                    box(x, y, z, a, b, 4, dark)
                }
                box(8, -12, 24, 8, 7, 6, clay)
            } else {
                for i in stride(from: CGFloat(0), to: 4, by: 1) {
                    for j in stride(from: CGFloat(0), to: 3, by: 1) {
                        box((22 + (i * 2)), (28 + (j * 2)), (5 + (j * 7)), (16 - (j * 3)), (12 - (j * 2)), 7, (j.truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
                    }
                }
                for i in stride(from: CGFloat(0), to: 3, by: 1) {
                    box(-24, (30 + (i * 8)), 5, 24, 3, 6, (i.truncatingRemainder(dividingBy: 2) != 0 ? wood : woodL))
                }
                box(-24, 34, 11, 22, 6, 5, woodL)
            }
            return
        }
        let h: CGFloat = ((n > 3) ? 50 : 24)
        let X: CGFloat = -22
        let Y: CGFloat = -28
        box(X, Y, 5, 38, 32, h, wall)
        ten.doorway(X, (Y + 32), 5, 10, min(36, h), ((n > 4) ? dark : hole))
        if (n > 3) {
            for x in ([-48, 4] as [CGFloat]) {
                seven.win(x, 4, 30, 5, 14, ((n > 9) ? shine : hole))
            }
            for y in ([-46, -14] as [CGFloat]) {
                seven.winR(16, y, 28, 5, 14, ((n > 9) ? lit : hole))
            }
        }
        if (n < 5) {
            box(X, Y, (5.1 + h), 33, 27, 0, hole)
            box(X, (Y + 20), (5.1 + h), 33, 7, 0, seven.flat(E.woodDark))
        }
        if (n > 4) {
            box(X, Y, 55, 41, 35, 6, clay)
            box(X, Y, 61, 37, 31, 2, rock)
        } else {
            if (n > 3) {
                for i in stride(from: CGFloat(0), to: 5, by: 1) {
                    box((-52 + (i * 15)), Y, 55, 2.6, 34, 4, wood)
                }
            }
        }
        if (n > 7) {
            box((X - 4), (Y - 4), 63, 27, 23, 36, wall)
            for x in ([-40, -26, -12] as [CGFloat]) {
                seven.win(x, -9, 74, 4, 14, ((n > 9) ? shine : hole))
            }
            seven.winR(1, -32, 74, 5, 14, ((n > 9) ? lit : hole))
            ten.roofC((X - 4), (Y - 4), 99, 33, 29, 24, (E.dome, E.domeShade, E.domeShine), E.domeShade)
            for x in ([2, 12] as [CGFloat]) {
                ten.plant(x, -2, 63, ((x > 5) ? gold : red))
            }
        }
        if (n > 5) {
            box(40, -38, 5, 21, 22, 40, wall)
            seven.win(40, -16, 5, 8, 24, dark)
            seven.winR(61, -38, 24, 6, 12, ((n > 9) ? lit : hole))
            box(40, -38, 45, 23, 24, 5, clay)
            box(40, -38, 50, 20, 21, 2, rock)
            if (n > 8) {
                for (x, y) in ([(24, -20), (56, -20), (56, -54)] as [(CGFloat, CGFloat)]) {
                    box(x, y, 52, 2, 2, 26, wood)
                }
                box(40, -38, 78, 22, 23, 3, linen)
                for x in ([28, 40, 52] as [CGFloat]) {
                    box(x, -38, 81, 3, 23, 0.4, ripe)
                }
            }
        }
        if (n > 6) {
            box(-40, 32, 5, 20, 22, 32, wall)
            seven.win(-40, 54, 14, 6, 14, ((n > 9) ? shine : hole))
            seven.winR(-20, 34, 5, 7, 24, dark)
            box(-40, 32, 37, 23, 25, 5, clay)
            box(-40, 32, 42, 19, 21, 2, rock)
            for (x, y) in ([(-52, 46), (-28, 46)] as [(CGFloat, CGFloat)]) {
                ten.plant(x, y, 44, ((x < -40) ? ripe : red))
            }
        }
        if (n > 8) {
            seven.rd(18, 26, 5, 22, 4, rock)
            seven.rd(18, 26, 9.2, 17, 0, seven.flat(E.water))
            box(18, 26, 9, 3, 3, 14, rock)
            seven.rd(18, 26, 23, 7, 3, blue)
            eleven.palmAt(44, 8, 5, 0.62)
        }
        if (n > 9) {
            box(22, 54, 5, 24, 6, 8, woodL)
            box(22, 54, 13, 25, 7, 1, linen)
            for (x, c) in ([(6, gold), (16, ripe), (28, red), (38, gold)] as [(CGFloat, Faces)]) {
                box(x, 54, 14, 4, 4, 5, c)
            }
        }
        if (n > 6) {
            for x in ([-10] as [CGFloat]) {
                box(x, 60, 5, 7, 3, 16, wall)
            }
        }
        if (n > 6) {
            box(56, 60, 5, 7, 3, 16, wall)
            box(60, 38, 5, 3, 22, 16, wall)
            box(60, -8, 5, 3, 8, 16, wall)
        }
    }

    func ashHeap(_ n: CGFloat) {
        seven.rd(0, 0, 0, 74, 3, ((n > 2) ? lawn : ash))
        let g: CGFloat = ([0, 1, 0.72, 0.5, 0.34] as [CGFloat])[Int(n)]
        vox(-4, -4, 3, 7, 9, 8, { i, j in
            let d: CGFloat = (hypot((i - 3), (j - 3)) / 3.5)
            return ((d > 1) ? 0 : max(5, ((((1 - d) * 62) + (((i * 5) + (j * 3)).truncatingRemainder(dividingBy: 4) * 3)) * g)))
        }, { k, i, j, t in
            ((n > 3) ? (t ? lawn : soil) : ((((n > 2) && t) && ((i + j).truncatingRemainder(dividingBy: 3) == 0)) ? lawn : (((k + i) + j).truncatingRemainder(dividingBy: 4) != 0 ? ash : rock)))
        })
        if (n < 3) {
            for (x, y, z) in ([(-34, 26, 5), (30, -22, 5), (10, 38, 5)] as [(CGFloat, CGFloat, CGFloat)]) {
                box(x, y, z, 9, 2.4, 3, dark)
            }
            box(38, 30, 3, 8, 7, 2, tile)
            box(45, 36, 3, 4, 5, 5, clay)
        }
        if (n == 3) {
            for (x, y, z) in ([(-30, 30, 8), (34, -8, 8), (16, 34, 8), (36, 26, 4)] as [(CGFloat, CGFloat, CGFloat)]) {
                box((x - 3), y, z, 1.8, 1.8, 9, leaf)
                box((x + 3), y, z, 1.8, 1.8, 6, leaf)
            }
        }
        if (n > 3) {
            for (x, y, z, c) in eight.byDepth(([(-44, 12, 6, red), (-24, 38, 6, gold), (2, 48, 5, ripe), (26, 36, 6, red), (46, 10, 5, gold), (38, -22, 6, ripe), (8, 14, 22, gold), (-14, 22, 18, red), (22, -4, 18, ripe)] as [(CGFloat, CGFloat, CGFloat, Faces)]), coordinates: { ($0.0, $0.1) }) {
                box(x, y, z, 2.6, 2.6, 9, leaf)
                box(x, y, (z + 9), 7, 7, 5, c)
                box(x, y, (z + 14), 3, 3, 2, ((c == gold) ? linen : gold))
            }
        }
    }

    func hopeTree(_ n: CGFloat) {
        seven.rd(0, 0, 0, ((n > 1) ? 46 : 36), 3, ((n > 1) ? lawn : soil))
        seven.rd(0, 0, 3, 16, 24, wood)
        seven.rd(0, 0, 27.1, 13, 0, seven.flat(E.goldDome))
        seven.rd(0, 0, 27.3, 7, 0, seven.flat(E.woodLight))
        for (x, y, a, b) in ([(20, 6, 10, 4), (4, 20, 4, 10), (-18, 14, 7, 4)] as [(CGFloat, CGFloat, CGFloat, CGFloat)]) {
            box(x, y, 3, a, b, 7, wood)
        }
        let L = ((n > 1) ? ([(-6, -4, 34), (6, 2, 46), (-2, 8, 28)] as [(CGFloat, CGFloat, CGFloat)]) : ([(4, 4, 16)] as [(CGFloat, CGFloat, CGFloat)]))
        for (x, y, h) in L {
            box(x, y, 27, 2, 2, h, leaf)
            box((x + 4), y, (27 + (h * 0.5)), 4, 2, 4, young)
            box((x - 4), y, (27 + (h * 0.7)), 4, 2, 4, young)
            box(x, y, (27 + h), 4, 4, 5, young)
            if (n > 1) {
                seven.rd(x, y, (20 + h), 11, 8, young)
            }
        }
    }

    func lambAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        func b(_ i: CGFloat, _ j: CGFloat, _ k: CGFloat, _ a: CGFloat, _ d: CGFloat, _ h: CGFloat, _ f: Faces) {
            box((x + (i * s)), (y + (j * s)), (z + (k * s)), (a * s), (d * s), (h * s), f)
        }
        for i in ([-9, 9] as [CGFloat]) {
            for j in ([-5, 5] as [CGFloat]) {
                b(i, j, 0, 2.2, 2.2, 9, wood)
            }
        }
        b(0, 0, 8, 15, 10, 15, white)
        b(0, 0, 23, 11, 7, 3, white)
        b(17, 0, 15, 5, 5.4, 11, wood)
        b(15, 0, 24, 5, 6, 4, white)
        b(18, 5.6, 20, 1.2, 0.4, 2.4, hole)
    }

    func fold(_ n: CGFloat) {
        seven.rd(0, 0, 0, 84, 3, lawn)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box((-44 + (i * 24)), -54, 3, 11.6, 5, 22, (i.truncatingRemainder(dividingBy: 2) != 0 ? wall : rock))
        }
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box(-54, (-44 + (i * 24)), 3, 5, 11.6, 22, (i.truncatingRemainder(dividingBy: 2) != 0 ? wall : rock))
        }
        let L = Array(([(-22, -26, 1.1), (18, -30, 1.05), (-28, 14, 1.1), (14, 8, 1.15), (46, -10, 1), (-6, 46, 1.05), (40, 36, 1.1)] as [(CGFloat, CGFloat, CGFloat)]).prefix(Int(([0, 1, 4, 7] as [CGFloat])[Int(n)])))
        for (x, y, s) in eight.byDepth(L, coordinates: { ($0.0, $0.1) }) {
            lambAt(x, y, 3, s)
        }
        if (n > 1) {
            box(54, -52, 3, 12, 8, 9, wood)
            box(54, -52, 12, 9, 5, 0.4, water)
        }
    }

    func brook(_ k: CGFloat) {
        let P = ([(-66, -22), (-54, -14), (-42, -8), (-28, -6), (-14, -8), (0, -6), (13, 0), (26, 8), (40, 12), (54, 12), (66, 16)] as [(CGFloat, CGFloat)])
        for (x, y) in P {
            seven.rd(x, y, 0, 15, 1, (k != 0 ? (E.leafShade, E.leafShade, E.stone) : rock))
        }
        for (x, y) in P {
            seven.rd(x, y, 1.2, ((k > 1) ? 11.4 : (k != 0 ? 6 : 10)), 0.3, seven.flat((k != 0 ? E.water : E.goldShade)))
        }
        for (index, (x, y)) in P.enumerated() {
            let i = CGFloat(index)
            if k != 0 {
                if i.truncatingRemainder(dividingBy: 2) != 0 {
                    box(x, (y + 1), 1.7, 4, 0.9, 0.2, pearl)
                }
            } else {
                if i.truncatingRemainder(dividingBy: 2) != 0 {
                    box(x, y, 1.6, 4, 3, 1.6, rock)
                } else {
                    box(x, y, 1.6, 5, 0.6, 0.1, seven.flat(E.woodDark))
                }
            }
        }
    }

    func drawJob(_ sprite: CodeSprite) {
        switch sprite {
        case .jobHouse1:
            jobHouse(1)
        case .jobHouse2:
            jobHouse(2)
        case .jobHouse3:
            jobHouse(3)
        case .jobHouse4:
            jobHouse(4)
        case .jobHouse5:
            jobHouse(5)
        case .jobHouse6:
            jobHouse(6)
        case .jobHouse7:
            jobHouse(7)
        case .jobHouse8:
            jobHouse(8)
        case .jobHouse9:
            jobHouse(9)
        case .jobHouse10:
            jobHouse(10)
        case .ashHeap1:
            ashHeap(1)
        case .ashHeap2:
            ashHeap(2)
        case .ashHeap3:
            ashHeap(3)
        case .ashHeap4:
            ashHeap(4)
        case .hopeStump1:
            hopeTree(1)
        case .hopeStump2:
            hopeTree(2)
        case .bareField:
            ruthField(0)
        case .jobFold1:
            fold(1)
        case .jobFold2:
            fold(2)
        case .jobFold3:
            fold(3)
        case .carvedRock:
            vox(-8, -8, 0, 5, 12, 12, { i, j in
                let d: CGFloat = hypot((i - 1.6), (j - 1.6))
                return ((d > 3) ? 0 : ((((i < 4) && (j < 4)) && (d < 2.6)) ? (84 - ((i + j).truncatingRemainder(dividingBy: 3) * 7)) : 22))
            }, { k, i, j, _ in
                (((k + (i * 2)) + j).truncatingRemainder(dividingBy: 4) != 0 ? wall : rock)
            })
            box(-8, 29.4, 22, 26, 1, 44, linen)
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box((-8 - (i.truncatingRemainder(dividingBy: 2) * 4)), 30.6, (58 - (i * 8)), (20 - (i.truncatingRemainder(dividingBy: 2) * 4)), 0.5, 2.8, seven.flat(E.window))
            }
            box(28, 34, 0, 9, 7, 8, rock)
        case .oxPair:
            func o(_ x: CGFloat, _ y: CGFloat, _ c: Faces) {
                for i in ([-26, 18] as [CGFloat]) {
                    for j in ([-9, 9] as [CGFloat]) {
                        box((x + i), (y + j), 0, 4.6, 4.6, 5, dark)
                        box((x + i), (y + j), 5, 4.4, 4.4, 22, c)
                    }
                }
                box((x - 4), y, 26, 34, 14, 26, c)
                box((x + 14), y, 52, 11, 10, 6, c)
                box((x + 36), y, 38, 9, 9, 20, c)
                box((x + 48), y, 36, 5, 7, 11, linen)
                for j in ([-1, 1] as [CGFloat]) {
                    box((x + 34), (y + (j * 11)), 56, 2.6, 4, 3, linen)
                    box((x + 34), (y + (j * 14)), 59, 2.2, 2.2, 8, linen)
                }
                box((x + 38), (y + 9.2), 48, 1.6, 0.4, 3, hole)
            }
            o(-4, -24, (E.woodLight, E.wood, E.goldDome))
            box(20, 0, 60, 4, 34, 5, dark)
            o(-4, 24, seven.red)
        case .dryStream:
            brook(0)
        case .smallStream:
            brook(1)
        case .fullStream:
            brook(2)
        default: break
        }
    }
}
