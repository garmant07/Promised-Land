import SwiftUI

extension BatchSevenArt {
    func gHouse(_ n: CGFloat) {
        let w: Faces = ((n > 2) ? lit : hole)
        func crate(_ x: CGFloat, _ y: CGFloat, _ c: Faces) {
            box(x, y, 5, 9, 8, 9, wood)
            box(x, y, 14, 10.5, 9.5, 3, gold)
            for (i, j) in [(-4, -4), (4, -4), (-4, 4), (4, 4)] as [(CGFloat, CGFloat)] {
                box((x + i), (y + j), 17, 3.8, 3.8, 6, c)
            }
        }
        box(-6, -6, 0, ((n > 1) ? 60 : 44), 50, 5, rock)
        roman(-18, -22, 5, 32, 26, 50, 20, w)
        if (n > 2) {
            box(-18, -22, 55, 18, 15, 34, wall)
            win(-26, -7, 70, 4.5, 13, lit)
            win(-10, -7, 70, 4.5, 13, lit)
            winR(0, -22, 70, 4.5, 13, lit)
            tiled(-18, -22, 89, 22, 19, 15)
        }
        if (n > 1) {
            roman(36, -30, 5, 17, 22, 42, 16, w)
            for x in [-46, -13, 20] as [CGFloat] {
                box(x, 18, 5, 2.5, 2.5, 44, wood)
            }
            if (n > 2) {
                crate(-30, 29, grape)
            }
            for x in [-46, -13, 20] as [CGFloat] {
                box(x, 40, 5, 2.5, 2.5, 44, wood)
            }
            for y in [18, 40] as [CGFloat] {
                box(-13, y, 49, 38, 2.2, 3, wood)
            }
            for i in stride(from: CGFloat(0), to: 8, by: 1) {
                box((-46 + (i * 9.5)), 29, 52, 2, 15, 3, woodL)
            }
            for (x, y, a) in [(-34, 24, 14), (-6, 32, 13), (16, 26, 10)] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, y, 55, a, 9, 7, leaf)
            }
            if (n > 2) {
                for x in [-38, -22, -4, 10] as [CGFloat] {
                    box(x, 43, 38, 3.5, 2, 11, grape)
                }
            }
        }
        if (n > 2) {
            crate(38, 8, clay)
            crate(42, 30, gold)
        } else {
            box(((n > 1) ? 38 : 20), 28, 5, 7, 7, 14, clay)
        }
    }

    func canopy(_ points: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]) {
        for (x, y, z, a, b, h) in points {
            box(x, y, z, a, b, h, leaf)
        }
    }

    func gardenBeds() {
        box(0, 0, 0, 63, 63, 2, (E.stoneShade, E.stoneShade, E.wallTop))
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            for j in [-2.8, 2.8] as [CGFloat] {
                box(j, ((i * 18) - 54), 2, 2.6, 7.5, 0.5, (((i + j) > 0) ? rock : flat(E.stone)))
            }
        }
        for x in [-34, 34] as [CGFloat] {
            for y in [-34, 34] as [CGFloat] {
                box(x, y, 2, 28, 28, 1.6, rock)
                box(x, y, 3.6, 26, 26, 1, soil)
                for i in stride(from: CGFloat(0), to: 4, by: 1) {
                    box(x, ((y - 18) + (i * 12)), 4.6, 23, 1.6, 0.5, flat(E.woodLight))
                }
            }
        }
    }

    func gardenHouse1() {
        gHouse(1)
    }

    func gardenHouse2() {
        gHouse(2)
    }

    func gardenHouse3() {
        gHouse(3)
    }

    func sapling() {
        box(12, -8, 0, 2.5, 2.5, 92, woodL)
        box(0, 0, 0, 4, 4, 64, wood)
        box(6, -4, 44, 8, 3, 4, linen)
        box(-12, 8, 46, 14, 12, 16, young)
        box(12, -4, 58, 16, 14, 20, young)
        box(0, 2, 76, 17, 16, 20, young)
        box(0, 0, 96, 9, 9, 12, young)
    }

    func pomegranateTree() {
        for (x, y) in [(-14, -6), (2, -10), (14, 2), (-2, 12)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 5, 5, 62, wood)
        }
        canopy([(-26, -24, 42, 34, 32, 46), (28, -24, 46, 32, 30, 42), (-24, 28, 36, 34, 28, 44), (30, 26, 40, 32, 28, 40), (0, -8, 86, 40, 36, 34), (2, 6, 118, 24, 22, 16)])
        let f: [(CGFloat, CGFloat)] = [(-48, 50), (-32, 64), (-12, 48), (6, 56)]
        fx(f, 57, 6.5, clay)
        fx(f.map { ($0.0, $0.1 + 13) }, 57, 2.4, gold)
        let g: [(CGFloat, CGFloat)] = [(24, 48), (46, 60)]
        fx(g, 55, 6.5, clay)
        fx(g.map { ($0.0, $0.1 + 13) }, 55, 2.4, gold)
        let h: [(CGFloat, CGFloat)] = [(2, 62), (22, 48), (42, 62)]
        fy(h, 63, 6.5, clay)
        fy(h.map { ($0.0, $0.1 + 13) }, 63, 2.4, gold)
        fx([(-14, 94), (14, 98)], 29, 6, clay)
    }

    func citronTree() {
        box(0, 0, 0, 13, 13, 10, wood)
        box(0, 0, 10, 9, 9, 60, wood)
        canopy([(0, 0, 62, 44, 42, 26), (-4, -4, 88, 50, 48, 34), (0, 0, 122, 40, 38, 28), (-2, -2, 150, 24, 22, 18)])
        fx([(-28, 66), (0, 62), (26, 68)], 43, 6, bronze)
        fx([(-42, 96), (-18, 104), (10, 94), (34, 104)], 45, 6.5, bronze)
        fy([(-26, 68), (6, 64)], 45, 6, bronze)
        fy([(-34, 100), (-6, 94), (22, 102)], 47, 6.5, bronze)
        fx([(-18, 130), (14, 128)], 39, 6, bronze)
        fy([(-14, 130), (14, 134)], 41, 6, bronze)
    }

    func apricotTree() {
        box(0, 0, 0, 16, 15, 10, wood)
        box(0, 0, 10, 11, 10, 46, wood)
        box(-24, 8, 46, 14, 8, 20, wood)
        box(26, 0, 44, 14, 8, 22, wood)
        canopy([(0, -30, 66, 58, 28, 28), (0, 28, 60, 62, 30, 28), (0, -4, 92, 46, 42, 24), (2, -6, 116, 26, 24, 14)])
        let a: Faces = (red.1, E.roofLight, red.2)
        fx([(-52, 66), (-38, 74), (-22, 64), (-6, 76), (10, 66), (26, 74), (42, 64), (54, 74)], 59, 4.8, a)
        fy([(4, 66), (18, 76), (34, 66), (48, 74)], 63, 4.8, a)
        fx([(-32, 98), (-12, 104), (10, 98), (30, 104)], 39, 4.8, a)
        fy([(-28, 98), (-8, 104), (14, 98)], 47, 4.8, a)
    }

    func almondTree() {
        box(0, 0, 0, 12, 12, 10, wood)
        box(-3, 2, 10, 8, 8, 54, dark)
        box(-22, 6, 56, 14, 6, 18, dark)
        box(16, -6, 52, 12, 6, 20, dark)
        let p: Faces = (red.0, red.1, E.foam)
        let q: Faces = (E.foam, E.cloth, E.foam)
        for (x, y, z, a, b, h, c) in [(-28, -22, 72, 28, 26, 30, p), (24, -28, 70, 28, 26, 32, q), (-26, 26, 66, 26, 24, 28, q), (26, 20, 64, 28, 26, 30, p), (0, -6, 104, 34, 30, 28, p), (-10, -12, 132, 20, 18, 18, q)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces)] {
            box(x, y, z, a, b, h, c)
        }
        fx([(-42, 72), (-26, 82), (-10, 70)], 50, 4, leaf)
        fx([(8, 68), (26, 80), (44, 70)], 46, 4, leaf)
        fx([(-34, 66), (-18, 74), (16, 66), (36, 82)], 50.5, 3.4, wood)
        fy([(2, 72), (20, 82), (36, 68)], 54, 3.6, wood)
        fx([(-20, 112), (12, 116)], 24, 4, wood)
    }

    func melonPatch() {
        for (x, y, a, b) in [(-34, -30, 26, 22), (22, -36, 30, 18), (-30, 24, 28, 24), (34, 14, 22, 28), (4, 46, 22, 14)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, 0, a, b, 9, leaf)
        }
        for (x, y) in [(-50, -40), (-20, -44), (6, -30), (46, -40), (-52, 8), (-8, 14), (50, 38), (-14, 48)] as [(CGFloat, CGFloat)] {
            box(x, y, 9, 8, 7, 8, young)
        }
        let mc: Faces = (E.goldDome, E.goldShade, E.goldDome)
        func melon(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
            rd(x, y, 4, (s * 0.8), (s * 0.35), mc)
            rd(x, y, (4 + (s * 0.35)), s, (s * 0.8), mc)
            rd(x, y, (4 + (s * 1.15)), (s * 0.75), (s * 0.35), mc)
            for i in [-0.45, 0, 0.45] as [CGFloat] {
                box((x + ((i * s) * 0.8)), ((y + s) + 0.3), (5 + (s * 0.35)), (s * 0.09), 0.6, (s * 0.8), flat(E.leafShade))
                box(((x + s) + 0.3), (y + ((i * s) * 0.8)), (5 + (s * 0.35)), 0.6, (s * 0.09), (s * 0.8), flat(E.leafShade))
            }
            box(x, y, (4 + (s * 1.5)), 1.8, 1.8, 7, wood)
        }
        melon(-22, -18, 19)
        melon(28, -20, 16)
        melon(-34, 30, 15)
        melon(14, 22, 21)
        box(44, 44, 0, 11, 8, 5, clay)
        box(44, 44, 5, 10, 7, 5, red)
        for x in [38, 44, 50] as [CGFloat] {
            box(x, 44, 10.2, 1, 1, 1, dark)
        }
    }

    func gardenGate() {
        for x in [-46, 46] as [CGFloat] {
            box(x, 0, 0, 15, 15, 7, rock)
            bricks(x, 0, 7, 12, 12, 74, 5, 2)
            box(x, 0, 81, 15, 15, 5, clay)
        }
        for (x, h) in [(-54, 30), (-38, 20), (54, 26)] as [(CGFloat, CGFloat)] {
            box(x, 14, 0, 4, 4, h, leaf)
        }
        box(-26, 26, 5, 2.5, 20, 58, wood)
        for z in [14, 48] as [CGFloat] {
            box(-23, 26, z, 0.8, 20, 4, dark)
        }
        box(26, 26, 5, 2.5, 20, 58, wood)
        for z in [14, 48] as [CGFloat] {
            box(29, 26, z, 0.8, 20, 4, dark)
        }
        for (x, z, a, h) in [(-46, 86, 17, 16), (-30, 96, 14, 18), (-10, 106, 14, 18), (12, 106, 14, 18), (32, 96, 14, 18), (48, 86, 17, 16)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, 0, z, a, 12, h, leaf)
        }
        for (x, z, c) in [(-50, 92, clay), (-32, 104, linen), (-12, 112, gold), (10, 116, clay), (30, 104, linen), (48, 92, gold)] as [(CGFloat, CGFloat, Faces)] {
            box(x, 13, z, 3.6, 2, 7, c)
        }
    }
}
