import SwiftUI

extension BatchFifteenArt {

    func solTemple(_ n: G) {
        if (n < 2) {
            seven.rd(0, 0, 0, 84, 5, lawn)
            seven.rd(-4, -4, 5, 66, 7, rock)
            seven.rd(-4, -4, 12, 64, 3, lawn)
            seven.rd(-8, -8, 15, 46, 7, rock)
            seven.rd(-8, -8, 22, 44, 3, lawn)
            for (x, y, c) in ([(30, 34, gold), (-40, 28, red), (44, -6, ripe)] as [(G, G, Faces)]) {
                flowerAt(x, y, 15, c)
            }
            return
        }
        box(0, 0, 0, 63, 63, 4, lawn)
        let P: G = ((n < 3) ? 6 : 12)
        seven.bricks(0, -4, 4, 61, 50, P, Int(((n < 3) ? 1 : 2)), Int(7))
        box(0, -4, (4 + P), 61, 50, 1.4, seven.flat(E.wallTop))
        if (n < 3) {
            for (x, y) in ([(-34, -24), (30, -30), (-30, 30)] as [(G, G)]) {
                box(x, y, 11, 10, 7, 9, rock)
            }
            box(34, 20, 11, 12, 9, 11, wall)
            box(4, 56, 4, 14, 5, 6, woodL)
            return
        }
        let z: G = 17.4
        let X: G = -14
        let Y: G = -14
        let a: G = 42
        let b: G = 21
        let H: G = ((n < 4) ? 14 : 76)
        if (n > 6) {
            box(0, -52, 4, 62, 2.4, 28, wall)
            box(-60, 0, 4, 2.4, 54, 28, wall)
            box(0, -52, 32, 62.6, 3.4, 3, rock)
            box(-60, 0, 32, 3.4, 54, 3, rock)
        }
        if (n < 4) {
            box((X + 4), (Y + 6), z, 48, 32, 5, rock)
            seven.bricks(X, Y, (z + 5), a, b, H, Int(2), Int(5))
            box(X, Y, ((z + 5) + H), (a - 5), (b - 5), 0, seven.flat(E.stoneShade))
            box(((X + a) + 8), Y, (z + 5), 7, b, 8, rock)
            for (x, y) in ([(-40, 40), (10, 38)] as [(G, G)]) {
                box(x, y, z, 12, 6, 9, ((x < 0) ? rock : wall))
            }
            return
        }
        box((X + 4), (Y + 7), z, 49, 34, 3, rock)
        let Z: G = (z + 3)
        let isG = (n > 7)
        let lt = (n > 5)
        seven.bricks(X, Y, Z, a, b, H, Int(8), Int(6))
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            pane(((X - 32) + (i * 16)), ((Y + b) + 0.8), (Z + 58), 3.4, 12, lt)
            box(((X - 32) + (i * 16)), ((Y + b) + 1.8), (Z + 58), 0.5, 0.4, 12, rock)
        }
        box(X, Y, (Z + H), (a + 3), (b + 3), 4, (isG ? gold : rock))
        box(X, Y, ((Z + H) + 4), (a + 1), (b + 1), 5, wall)
        box(X, Y, ((Z + H) + 9), (a + 3), (b + 3), 3, (isG ? gold : rock))
        box(X, Y, ((Z + H) + 12), (a - 1), (b - 1), 0.4, seven.flat((isG ? E.goldShine : E.wallTop)))
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            let q: G = (13 - (i * 3))
            let h: G = 17
            box((X - 1), (((Y + b) + (q / 2)) + 0.5), (Z + (i * h)), (a - 1), ((q / 2) + 0.6), (h - 2.4), wall)
            box((X - 1), (((Y + b) + (q / 2)) + 0.5), (((Z + (i * h)) + h) - 2.4), a, ((q / 2) + 1.4), 2.4, wood)
            for jIndex in 0..<Int(6) {
                let j = G(jIndex)
                pane(((X - 33) + (j * 13)), (((Y + b) + q) + 1.2), ((Z + (i * h)) + 4), 2.4, 7.4, lt)
            }
        }
        seven.win((X + 34), ((Y + b) + 14.6), Z, 3.6, 12, dark)
        let x: G = ((X + a) + 7)
        let ph: G = (H + 18)
        seven.bricks(x, Y, Z, 8, (b + 2), ph, Int(9), Int(2))
        box(x, Y, (Z + ph), 10, (b + 4), 4, (isG ? gold : rock))
        for o in ([-18, -6, 6, 18] as [G]) {
            box(x, (Y + o), ((Z + ph) + 4), 7, 3.4, 5, (isG ? gold : wall))
        }
        seven.winR((x + 8.8), Y, Z, 12, 50, rock)
        seven.winR((x + 9.8), Y, Z, 9, 46, ((n > 4) ? gold : hole))
        if (n > 4) {
            for o in ([-4.6, 4.6] as [G]) {
                for q in ([6, 20, 34] as [G]) {
                    seven.winR((x + 10.8), (Y + o), (Z + q), 3, 9, shine)
                }
            }
            seven.winR((x + 11), Y, Z, 0.5, 46, seven.flat(E.woodLight))
        }
        if isG {
            for o in ([-14, 0, 14] as [G]) {
                seven.winR((x + 8.8), (Y + o), (Z + 62), 3.6, 14, shine)
            }
        } else {
            for o in ([-12, 12] as [G]) {
                paneR((x + 8.8), (Y + o), (Z + 62), 3, 11, lt)
            }
        }
        for iIndex in 0..<Int(4) {
            let i = G(iIndex)
            box(((x + 12) + (i * 2.4)), Y, (z - 10), 1.6, 13, (13.6 - (i * 3.4)), rock)
        }
        if (n > 4) {
            for o in ([-19, 19] as [G]) {
                let u: G = (x + 15)
                let v: G = (Y + o)
                seven.rd(u, v, z, 7, 4, bronze)
                for iIndex in 0..<Int(5) {
                    let i = G(iIndex)
                    seven.rd(u, v, ((z + 4) + (i * 11)), 5.4, 11, ((i).truncatingRemainder(dividingBy: 2) != 0 ? (E.roofLight, E.roofDark, E.walls(.clay).top) : bronze))
                }
                seven.rd(u, v, (z + 59), 7.4, 4, gold)
                seven.rd(u, v, (z + 63), 6.4, 8, bronze)
                for iIndex in 0..<Int(4) {
                    let i = G(iIndex)
                    box(((u - 4.5) + (i * 3)), (v + 7), (z + 62), 1, 0.6, 3.4, clay)
                }
                seven.rd(u, v, (z + 71), 8.4, 4, gold)
                seven.rd(u, v, (z + 75), 5, 2, shine)
            }
        }
        if (n == 6) {
            eleven.cloud(((X + a) - 4), (Y - 4), ((Z + H) + 26), 0.92)
            eleven.cloud((X + 4), (Y + 8), ((Z + H) + 20), 0.74)
            eleven.star(((X + a) - 2), (Y + 8), ((Z + H) + 46), 0.8)
        }
        if (n > 4) {
            box(-36, 36, z, 8, 8, 9, bronze)
            ten.flame(-36, 36, (z + 9), 0.9)
        }
        if (n > 8) {
            for (u, v) in ([(-12, 37), (14, 37)] as [(G, G)]) {
                eleven.palmAt(u, v, z, 0.42)
            }
            for (u, v, c) in ([(-52, 38, red), (0, 40, gold), (28, 38, ripe), (42, 30, red)] as [(G, G, Faces)]) {
                ten.plant(u, v, z, c)
            }
        }
        if (n > 6) {
            func w(_ p: G, _ l: G) {
                box(p, 59, 4, l, 3, 17, wall)
                box(p, 59, 21, (l + 0.6), 4, 3, (isG ? gold : rock))
            }
            box(60, 17, 4, 3, 39, 17, wall)
            box(60, 17, 21, 4, 39.6, 3, (isG ? gold : rock))
            w(-41, 21)
            w(35, 25)
            for p in ([-18, 8] as [G]) {
                seven.bricks(p, 59, 4, 5, 5, 30, Int(3), Int(1))
                box(p, 59, 34, 6.4, 6.4, 4, gold)
                if (n > 8) {
                    ten.flame(p, 59, 38, 0.7)
                }
            }
        }
    }

    func cedarLogs() {
        func L(_ x: G, _ y: G, _ z: G) {
            box(x, y, z, 44, 6, 11, (E.roofDark, E.woodDark, E.walls(.clay).right))
            box((x + 44.4), y, (z + 1.6), 0.5, 4.4, 8, seven.flat(E.goldDome))
            box((x + 45), y, (z + 4), 0.4, 1.8, 3, seven.flat(E.woodLight))
        }
        for o in ([-28, 28] as [G]) {
            box(o, 0, 0, 3, 34, 3, dark)
        }
        for y in ([-22, -8, 6, 20] as [G]) {
            L(((y).truncatingRemainder(dividingBy: 4) != 0 ? 2 : -3), y, 3)
        }
        for y in ([-15, -1, 13] as [G]) {
            L(0, y, 14)
        }
        for y in ([-8, 6] as [G]) {
            L(-2, y, 25)
        }
    }

    func cedarPalace(_ n: G) {
        box(0, 0, 0, 63, 52, 4, ((n > 1) ? lawn : sandy))
        box(-2, -6, 4, 58, 40, 5, rock)
        let z: G = 9
        func cols(_ y: G, _ h: G) {
            for iIndex in 0..<Int(7) {
                let i = G(iIndex)
                let x: G = (-50 + (i * 16))
                box(x, y, z, 4, 4, 3, rock)
                box(x, y, (z + 3), 2.8, 2.8, (h - 7), (E.roofDark, E.woodDark, E.walls(.clay).right))
                box(x, y, ((z + h) - 4), 4.4, 4.4, 4, woodL)
            }
        }
        if (n < 2) {
            for iIndex in 0..<Int(7) {
                let i = G(iIndex)
                for y in ([-38, -20, 0, 20] as [G]) {
                    box((-50 + (i * 16)), y, z, 4, 4, 3, rock)
                }
            }
            cols(-38, 42)
            cols(-20, 30)
            return
        }
        box(-2, -36, z, 54, 3, 42, wall)
        cols(-14, 42)
        box(-40, -6, z, 14, 0.6, 0.6, shine)
        for x in ([-34, -2, 30] as [G]) {
            box(x, -32.6, (z + 8), 8, 0.6, 18, (E.roofLight, E.roofDark, E.walls(.clay).top))
            seven.disc(x, -31.6, (z + 10), 7, 0.5, gold)
        }
        cols(22, 42)
        box(-2, -6, (z + 42), 57, 34, 4, wood)
        if (n < 3) {
            seven.tiled(-2, -6, (z + 46), 57, 34, 20)
            return
        }
        box(-2, -6, (z + 46), 55, 32, 2, rock)
        box(-14, -12, (z + 48), 34, 20, 24, wall)
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            pane((-40 + (i * 13)), 8.6, (z + 53), 3, 11, true)
        }
        for y in ([-22, -6] as [G]) {
            paneR(20.6, y, (z + 53), 3, 11, true)
        }
        seven.tiled(-14, -12, (z + 72), 38, 24, 17)
        for (x, y, c) in ([(34, -20, red), (42, 4, gold), (30, 18, ripe)] as [(G, G, Faces)]) {
            ten.plant(x, y, (z + 48), c)
        }
        for (x, y, c) in ([(-54, 44, red), (-30, 46, gold), (30, 46, ripe), (54, 44, red)] as [(G, G, Faces)]) {
            flowerAt(x, y, 4, c)
        }
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            box(0, (37 + (i * 4)), 4, 14, 2.2, (4 - (i * 1.2)), rock)
        }
    }

    func ivoryThrone() {
        func lion(_ x: G, _ y: G, _ z: G) {
            box(x, y, z, 3.4, 5, 7, gold)
            box(x, (y + 3), (z + 6), 3.8, 3.6, 7, (E.goldShade, E.woodLight, E.goldDome))
            box(x, (y + 7), (z + 7), 2, 1, 3, shine)
        }
        seven.rd(0, 0, 0, 62, 3, sandy)
        var L: [(G,G)] = []
        for iIndex in 0..<Int(6) {
            let i = G(iIndex)
            let b: G = (34 - (i * 5))
            L.append((i, b))
        }
        for (i, b) in L {
            box(0, (-20 + (b / 1.6)), (3 + (i * 6)), (34 - (i * 1.6)), ((b / 1.6) + 6), 6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : (E.foam, E.cloth, E.foam)))
        }
        box(0, -16, 39, 13, 11, 12, linen)
        box(0, -14, 51, 11, 9, 3, purple)
        box(0, -26, 39, 14, 3, 44, linen)
        box(0, -22.6, 56, 9, 0.6, 20, gold)
        seven.rd(0, -26, 83, 13, 5, gold)
        for x in ([-14, 14] as [G]) {
            box(x, -14, 39, 2.6, 11, 22, linen)
            box(x, -14, 61, 3.4, 12, 3, gold)
        }
        for iIndex in 0..<Int(6) {
            let i = G(iIndex)
            let y: G = ((-20 + ((34 - (i * 5)) * 1.25)) + 1)
            if ((i).truncatingRemainder(dividingBy: 2) == 0) {
                for x in ([(-27 + i), (27 - i)] as [G]) {
                    lion(x, (y - 4), (9 + (i * 6)))
                }
            }
        }
    }

    func carmel(_ n: G) {
        seven.rd(0, 0, 0, 84, 4, lawn)
        twelve.vox(-6, -6, 4, 7, 9, 9, { i, j in
            max(0, min(45, (round((((72 - (hypot((i - 2.6), (j - 2.6)) * 14)) + ((((i * 5) + (j * 3))).truncatingRemainder(dividingBy: 3) * 3)) / 9)) * 9)))
        }, { k, i, j, t in
            (t ? ((((i * 3) + j)).truncatingRemainder(dividingBy: 5) != 0 ? lawn : young) : (((((k * 2) + i) + j)).truncatingRemainder(dividingBy: 4) != 0 ? rock : sandy))
        })
        let X: G = -20
        let Y: G = -20
        let z: G = 49
        seven.rd(X, Y, z, 30, 2, ((n > 2) ? rock : lawn))
        if (n < 2) {
            box(X, Y, (z + 2), 3, 3, 14, wood)
            seven.rd(X, Y, (z + 14), 17, 9, leaf)
            seven.rd(X, Y, (z + 23), 11, 8, leaf)
            return
        }
        if (n < 3) {
            for (x, y, a, h, q) in eight.byDepth(([(-34, -30, 8, 9, 0), (-14, -32, 6, 7, 1), (-28, -14, 9, 6, 1), (-8, -14, 7, 10, 0), (-20, -2, 6, 5, 0)] as [(G, G, G, G, G)]), coordinates: { ($0.0, $0.1) }) {
                box(x, y, (z + 2), a, 7, h, (q != 0 ? wall : rock))
            }
            return
        }
        seven.rd(X, Y, (z + 2), 29, 0.4, seven.flat(E.water))
        seven.rd(X, Y, (z + 2.4), 24, 2, rock)
        for rIndex in 0..<Int(3) {
            let r = G(rIndex)
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                let o: G = ((i - 1.5) * 10)
                box((X + o), (Y + 4), ((z + 4) + (r * 8)), 4.7, 16, 7.4, (((i + r)).truncatingRemainder(dividingBy: 2) != 0 ? wall : rock))
            }
        }
        for rIndex in 0..<Int(3) {
            let r = G(rIndex)
            for o in ([-6, 4, 14] as [G]) {
                box((X + 19.4), ((Y + o) + 2), ((z + 4) + (r * 8)), 1.2, 4.6, 7.4, (((o + r)).truncatingRemainder(dividingBy: 4) != 0 ? wall : rock))
            }
        }
        box(X, (Y + 3), (z + 28), 22, 19, 3, rock)
        for o in ([-9, 0, 9] as [G]) {
            box(X, ((Y + 3) + o), (z + 31), 16, 2.8, 4, wood)
        }
        func f(_ x: G, _ y: G, _ q: G, _ s: G, _ h: G) {
            box(x, y, (z + q), s, s, h, clay)
            box(x, y, ((z + q) + h), (s * 0.72), (s * 0.72), (h * 0.9), gold)
            box(x, y, ((z + q) + (h * 1.9)), (s * 0.4), (s * 0.4), (h * 0.8), seven.flat(E.goldShine))
        }
        f((X - 9), (Y - 4), 35, 7, 12)
        f((X + 8), (Y - 2), 35, 7, 10)
        f(X, (Y + 4), 35, 10, 22)
        for (x, y) in ([(24, 6), (8, 26)] as [(G, G)]) {
            seven.pot(x, y, ((n > 2) ? (z - 22) : z), 0.5, tile)
        }
    }

    func ravenBrook() {
        seven.rd(0, 0, 0, 72, 3, lawn)
        let P = ([(34, -50), (26, -38), (18, -26), (12, -13), (6, 0), (-2, 12), (-12, 22), (-22, 32), (-32, 42)] as [(G, G)])
        for (x, y) in P {
            seven.rd(x, y, 3, 15, 1, rock)
        }
        for (x, y) in P {
            seven.rd(x, y, 4.1, 11, 0.3, seven.flat(E.water))
        }
        for (index, (x,y)) in P.enumerated() {
            let i = G(index)
            if (i).truncatingRemainder(dividingBy: 2) != 0 {
                box((x - 2), y, 4.6, 3.6, 0.8, 0.2, pearl)
            }
        }
        seven.rd(-34, -22, 3, 22, 10, rock)
        seven.rd(-36, -24, 13, 15, 9, wall)
        seven.rd(34, 24, 3, 17, 8, rock)
        box(34, 24, 11, 8, 6, 5, gold)
        box(34, 24, 16, 6, 4, 2, shine)
        func rv(_ x: G, _ y: G, _ z: G, _ s: G, _ up: G = 0) {
            box(x, y, z, 1, 1, (3 * s), gold)
            box((x + (4 * s)), y, z, 1, 1, (3 * s), gold)
            box(x, y, (z + (3 * s)), (9 * s), (5 * s), (8 * s), dark)
            box((x - (11 * s)), y, (z + (5 * s)), (5 * s), (3 * s), (3 * s), hole)
            if up != 0 {
                box(x, (y - (8 * s)), (z + (10 * s)), (5 * s), (7 * s), (2 * s), hole)
                box(x, (y + (8 * s)), (z + (10 * s)), (5 * s), (7 * s), (2 * s), dark)
            } else {
                box((x - (1 * s)), (y + (5 * s)), (z + (5 * s)), (6 * s), 0.6, (4 * s), wood)
            }
            box((x + (8 * s)), y, (z + (9 * s)), (4.6 * s), (4.6 * s), (8 * s), dark)
            box((x + (14 * s)), y, (z + (11 * s)), (3 * s), (1.6 * s), (2.4 * s), gold)
            box((x + (9 * s)), (y + (4.8 * s)), (z + (13 * s)), 1, 0.4, 1.6, white)
        }
        rv(-34, -24, 22, 1.1)
        rv(14, 40, 3, 1)
        rv(20, -8, 46, 1, 1)
        box(36, -8, 57, 4, 3, 3, gold)
    }

    func drawFirstKings(_ sprite: CodeSprite) {
        switch sprite {
            case .solTemple1: solTemple(1)
            case .solTemple2: solTemple(2)
            case .solTemple3: solTemple(3)
            case .solTemple4: solTemple(4)
            case .solTemple5: solTemple(5)
            case .solTemple6: solTemple(6)
            case .solTemple7: solTemple(7)
            case .solTemple8: solTemple(8)
            case .solTemple9: solTemple(9)
            case .cedarLogs: cedarLogs()
            case .cedarPalace1: cedarPalace(1)
            case .cedarPalace2: cedarPalace(2)
            case .cedarPalace3: cedarPalace(3)
            case .ivoryThrone: ivoryThrone()
            case .carmel1: carmel(1)
            case .carmel2: carmel(2)
            case .carmel3: carmel(3)
            case .ravenBrook: ravenBrook()
            default: break
        }
    }
}
