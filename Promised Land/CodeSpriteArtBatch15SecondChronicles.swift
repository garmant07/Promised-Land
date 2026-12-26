import SwiftUI

extension BatchFifteenArt {

    func oxAt(_ x: G, _ y: G, _ z: G, _ d: G, _ s: G = 1) {
        func q(_ i: G, _ j: G, _ k: G, _ a: G, _ b: G, _ h: G, _ c: Faces) {
            (d != 0 ? box((x + (j * s)), (y + (i * s)), (z + (k * s)), (b * s), (a * s), (h * s), c) : box((x + (i * s)), (y + (j * s)), (z + (k * s)), (a * s), (b * s), (h * s), c))
        }
        let c = (E.roofLight, E.roofDark, E.walls(.clay).right)
        for (i, j) in eight.byDepth(([(-6, -3), (7, -3), (-6, 3), (7, 3)] as [(G, G)]), coordinates: { ($0.0, $0.1) }) {
            q(i, j, 0, 1.8, 1.8, 6, c)
        }
        q(0, 0, 6, 10, 5.4, 10, c)
        q(12, 0, 9, 4.4, 4.2, 9, c)
        q(16.8, 0, 9, 1.6, 3.2, 4, linen)
        for j in ([-5, 5] as [G]) {
            q(12, j, 17, 1.4, 1.6, 5, shine)
        }
    }

    func bronzeSea(_ x: G, _ y: G, _ z: G, _ s: G, _ w: G) {
        seven.rd(x, y, z, (17 * s), (18 * s), rock)
        var L: [(G,G,G)] = []
        for o in ([-16, 0, 16] as [G]) {
            L.append((21, o, 0))
            L.append((o, 21, 1))
        }
        for (i, j, d) in eight.byDepth(L, coordinates: { ($0.0, $0.1) }) {
            oxAt((x + (i * s)), (y + (j * s)), z, d, s)
        }
        let Z: G = (z + (18 * s))
        seven.rd(x, y, Z, (19 * s), (4 * s), bronze)
        seven.rd(x, y, (Z + (4 * s)), (25 * s), (7 * s), bronze)
        seven.rd(x, y, (Z + (11 * s)), (29 * s), (8 * s), bronze)
        seven.rd(x, y, (Z + (15 * s)), (29.6 * s), (2 * s), clay)
        seven.rd(x, y, (Z + (19 * s)), (32 * s), (4 * s), gold)
        seven.rd(x, y, (Z + (23.2 * s)), (28 * s), 0, seven.flat((w != 0 ? E.water : E.woodLight)))
        if w != 0 {
            for (i, j) in ([(-12, 4), (8, -10), (6, 14)] as [(G, G)]) {
                box((x + (i * s)), (y + (j * s)), (Z + (23.4 * s)), (5 * s), (1 * s), 0.2, pearl)
            }
        }
    }

    func templeCourt(_ n: G) {
        box(0, 0, 0, 63, 63, 5, rock)
        box(0, 0, 5, 61, 61, 0.6, seven.flat(E.wallTop))
        let z: G = 5.6
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            for jIndex in 0..<Int(5) {
                let j = G(jIndex)
                if ((((i + j)).truncatingRemainder(dividingBy: 2) == 0) && ((n > 1) || ((i + j) < 5))) {
                    box((-48 + (i * 24)), (-48 + (j * 24)), z, 11, 11, 0.3, seven.flat((((n > 6) && (((i + j)).truncatingRemainder(dividingBy: 4) == 0)) ? E.goldShine : E.stone)))
                }
            }
        }
        if (n < 2) {
            for (x, y) in ([(34, 20), (14, 42)] as [(G, G)]) {
                box(x, y, z, 12, 8, 9, wall)
            }
            box(34, 20, (z + 9), 9, 6, 7, rock)
            return
        }
        func colm(_ x: G, _ y: G, _ h: G) {
            box(x, y, z, 4, 4, 3, rock)
            box(x, y, (z + 3), 2.8, 2.8, (h - 6), linen)
            box(x, y, ((z + h) - 3), 4, 4, 3, ((n > 6) ? gold : rock))
        }
        let ch: G = ((n > 5) ? 44 : ((n > 2) ? 30 : 16))
        if (n > 5) {
            box(20, -58, z, 42, 2.4, ch, wall)
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                box((-4 + (i * 20)), -55.4, z, 5, 0.4, 26, ((i).truncatingRemainder(dividingBy: 2) != 0 ? purple : rock))
            }
        }
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            colm((-14 + (i * 18.6)), -42, ch)
        }
        if (n > 5) {
            box(20, -50, (z + ch), 44, 12, 4, wood)
            box(20, -50, ((z + ch) + 4), 44, 12, 1, tile, 0)
            for iIndex in 0..<Int(9) {
                let i = G(iIndex)
                box((-20 + (i * 10)), -50, ((z + ch) + 5), 4.4, 12.6, 2, ((i).truncatingRemainder(dividingBy: 2) != 0 ? (E.roofLight, E.roofDark, E.roofLight) : clay))
            }
        }
        if (n > 7) {
            for x in ([26, 44, 61] as [G]) {
                for y in ([-33, -24] as [G]) {
                    box(x, y, z, 1.4, 1.4, ((n > 8) ? 74 : 56), wood)
                }
            }
            for q in ((n > 8) ? ([24, 46, 66] as [G]) : ([24, 46] as [G])) {
                box(44, -28.5, (z + q), 19, 6, 2, woodL)
            }
            for x in ([35, 53] as [G]) {
                box(x, -22.4, (z + 36), 1.2, 0.8, 10, dark)
            }
            box(35, -28, (z + 26), 6, 4, 6, rock)
            box(54, -28, (z + 48), 5, 4, 5, wall)
            for iIndex in 0..<Int(9) {
                let i = G(iIndex)
                box(31, -21, ((z + 4) + (i * 5)), 5, 1, 1.6, woodL)
            }
            for x in ([26.4, 35.6] as [G]) {
                box(x, -21, z, 1, 1, 48, wood)
            }
        }
        let X: G = -42
        let Y: G = -12
        let H: G = ((n < 3) ? 18 : 88)
        seven.bricks(X, Y, z, 17, 40, H, Int(round((H / 10))), Int(4))
        if (n > 2) {
            let g = (n > 6)
            box(X, Y, (z + H), 19.6, 42.6, 5, (g ? gold : rock))
            for iIndex in 0..<Int(6) {
                let i = G(iIndex)
                box((X + 12), ((Y - 36) + (i * 14.4)), ((z + H) + 5), 5, 4, 6, (g ? gold : wall))
            }
            seven.winR((X + 17.8), Y, z, 15, 60, rock)
            seven.winR((X + 18.8), Y, z, 12, 56, ((n > 8) ? shine : gold))
            if (n < 9) {
                for o in ([-6, 6] as [G]) {
                    for q in ([6, 23, 40] as [G]) {
                        seven.winR((X + 19.8), (Y + o), (z + q), 4, 11, shine)
                    }
                }
            } else {
                for o in ([-15, 15] as [G]) {
                    box((X + 27), (Y + o), z, 8, 1.2, 54, gold)
                }
                seven.winR((X + 19.8), Y, z, 1.4, 20, gold)
                seven.winR((X + 19.9), Y, (z + 20), 3, 5, clay)
            }
            for o in ([-14, 14] as [G]) {
                paneR((X + 17.8), (Y + o), (z + 56), 4, 14, (n > 4))
            }
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                pane((X - 10), (Y + 40.8), ((z + 14) + (i * 18)), 3, 10, (n > 4))
                pane((X + 7), (Y + 40.8), ((z + 14) + (i * 18)), 3, 10, (n > 4))
            }
            for iIndex in 0..<Int(3) {
                let i = G(iIndex)
                box(((X + 22) + (i * 4)), Y, z, 2.4, 20, (6 - (i * 2)), rock)
            }
            if (n > 9) {
                for o in ([-34, 34] as [G]) {
                    seven.winR((X + 18.6), (Y + o), (z + 22), 4.6, 30, purple)
                    seven.winR((X + 19.4), (Y + o), (z + 33), 2.4, 8, gold)
                }
            }
            for o in ([-24, 24] as [G]) {
                let u: G = (X + 27)
                let v: G = (Y + o)
                seven.rd(u, v, z, 8, 4, bronze)
                for iIndex in 0..<Int(5) {
                    let i = G(iIndex)
                    seven.rd(u, v, ((z + 4) + (i * 12)), 6, 12, ((i).truncatingRemainder(dividingBy: 2) != 0 ? (E.roofLight, E.roofDark, E.walls(.clay).top) : bronze))
                }
                seven.rd(u, v, (z + 64), 8, 4, gold)
                seven.rd(u, v, (z + 68), 7, 7, bronze)
                seven.rd(u, v, (z + 75), 9, 4, gold)
            }
        }
        if (n == 5) {
            eleven.cloud((X + 6), (Y - 6), ((z + H) + 12), 0.9)
            eleven.cloud((X + 2), (Y + 20), ((z + H) + 8), 0.66)
        }
        if (n > 3) {
            bronzeSea(24, 16, z, 0.98, 1)
        }
        if (n > 4) {
            for (x, y) in ([(-38, 46), (-22, 54)] as [(G, G)]) {
                box(x, y, z, 6, 6, 6, bronze)
                seven.rd(x, y, (z + 6), 8, 5, bronze)
                seven.rd(x, y, (z + 11.2), 6.4, 0, seven.flat(E.water))
            }
        }
        if (n > 8) {
            for (x, y) in ([(-54, 54), (56, -19)] as [(G, G)]) {
                box(x, y, z, 3.4, 3.4, 20, rock)
                ten.flame(x, y, (z + 20), 0.9)
            }
        }
        if (n > 9) {
            for (x, y, c) in ([(-55, 42, red), (-54, 32, gold)] as [(G, G, Faces)]) {
                ten.plant(x, y, z, c)
            }
            eleven.star((X + 4), Y, ((z + H) + 11), 1.2)
        }
    }

    func bronzePlatform() {
        seven.rd(0, 0, 0, 58, 3, sandy)
        box(0, -4, 3, 30, 30, 18, bronze)
        for o in ([-18, 0, 18] as [G]) {
            box(o, 26.4, 6, 6.4, 0.5, 11, clay)
            box(30.4, (-4 + o), 6, 0.5, 6.4, 11, (E.roofDark, E.roofDark, E.roofLight))
        }
        box(0, -4, 21, 32, 32, 3, gold)
        box(0, -4, 24, 20, 20, 1, purple)
        box(0, -4, 25, 12, 7, 4, linen)
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            box(0, (30 + (i * 5)), 3, 11, 2.8, (14 - (i * 5)), bronze)
        }
        for x in ([-28, 28] as [G]) {
            box(x, -32, 24, 2, 2, 20, gold)
        }
    }

    func gatherSquare() {
        box(0, 0, 0, 63, 63, 1.6, rock)
        box(0, 0, 1.6, 60, 60, 0.2, seven.flat(E.wallTop))
        for (r, c) in ([(52, E.stone), (44, E.wallTop), (34, E.goldShine), (26, E.wallTop), (14, E.stone)] as [(G, Color)]) {
            seven.rd(0, 0, 1.9, r, 0.05, seven.flat(c))
        }
        for iIndex in 0..<Int(8) {
            let i = G(iIndex)
            let t: G = (((i / 8) * 6.283) + 0.39)
            box((cos(t) * 39), (sin(t) * 39), 2, 4, 4, 0.3, seven.flat(((i).truncatingRemainder(dividingBy: 2) != 0 ? E.domeShine : E.walls(.clay).top)))
        }
        for (x, y) in ([(-55, -55), (55, -55), (-55, 55), (55, 55)] as [(G, G)]) {
            box(x, y, 1.8, 4, 4, 0.4, seven.flat(E.goldDome))
        }
    }

    func farmTower(_ n: G) {
        seven.rd(0, 0, 0, 76, 3, ((n > 1) ? lawn : sandy))
        if (n < 2) {
            seven.bricks(-10, -14, 3, 22, 22, 30, Int(3), Int(3))
            box(-10, -14, 33, 17, 17, 0, hole)
            for (x, y) in ([(34, 6), (20, 28)] as [(G, G)]) {
                box(x, y, 3, 9, 7, 8, rock)
            }
            box(-28, 32, 3, 16, 4, 5, woodL)
            return
        }
        fourteen.tower(-14, -18, 3, 1.28, true, true)
        seven.rd(36, -4, 3, 15, 9, rock)
        seven.rd(36, -4, 12.2, 10, 0, seven.flat(E.water))
        for y in ([-17, 9] as [G]) {
            box(36, y, 3, 2, 2, 32, wood)
        }
        box(36, -4, 35, 2.4, 16, 3, woodL)
        box(36, -4, 22, 0.6, 0.6, 13, linen)
        box(36, -4, 18, 3, 3, 5, wood)
        for (x, y) in eight.byDepth(([(-34, 30), (-14, 34), (6, 38)] as [(G, G)]), coordinates: { ($0.0, $0.1) }) {
            box(x, y, 3, 1.6, 1.6, 20, wood)
            box(x, y, 18, 9, 5, 9, leaf)
            for o in ([-5, 1, 6] as [G]) {
                box((x + o), (y + 5.4), 13, 2, 1.4, 7, ripe)
            }
        }
    }

    func titheHeaps() {
        box(0, 0, 0, 60, 50, 3, rock)
        func hp(_ x: G, _ y: G, _ r: G, _ c: Faces, _ d: Faces) {
            for iIndex in 0..<Int(5) {
                let i = G(iIndex)
                seven.rd(x, y, (3 + (i * 6)), (r * (1 - (i * 0.19))), 6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? d : c))
            }
        }
        hp(-26, -20, 28, gold, (E.goldShade, E.woodLight, E.goldShine))
        hp(28, -24, 23, leaf, young)
        for (x, y, z) in ([(20, -4, 12), (34, -4, 12), (27, -8, 20), (46, -18, 12), (40, -10, 20)] as [(G, G, G)]) {
            box(x, y, z, 3, 3, 4, ((x).truncatingRemainder(dividingBy: 4) != 0 ? clay : ripe))
        }
        hp(-8, 24, 18, ripe, purple)
        for (x, y, s, c) in eight.byDepth(([(28, 16, 0.8, tile), (44, 10, 0.65, clay), (34, 34, 0.7, clay)] as [(G, G, G, Faces)]), coordinates: { ($0.0, $0.1) }) {
            seven.pot(x, y, 3, s, c)
        }
        twelve.sheafAt(-42, 22, 3, 0.9)
    }

    func drawSecondChronicles(_ sprite: CodeSprite) {
        switch sprite {
            case .templeCourt1: templeCourt(1)
            case .templeCourt2: templeCourt(2)
            case .templeCourt3: templeCourt(3)
            case .templeCourt4: templeCourt(4)
            case .templeCourt5: templeCourt(5)
            case .templeCourt6: templeCourt(6)
            case .templeCourt7: templeCourt(7)
            case .templeCourt8: templeCourt(8)
            case .templeCourt9: templeCourt(9)
            case .templeCourt10: templeCourt(10)
            case .bronzePlatform: bronzePlatform()
            case .gatherSquare: gatherSquare()
            case .farmTower1: farmTower(1)
            case .farmTower2: farmTower(2)
            case .titheHeaps: titheHeaps()
            default: break
        }
    }
}
