import SwiftUI

extension BatchTenArt {

    func lampBig(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ on: Bool) {
        func b(_ i: CGFloat, _ j: CGFloat, _ k: CGFloat, _ a: CGFloat, _ c: CGFloat, _ h: CGFloat, _ f: Faces) {
            box((x + (i * s)), (y + (j * s)), (z + (k * s)), (a * s), (c * s), (h * s), f)
        }
        func r(_ k: CGFloat, _ q: CGFloat, _ h: CGFloat, _ f: Faces) {
            seven.rd(x, y, (z + (k * s)), (q * s), (h * s), f)
        }
        b(-27, 0, 9, 3, 3.4, 16, tile)
        b(-22, 0, 23, 7, 3.4, 4, tile)
        b(-22, 0, 7, 6, 3.4, 4, tile)
        r(0, 11, 4, tile)
        r(4, 17, 6, tile)
        r(10, 20, 5, linen)
        r(15, 19, 6, tile)
        r(21, 13, 3, tile)
        r(24.2, 7, 0, hole)
        b(23, 0, 11, 9, 6.4, 8, tile)
        b(32, 0, 14, 6, 6.4, 8, tile)
        b(32, 0, 22, 4, 4, 0.3, hole)
        if on {
            flame((x + (32 * s)), y, (z + (22 * s)), (s * 1.7))
        }
    }

    func lampHill(_ n: CGFloat) {
        seven.rd(0, 0, 0, 80, 14, rock)
        seven.rd(-7, -7, 14, 64, 14, wall)
        seven.rd(-14, -14, 28, 48, 14, rock)
        for (x, y, z) in [(-34, 68, 4), (-14, 79.6, 6), (36, 60, 5), (60, 34, 4), (79.6, -12, 6)]
            as [(CGFloat, CGFloat, CGFloat)]
        {
            box(x, y, z, 5, 0.5, 4, stoneF)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(-14, (33 + (i * 5.6)), 0, 11, 3, (42 - (i * 4.6)), (CGFloat(Int(i) % 2) != 0 ? wall : linen))
        }
        if n > 1 {
            for (x, y, z) in eight.byDepth(
                [(36, -12, 28), (-40, 30, 28), (12, 30, 28), (52, 14, 14), (-46, 48, 14), (18, 56, 14)]
                    as [(CGFloat, CGFloat, CGFloat)], coordinates: { ($0.0, $0.1) })
            {
                box(x, y, z, 4, 4, 12, rock)
                box(x, y, (z + 12), 6, 6, 3, clay)
                if n > 1 {
                    flame(x, y, (z + 15), 0.62)
                }
            }
        }
        seven.rd(-14, -14, 42, 34, 5, wall)
        if n > 2 {
            for (x, y) in [(-48, -14), (-14, -48)] as [(CGFloat, CGFloat)] {
                seven.col(x, y, 47, 84, 4)
            }
        }
        seven.rd(-14, -14, 47, 17, 10, rock)
        seven.rd(-14, -14, 57, 23, 4, gold)
        lampBig(-19, -14, 61, 0.86, (n > 1))
        if n > 2 {
            for (x, y) in [(20, -14), (-14, 20)] as [(CGFloat, CGFloat)] {
                seven.col(x, y, 47, 84, 4)
            }
            let o: CGFloat = -14
            seven.rd(o, o, 131, 40, 6, rock)
            seven.rd(o, o, 137, 37, 5, gold)
            seven.rd(o, o, 142, 33, 10, ripe)
            seven.rd(o, o, 152, 29, 9, ripe)
            seven.rd(o, o, 161, 22, 8, ripe)
            seven.rd(o, o, 169, 13, 6, ripe)
            box(o, o, 175, 4, 4, 8, gold)
            box(o, o, 183, 9, 3, 4, gold)
            box(o, o, 179, 3, 3, 15, seven.flat(E.goldShine))
        }
    }

    func lampHill1() {
        lampHill(1)
    }

    func lampHill2() {
        lampHill(2)
    }

    func lampHill3() {
        lampHill(3)
    }

    func nightPath() {
        let P =
            [
                (-74, -25), (-56, -14), (-36, -12), (-14, -20), (6, -32), (28, -34), (46, -20), (48, 2), (34, 20),
                (26, 38), (38, 52), (56, 54),
            ] as [(CGFloat, CGFloat)]
        for (x, y) in P {
            seven.rd(x, y, 0, 25, 1.2, seven.flat(E.domeShade))
        }
        for (x, y) in P {
            seven.rd(x, y, 1.4, 19, 0.4, seven.flat(E.dome))
        }
        for i in [2, 5, 8, 11] as [CGFloat] {
            seven.rd(P[Int(i)].0, P[Int(i)].1, 2, 18, 0.3, seven.flat(E.goldDome))
        }
        for i in [2, 5, 8, 11] as [CGFloat] {
            seven.rd(P[Int(i)].0, P[Int(i)].1, 2.5, 11, 0.3, seven.flat(E.goldShine))
        }
        for (index, (x, y)) in (P).enumerated() {
            let i = CGFloat(index)
            if CGFloat(Int(i) % 3) != 2 {
                seven.rd(x, y, 2, 10, 0.6, seven.flat(E.domeShine))
            }
        }

    }

    func pathLamp() {
        seven.rd(0, 0, 0, 44, 6, rock)
        seven.rd(0, 0, 6, 30, 6, wall)
        box(0, 0, 12, 14, 14, 64, rock)
        for z in [26, 46] as [CGFloat] {
            box(0, 14.2, z, 8, 0.5, 5, stoneF)
        }
        for z in [34, 56] as [CGFloat] {
            box(14.2, 0, z, 0.5, 8, 5, seven.flat(E.goldShade))
        }
        box(0, 0, 76, 24, 24, 7, wall)
        lampBig(-6, 0, 83, 1.45, true)
    }

    func virtueSteps() {
        let C = [rock, linen, peach, gold, clay, ripe, (E.water, E.sea, E.waterShine), red] as [Faces]
        for i in stride(from: CGFloat(7), through: 0, by: -1) {
            box((56 - (i * 16)), 0, 0, 8, 30, (10 + (i * 11)), rock)
            box((56 - (i * 16)), 0, (10 + (i * 11)), 8.6, 32, 5, C[Int(i)])
            box((56 - (i * 16)), 30.4, 3, 5, 0.5, (4 + (i * 11)), seven.flat(E.stoneShade))
        }
        box(-56, 0, 92, 7, 7, 10, wall)
        flame(-56, 0, 102, 1.3)
    }

    func brightMountain() {
        let c =
            [(62, rock), (53, wall), (44, rock), (36, wall), (28, linen), (20, white), (12, white)]
            as [(CGFloat, Faces)]
        for (index, (r, k)) in (c).enumerated() {
            let i = CGFloat(index)
            seven.rd((-i * 1.5), (-i * 1.5), (i * 17), r, 17, k)
        }

        for (x, y, z) in [(36, 30, 17), (50, -10, 17), (-20, 44, 17), (8, 36, 34), (34, 2, 34)]
            as [(CGFloat, CGFloat, CGFloat)]
        {
            box(x, y, z, 6, 6, 8, leaf)
        }
        seven.rd(-10, -10, 119, 8, 6, seven.flat(E.goldShine))
        for (a, z) in [(0, 134), (-20, 130), (20, 130), (-34, 118), (34, 118)] as [(CGFloat, CGFloat)] {
            box((-10 + (a * 0.7)), (-10 - (a * 0.7)), z, 2.2, 2.2, (a != 0 ? 9 : 14), gold)
        }
        for i in stride(from: CGFloat(0), to: 6, by: 1) {
            box((-2 + (CGFloat(Int(i) % 2) * 9)), (62 - (i * 8)), (i * 14), 6, 3, 5, gold)
        }
    }

    func morningStar() {
        seven.rd(0, 0, 0, 42, 6, rock)
        seven.rd(0, 0, 6, 28, 6, ripe)
        box(0, 0, 12, 5, 5, 60, wood)
        box(0, 0, 40, 7, 7, 5, gold)
        box(0, 0, 72, 9, 6, 5, gold)
        for (index, w) in ([3, 5, 8, 12, 18, 38, 18, 12, 8, 5, 3] as [CGFloat]).enumerated() {
            let i = CGFloat(index)
            box(0, 0, (78 + (i * 8)), w, 5, 8.2, gold)
        }

        for (z, w) in [(94, 3), (102, 6), (110, 10), (118, 24), (126, 10), (134, 6), (142, 3)]
            as [(CGFloat, CGFloat)]
        {
            box(0, 5.2, z, w, 0.5, 8.2, seven.flat(((z == 118) ? E.foam : E.goldShine)))
        }

        for (x, z) in [(-26, 146), (26, 146), (-26, 92), (26, 92)] as [(CGFloat, CGFloat)] {
            box(x, 0, z, 3, 3, 6, gold)
        }
    }

    func drySpring() {
        seven.rd(0, 0, 0, 70, 6, rock)
        box(-18, -34, 6, 34, 12, 50, wall)
        box(-34, -34, 56, 14, 12, 14, rock)
        box(6, -34, 56, 10, 12, 7, rock)
        for (x, z) in [(-40, 14), (-22, 38), (4, 28), (-6, 12)] as [(CGFloat, CGFloat)] {
            box(x, -21.8, z, 6, 0.5, 5, stoneF)
        }
        box(-12, -18, 34, 5, 6, 5, clay)
        box(-12, -12, 35, 3, 0.6, 3, hole)
        seven.rd(0, 14, 6, 42, 14, rock)
        seven.rd(0, 14, 20.2, 35, 0, seven.flat(E.goldShade))
        for (x, y, a, b) in [(-10, 10, 14, 1), (4, 14, 1, 12), (12, 22, 12, 1), (-14, 20, 1, 9), (16, 6, 1, 8)]
            as [(CGFloat, CGFloat, CGFloat, CGFloat)]
        {
            box(x, y, 20.5, a, b, 0.3, seven.flat(E.woodDark))
        }
        box(50, -20, 6, 3, 3, 34, woodL)
        box(56, -20, 30, 7, 2, 3, woodL)
        box(44, -20, 24, 6, 2, 3, woodL)
        box(54, -20, 38, 2, 2, 9, woodL)
        seven.pot(-52, 22, 6, 0.8, tile)
        box(38, 50, 6, 9, 5, 5, clay)
        box(52, 42, 6, 5, 5, 4, clay)
    }

    func signpost() {
        seven.rd(0, 0, 0, 36, 6, rock)
        box(0, 0, 6, 5, 5, 134, wood)
        box(0, 0, 140, 7, 7, 5, gold)
        box(24, 3, 108, 32, 3, 18, woodL)
        box(58, 3, 111, 4, 3, 12, woodL)
        box(24, 6.2, 115, 20, 0.5, 3, dark)
        box(24, 6.2, 120, 14, 0.5, 2.4, dark)
        box(62, 3, 130, 1, 1, 1, wood)
        box(-24, 3, 78, 28, 3, 17, wood)
        box(-54, 3, 82, 4, 3, 9, wood)
        for (x, z) in [(-34, 84), (-20, 88)] as [(CGFloat, CGFloat)] {
            box(x, 6.2, z, 7, 0.5, 2.4, hole)
        }
        box(44, 3, 94, 1, 1, 14, wood)
        box(44, 3, 80, 7, 7, 14, lit)
        box(44, 3, 94, 8, 8, 3, clay)
        box(-20, 20, 6, 10, 8, 8, rock)
        box(20, 20, 6, 5, 5, 8, leaf)
        box(20, 20, 14, 3.4, 3.4, 4, ripe)
    }

    func sundial() {
        seven.rd(0, 0, 0, 58, 6, rock)
        seven.rd(0, 0, 6, 44, 6, wall)
        seven.rd(0, 0, 12, 24, 34, rock)
        for x in [-9, 9] as [CGFloat] {
            box(x, 24.2, 16, 2, 0.5, 26, stoneF)
        }
        seven.rd(0, 0, 46, 52, 8, wall)
        seven.rd(0, 0, 54.2, 44, 0, seven.flat(E.goldShine))
        seven.rd(0, 0, 54.6, 36, 0, seven.flat(E.wallTop))
        for i in stride(from: CGFloat(0), to: 12, by: 1) {
            let t: CGFloat = (((i / 12) * CGFloat.pi) * 2)
            box((cos(t) * 40), (sin(t) * 40), 54.8, 3, 3, 1, (CGFloat(Int(i) % 3) != 0 ? wood : clay))
        }
        box(14, 12, 55, 20, 5, 0.3, seven.flat(E.goldShade))
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-14 + (i * 4.6)), 0, 55, 2.4, 2.6, (46 - (i * 6.4)), bronze)
        }
    }

    func newEarth() {
        seven.rd(0, 0, 0, 72, 12, ripe)
        seven.rd(0, 0, 12, 76, 5, gold)
        seven.rd(0, 0, 17, 70, 3, (E.leafShade, E.leafShade, E.bush))
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box(
                (-44 + (i * 12)), ((14 + (CGFloat(Int(i) % 2) * 4)) + (i * 3)), 20.2, 7, 8, 0.3,
                seven.flat(E.water))
        }
        for i in stride(from: CGFloat(0), to: 13, by: 1) {
            let t: CGFloat = ((i / 12) * CGFloat.pi)
            box(
                (cos(t) * 56), -20, (20 + (sin(t) * 96)), 5, 3, 9,
                (CGFloat(Int(i) % 2) != 0 ? ripe : (E.dome, E.domeShade, E.dome)))
        }
        for (a, q) in [(2, 3), (4, 4), (6, 5), (8, 4), (10, 3)] as [(CGFloat, CGFloat)] {
            let t: CGFloat = ((a / 12) * CGFloat.pi)
            box((cos(t) * 56), -16, (22 + (sin(t) * 96)), q, 0.6, (q * 1.6), seven.flat(E.goldShine))
        }
        box(-10, -16, 20, 7, 7, 26, wood)
        seven.rd(-10, -16, 46, 26, 16, leaf)
        seven.rd(-10, -16, 62, 18, 12, leaf)
        for (x, z) in [(-22, 50), (-4, 54), (-14, 64)] as [(CGFloat, CGFloat)] {
            box(x, ((z > 60) ? 2 : 10), z, 4, 0.8, 6, gold)
        }
        for (x, y, c) in [
            (36, -20, red), (46, -2, gold), (-46, 0, red), (-20, 46, gold), (4, 54, ripe), (-40, 28, ripe),
        ] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 20, 3, 3, 6, leaf)
            box(x, y, 26, 5, 5, 5, c)
        }
    }
}
