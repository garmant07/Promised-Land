import SwiftUI

extension BatchTwelveArt {

    func sheafAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        box(x, y, z, (7 * s), (7 * s), (16 * s), gold)
        box(x, y, (z + (16 * s)), (5 * s), (5 * s), (4 * s), clay)
        box(x, y, (z + (20 * s)), (8 * s), (8 * s), (9 * s), gold)
        for (i, j, h) in ([(-6, -6, 9), (6, -6, 12), (-6, 6, 11), (0, 0, 15), (6, 6, 8)] as [(CGFloat, CGFloat, CGFloat)]) {
            box((x + (i * s)), (y + (j * s)), (z + (29 * s)), (2.6 * s), (2.6 * s), (h * s), (E.goldShine, E.goldDome, E.foam))
        }
    }

    func tent8(_ n: CGFloat) {
        box(0, 0, 0, 63, 32, 5, rock)
        box(0, 2, 5, 59, 27, 1, seven.flat(E.wallTop))
        let H: CGFloat = ((n > 1) ? 64 : 16)
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box((-52.5 + (i * 15)), -26, 5, 6.6, 3, 4, bronze)
            if ((n > 1) || (i.truncatingRemainder(dividingBy: 2) == 0)) {
                box((-52.5 + (i * 15)), -26, 9, ((n > 1) ? 7.3 : 2.4), 2, (H - 4), ((n > 1) ? gold : wood))
            }
        }
        for j in stride(from: CGFloat(0), to: 3, by: 1) {
            box(-59, (-17 + (j * 17)), 5, 3, 7, 4, bronze)
            if (n > 1) {
                box(-59, (-17 + (j * 17)), 9, 2, 8.3, (H - 4), gold)
            }
        }
        if (n > 1) {
            for z in ([24, 46] as [CGFloat]) {
                box(0, -23.6, z, 58, 0.6, 2.4, shine)
            }
        }
        if (n > 3) {
            for y in ([-12, 14] as [CGFloat]) {
                box(-40, y, 16, 17, 1.2, 1.6, shine)
            }
            box(-40, 1, 10, 11, 9, 13, gold)
            box(-40, 1, 23, 12, 10, 2, shine)
            for x in ([-48, -32] as [CGFloat]) {
                box(x, 1, 25, 2.4, 4, 9, gold)
                box((x + ((x < -40) ? 4 : -4)), 1, 33, 5, 5, 2, shine)
            }
            box(-19, 0, 6, 1.2, 24, 60, ripe)
            for z in ([14, 54] as [CGFloat]) {
                box(-17.6, 0, z, 0.4, 23, 2.4, gold)
            }
        }
        if (n > 5) {
            let X: CGFloat = 6
            let Y: CGFloat = -14
            box(X, Y, 6, 7, 5, 3, gold)
            box(X, Y, 9, 1.6, 1.6, 30, gold)
            for o in ([6, 12, 18] as [CGFloat]) {
                box(X, Y, (16 + ((18 - o) * 0.7)), o, 1.4, 2.2, gold)
                for s in ([-1, 1] as [CGFloat]) {
                    box((X + (s * o)), Y, (18 + ((18 - o) * 0.7)), 1.3, 1.3, (22 - ((18 - o) * 0.7)), gold)
                }
            }
            for i in stride(from: CGFloat(-3), through: 3, by: 1) {
                box((X + (i * 6)), Y, 40, 2, 2, 2.4, gold)
                box((X + (i * 6)), Y, 42.4, 1.2, 1.2, 5, clay)
            }
            box(-6, 8, 6, 5, 5, 20, gold)
            box(-6, 8, 26, 6.4, 6.4, 3, shine)
            seven.rd(-6, 8, 29, 3.6, 6, white)
            seven.rd(-7, 7, 36, 2.6, 6, white)
            for x in ([20, 44] as [CGFloat]) {
                box(x, 10, 6, 1.6, 1.6, 14, gold)
            }
            box(32, 8, 20, 15, 8, 3, gold)
            for x in ([25, 38] as [CGFloat]) {
                for i in stride(from: CGFloat(0), to: 3, by: 1) {
                    box(x, 8, (23 + (i * 4)), 5, 6, 3.6, (E.goldShade, E.woodLight, E.goldDome))
                }
            }
        }
        if (n > 2) {
            for x in ([-58, -19, 20, 58] as [CGFloat]) {
                box(x, 29, 5, 3.4, 3.4, 4, bronze)
                box(x, 29, 9, 2.2, 2.2, 60, gold)
            }
        } else {
            for x in ([-58, 58] as [CGFloat]) {
                box(x, 29, 5, 3, 3, 4, bronze)
            }
        }
        if (n > 2) {
            for y in ([-24, 0] as [CGFloat]) {
                box(59, y, 9, 2.2, 2.2, 60, gold)
            }
        }
        if (n > 7) {
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box(60.6, (-19 + (i * 10)), 9, 1, 5, 58, ((i == 2) ? ripe : linen))
            }
        }
        if (n > 2) {
            box(0, 29, 66, 60, 2, 3, shine)
        }
        if (n > 4) {
            box(0, 1, 69, 62, 32, 4, linen)
            if (n < 7) {
                for i in stride(from: CGFloat(0), to: 7, by: 1) {
                    box((-54 + (i * 18)), 33.4, 62, 6, 0.8, 9, linen)
                }
            }
        }
        if (n > 6) {
            box(0, 1, 73, 63, 33, 5, dark)
            box(0, 1, 78, 63, 32, 5, wood)
            box(0, 1, 83, 60, 29, 3, (E.wood, E.woodDark, E.woodLight))
            for i in stride(from: CGFloat(0), to: 7, by: 1) {
                box((-54 + (i * 18)), 34.4, 60, 8.6, 0.8, 18, linen)
            }
            for x in ([-58, -19, 20] as [CGFloat]) {
                box((x + 3), 33, 14, 4, 1.2, 46, linen)
                box((x + 3), 34.4, 32, 4.6, 0.6, 3, gold)
            }
        }
        if (n > 7) {
            eleven.cloud(-28, -4, 92, 1.25)
            eleven.cloud(12, 4, 96, 0.9)
            ten.flame(-24, -2, 112, 1.4)
        }
    }

    func bronzeAltar(_ on: CGFloat) {
        box(0, 0, 0, 50, 50, 5, rock)
        for i in stride(from: CGFloat(0), to: 3, by: 1) {
            box((48 - (i * 7)), 0, 5, 4, 16, (6 + (i * 6)), rock)
        }
        box(-6, 0, 5, 34, 34, 40, bronze)
        for k in stride(from: CGFloat(-24), through: 24, by: 12) {
            box((-6 + k), 34.4, 8, 2, 0.5, 30, seven.flat(E.woodLight))
            box(28.4, k, 8, 0.5, 2, 30, seven.flat(E.wood))
        }
        box(-6, 0, 45, 38, 38, 5, (E.woodLight, E.wood, E.goldDome))
        box(-6, 0, 50, 31, 31, 0.4, hole)
        for (i, j) in ([(-34, -34), (34, -34), (-34, 34)] as [(CGFloat, CGFloat)]) {
            box((-6 + i), j, 50, 4, 4, 12, gold)
        }
        for (x, y) in ([(-16, -14), (4, -12), (-10, 8), (8, 12)] as [(CGFloat, CGFloat)]) {
            box((x - 4), y, 50.4, 14, 4, 5, wood)
        }
        if on != 0 {
            ten.flame(-18, -14, 55, 1.8)
            ten.flame(6, -12, 55, 1.6)
            ten.flame(-14, 12, 55, 1.5)
            ten.flame(-4, 0, 56, 2.6)
        }
        box(28, 34, 50, 4, 4, 12, gold)
    }

    func basin(_ on: CGFloat) {
        seven.rd(0, 0, 0, 48, 6, rock)
        if on != 0 {
            seven.rd(0, 0, 6.2, 34, 0, seven.flat(E.waterShine))
        }
        seven.rd(0, 0, 6.3, 24, 8, bronze)
        seven.rd(0, 0, 14, 11, 22, bronze)
        seven.rd(0, 0, 36, 26, 7, bronze)
        seven.rd(0, 0, 43, 38, 10, bronze)
        seven.rd(0, 0, 53, 41, 4, gold)
        seven.rd(0, 0, 57.2, 35, 0, (on != 0 ? seven.flat(E.water) : hole))
        if on != 0 {
            for (x, y) in ([(-12, -6), (8, 8)] as [(CGFloat, CGFloat)]) {
                box(x, y, 57.4, 9, 1.4, 0.3, pearl)
            }
        }
    }

    func linenWall(_ v: CGFloat) {
        func b(_ p: CGFloat, _ q: CGFloat, _ z: CGFloat, _ a: CGFloat, _ c: CGFloat, _ h: CGFloat, _ f: Faces) {
            if v != 0 {
                box(q, p, z, c, a, h, f)
            } else {
                box(p, q, z, a, c, h, f)
            }
        }
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            b((-47 + (i * 31.4)), 0, 6, 14.6, 1, 34, linen)
            b((-47 + (i * 31.4)), 1.2, 13, 14.6, 0.4, 2, seven.flat(E.clothShade))
        }
        b(0, 0, 39, 62.6, 1.6, 2.4, wood)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            let p: CGFloat = (-62 + (i * 31))
            b(p, 1, 0, 4, 4, 5, bronze)
            b(p, 1, 5, 2.2, 2.2, 38, wood)
            b(p, 1, 43, 3, 3, 4, gold)
        }
    }

    func drawLeviticus(_ sprite: CodeSprite) {
        switch sprite {
        case .tabernacle1:
            tent8(1)
        case .tabernacle2:
            tent8(2)
        case .tabernacle3:
            tent8(3)
        case .tabernacle4:
            tent8(4)
        case .tabernacle5:
            tent8(5)
        case .tabernacle6:
            tent8(6)
        case .tabernacle7:
            tent8(7)
        case .tabernacle8:
            tent8(8)
        case .courtFloor:
            box(0, 0, 0, 63.6, 63.6, 1, (E.goldShade, E.goldShade, E.wallTop))
            box(0, -2, 1.1, 61, 9, 0, seven.flat(E.goldShine))
            for (x, y) in ([(-42, 38), (-10, 46), (24, 34), (44, -34), (8, -44), (-34, -48), (46, 46)] as [(CGFloat, CGFloat)]) {
                box(x, y, 1.1, 6, 4, 0, seven.flat(E.goldShine))
            }
        case .courtWallU:
            linenWall(0)
        case .courtWallV:
            linenWall(1)
        case .courtGate:
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                box(0, (-46.5 + (i * 31)), 6, 1.4, 15, 52, (((i == 1) || (i == 2)) ? ripe : linen))
            }
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                for z in ([18, 38] as [CGFloat]) {
                    box(1.8, (-46.5 + (i * 31)), z, 0.5, 15, 3, gold)
                }
            }
            box(0, 0, 58, 1.8, 62, 3, wood)
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box(1, (-62 + (i * 31)), 0, 4.4, 4.4, 5, bronze)
                box(1, (-62 + (i * 31)), 5, 2.6, 2.6, 58, wood)
                box(1, (-62 + (i * 31)), 63, 3.6, 3.6, 5, gold)
            }
        case .bronzeAltar1:
            bronzeAltar(0)
        case .bronzeAltar2:
            bronzeAltar(1)
        case .bronzeBasin1:
            basin(0)
        case .bronzeBasin2:
            basin(1)
        case .grainOffering:
            seven.rd(0, 0, 0, 50, 3, linen)
            seven.rd(-14, -12, 3, 22, 7, wood)
            seven.rd(-14, -12, 10, 24, 4, gold)
            seven.rd(-14, -12, 14.2, 19, 7, (E.goldShine, E.goldDome, E.foam))
            seven.rd(-14, -12, 21.4, 10, 5, (E.goldShine, E.goldDome, E.foam))
            seven.pot(24, -8, 3, 0.95, tile)
            for (x, y) in ([(-4, 26), (14, 24)] as [(CGFloat, CGFloat)]) {
                seven.rd(x, y, 3, 9, 4, (E.goldShade, E.woodLight, E.goldDome))
                seven.rd(x, y, 7.2, 5, 1.4, gold)
            }
        case .firstSheaf:
            sheafAt(-10, -10, 0, 2.3)
            sheafAt(30, 22, 0, 1.5)
        default: break
        }
    }
}
