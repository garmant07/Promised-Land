import SwiftUI

extension BatchThirteenArt {
    func riverTemple(_ n: Int) {
        box(0, 0, 0, 63, 63, 7, rock)
        for k in [-44, -14, 16, 44] as [G] {
            box(k, 63, 2, 6, 0.4, 3, stoneF)
            box(63, k, 2, 0.4, 6, 3, stoneF)
        }
        if n < 3 {
            for i in 0..<4 {
                for j in 0..<4 where (i * 3 + j) % 4 != 0 {
                    box(
                        -45 + G(i) * 30, -45 + G(j) * 30, 7, 13, 13, 0.6,
                        (i + j) % 2 != 0 ? seven.flat(E.stoneShade) : seven.flat(E.wallTop))
                }
            }
            if n < 2 {
                let ruins: [(G, G, G, G, G)] = [
                    (-46, -50, 12, 7, 26), (-52, -14, 6, 12, 16), (-14, -44, 12, 6, 10), (-20, -8, 9, 9, 12),
                    (14, -22, 12, 8, 7), (-34, 28, 8, 12, 9), (6, 18, 10, 8, 14), (42, 2, 8, 10, 6),
                    (28, 42, 10, 7, 8), (-6, 46, 8, 8, 5),
                ]
                for (x, y, a, b, h) in eight.byDepth(ruins, coordinates: { ($0.0, $0.1) }) {
                    box(x, y, 7, a, b, h, Int(x + y) % 3 != 0 ? wall : rock)
                }
            } else {
                for (x, y) in [(-44, -44), (-20, -46), (-46, -20)] as [(G, G)] {
                    for i in 0..<3 {
                        box(x, y, 7 + G(i) * 7, 10 - G(i) * 2, 8 - G(i), 7, i % 2 != 0 ? wall : rock)
                    }
                }
            }
            return
        }
        box(0, 0, 7, 60, 60, 0.6, seven.flat(E.wallTop))
        let height: G = n < 4 ? 9 : n < 5 ? 18 : 26
        box(0, -57, 7, 60, 4, height, wall)
        box(-57, 0, 7, 4, 60, height, wall)
        if n > 4 {
            box(0, -57, 7 + height, 61, 5, 3, rock)
            box(-57, 0, 7 + height, 5, 61, 3, rock)
        }
        if n > 4 {
            box(-18, -14, 7.6, 38, 30, 5, rock)
            box(-18, -14, 12.6, 35, 27, 4, linen)
            for i in 0..<3 { box(20 + G(i) * 5, -14, 7.6, 3, 13, 7.5 - G(i) * 2.5, rock) }
        }
        if n > 6 {
            let h: G = n > 7 ? 66 : 34
            box(-26, -14, 16.6, 25, 21, h, linen)
            for z in (n > 7 ? [30, 56] : [30]) as [G] {
                for x in [-42, -26, -10] as [G] { seven.win(x, 7, z, 3.4, 13, n > 8 ? shine : hole) }
            }
            if n > 7 {
                box(-26, -14, 82.6, 28, 24, 5, gold)
                for x in [-46, -32, -18, -4] as [G] { box(x, -14, 87.6, 3, 24, 4, linen) }
            }
            let p: G = n > 7 ? 82 : 22
            box(6, -14, 16.6, 8, 23, p, wall)
            seven.winR(14, -14, 16.6, 9, min(p - 4, 44), n > 8 ? lit : dark)
            if n > 7 {
                box(6, -14, 98.6, 10, 25, 5, gold)
                seven.winR(14.2, -14, 68, 4, 14, n > 8 ? shine : hole)
                box(6, -14, 103.6, 7, 21, 3, linen)
            }
            if n > 7 {
                for y in [-31, 3] as [G] {
                    box(18, y, 16.6, 3, 3, 50, gold)
                    box(18, y, 66.6, 4.6, 4.6, 5, clay)
                }
            }
            if n > 10 {
                for y in [-28, 0] as [G] { box(6, y, 106.6, 3, 3, 7, gold) }
                box(6, -14, 106.6, 8, 14, 8, linen)
                box(6, -14, 114.6, 9.6, 15.6, 4, gold)
            }
            if n > 10 {
                for x in [-42, -26, -10] as [G] {
                    box(x, 7.6, 20, 1.4, 0.4, 7, wood)
                    box(x, 7.6, 26, 4, 0.4, 3, leaf)
                }
            }
        }
        if n > 8 {
            box(-18, 38, 7.6, 17, 13, 5, rock)
            box(-18, 38, 12.6, 13, 10, 10, rock)
            box(-18, 38, 22.6, 15, 12, 3, linen)
            twelve.ten.flame(-18, 38, 25.6, 1.15)
        }
        if n > 9 {
            box(41, -14, 7.7, 22, 7, 0.5, seven.flat(E.water))
            for x in [30, 46, 56] { box(G(x), G(-12 + (x % 3) * 2), 8.3, 4, 0.8, 0.2, pearl) }
        }
        func fw(_ p: G, _ l: G) {
            box(p, 57, 7, l, 4, height, wall)
            if n > 4 { box(p, 57, 7 + height, l + 0.6, 5, 3, rock) }
        }
        func rw(_ p: G, _ l: G) {
            box(57, p, 7, 4, l, height, wall)
            if n > 4 { box(57, p, 7 + height, 5, l + 0.6, 3, rock) }
        }
        rw(-46, 15)
        if n > 9 {
            box(62, -14, 0, 2.4, 8, 8.4, water)
            box(64.6, -16, 1, 0.3, 1.2, 6, pearl)
        }
        rw(n > 5 ? 35 : 26.5, n > 5 ? 26 : 34.5)
        fw(-38, 22)
        fw(38, 22)
        if n < 6 { return }
        for y in [-29, 1] as [G] {
            box(57, y, 7, 6, 5, 40, linen)
            box(57, y, 47, 7, 6, 4, gold)
        }
        if n > 6 { box(57, -14, 41, 5, 12, 6, linen) }
        for x in [-14, 14] as [G] {
            box(x, 57, 7, 5, 6, 40, linen)
            box(x, 57, 47, 6, 7, 4, gold)
        }
        box(0, 57, 41, 12, 5, 6, linen)
    }

    var rv: [[G]] {
        [
            [-62, -52, 0.62], [-50, -51, 0.66], [-37, -49, 0.72], [-24, -45, 0.78], [-12, -38, 0.84],
            [-3, -28, 0.9], [3, -16, 0.96], [7, -3, 1.02], [10, 11, 1.08], [14, 25, 1.14], [20, 38, 1.2],
            [28, 50, 1.25], [37, 61, 1.28], [46, 71, 1.28],
        ]
    }

    func templeRiver(_ k: Int) {
        flowAlong(
            k > 1 ? rv : rv.map { [$0[0], $0[1], $0[2] * 0.85] }, k > 1 ? 17 : 15, k > 1 ? lawn : rock,
            k > 1 ? E.water : E.goldShade, k > 1)
        if k < 2 {
            for (i, p) in rv.enumerated() where i % 2 != 0 {
                box(p[0] + G(i % 4 - 2) * 3, p[1], 1.6, 5, 3.4, 1.6, rock)
            }
        }
        if k == 1 { for p in rv { seven.rd(p[0], p[1], 1.7, 7 * p[2], 0.2, seven.flat(E.water)) } }
        if k > 1 {
            for (i, p) in rv.enumerated() where i % 2 != 0 {
                box(p[0] + G(i % 4 - 2) * 3, p[1], 2, 5, 0.9, 0.2, pearl)
            }
            for (x, y, c) in [(2, -6, gold), (12, 18, clay), (24, 46, gold)] as [(G, G, Faces)] {
                box(x, y, 2, 4.4, 2, 1.6, c)
                box(x - 5.4, y, 2, 1.6, 2.8, 1.8, c)
            }
        }
    }

    func bone(_ x: G, _ y: G, _ l: G, _ u: Bool = false) {
        func b(_ o: G, _ p: G, _ a: G, _ c: G, _ h: G) {
            if u { box(x + p, y + o, 3, c, a, h, linen) } else { box(x + o, y + p, 3, a, c, h, linen) }
        }
        b(0, 0, l, 1.8, 3)
        for o in [-l, l] { for p in [-2.6, 2.6] as [G] { b(o, p, 2.4, 2.2, 4.4) } }
    }

    func ribs(_ x: G, _ y: G) {
        box(x, y, 3, 19, 2, 3.4, linen)
        for i in 0..<4 {
            let o = -14 + G(i) * 9
            box(x + o, y - 9, 3, 1.6, 1.8, 13, linen)
            box(x + o, y - 5, 15, 1.6, 5, 2.6, linen)
            box(x + o, y + 4, 15, 1.6, 5, 2.6, linen)
            box(x + o, y + 9, 3, 1.6, 1.8, 13, linen)
        }
    }

    func boneValley(_ on: Bool) {
        seven.rd(0, 0, 0, 82, 3, on ? lawn : sandy)
        if !on {
            for (x, y, a, b) in [(-40, 30, 12, 1), (20, -52, 1, 12), (46, 30, 10, 1)] as [(G, G, G, G)] {
                box(x, y, 3, a, b, 0.2, seven.flat(E.goldDome))
            }
            bone(-44, -34, 11)
            bone(8, -58, 9, true)
            ribs(-14, -14)
            bone(44, -30, 10, true)
            bone(-54, 16, 9, true)
            bone(20, 14, 12)
            ribs(36, 40)
            bone(-22, 42, 11)
            bone(-2, 64, 9)
        } else {
            let colors = [red, gold, ripe, linen]
            let flowers: [(G, G, Int)] = [
                (-50, -22, 0), (-34, -44, 1), (-10, -56, 2), (14, -46, 3), (44, -34, 0), (-60, 6, 2),
                (-28, -14, 3), (0, -22, 0), (28, -12, 1), (58, -4, 2), (-44, 30, 1), (-14, 14, 2), (12, 8, 3),
                (40, 18, 0), (-26, 48, 0), (2, 40, 1), (26, 42, 2), (50, 44, 3), (6, 66, 0),
            ]
            for (x, y, i) in eight.byDepth(flowers, coordinates: { ($0.0, $0.1) }) {
                box(x, y, 3, 2.6, 2.6, 7 + G(i % 2) * 4, leaf)
                box(x, y, 10 + G(i % 2) * 4, 6, 6, 5, colors[i])
                box(x, y, 15 + G(i % 2) * 4, 2.6, 2.6, 2, i == 1 ? linen : gold)
            }
        }
    }

    func drawEzekiel(_ sprite: CodeSprite) {
        switch sprite {
        case .riverTemple1: riverTemple(1)
        case .riverTemple2: riverTemple(2)
        case .riverTemple3: riverTemple(3)
        case .riverTemple4: riverTemple(4)
        case .riverTemple5: riverTemple(5)
        case .riverTemple6: riverTemple(6)
        case .riverTemple7: riverTemple(7)
        case .riverTemple8: riverTemple(8)
        case .riverTemple9: riverTemple(9)
        case .riverTemple10: riverTemple(10)
        case .riverTemple11: riverTemple(11)
        case .templeRiver1: templeRiver(0)
        case .templeRiver2: templeRiver(1)
        case .templeRiver3: templeRiver(2)
        case .boneValley1: boneValley(false)
        case .boneValley2: boneValley(true)
        default: break
        }
    }
}
