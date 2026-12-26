import SwiftUI

extension BatchFifteenArt {

    func shunem(_ n: G) {
        box(0, 0, 0, 63, 63, 4, ((n > 4) ? lawn : sandy))
        let X: G = -14
        let Y: G = -18
        let a: G = 40
        let b: G = 30
        let z: G = 8
        let H: G = ((n < 3) ? 18 : 48)
        box((X + 2), (Y + 4), 4, 46, 38, 4, rock)
        if (n < 2) {
            for (x, y, s) in ([(-40, -44, 10), (14, -44, 12), (-46, -10, 9)] as [(G, G, G)]) {
                box(x, y, 8, s, 6, 9, rock)
            }
            box(30, 28, 8, 13, 8, 10, wall)
            for iIndex in 0..<Int(3) {
                let i = G(iIndex)
                box(-30, (34 + (i * 7)), 4, 20, 2.8, 5, ((i).truncatingRemainder(dividingBy: 2) != 0 ? wood : woodL))
            }
            return
        }
        if (n > 4) {
            box(0, -59, 4, 60, 3, 16, wall)
            box(-59, 0, 4, 3, 60, 16, wall)
            box(0, -59, 20, 61, 4, 3, rock)
            box(-59, 0, 20, 4, 61, 3, rock)
        }
        seven.bricks(X, Y, z, a, b, H, Int(round((H / 9))), Int(5))
        if (n < 3) {
            box(X, Y, (z + H), (a - 5), (b - 5), 0, hole)
            seven.win((X + 12), ((Y + b) + 0.8), z, 7, 18, hole)
            return
        }
        let on = (n > 8)
        seven.win((X + 18), ((Y + b) + 0.8), z, 8, 28, rock)
        seven.win((X + 18), ((Y + b) + 1.8), z, 6, 25, dark)
        pane((X + 33), ((Y + b) + 0.8), (z + 20), 3.4, 13, on)
        for y in ([-34, -6] as [G]) {
            paneR(((X + a) + 0.8), y, (z + 20), 4, 13, on)
            seven.winR(((X + a) + 1.2), y, (z + 17), 5.4, 2.4, rock)
        }
        box(X, Y, (z + H), (a + 3), (b + 3), 5, clay)
        box(X, Y, ((z + H) + 5), (a + 1), (b + 1), 2, rock)
        let R: G = ((z + H) + 7)
        for iIndex in 0..<Int(10) {
            let i = G(iIndex)
            box(((X - 42) + (i * 5)), ((Y + b) + 7), (z - 4), 2.5, 6, ((i + 1) * 5.6), ((i).truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
        }
        box(X, ((Y - b) + 1), R, (a + 1), 2, 8, wall)
        box(((X - a) + 1), Y, R, 2, (b + 1), 8, wall)
        if (n > 3) {
            let x: G = -22
            let y: G = -30
            let A: G = 30
            let B: G = 17
            let h: G = 36
            box(x, y, R, A, B, 1.4, woodL)
            box(x, ((y - B) + 1.4), R, A, 2, h, wall)
            box(((x - A) + 1.4), y, R, 2, B, h, wall)
            pane((x + 16), ((y - B) + 4), (R + 14), 4.4, 12, on)
            box((x - 15), (y - 2), (R + 1.4), 10, 10, 6, wood)
            box((x - 15), (y - 2), (R + 7.4), 9.4, 9.4, 3, linen)
            box((x - 15), (y + 2), (R + 10.4), 9.8, 5.4, 1.6, purple)
            box((x - 15), (y - 9), (R + 10.4), 7, 2.6, 3, white)
            box((x + 7), (y - 2), (R + 1.4), 1.4, 1.4, 11, wood)
            box((x + 7), (y - 2), (R + 12.4), 7, 6, 2, woodL)
            box((x + 5), (y - 3), (R + 14.4), 2, 2, 4, gold)
            ten.flame((x + 5), (y - 3), (R + 18), 0.42)
            box((x + 10), y, (R + 14.4), 3, 2.4, 1.4, linen)
            box((x + 20), (y + 1), (R + 1.4), 4.4, 4.4, 7, wood)
            box((x + 20), (y - 3), (R + 8.4), 4.4, 1, 10, woodL)
            for o in ([(-A + 2), (A - 2)] as [G]) {
                box((x + o), ((y + B) - 1.6), R, 1.8, 1.8, h, wood)
            }
            box(x, (y - 5), (R + h), (A + 3), (B - 3), 3.4, wood)
            if (n > 5) {
                six.thatch(x, (y - 5), ((R + h) + 3.4), (A + 3), (B - 2), 12)
            } else {
                for iIndex in 0..<Int(7) {
                    let i = G(iIndex)
                    box(((x - 26) + (i * 8.6)), (y - 4), ((R + h) + 3.4), 2, (B - 2), 2.4, woodL)
                }
            }
        }
        box(((X + a) - 1), Y, R, 2, (b + 1), 8, wall)
        box((X - 19), ((Y + b) - 1), R, 21, 2, 8, wall)
        box((X + 26), ((Y + b) - 1), R, 15, 2, 8, wall)
        if (n > 5) {
            for (x, y, c) in ([(16, -34, red), (17, -18, gold), (14, -2, ripe)] as [(G, G, Faces)]) {
                ten.plant(x, y, R, c)
            }
        }
        if (n > 6) {
            for o in ([-8, 14] as [G]) {
                box(((X + 21) + o), ((Y + b) + 17), (z - 4), 1.6, 1.6, 30, wood)
            }
            for iIndex in 0..<Int(6) {
                let i = G(iIndex)
                box(((X + 13) + (i * 5)), ((Y + b) + 9), (z + 30), 2.5, 10, 2, ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : clay))
            }
        }
        if (n > 4) {
            box(42, -34, 4, 14, 17, 27, wall)
            seven.win(42, -16.4, 4, 5, 18, dark)
            paneR(56.6, -34, 14, 4, 9, on)
            box(42, -34, 31, 16, 19, 4, clay)
            box(42, -34, 35, 13, 16, 1.2, rock)
        }
        if (n > 7) {
            for (x, y) in ([(34, -42), (48, -42), (34, -24)] as [(G, G)]) {
                box(x, y, 36, 1.4, 1.4, 18, wood)
            }
            box(48, -24, 36, 1.4, 1.4, 18, wood)
            box(41, -33, 54, 12, 14, 4, leaf)
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                box((32 + (i * 6)), -18.6, 46, 2, 1.4, 8, ((i).truncatingRemainder(dividingBy: 2) != 0 ? purple : ripe))
            }
        }
        if (n > 5) {
            for (x, y, s, c) in ([(34, -6, 0.6, tile), (46, -4, 0.5, clay)] as [(G, G, G, Faces)]) {
                seven.pot(x, y, 4, s, c)
            }
        }
        if (n > 7) {
            box(38, 34, 4, 3, 3, 26, wood)
            seven.rd(38, 34, 28, 16, 9, leaf)
            seven.rd(37, 33, 37, 11, 7, leaf)
            for (x, y) in ([(35, 50.6), (42, 50.6), (54.6, 32), (54.6, 38)] as [(G, G)]) {
                box(x, y, 30, ((x > 50) ? 0.6 : 2), ((x > 50) ? 2 : 0.6), 4, ripe)
            }
        }
        if (n > 9) {
            for (x, y, c) in ([(-36, 44, red), (-22, 47, gold), (18, 44, ripe)] as [(G, G, Faces)]) {
                flowerAt(x, y, 4, c)
            }
        }
        if (n > 4) {
            func w(_ p: G, _ l: G) {
                box(p, 59, 4, l, 3, 12, wall)
                box(p, 59, 16, (l + 0.6), 4, 3, rock)
            }
            box(59, 14, 4, 3, 47, 12, wall)
            box(59, 14, 16, 4, 47.6, 3, rock)
            w(-38, 22)
            w(38, 22)
            for p in ([-13, 13] as [G]) {
                box(p, 59, 4, 4.4, 4.4, 22, rock)
                box(p, 59, 26, 5.6, 5.6, 3, wall)
                if on {
                    ten.flame(p, 59, 29, 0.6)
                }
            }
        }
    }

    var KR: [(G, G)] { ([(-62, 46), (-53, 43), (-44, 41), (-35, 38), (-26, 34), (-17, 29), (-8, 23), (0, 16), (8, 8), (15, 0), (21, -9), (26, -18), (29, -28), (30, -38)] as [(G, G)]) }

    func kingsRoad(_ k: G) {
        for (x, y) in KR {
            seven.rd(x, y, 0, ((k > 1) ? 11.6 : 9.6), 1, ((k > 1) ? lawn : seven.flat(E.goldShade)))
        }
        for (x, y) in KR {
            seven.rd(x, y, 1.1, ((k > 1) ? 9.4 : 8.4), 0.3, seven.flat((k != 0 ? E.wallTop : E.goldDome)))
        }
        if k != 0 {
            for (index, (x,y)) in KR.enumerated() {
                let i = G(index)
                box((x - 2.6), (y - 2), 1.5, 2.4, 2, 0.6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
                box((x + 3), (y + 1), 1.5, 2.2, 2.2, 0.6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? wall : rock))
                box((x - 1), (y + 4.4), 1.5, 2.2, 1.4, 0.6, rock)
                if (i).truncatingRemainder(dividingBy: 2) != 0 {
                    box((x + 3), (y - 4.4), 1.5, 2.2, 1.4, 0.6, linen)
                }
            }
        } else {
            for o in ([-3, 3] as [G]) {
                for (x, y) in KR {
                    box((x + (o * 0.6)), (y + (o * 0.6)), 1.5, 2, 1, 0.2, seven.flat(E.goldShade))
                }
            }
        }
        if (k > 1) {
            for (x, y) in ([(-46, 53), (-20, 42), (4, 28), (22, 8)] as [(G, G)]) {
                box(x, y, 1, 2, 2, 8, rock)
                box(x, y, 9, 1.4, 1.4, 2, wall)
            }
        }
    }

    func kingsGate(_ n: G) {
        box(0, 0, 0, 63, 56, 4, ((n > 1) ? lawn : sandy))
        let Y: G = 26
        let h: G = ((n < 2) ? 18 : 44)
        if (n > 1) {
            let L = ([(-46, -30, 11, 12, 38, 1), (-20, -34, 12, 11, 52, 0), (8, -32, 12, 12, 44, 1), (36, -34, 13, 12, 58, 1), (-34, -6, 10, 9, 30, 0), (34, -6, 11, 10, 36, 0)] as [(G, G, G, G, G, G)])
            for (x, y, a, b, q, k) in eight.byDepth(Array(L.prefix(Int(((n > 2) ? 6 : 4)))), coordinates: { ($0.0, $0.1) }) {
                home(x, y, 4, a, b, q, (((n > 2) && (q > 50)) ? 2 : k), (n > 2))
            }
        } else {
            for (x, y) in ([(-36, -20), (6, -26), (40, -14)] as [(G, G)]) {
                box(x, y, 4, 10, 8, 8, rock)
            }
        }
        func seg(_ x: G, _ a: G) {
            seven.bricks(x, Y, 4, a, 7, h, Int(round((h / 9))), Int(4))
            if (n > 1) {
                for iIndex in 0..<Int(3) {
                    let i = G(iIndex)
                    cren((((x - a) + 6) + (i * (a - 6))), Y, (4 + h))
                }
            }
        }
        if (n < 2) {
            seg(-36, 24)
            seg(38, 24)
            return
        }
        wallTower(-55, Y, 4, 8, 56, (n > 2))
        seg(-40, 10)
        wallTower(-22, (Y + 2), 4, 9, 62, (n > 2))
        box(2, Y, 4, 17, 9, 38, rock)
        seven.win(2, (Y + 9.2), 4, 13, 35, hole)
        for o in ([-6.4, 6.4] as [G]) {
            seven.win((2 + o), (Y + 10), 4, 5.8, 32, ((n > 2) ? gold : wood))
            for q in ([6, 20] as [G]) {
                seven.win((2 + o), (Y + 10.6), (4 + q), 5.8, 2, ((n > 2) ? clay : bronze))
            }
        }
        box(2, Y, 42, 17, 10, 15, wall)
        box(2, (Y + 10.2), 46, 9, 0.4, 6, rock)
        for x in ([-9, 2, 13] as [G]) {
            cren(x, (Y + 5), 57)
        }
        wallTower(26, (Y + 2), 4, 9, 62, (n > 2))
        seg(42, 8)
        wallTower(55, Y, 4, 8, 56, (n > 2))
        if (n > 2) {
            for x in ([-22, 26] as [G]) {
                box(x, (Y + 12), 26, 5, 0.6, 28, purple)
                box(x, (Y + 12.8), 36, 2.6, 0.4, 7, gold)
            }
            seven.garland(2, (Y + 11.4), 45, 12, 7)
            for (x, c) in ([(-42, red), (-28, gold), (34, ripe), (46, red)] as [(G, Faces)]) {
                flowerAt(x, 44, 4, c)
            }
        }
    }

    func fireChariot() {
        for (x, y, r) in ([(0, 0, 70), (-46, 14, 34), (40, 24, 38), (34, -28, 36)] as [(G, G, G)]) {
            seven.rd(x, y, 0, r, 3.6, white)
        }
        let hc = (E.roofLight, E.roofDark, E.walls(.clay).right)
        func fl(_ x: G, _ y: G, _ z: G, _ s: G) {
            box(x, y, z, (4.4 * s), (4.4 * s), (7 * s), clay)
            box(x, y, (z + (7 * s)), (3 * s), (3 * s), (6 * s), gold)
            box(x, y, (z + (13 * s)), (1.4 * s), (1.4 * s), (4 * s), shine)
        }
        func hs(_ x: G, _ y: G) {
            for (i, j) in ([(-13, -4), (13, -4), (-13, 4), (13, 4)] as [(G, G)]) {
                box((x + i), (y + j), 4, 2.4, 2.4, 16, hc)
                box((x + i), (y + j), 4, 2.8, 2.8, 4, gold)
            }
            box(x, y, 20, 18, 7, 14, hc)
            box((x - 20), y, 22, 3, 3, 14, gold)
            fl((x - 21), y, 32, 0.8)
            box((x + 18), y, 28, 5, 5, 20, hc)
            box((x + 24), y, 42, 9, 4.6, 8, hc)
            box((x + 31.6), y, 42, 2.4, 4, 5, gold)
            box((x + 18), y, 50, 2, 1.6, 4, hc)
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                fl(((x + 15) - (i * 5)), y, (46 - (i * 4)), 0.62)
            }
            box((x + 26), (y + 4.8), 46, 1.4, 0.4, 2, hole)
        }
        seven.disc(-42, -20, 4, 14, 2, dark)
        hs(26, -20)
        box(-42, 0, 16, 17, 17, 5, wood)
        box(-42, -16, 21, 17, 2, 18, gold)
        box(-26, 0, 21, 2, 17, 24, gold)
        box(-58, 0, 21, 2, 17, 8, gold)
        for o in ([-9, 0, 9] as [G]) {
            fl((-42 + o), -8, 21, 1.1)
        }
        box(-42, 16, 21, 17, 2, 18, gold)
        for o in ([-10, 0, 10] as [G]) {
            box((-42 + o), 18.4, 24, 3.4, 0.5, 11, (o != 0 ? clay : shine))
        }
        box(0, 0, 22, 22, 1.8, 3, wood)
        hs(28, 18)
        seven.disc(-42, 22, 4, 15, 2, dark)
        seven.disc(-42, 23, 8.6, 10.4, 1.4, gold)
        box(-42, 24.6, 17, 2.6, 1, 5, clay)
        for x in ([-66, -58] as [G]) {
            fl(x, ((x < -60) ? 6 : 26), 4, 1)
        }
        fl(-20, 40, 4, 0.9)
        fl(52, 36, 4, 0.8)
    }

    func oilJars() {
        seven.rd(0, 0, 0, 56, 3, sandy)
        for (x, y, s, c) in eight.byDepth(([(-30, -22, 1, tile), (2, -32, 1.15, clay), (30, -14, 0.85, tile), (-14, 6, 0.9, clay), (-38, 16, 0.7, clay), (16, 14, 1, tile), (-10, 36, 0.75, tile)] as [(G, G, G, Faces)]), coordinates: { ($0.0, $0.1) }) {
            seven.pot(x, y, 3, s, c)
            seven.rd(x, y, (3 + (33.2 * s)), (6 * s), 0, shine)
        }
        seven.pot(38, 22, 3, 0.5, linen)
    }

    func naamanRiver(_ k: G) {
        seven.rd(0, 0, 0, 84, 3, lawn)
        seven.rd(0, 0, 3, 72, 1.4, rock)
        seven.rd(0, 0, 4.5, 66, 0.4, seven.flat(E.water))
        for (r, c) in ([(34, E.waterShine), (28, E.water), (21, E.waterShine), (15, E.water), (8, E.waterShine)] as [(G, Color)]) {
            seven.rd(8, 8, 5, r, 0.05, seven.flat(c))
        }
        for (x, y) in ([(-40, 10), (14, -44), (-14, 44), (46, -12)] as [(G, G)]) {
            box(x, y, 5, 6, 1, 0.3, pearl)
        }
        seven.rd(-44, -38, 4, 20, 12, rock)
        box(-46, -40, 16, 11, 9, 4, purple)
        box(-46, -40, 20, 10, 8, 4, linen)
        box(-46, -40, 24, 8, 7, 3, red)
        box(-34, -32, 16, 3, 3, 6, gold)
        for (x, y, h) in eight.byDepth(([(-62, 8, 28), (-52, 18, 38), (-54, 34, 26), (46, -50, 34), (60, -32, 26), (52, -40, 22), (14, 62, 28)] as [(G, G, G)]), coordinates: { ($0.0, $0.1) }) {
            box(x, y, 3, 1.6, 1.6, h, leaf)
            box(x, y, (3 + h), 2.4, 2.4, 8, wood)
        }
        if k != 0 {
            box(32, 30, 5, 17, 2, 3, woodL)
            box(20, 40, 5.2, 7, 8, 3, silver)
            box(20, 48, 5.6, 9, 2, 2, white)
            box(20, 40, 8.2, 3, 3, 2, wood)
        }
    }

    func shadowSteps() {
        seven.rd(0, 0, 0, 84, 3, sandy)
        for iIndex in 0..<Int(10) {
            let i = G(iIndex)
            box((-46 + (i * 10)), -31, 3, 5, 3, (((10 - i) * 5.4) + 7), rock)
        }
        for iIndex in 0..<Int(10) {
            let i = G(iIndex)
            let x: G = (-46 + (i * 10))
            let q: G = ((10 - i) * 5.4)
            box(x, 0, 3, 5, 28, q, ((i).truncatingRemainder(dividingBy: 2) != 0 ? wall : rock))
            box(x, -9, (3 + q), 5, 19, 0.2, seven.flat(E.goldShade))
        }
        box(-46, -10, 57, 3.4, 3.4, 34, gold)
        box(-46, -10, 91, 5, 5, 5, shine)
    }

    func repairChest() {
        seven.rd(0, 0, 0, 50, 3, sandy)
        box(-4, -4, 3, 28, 18, 4, dark)
        box(-4, -4, 7, 26, 16, 24, wood)
        for x in ([-26, -4, 18] as [G]) {
            box(x, 12.4, 7, 2.4, 0.8, 24, gold)
        }
        for y in ([-12, 6] as [G]) {
            box(22.4, y, 7, 0.8, 2.4, 24, gold)
        }
        box(-4, -4, 31, 28, 18, 5, woodL)
        box(-4, -4, 36, 8, 2.4, 0.4, hole)
        box(-4, 12.8, 20, 4.4, 0.8, 7, shine)
        box(-4, -4, 38, 2.4, 0.8, 5, gold)
        func c(_ x: G, _ y: G, _ h: G, _ k: G) {
            for iIndex in 0..<Int(h) {
                let i = G(iIndex)
                seven.rd(x, y, (3 + (i * 3)), 6, 2.4, (((i + k)).truncatingRemainder(dividingBy: 2) != 0 ? silver : gold))
            }
        }
        c(-22, 30, 3, 0)
        c(-6, 34, 2, 1)
        c(10, 30, 4, 0)
        c(36, 8, 3, 1)
        c(34, -10, 2, 0)
    }

    func drawSecondKings(_ sprite: CodeSprite) {
        switch sprite {
            case .shunemHouse1: shunem(1)
            case .shunemHouse2: shunem(2)
            case .shunemHouse3: shunem(3)
            case .shunemHouse4: shunem(4)
            case .shunemHouse5: shunem(5)
            case .shunemHouse6: shunem(6)
            case .shunemHouse7: shunem(7)
            case .shunemHouse8: shunem(8)
            case .shunemHouse9: shunem(9)
            case .shunemHouse10: shunem(10)
            case .kingsRoad1: kingsRoad(0)
            case .kingsRoad2: kingsRoad(1)
            case .kingsRoad3: kingsRoad(2)
            case .kingsGate1: kingsGate(1)
            case .kingsGate2: kingsGate(2)
            case .kingsGate3: kingsGate(3)
            case .fireChariot: fireChariot()
            case .oilJars: oilJars()
            case .naamanRiver1: naamanRiver(0)
            case .naamanRiver2: naamanRiver(1)
            case .shadowSteps: shadowSteps()
            case .repairChest: repairChest()
            default: break
        }
    }
}
