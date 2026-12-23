import SwiftUI

extension BatchElevenArt {
    private func deer(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        for i: CGFloat in [-20, 18] {
            for j: CGFloat in [-8, 8] { box(x + i, y + j, z, 3, 3, 36, dark) }
        }
        box(x - 29, y, z + 50, 4, 5, 14, linen)
        box(x, y, z + 34, 27, 13, 26, wood)
        box(x - 2, y + 13, z + 34, 20, 0.6, 8, linen)
        box(x + 23, y, z + 54, 7, 7, 32, wood)
        box(x + 31, y, z + 80, 14, 8, 15, wood)
        box(x + 43, y, z + 80, 3, 6, 8, dark)
        for j: CGFloat in [-9, 9] {
            box(x + 22, y + j * 1.2, z + 90, 3, 5, 5, wood)
            let v = y + j * 0.7
            box(x + 22, v, z + 95, 2, 2, 36, dark)
            box(x + 30, v, z + 108, 7, 2, 4, dark)
            box(x + 36, v, z + 112, 2, 2, 12, dark)
            box(x + 16, v, z + 119, 6, 2, 4, dark)
            box(x + 11, v, z + 123, 2, 2, 9, dark)
        }
    }

    func fruitTree(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ c: Faces) {
        box(x, y, z, 4 * s, 4 * s, 24 * s, wood)
        seven.rd(x, y, z + 22 * s, 21 * s, 13 * s, leaf)
        seven.rd(x, y, z + 35 * s, 16 * s, 10 * s, leaf)
        seven.rd(x, y, z + 45 * s, 9 * s, 6 * s, leaf)
        for (i, k) in [(-6, 26), (5, 30)] as [(CGFloat, CGFloat)] {
            box(x + i * s, y + 21 * s, z + k * s, 2.6 * s, 0.8, 5 * s, c)
        }
        for (i, k) in [(-5, 29), (5, 25)] as [(CGFloat, CGFloat)] {
            box(x + 21 * s, y + i * s, z + k * s, 0.8, 2.6 * s, 5 * s, c)
        }
        box(x - 3 * s, y + 16 * s, z + 38 * s, 2.4 * s, 0.8, 4.6 * s, c)
    }

    func eden(_ n: Int) {
        seven.rd(0, 0, 0, 84, 9, (E.goldShade, E.woodLight, E.goldShade))
        seven.rd(0, 0, 9, 80, 4, lawn)
        seven.rd(-16, -16, 13, 52, 13, rock)
        for x in [-28, -10] as [CGFloat] {
            box(x, 36.2, 16, 5, 0.5, 4, stoneF)
        }
        for y in [-26, -6] as [CGFloat] {
            box(36.2, y, 18, 0.5, 5, 4, stoneF)
        }
        seven.rd(-16, -16, 26, 49, 4, lawn)
        if n < 2 {
            for (x, y, z) in eight.byDepth(
                [
                    (-16, -16, 30), (-36, -6, 30), (4, -30, 30), (-50, 40, 13), (46, -44, 13), (10, 60, 13),
                    (62, 8, 13),
                ] as [(CGFloat, CGFloat, CGFloat)], coordinates: { ($0.0, $0.1) })
            {
                box(x - 3, y, z, 2, 2, 6, leaf)
                box(x + 3, y, z, 2, 2, 9, leaf)
            }
            return
        }
        for (x, y, c) in eight.byDepth(
            [(-52, -20, gold), (-20, -52, clay), (-44, -40, ripe)] as [(CGFloat, CGFloat, Faces)],
            coordinates: { ($0.0, $0.1) })
        {
            box(x, y, 30, 3, 3, 5, leaf)
            box(x, y, 35, 4.4, 4.4, 4, c)
        }
        if n > 4 {
            fruitTree(-52, -28, 30, 0.8, clay)
            fruitTree(-28, -52, 30, 0.8, gold)
        }
        let s: CGFloat = [0, 0, 0.42, 0.62, 0.86, 1, 1.2][n]
        let X: CGFloat = -18
        let Y: CGFloat = -18
        let Z: CGFloat = 30
        box(X, Y, Z, 11 * s, 11 * s, 5, wood)
        box(X, Y, Z + 4, 7 * s, 7 * s, 46 * s, wood)
        box(X + 7 * s, Y + 2 * s, Z + 26 * s, 9 * s, 3 * s, 6 * s, wood)
        box(X - 2 * s, Y + 9 * s, Z + 30 * s, 3 * s, 8 * s, 6 * s, wood)
        seven.rd(X, Y, Z + 44 * s, 47 * s, 20 * s, leaf)
        seven.rd(X, Y, Z + 64 * s, 40 * s, 17 * s, leaf)
        seven.rd(X, Y, Z + 81 * s, 30 * s, 14 * s, leaf)
        seven.rd(X, Y, Z + 95 * s, 18 * s, 10 * s, leaf)
        if n > 2 {
            let F: Faces = (n > 5 ? gold : (n > 3 ? clay : linen))
            for (i, k) in [(-14, 48), (0, 54), (13, 47)] as [(CGFloat, CGFloat)] {
                box(X + i * s, Y + 47 * s, Z + k * s, 3.6 * s, 1, 7 * s, F)
                box(X + 47 * s, Y - i * s, Z + (k + 2) * s, 1, 3.6 * s, 7 * s, F)
            }
            for (i, k) in [(-26, 50), (26, 52)] as [(CGFloat, CGFloat)] {
                box(X + i * s, Y + 36 * s, Z + k * s, 3.4 * s, 1, 6.6 * s, F)
            }
            for (i, k) in [(-9, 67), (8, 70)] as [(CGFloat, CGFloat)] {
                box(X + i * s, Y + 40 * s, Z + k * s, 3.4 * s, 1, 6.6 * s, F)
                box(X + 40 * s, Y - i * s, Z + k * s, 1, 3.4 * s, 6.6 * s, F)
            }
            for i in [-6, 7] as [CGFloat] {
                box(X + i * s, Y + 30 * s, Z + 85 * s, 3 * s, 1, 6 * s, F)
            }
        }
        if n > 5 {
            star(X, Y, Z + 104 * s, 1.5)
        }
        for indexi in 0..<4 {
            let i = CGFloat(indexi)
            box(6 + i * 5.4, 6 + i * 5.4, 30, 5.6, 5.6, 0.6, seven.flat(E.water))
        }
        box(25, 25, 13, 6, 6, 17.6, water)
        box(28, 32.2, 15, 1, 0.4, 13, pearl)
        box(32.2, 27, 17, 0.4, 1, 11, pearl)
        for indexi in 0..<5 {
            let i = CGFloat(indexi)
            box(33 + i * 7.4, 33 + i * 7.4, 13, 8, 8, 0.6, seven.flat(E.water))
        }
        for indexi in 0..<4 {
            let i = CGFloat(indexi)
            box(36 + i * 8, 33 + i * 8, 13.8, 3, 1, 0.2, pearl)
        }
        box(64, 64, 0, 6, 6, 13.6, water)
        box(67, 70.2, 2, 1, 0.4, 10, pearl)
        box(70.2, 66, 3, 0.4, 1, 8, pearl)
        let T: [(CGFloat, CGFloat, CGFloat, Faces, CGFloat)] = [
            (-34, 58, 0.92, clay, 3), (60, -34, 0.92, gold, 3), (-60, 30, 0.8, ripe, 4),
            (30, -62, 0.8, clay, 4), (4, 70, 0.72, gold, 5), (72, 6, 0.72, ripe, 5),
        ]
        for (x, y, q, c, m) in eight.byDepth(T, coordinates: { ($0.0, $0.1) }) {
            if CGFloat(n) >= m {
                fruitTree(x, y, 13, q, c)
            }
        }
        let W: [(CGFloat, CGFloat, Faces)] = [
            (-14, 62, red), (20, 60, ripe), (62, 20, red), (56, -10, gold), (-48, 50, gold),
            (48, -48, ripe), (30, 70, gold), (70, 30, ripe), (44, 66, red), (66, 46, gold),
        ]
        for (x, y, c) in eight.byDepth(W, coordinates: { ($0.0, $0.1) }).prefix(n * 2 - 1) {
            box(x, y, 13, 2.6, 2.6, 4, leaf)
            box(x, y, 17, 3.8, 3.8, 3.6, c)
        }
    }

    func bloomBed(_ on: CGFloat, _ A: Faces, _ B: Faces) {
        seven.rd(0, 0, 0, 66, 4, lawn)
        seven.rd(0, 0, 4, 56, 3, soil)
        for indexj in 0..<5 {
            let j = CGFloat(indexj)
            for indexi in 0..<5 {
                let i = CGFloat(indexi)
                let x: CGFloat = -40 + i * 20 + CGFloat(Int(j) % 2) * 4
                let y: CGFloat = -40 + j * 20
                if abs(x) + abs(y) > 66 {
                    continue
                }
                let h: CGFloat = (on != 0 ? 12 + CGFloat(Int(i * 2 + j) % 3) * 6 : 7)
                box(x, y, 7, 3, 3, h, leaf)
                if on != 0 {
                    let c: Faces = (Int(i + j) % 2 != 0 ? A : B)
                    box(x, y, 7 + h, 8, 8, 6, c)
                    box(x, y, 13 + h, 3.4, 3.4, 2.4, (c == gold ? linen : gold))
                } else {
                    box(x, y, 14, 3.6, 3.6, 3.6, (Int(i + j) % 2 != 0 ? A : B))
                }
            }
        }
    }

    func eden1() {
        eden(1)
    }

    func eden2() {
        eden(2)
    }

    func eden3() {
        eden(3)
    }

    func eden4() {
        eden(4)
    }

    func eden5() {
        eden(5)
    }

    func eden6() {
        eden(6)
    }

    func edenLawn() {
        box(0, 0, 0, 63, 63, 1.4, lawn)
        for (x, y, a, b) in [
            (-40, 40, 14, 9), (42, -38, 12, 10), (46, 20, 9, 12), (14, 48, 13, 8), (50, 50, 8, 8),
            (-50, 6, 8, 12), (8, -50, 12, 8),
        ] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, 1.5, a, b, 0, seven.flat(E.leaf))
        }
    }

    func edenStream() {
        let P: [(CGFloat, CGFloat)] = [
            (-56, -56), (-46, -46), (-36, -36), (-26, -26), (-16, -16), (-6, -6), (4, 3), (14, 11),
            (24, 20),
        ]
        for (x, y) in P {
            seven.rd(x, y, 0, 12, 1, seven.flat(E.goldShade))
        }
        for (x, y) in P {
            seven.rd(x, y, 1.2, 9.4, 0.3, seven.flat(E.water))
        }
        for (i, (x, y)) in (P).enumerated() {
            if Int(i) % 2 != 0 {
                box(x, y, 1.7, 4, 0.9, 0.2, pearl)
            }
        }
    }

    func youngTree() {
        box(0, 0, 0, 7, 7, 46, wood)
        seven.rd(0, 0, 40, 34, 20, leaf)
        seven.rd(0, 0, 60, 26, 16, leaf)
        seven.rd(0, 0, 76, 15, 10, leaf)
        for (x, z) in [(-8, 46), (7, 51)] as [(CGFloat, CGFloat)] {
            box(x, 34, z, 2.6, 0.8, 5, linen)
            box(34, -x, z, 0.8, 2.6, 5, linen)
        }
    }

    func knowledgeTree() {
        seven.rd(0, 0, 0, 62, 4, lawn)
        for (x, y, a, b) in [(17, 2, 11, 5), (2, 17, 5, 11), (-15, 4, 10, 5), (4, -15, 5, 10)]
            as [(CGFloat, CGFloat, CGFloat, CGFloat)]
        {
            box(x, y, 4, a, b, 5, wood)
        }
        lifeTreeTop(0, 0, 4, 1.42, [clay, ripe])
        for (x, y, c) in [(-34, 34, ripe), (34, -30, ripe), (40, 16, gold), (10, 44, gold)]
            as [(CGFloat, CGFloat, Faces)]
        {
            box(x, y, 4, 2.6, 2.6, 5, leaf)
            box(x, y, 9, 4, 4, 4, c)
        }
    }

    func bedBuds() {
        bloomBed(0, young, linen)
    }

    func bedRose() {
        bloomBed(1, red, clay)
    }

    func bedGold() {
        bloomBed(1, gold, linen)
    }

    func bedPurple() {
        bloomBed(1, ripe, linen)
    }

    func edenDeer() {
        deer(-14, -22, 0)
        func b(
            _ i: CGFloat, _ j: CGFloat, _ z: CGFloat, _ a: CGFloat, _ c: CGFloat, _ h: CGFloat, _ f: Faces
        ) {
            box(24 + i, 34 + j, z, a, c, h, f)
        }
        for i in [-12, 11] as [CGFloat] {
            for j in [-5, 5] as [CGFloat] {
                b(i, j, 0, 2.2, 2.2, 22, dark)
            }
        }
        b(0, 0, 21, 17, 8, 16, wood)
        b(-3, 8, 23, 11, 0.4, 5, linen)
        b(15, 0, 33, 4.4, 4.4, 18, wood)
        b(20, 0, 48, 8, 5, 9, wood)
        b(27, 0, 48, 2, 4, 5, dark)
        for j in [-6, 6] as [CGFloat] {
            b(14, j, 54, 2, 3, 4, wood)
        }
    }

    func gentleLion() {
        let c: Faces = (E.goldDome, E.goldShade, E.goldShine)
        seven.rd(0, 0, 0, 70, 3, lawn)
        box(-46, -2, 3, 14, 3, 5, c)
        box(-58, -2, 3, 4, 4.6, 7, dark)
        box(-16, -8, 3, 34, 16, 26, c)
        box(-30, 10, 3, 13, 6, 10, c)
        box(20, -8, 6, 9, 21, 42, wood)
        box(28, -8, 3, 6, 18, 50, dark)
        box(22, -8, 48, 7, 14, 6, wood)
        for y in [-23, 7] as [CGFloat] {
            box(31, y, 44, 3, 4, 8, c)
        }
        box(37, -8, 14, 7, 13, 28, c)
        box(47, -8, 14, 5, 8, 12, linen)
        box(52.2, -8, 21, 0.6, 4, 4, hole)
        for y in [-15, -1] as [CGFloat] {
            box(44.2, y, 30, 0.6, 2.4, 5, hole)
        }
        for y in [-20, 6] as [CGFloat] {
            box(42, y, 3, 14, 5, 7, c)
        }
        ten.lamb(-8, 36, 1.1)
        box(26, 40, 3, 2.6, 2.6, 5, leaf)
        box(26, 40, 8, 4, 4, 4, red)
    }

    func edenElephant() {
        let c: Faces = (E.stone, E.stoneShade, E.wallTop)
        let k: Faces = seven.flat(E.goldShade)
        for x in [-36, 10] as [CGFloat] {
            for y in [-15, 15] as [CGFloat] {
                box(x, y, 0, 9, 8, 34, c)
                box(x + 9.1, y, 0, 0.4, 6, 4, k)
            }
        }
        box(-53, 0, 40, 2, 2.4, 24, c)
        box(-12, 0, 30, 40, 24, 44, c)
        box(-12, 0, 74, 32, 18, 7, c)
        box(24, -22, 44, 5, 6, 34, c)
        box(38, 0, 48, 18, 18, 36, c)
        box(38, 0, 84, 13, 13, 5, c)
        box(24, 23, 42, 12, 4, 38, c)
        box(24, 27.2, 46, 8, 0.5, 28, peach)
        box(60, 0, 46, 6, 6, 24, c)
        box(62, 0, 16, 5, 5, 32, c)
        box(69, 0, 12, 8, 5, 7, c)
        for y in [-10, 10] as [CGFloat] {
            box(62, y, 44, 8, 2.4, 4, linen)
        }
        box(48, 18.4, 66, 2.4, 0.5, 5, hole)
        box(76, 0, 16, 3, 3, 9, leaf)
    }

    func edenGiraffe() {
        let c: Faces = (E.goldDome, E.goldShade, E.goldShine)
        for x in [-26, 14] as [CGFloat] {
            for y in [-9, 9] as [CGFloat] {
                box(x, y, 0, 4.4, 4.4, 5, dark)
                box(x, y, 5, 3.6, 3.6, 62, c)
            }
        }
        box(-36, 0, 52, 1.8, 1.8, 28, dark)
        box(-6, 0, 64, 29, 14, 28, c)
        for (x, z) in [(-26, 70), (-12, 80), (4, 69), (14, 82), (-4, 86)] as [(CGFloat, CGFloat)] {
            box(x, 14.2, z, 5, 0.5, 6, wood)
        }
        for (i, (x, z))
            in ([(18, 88), (21, 104), (24, 120), (27, 136), (30, 152), (33, 168)] as [(CGFloat, CGFloat)])
            .enumerated()
        {
            box(x - 8, 0, z + 2, 2.4, 2.6, 15, wood)
            box(x, 0, z, 7.4, 7, 17, c)
            box(x + (Int(i) % 2 != 0 ? 2 : -2), 7.2, z + 5, 3, 0.5, 6, wood)
        }
        box(42, 0, 182, 15, 8, 14, c)
        box(59, 0, 182, 4, 6.6, 9, linen)
        for y in [-4, 4] as [CGFloat] {
            box(34, y, 196, 1.6, 1.6, 9, c)
            box(34, y, 205, 2.4, 2.4, 4, dark)
        }
        for y in [-10, 10] as [CGFloat] {
            box(31, y, 190, 3, 4, 4, c)
        }
        box(46, 8.4, 189, 2, 0.5, 4, hole)
    }

    func edenDoves() {
        seven.rd(0, 0, 0, 46, 4, lawn)
        box(-6, -6, 4, 20, 16, 14, rock)
        box(8, 10, 4, 13, 11, 8, wall)
        ten.dove(-8, -6, 18, 1.6)
        ten.dove(14, 12, 12, 1.4)
        ten.dove(-24, 30, 4, 1.3)
    }

    func edenDucks() {
        seven.rd(0, 0, 0, 74, 3, lawn)
        seven.rd(0, 0, 3.2, 64, 0, seven.flat(E.waterShine))
        seven.rd(0, 0, 3.5, 56, 0, seven.flat(E.water))
        for (x, y, q, c) in [(-16, -18, 1.2, white), (16, 4, 1.2, white), (-20, 28, 0.8, gold)]
            as [(CGFloat, CGFloat, CGFloat, Faces)]
        {
            func b(
                _ i: CGFloat, _ j: CGFloat, _ z: CGFloat, _ a: CGFloat, _ d: CGFloat, _ h: CGFloat,
                _ f: Faces
            ) {
                box(x + i * q, y + j * q, 4 + z * q, a * q, d * q, h * q, f)
            }
            b(0, 0, 0, 15, 9, 10, c)
            b(-15, 0, 6, 4, 5, 7, c)
            b(12, 0, 10, 4.4, 4.4, 18, c)
            b(15, 0, 26, 7, 5.4, 8, c)
            b(23.4, 0, 27, 3, 3, 3, clay)
            b(17, 5.6, 30, 1.2, 0.3, 2, hole)
        }
        for (x, y) in [(34, -28), (36, 34)] as [(CGFloat, CGFloat)] {
            seven.rd(x, y, 4, 10, 1, leaf)
            box(x, y, 5, 4, 4, 4, red)
            box(x, y, 9, 2, 2, 2, gold)
        }
        for (x, y, h) in [(-52, -6, 34), (-48, 6, 26), (6, -52, 30)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 3, 1.8, 1.8, h, leaf)
            box(x, y, 3 + h, 2.6, 2.6, 9, wood)
        }
    }

    func edenButterflies() {
        for (x, y, z, c) in [
            (-34, 0, 66, ripe), (0, -14, 104, clay), (30, 10, 76, gold), (4, 30, 44, linen),
        ] as [(CGFloat, CGFloat, CGFloat, Faces)] {
            box(x - 8, y, z + 2, 6, 1.2, 11, c)
            box(x - 6, y, z - 5, 4, 1.2, 7, c)
            box(x, y, z - 5, 1.6, 1.8, 19, dark)
            box(x + 8, y, z + 2, 6, 1.2, 11, c)
            box(x + 6, y, z - 5, 4, 1.2, 7, c)
        }
        for (x, y, c) in [(-26, 14, red), (6, 34, ripe), (24, -8, gold)] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 0, 2.6, 2.6, 16, leaf)
            box(x, y, 16, 6, 6, 6, c)
        }
    }

    func fourRivers() {
        let P: [(CGFloat, CGFloat)] = [(-56, -56), (-46, -46), (-36, -36)]
        let A: [(CGFloat, CGFloat)] = [
            (-24, -38), (-10, -42), (4, -46), (17, -48), (29, -50), (41, -52), (50, -53),
        ]
        let B: [(CGFloat, CGFloat)] = [
            (-24, -22), (-10, -14), (6, -10), (20, -2), (34, 4), (48, 6), (62, 4),
        ]
        let C: [(CGFloat, CGFloat)] = [(-22, -10), (-14, 4), (-10, 18), (-2, 32), (4, 46), (6, 62)]
        let D: [(CGFloat, CGFloat)] = [
            (-38, -24), (-42, -10), (-46, 4), (-48, 17), (-50, 29), (-52, 41), (-53, 50),
        ]
        let L: [(CGFloat, CGFloat)] = P + A + B + C + D
        for (x, y) in L {
            seven.rd(x, y, 0, 12, 1, seven.flat(E.goldShade))
        }
        for (x, y) in L {
            seven.rd(x, y, 1.2, 9.4, 0.3, seven.flat(E.water))
        }
        for (i, (x, y)) in (L).enumerated() {
            if Int(i) % 2 != 0 {
                box(x, y, 1.7, 4, 0.9, 0.2, pearl)
            }
        }
    }
}
