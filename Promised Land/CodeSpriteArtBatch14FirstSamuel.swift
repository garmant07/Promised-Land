import SwiftUI

extension BatchFourteenArt {
    func shiloh(_ n: G) {
        box(0, 0, 0, 63, 63, 5, ((n > 3) ? lawn : sandy))
        box(-8, -10, 5, 50, 42, 3, rock)
        if n > 3 {
            for iIndex in 0..<Int(5) {
                let i = G(iIndex)
                box(
                    -14, (38 + (i * 5.4)), 5, 11, 2.4, 0.8, ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : rock)
                )
            }
        }
        let X: G = -12
        let Y: G = -18
        let z: G = 8
        let A: G = 42
        let B: G = 28
        let H = ([0, 0, 14, 42, 42, 46, 46, 46, 46, 46] as [G])[Int(n)]
        if n > 6 {
            box(0, -58, 5, 60, 3, 18, wall)
            box(-58, 0, 5, 3, 60, 18, wall)
            box(0, -58, 23, 61, 4, 3, rock)
            box(-58, 0, 23, 4, 61, 3, rock)
        }
        if n < 2 {
            for (x, y) in ([(-50, -44), (26, -44), (-50, 6), (26, 6)] as [(G, G)]) {
                box(x, y, z, 4, 4, 34, wood)
            }
            box(X, Y, z, A, B, 1, seven.flat(E.wallTop))
            for iIndex in 0..<Int(3) {
                let i = G(iIndex)
                box(20, (34 + (i * 7)), 5, 18, 2.8, 5, ((i).truncatingRemainder(dividingBy: 2) != 0 ? wood : woodL))
            }
            box(-34, 40, 5, 12, 9, 9, rock)
            box(-34, 40, 14, 9, 7, 7, wall)
            return
        }
        seven.bricks(X, Y, z, A, B, H, Int(max(2, round((H / 9)))), Int(5))
        if n < 3 {
            box(X, Y, (z + H), (A - 5), (B - 5), 0, seven.flat(E.wallTop))
        }
        if n > 2 {
            let on = (n > 7)
            for x in ([-44, 18] as [G]) {
                seven.win(x, ((Y + B) + 0.7), (z + 15), 4, 16, (on ? shine : hole))
                seven.win(x, ((Y + B) + 0.9), (z + 12), 5.6, 2.4, rock)
            }
            for y in ([-34, -8] as [G]) {
                seven.winR(((X + A) + 0.7), y, (z + 15), 4, 16, (on ? lit : hole))
            }
            box((X - 2), ((Y + B) + 1), z, 13, 1.4, 38, rock)
            seven.win((X - 2), ((Y + B) + 2.6), z, 9, 33, hole)
            box((X - 2), ((Y + B) + 3), z, 3.4, 0.6, 9, gold)
            box((X - 2), ((Y + B) + 3), (z + 9), 4.6, 0.6, 3, gold)
            ten.flame((X - 2), ((Y + B) + 4), (z + 12), 0.62)
        }
        if (n == 3) || (n == 4) {
            box(X, Y, ((z + H) + 0.1), (A - 4), (B - 4), 0, hole)
            if n > 3 {
                for iIndex in 0..<Int(6) {
                    let i = G(iIndex)
                    box((-47 + (i * 14)), Y, (z + H), 2.4, (B + 3), 4, wood)
                }
                box(X, Y, ((z + H) + 4), (A + 3), 2.4, 3, woodL)
            }
        }
        if n > 4 {
            let rz: G = (z + H)
            let a: G = (A + 7)
            let b: G = (B + 8)
            let p: G = 38
            box(X, Y, rz, a, b, 4, linen)
            box(X, Y, (rz + 4), a, b, 1, (E.cloth, E.clothShade, E.cloth), p)
            if n > 5 {
                for iIndex in 0..<Int(4) {
                    let i = G(iIndex)
                    let o: G = ((-a + (a / 4)) + ((i * a) / 2))
                    let w: G = (a / 9)
                    for qIndex in 0..<Int(16) {
                        let q = G(qIndex)
                        let t: G = ((q + 0.5) / 16)
                        box(
                            (X + o), (Y + (b * (1 - t))), (((rz + 4) + (p * t)) - 1), w, ((b / 32) + 0.5), 2.4,
                            ((i).truncatingRemainder(dividingBy: 2) != 0 ? ripe : red))
                    }
                }
            }
            for i in ([-1, 1] as [G]) {
                box((X + (i * a)), Y, ((rz + p) + 3), 1.8, 1.8, 9, wood)
            }
            if n > 8 {
                for i in ([-1, 0, 1] as [G]) {
                    box((X + (i * a)), Y, ((rz + p) + (i != 0 ? 12 : 5)), 3.6, 3.6, 5, gold)
                }
            }
            for iIndex in 0..<Int(8) {
                let i = G(iIndex)
                box(
                    (((X - a) + (a / 8)) + ((i * a) / 4)), ((Y + b) + 0.4), (rz - 5), ((a / 8) - 0.8), 0.8, 9,
                    ((n > 5) ? ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : ripe) : linen))
            }
            for iIndex in 0..<Int(5) {
                let i = G(iIndex)
                box(
                    ((X + a) + 0.4), (((Y - b) + (b / 5)) + ((i * b) * 0.4)), (rz - 5), 0.8, ((b / 5) - 0.8), 9,
                    ((n > 5) ? ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : ripe) : linen))
            }
        }
        if n > 5 {
            for o in ([-15, 11] as [G]) {
                box((X + o), ((Y + B) + 6), z, 3, 3, 42, gold)
                box((X + o), ((Y + B) + 6), (z + 42), 4.4, 4.4, 5, clay)
            }
        }
        if n > 6 {
            box(46, -34, 5, 12, 18, 26, wall)
            seven.winR(58, -34, 12, 5, 10, ((n > 7) ? lit : hole))
            seven.win(46, -16, 5, 5, 18, dark)
            box(46, -34, 31, 14, 20, 4, clay)
            box(46, -34, 35, 11, 17, 1.4, rock)
        }
        if n > 7 {
            box(40, 8, 5, 2.4, 2.4, 16, wood)
            seven.rd(40, 8, 19, 14, 8, leaf)
            seven.rd(39, 7, 27, 9, 6, leaf)
            box(-44, 24, 5, 9, 8, 10, bronze)
            ten.flame(-44, 24, 15, 0.9)
        }
        if n > 6 {
            func w(_ x: G, _ l: G) {
                box(x, 58, 5, l, 3, 13, wall)
                box(x, 58, 18, (l + 0.6), 4, 3, rock)
            }
            func r(_ y: G, _ l: G) {
                box(58, y, 5, 3, l, 13, wall)
                box(58, y, 18, 4, (l + 0.6), 3, rock)
            }
            r(24, 34)
            w(-43, 17)
            w(29, 29)
            for x in ([-25, -3] as [G]) {
                box(x, 58, 5, 4.4, 4.4, 24, linen)
                box(x, 58, 29, 5.4, 5.4, 4, gold)
                if n > 8 {
                    ten.flame(x, 58, 33, 0.6)
                }
            }
        }
        if n > 8 {
            for (x, y, c) in eight.byDepth(
                ([(14, 42, red), (26, 36, gold), (38, 40, ripe)] as [(G, G, Faces)]), coordinates: { ($0.0, $0.1) })
            {
                ten.plant(x, y, 5, c)
            }
        }
    }
    var EV: [(G, G)] {
        ([
            (54, -51), (49, -41), (41, -31), (32, -21), (23, -11), (14, 0), (6, 11), (-1, 23), (-8, 35), (-16, 46),
            (-26, 56),
        ] as [(G, G)])
    }
    func elahBrook(_ k: G) {
        for (x, y) in EV {
            seven.rd(x, y, 0, (k != 0 ? 13.6 : 11), 1, (k != 0 ? lawn : rock))
        }
        for (x, y) in EV {
            seven.rd(x, y, 1.2, (k != 0 ? 10 : 9), 0.3, seven.flat((k != 0 ? E.water : E.goldShade)))
        }
        for (i, (x, y)) in EV.enumerated() {
            if i % 2 != 0 {
                if k != 0 { box(x - 2, y + 3, 1.7, 3.4, 0.8, 0.2, pearl) } else { box(x, y, 1.6, 3.6, 2.6, 1.6, rock) }
            }
        }
        if k != 0 {
            for (x, y) in eight.byDepth(
                ([(19, -6), (11, 3), (20, 5), (7, 14), (15, 13)] as [(G, G)]), coordinates: { ($0.0, $0.1) })
            {
                seven.rd(x, y, 1.7, 4.2, 2.2, white)
                seven.rd(x, y, 3.9, 2.8, 0.8, linen)
            }
        }
    }
    func giantArmour() {
        seven.rd(0, 0, 0, 50, 4, rock)
        box(0, 0, 4, 6, 6, 60, wood)
        box(0, 0, 58, 30, 5, 5, wood)
        box(0, 0, 24, 22, 14, 9, dark)
        box(0, 0, 32, 21, 13, 34, bronze)
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            for jIndex in 0..<Int(4) {
                let j = G(jIndex)
                box(
                    (-14 + (j * 9.4)), 13.4, (35 + (i * 10)), 3.8, 0.5, 7,
                    ((i).truncatingRemainder(dividingBy: 2) != 0 ? gold : bronze))
            }
        }
        for x in ([-26, 26] as [G]) {
            box(x, 0, 56, 8, 10, 10, bronze)
        }
        box(0, 0, 66, 8, 8, 6, wood)
        box(0, 0, 72, 13, 12, 18, bronze)
        box(0, 12.4, 76, 8, 0.6, 7, hole)
        box(0, 0, 90, 10, 9, 5, bronze)
        box(0, -2, 95, 3, 9, 12, clay)
        box(40, -4, 4, 2.4, 2.4, 132, wood)
        box(40, -4, 136, 5, 2.4, 8, bronze)
        box(40, -4, 144, 3.4, 2, 8, gold)
        box(40, -4, 152, 1.6, 1.4, 6, shine)
        seven.rd(-34, 28, 4, 8, 4, wood)
        box(-30, 26, 6, 19, 3, 40, wood)
        box(-30, 29.4, 9, 16, 0.6, 34, bronze)
        box(-30, 30.4, 22, 6, 0.8, 9, gold)
    }
    func arkCart() {
        func wheel(_ x: G, _ y: G) {
            seven.disc(x, y, 0, 15, 2, dark)
        }
        func hub(_ x: G, _ y: G) {
            box(x, (y + 2.2), 11, 4, 1, 8, gold)
        }
        box(-8, 0, 20, 42, 20, 5, wood)
        for y in ([-19, 19] as [G]) {
            box(-8, y, 25, 42, 1.4, 5, woodL)
        }
        box(46, 0, 20, 14, 2.4, 3.4, wood)
        box(-10, 0, 25, 24, 12, 22, gold)
        for x in ([-27, -10, 7] as [G]) {
            box(x, 12.2, 29, 5, 0.5, 14, shine)
        }
        box(-10, 0, 47, 26, 14, 3, shine)
        for x in ([-28, 8] as [G]) {
            let s: G = ((x < 0) ? 1 : -1)
            box(x, 0, 50, 3.4, 6, 17, gold)
            box((x + (s * 6)), 0, 62, 7, 7, 2.6, shine)
            box(x, 0, 67, 2.6, 3, 5, gold)
        }
        box(-10, 15, 34, 38, 1.4, 2.6, dark)
        for x in ([-30, 14] as [G]) {
            wheel(x, 22)
            hub(x, 22)
        }
    }
    func ebenezer() {
        seven.rd(0, 0, 0, 52, 4, lawn)
        seven.rd(0, 0, 4, 34, 6, rock)
        _ = ([(20, 34), (18, 30), (14, 20)] as [(G, G)]).enumerated().reduce(G(10)) { z, item in
            let (i, (r, h)) = item
            seven.rd(-2 + G(i), -2 + G(i), z, r, h, i % 2 != 0 ? wall : rock)
            return z + h
        }
        box(-2, 20, 40, 9, 0.6, 2.6, seven.flat(E.window))
        box(-2, 20, 48, 7, 0.6, 2.6, seven.flat(E.window))
        for (x, y, c) in ([(-34, 26, ripe), (32, 20, gold), (6, 40, red)] as [(G, G, Faces)]) {
            box(x, y, 4, 2.4, 2.4, 7, leaf)
            box(x, y, 11, 5.4, 5.4, 5, c)
        }
    }
    func slingStand() {
        seven.rd(0, 0, 0, 48, 3, lawn)
        seven.rd(-10, -8, 3, 24, 14, rock)
        seven.rd(-10, -8, 17, 20, 6, wall)
        box(-16, -8, 23, 9, 8, 10, woodL)
        box(-16, -8, 33, 10, 9, 3, wood)
        box(4, -10, 23, 9, 5, 2, dark)
        box(4, -2, 23, 3, 5, 2, wood)
        for (x, y) in eight.byDepth(
            ([(18, 20), (26, 14), (10, 28), (22, 28), (32, 22)] as [(G, G)]), coordinates: { ($0.0, $0.1) })
        {
            seven.rd(x, y, 3, 5.4, 4, white)
        }
        box(-36, 16, 3, 2, 2, 86, wood)
        for (o, z) in ([(3, 88), (8, 91), (13, 88), (14, 81)] as [(G, G)]) {
            box((-36 + o), 16, z, 3.4, 2, 5, wood)
        }
    }
    func drawFirstSamuel(_ sprite: CodeSprite) {
        switch sprite {
        case .shiloh1:
            shiloh(1)
        case .shiloh2:
            shiloh(2)
        case .shiloh3:
            shiloh(3)
        case .shiloh4:
            shiloh(4)
        case .shiloh5:
            shiloh(5)
        case .shiloh6:
            shiloh(6)
        case .shiloh7:
            shiloh(7)
        case .shiloh8:
            shiloh(8)
        case .shiloh9:
            shiloh(9)
        case .elahBrook1:
            elahBrook(0)
        case .elahBrook2:
            elahBrook(1)
        case .arkCart:
            arkCart()
        case .ebenezer:
            ebenezer()
        case .slingStand:
            slingStand()
        case .giantArmour:
            giantArmour()
        default: break
        }
    }
}
