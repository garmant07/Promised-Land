import SwiftUI

extension BatchElevenArt {

    func palmAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        for indexi in 0..<7 {
            let i = CGFloat(indexi)
            box(
                x, y, z + i * 11 * s, (6 - i * 0.35) * s, (6 - i * 0.35) * s, 11 * s,
                (Int(i) % 2 != 0 ? wood : woodL))
        }
        let h: CGFloat = z + 77 * s
        for (i, j) in [(-1, 0), (0, -1)] as [(CGFloat, CGFloat)] {
            box(
                x + i * 18 * s, y + j * 18 * s, h, (i != 0 ? 16 * s : 6 * s), (j != 0 ? 16 * s : 6 * s),
                6 * s, leaf)
        }
        box(x, y, h, 9 * s, 9 * s, 11 * s, leaf)
        for (i, j) in [(1, 0), (0, 1)] as [(CGFloat, CGFloat)] {
            box(
                x + i * 18 * s, y + j * 18 * s, h, (i != 0 ? 14 * s : 6 * s), (j != 0 ? 14 * s : 6 * s),
                6 * s, leaf)
            box(x + i * 32 * s, y + j * 32 * s, h - 9 * s, 5 * s, 5 * s, 11 * s, leaf)
        }
    }

    func pearlGate(_ p: CGFloat, _ s: CGFloat) {
        if s != 0 {
            box(59, p, 34, 1, 10, 32, gold)
            box(60, p, 34, 1, 7, 26, pearl)
            box(60, p, 60, 1, 4.6, 4, pearl)
            box(61, p, 34, 0.6, 4, 20, shine)
        } else {
            box(p, 59, 34, 10, 1, 32, gold)
            box(p, 60, 34, 7, 1, 26, pearl)
            box(p, 60, 60, 4.6, 1, 4, pearl)
            box(p, 61, 34, 4, 0.6, 20, shine)
        }
    }

    func holy(_ n: Int) {
        if n < 2 {
            seven.rd(0, 0, 0, 80, 10, rock)
            seven.rd(-3, -3, 10, 64, 10, wall)
            seven.rd(-6, -6, 20, 46, 10, linen)
            cloud(-18, -10, 30, 1.1)
            cloud(22, -16, 30, 0.8)
            cloud(-8, 18, 30, 0.8)
            star(0, 0, 62, 3.2)
            return
        }
        box(0, 0, 0, 63.5, 63.5, 4, rock)
        for (i, c)
            in ([
                (E.water, E.sea, E.waterShine), ripe, leaf, gold, clay, (E.dome, E.domeShade, E.domeShine),
                (E.waterShine, E.water, E.foam), red,
            ].prefix((n < 3 ? 4 : 8))).enumerated()
        {
            let a: CGFloat = 62.6 - CGFloat(i) * 0.4
            box(0, 0, 4 + CGFloat(i) * 3.75, a, a, 3.8, c)
            if Int(i) % 2 != 0 {
                for k in [-48, -16, 16, 48] as [CGFloat] {
                    box(k, a, 4.6 + CGFloat(i) * 3.75, 3, 0.4, 2.6, pearl)
                    box(a, k, 4.6 + CGFloat(i) * 3.75, 0.4, 3, 2.6, seven.flat(E.waterShine))
                }
            }
        }
        let F: CGFloat = (n < 3 ? 19 : 34)
        box(0, 0, F, 58, 58, 0.4, shine)
        let H: CGFloat = (n < 4 ? 0 : (n < 5 ? 22 : 44))
        if n < 4 {
            for indexi in 0..<5 {
                let i = CGFloat(indexi)
                for indexj in 0..<5 {
                    let j = CGFloat(indexj)
                    if Int(i + j) % 2 != 0 {
                        box(-46 + i * 23, -46 + j * 23, F + 0.4, 9, 9, 0.4, seven.flat(E.goldDome))
                    }
                }
            }
            return
        }
        box(0, -54, 34, 58, 5, H, linen)
        box(-54, 0, 34, 5, 58, H, linen)
        if n > 4 {
            box(0, -54, 34 + H, 59, 6, 5, gold)
            box(-54, 0, 34 + H, 6, 59, 5, gold)
        }
        if n > 6 {
            let C: Faces = (E.goldDome, E.goldShade, E.goldShine)
            func tower(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ h: CGFloat, _ t: Faces? = nil) {
                box(x, y, 34, a, a, h, C)
                for indexz in stride(from: CGFloat(44), to: 30 + h - 8, by: 20) {
                    let z = CGFloat(indexz)
                    seven.win(x - a * 0.45, y + a, z, 2.4, 9, shine)
                    seven.win(x + a * 0.45, y + a, z, 2.4, 9, shine)
                    seven.winR(x + a, y, z, 2.6, 9, pearl)
                }
                box(x, y, 34 + h, a + 2, a + 2, 4, linen)
                if let t {
                    seven.roundTop(x, y, 38 + h, a * 0.95, t)
                    box(x, y, 38 + h + a * 1.35, 1.6, 1.6, 8, shine)
                }
            }
            for q in eight.byDepth(
                [
                    (-38, -38, 11, 92, ripe), (-10, -42, 11, 72, gold), (-42, -10, 11, 72, gold),
                    (20, -40, 10, 60, ripe), (-40, 20, 10, 60, ripe), (42, -38, 8, 48, gold),
                    (-38, 42, 8, 48, gold),
                ] as [(CGFloat, CGFloat, CGFloat, CGFloat, Faces)], coordinates: { ($0.0, $0.1) })
            {
                tower(q.0, q.1, q.2, q.3, q.4)
            }
            if n > 7 {
                box(-6, -6, 34, 22, 22, 84, linen)
                for z in [46, 72, 96] as [CGFloat] {
                    for o in [-12, 0, 12] as [CGFloat] {
                        seven.win(-6 + o, 16, z, 3, 13, shine)
                        seven.winR(16, -6 + o, z, 3, 13, seven.flat(E.goldDome))
                    }
                }
                box(-6, -6, 118, 25, 25, 5, gold)
                if n < 9 {

                } else if n < 10 {
                    box(-6, -6, 123, 16, 16, 22, C)
                    box(-6, -6, 145, 18, 18, 4, linen)
                    seven.roundTop(-6, -6, 149, 16, gold)
                    star(-6, -6, 170, 1.5)
                } else {
                    box(-6, -6, 123, 20, 20, 3, lawn)
                    box(-6, -6, 126, 5, 5, 24, wood)
                    seven.rd(-6, -6, 148, 34, 14, leaf)
                    seven.rd(-6, -6, 162, 29, 12, leaf)
                    seven.rd(-6, -6, 174, 20, 10, leaf)
                    seven.rd(-6, -6, 184, 11, 7, leaf)
                    let f: [Faces] = [red, gold, ripe]
                    for (i, (o, z)) in ([(-10, 151), (2, 155), (12, 150)] as [(CGFloat, CGFloat)])
                        .enumerated()
                    {
                        box(-6 + o, 28, z, 2.8, 1, 6, f[i])
                        box(28, -6 - o, z + 1, 1, 2.8, 6, f[2 - i])
                    }
                    for (i, (o, z)) in ([(-7, 165), (6, 167)] as [(CGFloat, CGFloat)]).enumerated() {
                        box(-6 + o, 23, z, 2.6, 1, 5.4, f[i + 1])
                        box(23, -6 - o, z, 1, 2.6, 5.4, f[i])
                    }
                    star(-6, -6, 191, 2.2)
                    box(17, -6, 38, 0.8, 3.4, 80, seven.flat(E.water))
                    box(18, -6, 40, 0.4, 1, 74, pearl)
                }
            }
            if n > 8 {
                for q in eight.byDepth(
                    [
                        (40, -14, 8, 34, nil), (-14, 42, 8, 34, nil), (36, 18, 8, 26, ripe),
                        (16, 38, 8, 26, ripe), (40, 42, 7, 20, gold),
                    ] as [(CGFloat, CGFloat, CGFloat, CGFloat, Faces?)], coordinates: { ($0.0, $0.1) })
                {
                    tower(q.0, q.1, q.2, q.3, q.4)
                }
            }
            if n > 9 {
                box(38, -1, 34.6, 22, 4, 0.4, seven.flat(E.water))
            }
        }
        box(0, 54, 34, 58, 5, H, linen)
        box(54, 0, 34, 5, 58, H, linen)
        if n > 4 {
            box(0, 54, 34 + H, 59, 6, 5, gold)
            box(54, 0, 34 + H, 6, 59, 5, gold)
        }
        if n < 6 {
            for k in [-36, 0, 36] as [CGFloat] {
                box(k, 59, 34, 7, 0.6, H, gold)
                box(59, k, 34, 0.6, 7, H, gold)
            }
            return
        }
        for k in [-36, 0, 36] as [CGFloat] {
            pearlGate(k, 0)
            pearlGate(k, 1)
        }
        for (x, y) in [(54, -54), (-54, 54), (54, 54)] as [(CGFloat, CGFloat)] {
            box(x, y, 34, 8, 8, H + 14, linen)
            box(x, y, 48 + H, 9.5, 9.5, 4, gold)
            if n > 6 {
                seven.roundTop(x, y, 52 + H, 8, (x == y ? ripe : gold))
            }
        }
        if n > 9 {
            box(62.5, 0, 33, 2, 4.6, 2, water)
            box(63.4, 0, 0, 2, 4.6, 34, water)
            box(65.6, 1, 2, 0.4, 1.2, 30, pearl)
        }
    }

    func lamps7(_ n: Int) {
        seven.rd(0, 0, 0, 80, 5, rock)
        seven.rd(0, 0, 5, 72, 3, ripe)
        var L: [(CGFloat, CGFloat, CGFloat)] = []
        for indexi in 0..<7 {
            let i = CGFloat(indexi)
            let t: CGFloat = (i / 6 * 200 - 55) * CGFloat.pi / 180
            L.append((cos(t) * 48, sin(t) * 48, i))
        }
        for (x, y, i) in eight.byDepth(L, coordinates: { ($0.0, $0.1) }) {
            box(x, y, 8, 9, 9, 4, gold)
            box(x, y, 12, 5, 5, 4, gold)
            box(x, y, 16, 2.2, 2.2, 54, gold)
            box(x, y, 38, 4.4, 4.4, 5, gold)
            box(x, y, 68, 8, 8, 5, gold)
            if i < CGFloat(n) {
                ten.flame(x, y, 72, 1.05)
            }
        }
    }

    func holyCity1() {
        holy(1)
    }

    func holyCity2() {
        holy(2)
    }

    func holyCity3() {
        holy(3)
    }

    func holyCity4() {
        holy(4)
    }

    func holyCity5() {
        holy(5)
    }

    func holyCity6() {
        holy(6)
    }

    func holyCity7() {
        holy(7)
    }

    func holyCity8() {
        holy(8)
    }

    func holyCity9() {
        holy(9)
    }

    func holyCity10() {
        holy(10)
    }

    func sevenLamps1() {
        lamps7(4)
    }

    func sevenLamps2() {
        lamps7(7)
    }

    func lifeTree() {
        seven.rd(0, 0, 0, 54, 3, lawn)
        lifeTreeTop(0, 0, 3, 1.35, [red, gold, ripe, clay])
    }

    func goldStreet() {
        let P: [(CGFloat, CGFloat)] = [
            (-60, -66), (-48, -64), (-36, -60), (-26, -52), (-16, -42), (-6, -32), (4, -22), (14, -10),
            (22, 2), (28, 16), (34, 30), (42, 42), (52, 52), (62, 60),
        ]
        for (x, y) in P {
            seven.rd(x, y, 0, 24, 1.2, gold)
        }
        for (x, y) in P {
            seven.rd(x, y, 1.4, 15, 0.4, shine)
        }
        for (i, (x, y)) in (P).enumerated() {
            if Int(i) % 2 != 0 {
                seven.rd(x, y, 2, 7, 0.3, seven.flat(E.goldDome))
            }
        }
    }

    func patmosSea() {
        seven.rd(0, 0, 0, 84, 1.4, seven.flat(E.goldShine))
        seven.rd(0, 0, 1.6, 80, 1.2, seven.flat(E.water))
        for (x, y, l) in [
            (-52, -18, 12), (-14, -54, 12), (34, -44, 12), (60, -8, 9), (-58, 30, 9), (-30, 56, 12),
            (20, 62, 12), (56, 34, 10), (4, -28, 10), (40, 14, 9),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 3, l, 1.4, 0.3, pearl)
        }
    }

    func patmos() {
        seven.rd(0, 0, 0, 76, 3, seven.flat(E.waterShine))
        seven.rd(0, 0, 3, 70, 10, rock)
        seven.rd(-8, -8, 13, 54, 22, wall)
        seven.rd(-14, -14, 35, 42, 20, rock)
        seven.rd(-20, -20, 55, 26, 12, wall)
        seven.rd(-20, -20, 67, 18, 4, lawn)
        box(-10, 46, 13, 17, 1, 34, stoneF)
        box(-10, 47, 13, 14, 1, 28, hole)
        box(-10, 47, 41, 9, 1, 5, hole)
        ten.flame(-18, 42, 13, 0.8)
        box(24, 48, 13, 3, 3, 13, wood)
        box(6, 54, 13, 3, 3, 13, wood)
        box(15, 51, 26, 15, 9, 3, woodL)
        box(15, 51, 29, 11, 6, 0.8, linen)
        box(15, 51, 29.9, 7, 0.8, 0.2, dark)
        box(26, 48, 29, 1, 1, 11, white)
        palmAt(54, -22, 13, 0.62)
        for (x, y) in [(50, 24), (-50, 30)] as [(CGFloat, CGFloat)] {
            box(x, y, 13, 7, 6, 8, leaf)
        }
    }

    func riverOfLife() {
        let P: [(CGFloat, CGFloat)] = [
            (-60, -66), (-48, -64), (-36, -60), (-26, -52), (-16, -42), (-6, -32), (4, -22), (14, -10),
            (22, 2), (28, 16), (34, 30), (42, 42), (52, 52), (62, 60),
        ]
        for (x, y) in P {
            seven.rd(x, y, 0, 24, 1.2, gold)
        }
        for (x, y) in P {
            seven.rd(x, y, 1.4, 15, 0.4, seven.flat(E.water))
        }
        for (i, (x, y)) in (P).enumerated() {
            if Int(i) % 2 != 0 {
                box(x - 3, y + 2, 2, 6, 1.2, 0.3, pearl)
            } else {
                box(x + 4, y - 3, 2, 3, 0.8, 0.3, seven.flat(E.waterShine))
            }
        }
        for (i, (x, y)) in (P).enumerated() {
            if Int(i) % 3 == 1 {
                box(x - 14, y + 14, 1.4, 2.6, 2.6, 1, shine)
                box(x + 14, y - 14, 1.4, 2.6, 2.6, 1, shine)
            }
        }
    }
}
