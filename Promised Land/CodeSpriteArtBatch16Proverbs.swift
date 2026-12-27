import SwiftUI

extension BatchSixteenArt {

    // MARK: Proverbs: the House of Wisdom and its seven pillars, in ten steps

    func wisePillar(_ x: G, _ y: G, _ z: G, _ h: G, _ c: Faces) {
        rd(x, y, z, 6.4, 4, rock)
        rd(x, y, z + 4, 4.2, h - 14, linen)
        rd(x, y, z + h * 0.42, 4.8, 5, c)
        rd(x, y, z + h - 10, 5.4, 4, gold)
        box(x, y, z + h - 6, 6.4, 6.4, 6, rock)
    }

    func wisdomHouse(_ n: G) {
        box(0, 0, 0, 63, 63, 4, n > 2 ? lawn : sandy)
        let X: G = -4, Y: G = -10
        if n < 2 {
            rd(-6, -6, 4, 54, 5, lawn)
            for (x, y) in [(-44, -44), (32, -44), (-44, 24), (32, 24)] as [(G, G)] {
                box(x, y, 8, 1.8, 1.8, 16, wood)
                box(x, y, 22, 3, 3, 3, red)
            }
            box(-6, -44, 20, 38, 0.5, 0.8, linen)
            box(-44, -10, 20, 0.5, 34, 0.8, linen)
            box(6, 34, 9, 12, 7, 8, rock)
            box(26, 40, 4, 8, 6, 7, wall)
            return
        }
        box(X, Y + 8, 4, 58, 54, 5, rock)
        box(X, Y + 4, 9, 55, 48, 5, wall)
        let z: G = 14
        for i in [2, 1, 0] as [G] {
            box(X, 58 - i * 3.4 + 1, 4, 18, 2, 3 + i * 2.6, rem(i, 2) != 0 ? wall : rock)
        }
        if n < 3 {
            for i in idx(5) {
                box(X - 40 + i * 20, Y, z, 8, 30, 0.5, rem(i, 2) != 0 ? rock : linen)
            }
            box(30, 20, z, 10, 7, 8, wall)
            return
        }
        let H: G = n < 4 ? 20 : 62
        let on = n > 7
        let a: G = 48, b: G = 26
        // the house wall behind the pillars
        bricks(X, Y - 10, z, a, b, H, Int(round(H / 9)), 6)
        if n < 4 {
            box(X, Y - 10, z + H, a - 5, b - 5, 0, hole)
            return
        }
        let f: G = Y - 10 + b
        win(X, f + 0.8, z, 10, 38, rock)
        win(X, f + 1.8, z, 8, 35, n > 8 ? gold : dark)
        if n > 8 {
            for o in [-4, 4] as [G] {
                win(X + o, f + 2.6, z + 4, 2.8, 26, shine)
            }
        }
        for o in [-32, -19, 19, 32] as [G] {
            pane(X + o, f + 0.8, z + 20, 4, 17, on)
        }
        for y in [-14, 6] as [G] {
            paneR(X + a + 0.8, Y - 10 + y, z + 20, 4.4, 17, on)
        }
        if n > 5 {
            box(X, Y - 10, z + H, a + 3, b + 3, 5, clay)
            box(X, Y - 10, z + H + 5, a + 1, b + 1, 1.6, rock)
        } else {
            box(X, Y - 10, z + H, a - 4, b - 4, 0, hole)
        }
        // Wisdom has set her table
        if n > 4 {
            let y: G = f + 11
            for x in [-18, 18] as [G] {
                box(X + x, y, z, 2, 4, 9, wood)
            }
            box(X, y, z + 9, 24, 6, 2.4, woodL)
            box(X, y, z + 11.4, 22, 5.2, 1, linen)
            for (x, c) in [(-14, gold), (12, ripe)] as [(G, Faces)] {
                rd(X + x, y, z + 12.4, 4, 3, wood)
                rd(X + x, y, z + 15.4, 3, 2.6, c)
            }
            for x in [-4, 4] as [G] {
                box(X + x, y, z + 12.4, 1.4, 1.4, 5, gold)
            }
        }
        // seven pillars, each with its own band
        let py: G = Y + 40
        let h: G = 62
        let C: [Faces] = [red, gold, leaf, royalB, purple, clay, ripe]
        if n < 5 {
            for i in idx(7) {
                rd(X - 48 + i * 16, py, z, 6.4, 4, rock)
            }
        } else {
            for (iIndex, i) in idx(7).enumerated() {
                wisePillar(X - 48 + i * 16, py, z, h, C[iIndex])
            }
        }
        if n > 5 {
            let R: G = z + 62
            box(X, Y + 26, R, 56, 20, 5, wood)
            box(X, Y + 26, R + 5, 57, 21, 2, n > 8 ? gold : rock)
            tiled(X, Y + 26, R + 7, 56, 21, 15)
            if n > 6 { // upper room with its balcony
                let Q: G = z + H + 6.6
                box(X - 2, Y - 16, Q, 30, 17, 40, wall)
                for o in [-18, -6, 6, 18] as [G] {
                    pane(X - 2 + o, Y + 1.8, Q + 17, 3.2, 15, on)
                }
                for o in [-7, 7] as [G] {
                    paneR(X + 28.8, Y - 16 + o, Q + 17, 3.2, 15, on)
                }
                if n > 8 { box(X - 2, Y + 2, Q + 34, 29, 0.6, 3, gold) }
                box(X - 2, Y - 16, Q + 40, 33, 20, 4, rock)
                roofC(X - 2, Y - 16, Q + 44, 32, 19, 18, purple, E.domeShade)
                if n > 9 {
                    box(X - 2, Y - 16, Q + 66, 5, 5, 6, gold)
                    flame(X - 2, Y - 16, Q + 72, 0.8)
                }
            }
        }
        if n > 8 {
            for (x, y, c) in [(-54, 54, red), (-38, 56, gold), (32, 56, ripe), (50, 54, red)] as [(G, G, Faces)] {
                flowerAt(x, y, 4, c)
            }
            box(56, -24, 4, 5, 12, 14, wood)
            box(56, -24, 18, 5.6, 12.6, 3, gold)
        }
        if n > 9 {
            for x in [-22, 14] as [G] {
                box(X + x + 4, 59, 4, 2.6, 2.6, 16, rock)
                flame(X + x + 4, 59, 20, 0.66)
            }
            garland(X, py + 7.4, z + 60, 48, 13)
            palmAt(57, 10, 4, 0.42)
        }
    }

    /// The gate where Wisdom calls out, with its seats. n: 2 with the town elders' seats and awning.
    func wisdomGate(_ n: G) {
        box(0, 0, 0, 62, 40, 3, n > 1 ? lawn : sandy)
        let h: G = n < 2 ? 26 : 56
        for x in [-40, 40] as [G] {
            bricks(x, -8, 3, 18, 15, h, n < 2 ? 3 : 6, 3)
            if n > 1 {
                box(x, -8, 3 + h, 20, 17, 4, rock)
                for o in [-13, 0, 13] as [G] {
                    cren(x + o, 6, 7 + h)
                }
                cren(x + 17, -17, 7 + h)
                pane(x, 7.8, 33, 3, 12, true)
                if x > 0 { paneR(58.8, -8, 33, 3, 12, true) }
            }
        }
        if n < 2 {
            box(0, 14, 3, 12, 7, 8, rock)
            return
        }
        box(0, -14, 3, 22, 7, 44, hole)
        for s in [-1, 1] as [G] {
            box(s * 20, -2, 3, 1.4, 9, 38, wood)
            for q in [8, 26] as [G] {
                box(s * 18.4, -2, 3 + q, 0.4, 9, 3, bronze)
            }
        }
        box(0, -8, 41, 22, 13, 16, wall)
        box(0, -8, 57, 23, 15, 4, rock)
        for o in [-14, 0, 14] as [G] {
            cren(o, 5, 61)
        }
        box(0, 5.4, 45, 13, 0.5, 8, linen)
        for i in idx(2) {
            box(0, 6, 47 + i * 3, 10 - i * 3, 0.3, 1, inkC)
        }
        let seats: [Faces] = [purple, red, gold]
        for x in [-40, 40] as [G] {
            box(x, 20, 3, 17, 6, 8, rock)
            box(x, 20, 11, 18, 7, 2.4, wall)
            for o in [-9, 0, 9] as [G] {
                box(x + o, 20, 13.4, 3.6, 5, 1.8, seats[Int((o + 9) / 9)])
            }
        }
        for x in [-58, -22] as [G] {
            box(x, 30, 3, 1.4, 1.4, 34, wood)
        }
        for i in idx(6) {
            box(-56 + i * 6.4, 20, 36, 3.2, 11, 2, rem(i, 2) != 0 ? linen : purple)
        }
    }

    /// The ant hill. n: 1 small, 2 bigger with a trail of ants carrying grain, 3 with its storerooms showing.
    func antHill(_ n: G) {
        rd(0, 0, 0, 70, 3, lawn)
        let N: G = n < 2 ? 3 : 5
        let r: G = n < 2 ? 30 : 44
        for i in idx(N) {
            rd(-14, -14, 3 + i * 9, r - i * (r - 10) / N, 9, rem(i, 2) != 0 ? (E.goldShade, E.woodLight, E.goldDome) : soil)
        }
        rd(-14, -14, 3 + N * 9, 6, 0, hole)
        func ant(_ x: G, _ y: G, _ z: G, _ g: Faces?, _ d: Bool) {
            func q(_ i: G, _ a: G, _ b: G, _ h: G, _ c: Faces, _ k: G = 0) {
                if d {
                    box(x, y + i, z + k, b, a, h, c)
                } else {
                    box(x + i, y, z + k, a, b, h, c)
                }
            }
            for i in [-3, 0, 3] as [G] {
                q(i, 0.7, 4, 1.4, hole)
            }
            q(-5, 3, 2.6, 4, dark, 1.2)
            q(0, 2, 1.8, 3, dark, 1.4)
            q(4.4, 2.4, 2.2, 3.4, dark, 1.4)
            if let g { q(4.4, 3, 2.6, 3.6, g, 5) }
        }
        if n > 2 {
            for (y, z, w, h) in [(-14, 10, 9, 9), (4, 24, 6, 7), (-26, 26, 6, 7)] as [(G, G, G, G)] {
                box(-14 + 44 - (z > 20 ? 13 : 0) + 0.6, y, z, 0.5, w, h, hole)
            }
            for (y, z) in [(-18, 10), (-12, 10), (-9, 10), (-15, 13)] as [(G, G)] {
                box(31, y, z, 0.6, 2.4, 3, gold)
            }
            for (x, z, w, h) in [(-16, 10, 10, 9), (-24, 24, 7, 8)] as [(G, G, G, G)] {
                box(x, z > 20 ? 17.6 : 30.6, z, w, 0.5, h, hole)
                for o in [-5, 0, 5] as [G] {
                    if abs(o) < w - 2 { box(x + o, (z > 20 ? 17.6 : 30.6) + 0.6, z, 2.2, 0.5, 3.4, gold) }
                }
            }
        }
        ant(20, 30, 3, n > 1 ? gold : nil, false)
        ant(38, 14, 3, n > 1 ? leaf : nil, true)
        if n > 1 {
            ant(0, 40, 3, gold, false)
            ant(-20, 46, 3, nil, false)
            ant(44, -8, 3, gold, true)
            ant(6, 6, 21, gold, true)
            sheafAt(48, 34, 3, 0.6)
        }
        if n > 2 {
            ant(30, 46, 3, gold, false)
            for (x, y) in [(12, 50), (52, 14), (40, 40)] as [(G, G)] {
                box(x, y, 3, 2.4, 1.6, 1.6, gold)
            }
        }
    }

    /// Fair scales, balanced with gold and stone weights.
    func fairScales() {
        rd(0, 0, 0, 36, 4, rock)
        rd(0, 0, 4, 22, 4, wall)
        box(0, 0, 8, 3, 3, 66, gold)
        box(0, 0, 74, 5, 5, 5, shine)
        box(0, 0, 66, 38, 2, 3.4, wood)
        for x in [-36, 36] as [G] {
            for o in [-7, 7] as [G] {
                box(x + o * 0.6, 0, 38, 0.5, 0.5, 28, flat(E.goldShade))
            }
            rd(x, 0, 34, 13, 3.6, gold)
            rd(x, 0, 37.6, 10, 0, flat(E.goldShade))
        }
        for (i, j, _) in [(-4, -3, 0), (4, -2, 0), (0, 4, 0)] as [(G, G, G)] {
            box(-36 + i, j, 37.6, 3.4, 3.4, 5, shine)
        }
        box(36, 0, 37.6, 5, 5, 8, wall)
        box(36, 0, 45.6, 2.4, 2.4, 2.4, rock)
    }

    /// Gold apples on a silver tray.
    func goldApples() {
        rd(0, 0, 0, 30, 3, wood)
        rd(0, 0, 3, 8, 16, woodL)
        rd(0, 0, 19, 36, 3, silver)
        rd(0, 0, 22, 39, 3, (E.waterShine, E.water, E.foam))
        rd(0, 0, 25, 33, 0, flat(E.waterShine))
        func A(_ x: G, _ y: G, _ z: G) {
            rd(x, y, z, 7, 3, gold)
            rd(x, y, z + 3, 8.4, 7, gold)
            rd(x, y, z + 10, 6, 2.4, shine)
            box(x, y, z + 12.4, 1, 1, 4, wood)
            box(x + 2.6, y, z + 14, 2.4, 1.4, 1.2, leaf)
        }
        let apples: [(G, G)] = [(-16, -12), (4, -20), (20, -4), (-20, 8), (-2, 18), (14, 14)]
        for (x, y) in byDepth(apples, { ($0.0, $0.1) }) {
            A(x, y, 25)
        }
        A(-6, -4, 37)
        A(7, 2, 37)
    }

    /// The strong tower, a safe place to run to. n: 2 finished.
    func strongTower(_ n: G) {
        rd(0, 0, 0, 62, 4, rock)
        if n < 2 {
            for i in idx(3) {
                rd(0, 0, 4 + i * 10, 38, 10, rem(i, 2) != 0 ? wall : rock)
            }
            rd(0, 0, 34, 31, 0, hole)
            box(46, 20, 4, 8, 7, 8, wall)
            return
        }
        for i in idx(9) {
            rd(0, 0, 4 + i * 11, 38 - i * 0.8, 11, rem(i, 2) != 0 ? wall : rock)
        }
        win(-4, 38.6, 4, 9, 30, rock)
        win(-4, 39.6, 4, 7, 27, gold)
        for z in [52, 82] as [G] {
            pane(-3, 36, z, 3, 12, true)
            paneR(36, -3, z, 3, 12, true)
        }
        rd(0, 0, 103, 40, 5, rock)
        rd(0, 0, 108, 34, 0.4, flat(E.wallTop))
        let crown: [(G, G)] = [(-37, -10), (-10, -37), (18, -33), (-33, 18), (37, -8), (-8, 37), (37, 8), (24, 28), (10, 37)]
        for (x, y) in byDepth(crown, { ($0.0, $0.1) }) {
            box(x, y, 108, 5, 5, 9, wall)
        }
        rd(-4, -4, 108, 16, 16, wall)
        rd(-4, -4, 124, 20, 6, tile)
        rd(-4, -4, 130, 14, 6, tile)
        rd(-4, -4, 136, 8, 6, tile)
        box(-4, -4, 142, 2, 2, 14, gold)
        pennant(24, -14, 108, 38, purple)
        for i in idx(3) {
            box(-4, 42 + i * 4, 2, 11, 2.2, 8 - i * 2.4, wall)
        }
        for (x, y, c) in [(-34, 44, red), (44, 30, gold), (24, 48, ripe)] as [(G, G, Faces)] {
            flowerAt(x, y, 2, c)
        }
    }

    /// Four small and wise creatures: ants, rock badgers, locusts and a lizard.
    func smallWise() {
        rd(0, 0, 0, 68, 3, lawn)
        vox(-10, -10, 3, 5, 10, 9, { i, j in
            let d = hypot(i - 1.4, j - 1.4)
            return d > 3.4 ? 0 : max(9, 54 - d * 16)
        }, { k, i, j, _ in
            rem(k * 2 + i + j, 4) != 0 ? rock : wall
        })
        func hy(_ x: G, _ y: G, _ z: G, _ s: G) {
            box(x, y, z, 9 * s, 6 * s, 9 * s, hyrax)
            box(x + 8 * s, y, z + 5 * s, 4.6 * s, 4.6 * s, 8 * s, hyrax)
            box(x + 12.8 * s, y, z + 6 * s, 1 * s, 2 * s, 2 * s, hole)
            for j in [-3.6, 3.6] as [G] {
                box(x + 6.4 * s, y + j * s, z + 13 * s, 1.4 * s, 1.4 * s, 2 * s, hyrax)
            }
            box(x + 9 * s, y + 4.8 * s, z + 9 * s, 1, 0.3, 1.8, hole)
        }
        hy(-26, -22, 57, 1)
        hy(12, -30, 30, 1.1)
        hy(-34, 20, 30, 1)
        hy(8, 8, 30, 0.8)
        func lz(_ x: G, _ y: G, _ z: G) {
            box(x - 11, y, z, 6, 1.2, 1.6, leaf)
            box(x, y, z, 7, 2.6, 3, leaf)
            box(x + 9, y, z + 0.6, 3.6, 2.4, 3, young)
            for i in [-4, 4] as [G] {
                box(x + i, y, z, 1, 5, 1, leaf)
            }
            box(x + 10, y + 2.5, z + 2, 0.8, 0.3, 1, hole)
        }
        lz(20, 36, 3)
        func lo(_ x: G, _ y: G, _ z: G) {
            box(x, y, z + 2, 7, 2, 3, young)
            box(x - 2, y, z + 5, 6, 1.4, 1.4, gold)
            box(x + 7, y, z + 3, 2.2, 2, 3.4, leaf)
            for j in [-2.6, 2.6] as [G] {
                box(x - 3, y + j, z, 1, 0.7, 7, leaf)
            }
        }
        lo(44, 14, 3)
        lo(48, -6, 3)
        lo(-4, 50, 3)
        for i in idx(5) {
            box(-34 + i * 7, 42, 3, 2.2, 1.2, 2.4, dark)
        }
    }

    /// The path of the righteous, brighter from end to end. k: 0 first light, 1 half way, 2 full day.
    var BP: [(G, G)] {
        [(-62, 30), (-54, 24), (-45, 20), (-36, 18), (-27, 18), (-18, 19), (-9, 20), (0, 19),
         (9, 15), (17, 9), (24, 1), (30, -8), (37, -16), (45, -22), (54, -26), (62, -30)]
    }

    func brightPath(_ k: G) {
        for (x, y) in BP {
            rd(x, y, 0, 12, 1, lawn)
        }
        let light: [Color] = [E.goldShade, E.goldDome, E.goldShine, E.foam]
        for (i, p) in BP.enumerated() {
            let (x, y) = p
            rd(x, y, 1.1, 9.6, 0.3, flat(light[Int(min(3, floor(G(i) / 16 * 2.2) + k))]))
        }
        for (i, p) in BP.enumerated() {
            let (x, y) = p
            if i % 2 != 0 {
                box(x + G(i % 4 - 2), y - 1, 1.5, 2.4, 2, 0.3, flat(k > 1 ? E.foam : E.wallTop))
            }
        }
        if k != 0 {
            for (i, p) in BP.enumerated() {
                let (x, y) = p
                if i % 3 == 1 {
                    box(x + 2, y - 11, 1, 1.4, 1.4, 5, leaf)
                    box(x + 2, y - 11, 6, 3, 3, 3, i % 2 != 0 ? gold : red)
                }
            }
        }
    }

    /// The wise woman's table: spinning, bread and a lamp that does not go out.
    func nobleTable() {
        box(0, 0, 0, 56, 44, 1.4, ripe)
        box(0, 0, 1.4, 52, 40, 0.3, flat(E.domeShine))
        for x in [-34, 34] as [G] {
            for y in [-14, 8] as [G] {
                box(x, y, 1.7, 2.2, 2.2, 20, wood)
            }
        }
        box(0, -3, 21.7, 40, 16, 4, woodL)
        box(-26, -6, 25.7, 7, 6, 3, wood)
        box(-26, -6, 28.7, 1.4, 1.4, 30, wood)
        rd(-26, -6, 40, 6, 14, linen)
        rd(-26, -6, 54, 4, 5, linen)
        box(-12, 2, 25.7, 6, 4, 4, red)
        box(-12, 2, 29.7, 5.4, 3.6, 4, purple)
        box(-12, 2, 33.7, 5, 3.2, 3, royalB)
        for (x, y) in [(4, -9), (14, -8)] as [(G, G)] {
            rd(x, y, 25.7, 5, 5, (E.goldShade, E.woodLight, E.goldDome))
        }
        rd(8, 4, 25.7, 8, 3, clay)
        for (i, j, c) in [(-3, 0, ripe), (3, 1, red)] as [(G, G, Faces)] {
            box(8 + i, 4 + j, 28.7, 2.6, 2.6, 4, c)
        }
        rd(30, -4, 25.7, 5, 4, gold)
        rd(30, -4, 29.7, 3, 7, gold)
        rd(30, -4, 36.7, 6, 3, gold)
        flame(30, -4, 39.7, 0.8)
        rd(-20, 28, 1.7, 11, 8, wood)
        for (i, j, c) in [(-4, -3, linen), (4, -2, purple), (0, 4, red)] as [(G, G, Faces)] {
            rd(-20 + i, 28 + j, 9.7, 5, 5, c)
        }
        box(20, 26, 1.7, 10, 8, 9, wood)
        box(20, 26, 10.7, 10.6, 8.6, 3, gold)
    }

    func drawProverbs(_ sprite: CodeSprite) {
        switch sprite {
        case .wisdomHouse1: wisdomHouse(1)
        case .wisdomHouse2: wisdomHouse(2)
        case .wisdomHouse3: wisdomHouse(3)
        case .wisdomHouse4: wisdomHouse(4)
        case .wisdomHouse5: wisdomHouse(5)
        case .wisdomHouse6: wisdomHouse(6)
        case .wisdomHouse7: wisdomHouse(7)
        case .wisdomHouse8: wisdomHouse(8)
        case .wisdomHouse9: wisdomHouse(9)
        case .wisdomHouse10: wisdomHouse(10)
        case .wisdomGate1: wisdomGate(1)
        case .wisdomGate2: wisdomGate(2)
        case .brightPath1: brightPath(0)
        case .brightPath2: brightPath(1)
        case .brightPath3: brightPath(2)
        case .antHill1: antHill(1)
        case .antHill2: antHill(2)
        case .antHill3: antHill(3)
        case .fairScales: fairScales()
        case .strongTower1: strongTower(1)
        case .strongTower2: strongTower(2)
        case .goldApples: goldApples()
        case .smallWise: smallWise()
        case .nobleTable: nobleTable()
        default: break
        }
    }
}
