import SwiftUI

extension BatchSixteenArt {

    // MARK: Ecclesiastes: the great sundial in its four-season garden, one hour stone for each chapter

    /// k: 0 spring, 1 summer, 2 autumn, 3 winter
    func seasonTree(_ x: G, _ y: G, _ z: G, _ k: G) {
        box(x, y, z, 3.6, 3.6, 22, k > 2 ? dark : wood)
        if k > 2 {
            for (i, j, h, l) in [(-7, 0, 20, 14), (7, 0, 24, 16), (0, -7, 26, 14), (0, 7, 18, 12)] as [(G, G, G, G)] {
                box(x + i, y + j, z + h, i != 0 ? 5 : 1.6, j != 0 ? 5 : 1.6, 2.4, dark)
                box(x + i * 1.7, y + j * 1.7, z + h, 1.4, 1.4, l, dark)
            }
            box(x, y, z + 22, 2, 2, 24, dark)
            for (i, j, h) in [(-12, 0, 34), (0, -12, 40), (0, 0, 46), (12, 0, 40), (0, 12, 30)] as [(G, G, G)] {
                box(x + i, y + j, z + h, 2.4, 2.4, 2.6, snowy)
            }
            for (i, j, h) in [(-7, 0, 22.4), (7, 0, 26.4), (0, 7, 20.4)] as [(G, G, G)] {
                box(x + i, y + j, z + h, i != 0 ? 5 : 1.8, j != 0 ? 5 : 1.8, 1.2, snowy)
            }
            return
        }
        let c: Faces = ([(E.foam, red.2, E.foam), leaf, (E.goldDome, E.goldShade, E.goldShine)] as [Faces])[Int(k)]
        let d: Faces = [white, gold, clay][Int(k)]
        rd(x, y, z + 20, 18, 10, c)
        rd(x, y, z + 30, 15, 9, c)
        rd(x, y, z + 39, 9, 6, c)
        for (i, q) in [(-6, 23), (5, 27)] as [(G, G)] {
            box(x + i, y + 18, z + q, 2.4, 0.7, 4.4, k != 0 ? d : red)
            box(x + 18, y + i, z + q + 1, 0.7, 2.4, 4.4, k != 0 ? d : red)
        }
        box(x - 2, y + 15, z + 33, 2.2, 0.7, 4, k != 0 ? d : red)
    }

    func sundialGarden(_ n: G) {
        rd(0, 0, 0, 84, 4, n > 1 ? lawn : sandy)
        // four beds, one for each season, going round with the sun
        func bed(_ x: G, _ y: G, _ c: Color) {
            box(x, y, 4, 15, 15, 4, rock)
            box(x, y, 8, 13, 13, 0.4, flat(c))
        }
        let A: [(G, G, G, G)] = [(-26, -66, 3, 5), (46, -46, 1, 3), (-46, 46, 0, 2)]
        for (x, y, k, m) in byDepth(A, { ($0.0, $0.1) }) {
            bed(x, y, n < m ? E.goldShade : k > 2 ? E.foam : k < 1 ? E.bush : E.leafShade)
            if n >= m {
                if n < m + 3 && k < 3 {
                    box(x, y, 8.4, 2, 2, 12, wood)
                    rd(x, y, 18, 9, 9, k != 0 ? leaf : (E.foam, red.2, E.foam))
                } else {
                    seasonTree(x, y, 8.4, k)
                }
            }
            if n >= m + 3 {
                for (i, j) in [(-10, 10), (10, 10), (10, -10)] as [(G, G)] {
                    if k > 2 {
                        box(x + i, y + j, 8.4, 3, 3, 2.6, snowy)
                    } else {
                        flowerAt(x + i, y + j, 8.4, k != 0 ? ripe : red)
                    }
                }
            }
        }
        // paths in from the four sides
        if n > 2 {
            for (u, v) in [(0, 1), (1, 0)] as [(G, G)] {
                for i in idx(3) {
                    box(u * (64 - i * 2) + (v != 0 ? -9 + i * 9 : 0), v * (64 - i * 2) + (u != 0 ? -9 + i * 9 : 0), 4, 3.6, 3.6, 0.8, rock)
                }
            }
        }
        // the round terrace
        rd(0, 0, 4, 54, 6, rock)
        rd(0, 0, 10, 50, 5, wall)
        rd(0, 0, 15, 46, 1, flat(n > 5 ? E.goldShine : E.wallTop))
        if n > 5 { rd(0, 0, 16.1, 40, 0.2, flat(E.wallTop)) }
        rd(0, 0, 16.4, 19, 0.2, flat(n > 5 ? E.domeShine : E.stone))
        let z: G = 16.6
        if n > 5 {
            let ring: [Color] = [red.2, E.bush, E.goldDome, E.waterShine]
            let pick: [Int] = [3, 1, 2, 0]
            for i in idx(24) {
                let u = (i / 24 * 360 - 135) * G.pi / 180
                box(cos(u) * 32, sin(u) * 32, 16.3, 3, 3, 0.2, flat(ring[pick[Int(floor(rem(i + 3, 24) / 6))]]))
            }
        }
        // the shadow, moving on one hour with each chapter
        let t0 = (-20 + n * 15.5) * G.pi / 180
        if n > 1 {
            for i in idx(9) {
                box(cos(t0) * (4 + i * 3.6), sin(t0) * (4 + i * 3.6), z, 2.6, 2.6, 0.2, flat(E.stoneShade))
            }
        }
        // twelve hour stones
        var T: [(G, G, G)] = []
        for i in idx(12) {
            let u = (i / 12 * 360 - 135) * G.pi / 180
            T.append((cos(u) * 45, sin(u) * 45, i))
        }
        func fin() { // the pointer
            if n < 2 {
                box(0, 0, z, 6, 6, 8, rock)
                return
            }
            box(0, 0, z, 20, 5, 3.4, rock)
            let m: G = n > 6 ? 10 : n > 3 ? 7 : 4
            for i in idx(m) {
                let x = 16 - i * 3.4
                box(x, 0, z + 3.4, 1.7, 2.6, (i + 1) * 8.2, n > 4 ? gold : woodL)
            }
            if n > 6 {
                box(-14.6, 0, z + 3.4, 1.8, 3.6, 86, gold)
                rd(-14.6, 0, z + 89, 8, 4, rock)
                if n > 10 {
                    box(-14.6, 0, z + 93, 2, 2, 5, gold)
                    ringXZ(-14.6, 0, z + 111, 17, 12, 2, [gold])
                    disc(-14.6, 0, z + 98, 13, 2, gold)
                    disc(-14.6, 2.2, z + 102.4, 8.6, 0.6, shine)
                } else {
                    rd(-14.6, 0, z + 93, 8, 10, gold)
                }
            }
        }
        func S0(_ x: G, _ y: G, _ i: G) {
            if i >= n {
                box(x, y, z, 4, 4, 2, rock)
            } else {
                let big = rem(i, 3) == 0
                box(x, y, z, big ? 5 : 4, big ? 5 : 4, big ? 17 : 11, big ? linen : wall)
                box(x, y, z + (big ? 17 : 11), big ? 5.8 : 4.8, big ? 5.8 : 4.8, 3, gold)
                if n > 11 && big { flame(x, y, z + 20, 0.6) }
            }
        }
        var stones: [Piece] = T.map { q in (q.0, q.1, { S0(q.0, q.1, q.2) }) }
        stones.append((0, 0, fin))
        pile(stones)
        // summer into autumn: the front of the garden
        if n > 3 {
            box(44, 44, 4, 15, 15, 4, rock)
            box(44, 44, 8, 13, 13, 0.4, flat(E.goldShade))
            if n < 7 {
                for i in idx(3) {
                    for j in idx(3) {
                        box(36 + i * 8, 36 + j * 8, 8.4, 1.4, 1.4, 5, n > 5 ? leaf : young)
                    }
                }
            } else {
                for (x, y) in [(37, 37), (50, 37), (37, 50)] as [(G, G)] {
                    sheafAt(x, y, 8.4, 0.5)
                }
                rd(50, 50, 8.4, 6, 5, clay)
                rd(50, 50, 13.4, 4, 2, leaf)
            }
        }
        if n > 9 {
            for (x, y, c) in [(8, 72, red), (-12, 74, gold), (72, 8, ripe), (74, -12, red)] as [(G, G, Faces)] {
                flowerAt(x, y, 4, c)
            }
        }
    }

    /// The wind vane, turning round and round.
    func windVane() {
        rd(0, 0, 0, 40, 4, rock)
        rd(0, 0, 4, 28, 5, wall)
        box(0, 0, 9, 4, 4, 70, wood)
        rd(0, 0, 40, 7, 3, gold)
        for (a, b) in [(17, 1.4), (1.4, 17)] as [(G, G)] {
            box(0, 0, 60, a, b, 2.4, gold)
        }
        for (i, j, c) in [(-17, 0, red), (0, -17, royalB), (17, 0, purple), (0, 17, clay)] as [(G, G, Faces)] {
            box(i, j, 57, 3, 3, 8, c)
        }
        box(0, 0, 79, 2.4, 2.4, 16, gold)
        box(0, 0, 95, 26, 1.6, 3, gold)
        box(24, 0, 92, 2.4, 1.8, 9, gold)
        box(28, 0, 94.4, 2.4, 1.8, 4.4, shine)
        for i in idx(3) {
            box(-18 - i * 5, 0, 92 - i * 1, 3, 1.6, 10 + i * 2, rem(i, 2) != 0 ? linen : red)
        }
        // a dove on top
        box(0, 0, 98, 7, 4, 6, white)
        box(6, 0, 102, 3.4, 3, 6, white)
        box(9.8, 0, 104, 1.4, 1, 1.4, gold)
        box(-8, 0, 100, 4, 2.6, 3, linen)
    }

    /// A quiet bench under a small tree.
    func quietBench() {
        rd(0, 0, 0, 60, 3, lawn)
        box(0, 16, 3, 34, 10, 0.5, wall)
        box(-24, -24, 3, 5, 5, 44, wood)
        rd(-24, -24, 40, 30, 14, leaf)
        rd(-24, -24, 54, 24, 12, leaf)
        rd(-24, -24, 66, 14, 8, leaf)
        for x in [-20, 24] as [G] {
            box(x, 6, 3, 4, 8, 12, rock)
        }
        box(2, 6, 15, 32, 9, 4, wall)
        box(2, -2.4, 19, 32, 1.8, 16, wood)
        box(2, -0.4, 22, 30, 0.4, 3, woodL)
        box(2, -0.4, 29, 30, 0.4, 3, woodL)
        box(-16, 6, 19, 7, 6.4, 4, purple)
        rd(18, 7, 19, 5, 3, clay)
        box(18, 7, 22, 2, 2, 3, ripe)
        for (x, y, c) in [(44, -6, red), (40, 26, gold), (-36, 30, ripe)] as [(G, G, Faces)] {
            flowerAt(x, y, 3, c)
        }
    }

    /// Gardens and pools: the long pool that waters the trees.
    func longPool() {
        box(0, 0, 0, 63, 40, 3, lawn)
        box(0, 0, 3, 52, 27, 7, rock)
        box(0, 0, 10, 53, 28, 2, wall)
        box(0, 0, 12.1, 46, 21, 0, flat(E.water))
        for (x, y, l) in [(-26, -8, 8), (8, 6, 10), (28, -10, 7), (-10, 12, 6)] as [(G, G, G)] {
            box(x, y, 12.3, l, 1, 0.2, pearl)
        }
        for (x, y) in [(-14, -2), (22, 10)] as [(G, G)] {
            rd(x, y, 12.3, 6, 1, leaf)
            box(x, y, 13.3, 2.6, 2.6, 3, x < 0 ? linen : red)
        }
        box(-53, 0, 3, 5, 12, 24, wall)
        box(-47.6, 0, 18, 1, 3, 4, gold)
        box(-45.6, 0, 12.2, 1.4, 2, 7, royalB)
        for (x, y, c) in [(-34, 34, red), (-12, 35, gold), (12, 35, ripe), (34, 34, red)] as [(G, G, Faces)] {
            flowerAt(x, y, 3, c)
        }
        for x in [-20, 8, 36] as [G] {
            box(x, -34, 3, 2, 2, 14, wood)
            rd(x, -34, 15, 10, 9, leaf)
            rd(x, -34, 24, 7, 6, leaf)
        }
    }

    /// A time to scatter stones and a time to gather them. n: 2 gathered.
    func gatherStones(_ n: G) {
        rd(0, 0, 0, 56, 3, n > 1 ? lawn : sandy)
        if n < 2 {
            let loose: [(G, G, G, Faces)] = [
                (-34, -20, 7, rock), (-10, -36, 6, wall), (14, -22, 8, rock), (36, -10, 6, wall),
                (-20, 4, 6, wall), (8, 8, 7, rock), (-32, 28, 7, rock), (2, 36, 6, wall), (28, 24, 7, rock),
            ]
            for (x, y, a, c) in byDepth(loose, { ($0.0, $0.1) }) {
                box(x, y, 3, a, a * 0.8, a * 0.9, c)
            }
            return
        }
        var k: G = 0
        let shades: [Faces] = [wall, rock, peach, linen]
        for r in idx(4) {
            let m = 4 - r
            for i in idx(m) {
                for j in idx(m) {
                    box(-(m - 1) * 9 + i * 18 - 4, -(m - 1) * 8 + j * 16 - 4, 3 + r * 11, 8.6, 7.6, 10.6, shades[Int(rem(k * 3 + r, 4))])
                    k += 1
                }
            }
        }
        box(-4, -4, 47, 5, 4, 6, rock)
        flowerAt(38, 24, 3, gold)
        flowerAt(20, 40, 3, red)
    }

    /// A cord of three strands, holding fast between two posts.
    func threeCord() {
        rd(0, 0, 0, 52, 3, sandy)
        for x in [-40, 40] as [G] {
            box(x, 0, 3, 5, 5, 50, wood)
            box(x, 0, 53, 6.4, 6.4, 4, gold)
            box(x, 0, 34, 6, 6, 9, woodL)
        }
        let C: [Faces] = [purple, gold, red]
        for i in idx(24) {
            let t = i / 23
            let x = -34 + 68 * t
            let s = sin(t * G.pi) * 7
            let strands: [(G, G, Int)] = (0..<3).map { k in
                let p = t * G.pi * 6 + G(k) * 2.094
                return (cos(p) * 2.6, sin(p) * 3.4, k)
            }
            // sorted by the first value, keeping the listed order when two are equal
            let L = strands.enumerated().sorted { lhs, rhs in
                lhs.element.0 == rhs.element.0 ? lhs.offset < rhs.offset : lhs.element.0 < rhs.element.0
            }.map(\.element)
            for (y, z, k) in L {
                box(x, y, 37 - s + z, 1.8, 1.9, 4, C[k])
            }
        }
        rd(0, 24, 3, 13, 4, purple)
        rd(0, 24, 7, 10, 4, gold)
        rd(0, 24, 11, 8, 4, red)
        rd(0, 24, 15, 3, 0.3, hole)
    }

    /// Bread sent out across the water.
    func breadWaters() {
        rd(0, 0, 0, 70, 3, lawn)
        rd(0, 0, 3, 60, 1.4, rock)
        rd(0, 0, 4.5, 55, 0.4, flat(E.water))
        for (r, c) in [(34, E.waterShine), (29, E.water), (17, E.waterShine), (12, E.water)] as [(G, Color)] {
            rd(4, 4, 5, r, 0.05, flat(c))
        }
        func lf(_ x: G, _ y: G, _ z: G) {
            box(x, y, z, 8, 5.4, 4.4, (E.goldShade, E.woodLight, E.goldDome))
            for o in [-4, 0, 4] as [G] {
                box(x + o, y, z + 4.4, 0.9, 4, 0.5, shine)
            }
        }
        lf(4, 4, 5)
        lf(-22, -14, 5)
        lf(26, -20, 5)
        lf(-14, 30, 5)
        box(-50, 8, 3, 6, 14, 6, woodL)
        lf(-50, 2, 9)
        lf(-49, 14, 9)
        let reeds: [(G, G, G)] = [(-34, -42, 26), (-42, -34, 34), (50, -24, 28), (42, 30, 20)]
        for (x, y, h) in byDepth(reeds, { ($0.0, $0.1) }) {
            box(x, y, 3, 1.5, 1.5, h, leaf)
            box(x, y, 3 + h, 2.2, 2.2, 7, wood)
        }
    }

    /// The well with its wheel, the silver cord and the golden bowl.
    func wheelWell() {
        rd(0, 0, 0, 58, 3, lawn)
        rd(-4, -4, 3, 28, 15, rock)
        rd(-4, -4, 18, 30, 3, wall)
        rd(-4, -4, 21.1, 22, 0, flat(E.water))
        for y in [-34, 26] as [G] {
            box(-4, y, 3, 3.4, 3.4, 68, wood)
        }
        box(-4, -4, 68, 3.4, 34, 5, woodL)
        // wheel, face to the right
        func w(_ r: G, _ c: Faces, _ t: G) {
            for i in idx(16) {
                let a = i / 16 * 6.283
                box(-4, -4 + cos(a) * r, 52 + sin(a) * r, 2.2, t, t * 1.6, c)
            }
        }
        for i in idx(6) {
            let a = i / 6 * 3.1416
            for q in [-3, -2, -1, 0, 1, 2, 3] as [G] {
                box(-4, -4 + cos(a) * q * 4, 52 + sin(a) * q * 4, 1.6, 1.6, 2.6, woodL)
            }
        }
        w(15, wood, 3.2)
        box(-1.6, -4, 50, 1.4, 3.4, 6, gold)
        for i in idx(7) {
            box(-1, 11, 49 - i * 3.6, 0.9, 0.9, 3, silver)
        }
        rd(-1, 11, 16 + 4, 7, 3, gold)
        rd(-1, 11, 23, 9, 3, shine)
        box(38, 14, 3, 9, 9, 9, rock)
        rd(38, 14, 12, 8, 4, gold)
        rd(38, 14, 16, 10, 3, shine)
        pot(12, 42, 3, 0.7, tile)
    }

    /// All the streams run to the sea. k: 1 with green banks.
    func seaStreams(_ k: G) {
        let L: [[(G, G)]] = [
            [(-58, -50), (-48, -42), (-40, -32), (-31, -24), (-22, -15), (-12, -8)],
            [(56, -56), (47, -46), (40, -36), (31, -28), (22, -18), (12, -9)],
            [(-62, 4), (-51, 5), (-40, 3), (-29, 4), (-18, 4)],
        ]
        let all = L.flatMap { $0 }
        for (x, y) in all {
            rd(x, y, 0, 10, 1, k != 0 ? lawn : flat(E.goldShade))
        }
        rd(16, 20, 0, 44, 1, k != 0 ? lawn : flat(E.goldShade))
        rd(16, 20, 1.1, 40, 0.3, flat(E.goldShine))
        for (x, y) in all {
            rd(x, y, 1.1, 6.6, 0.4, flat(E.water))
        }
        rd(4, 4, 1.2, 14, 0.35, flat(E.water))
        rd(16, 20, 1.5, 35, 0.2, flat(E.water))
        for (r, c) in [(26, E.waterShine), (22, E.water)] as [(G, Color)] {
            rd(18, 22, 1.75, r, 0.02, flat(c))
        }
        for (i, p) in all.enumerated() {
            if i % 2 != 0 { box(p.0, p.1, 1.8, 2.6, 0.7, 0.1, pearl) }
        }
        for (x, y, l) in [(4, 14, 6), (26, 10, 5), (20, 34, 7), (34, 28, 5)] as [(G, G, G)] {
            box(x, y, 1.9, l, 0.8, 0.2, pearl)
        }
    }

    func drawEcclesiastes(_ sprite: CodeSprite) {
        switch sprite {
        case .sundialGarden1: sundialGarden(1)
        case .sundialGarden2: sundialGarden(2)
        case .sundialGarden3: sundialGarden(3)
        case .sundialGarden4: sundialGarden(4)
        case .sundialGarden5: sundialGarden(5)
        case .sundialGarden6: sundialGarden(6)
        case .sundialGarden7: sundialGarden(7)
        case .sundialGarden8: sundialGarden(8)
        case .sundialGarden9: sundialGarden(9)
        case .sundialGarden10: sundialGarden(10)
        case .sundialGarden11: sundialGarden(11)
        case .sundialGarden12: sundialGarden(12)
        case .windVane: windVane()
        case .seaStreams1: seaStreams(0)
        case .seaStreams2: seaStreams(1)
        case .longPool: longPool()
        case .gatherStones1: gatherStones(1)
        case .gatherStones2: gatherStones(2)
        case .threeCord: threeCord()
        case .quietBench: quietBench()
        case .breadWaters: breadWaters()
        case .wheelWell: wheelWell()
        default: break
        }
    }
}
