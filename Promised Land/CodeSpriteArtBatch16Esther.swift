import SwiftUI

extension BatchSixteenArt {

    // MARK: Esther: the palace at Susa, in ten steps

    /// Tall Persian column with a double-bull top.
    func bullCol(_ x: G, _ y: G, _ z: G, _ h: G, _ g: Bool, _ d: Bool) {
        box(x, y, z, 4.6, 4.6, 3, rock)
        rd(x, y, z + 3, 4, 3, linen)
        box(x, y, z + 6, 2.6, 2.6, h - 18, linen)
        box(x, y, z + h - 12, 4, 4, 3.6, g ? gold : rock)
        if d {
            box(x, y, z + h - 8.4, 2.6, 8, 5, g ? gold : linen)
            box(x, y + 8.6, z + h - 6, 2.2, 2, 5, g ? shine : rock)
        } else {
            box(x, y, z + h - 8.4, 8, 2.6, 5, g ? gold : linen)
            box(x + 8.6, y, z + h - 6, 2, 2.2, 5, g ? shine : rock)
        }
        box(x, y, z + h - 3.4, 4, 4, 3.4, rock)
    }

    func merlon(_ x: G, _ y: G, _ z: G, _ c: Faces, _ d: Bool) {
        if d {
            box(x, y, z, 2, 5, 4, c)
            box(x, y, z + 4, 2, 3, 3.4, c)
            box(x, y, z + 7.4, 2, 1.2, 3, c)
        } else {
            box(x, y, z, 5, 2, 4, c)
            box(x, y, z + 4, 3, 2, 3.4, c)
            box(x, y, z + 7.4, 1.2, 2, 3, c)
        }
    }

    /// Glazed tile band round the two near sides.
    func glaze(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G) {
        box(x, y, z, a + 0.6, b + 0.6, h, royalB)
        let m = round(a / 6)
        let q = round(b / 6)
        for i in idx(m) {
            box(x - a + (i + 0.5) * 2 * a / m, y + b + 0.8, z + h * 0.24, 2, 0.4, h * 0.52, rem(i, 2) != 0 ? gold : pearl)
        }
        for i in idx(q) {
            box(x + a + 0.8, y - b + (i + 0.5) * 2 * b / q, z + h * 0.24, 0.4, 2, h * 0.52, rem(i, 2) != 0 ? gold : pearl)
        }
    }

    func susaPalace(_ n: G) {
        box(0, 0, 0, 63, 63, 4, n > 3 ? lawn : sandy)
        let X: G = -6, Y: G = -8, T: G = 26
        box(X, Y, 4, 57, 53, 4, rock)
        bricks(X, Y, 8, 54, 50, T - 8, 2, 7)
        if n > 5 { glaze(X, Y, 14, 54.6, 50.6, 8) }
        box(X, Y, 22, 54, 50, T - 22, wall)
        box(X, Y, T, 56, 52, 2.4, rock)
        box(X, Y, T + 2.4, 54, 50, 0.3, flat(E.wallTop))
        let z: G = T + 2.7
        if n < 2 {
            for (x, y) in [(-46, -44), (-20, -46), (-46, -18)] as [(G, G)] {
                box(x, y, z, 9, 7, 8, wall)
            }
            box(20, 10, z, 14, 7, 6, rock)
            for i in idx(3) {
                box(-10, 46 + i * 5, 4, 14, 2.6, 14 - i * 4, rock)
            }
            return
        }
        // the double stairway on the left-hand face
        let sy: G = Y + 50
        for i in idx(8) {
            for s in [-1, 1] as [G] {
                box(X + s * (12 + i * 4.4), sy + 7, 4, 2.2, 5, T - 2 - i * 2.7, rem(i, 2) != 0 ? wall : rock)
            }
        }
        box(X, sy + 7, 4, 10, 6, T - 1.6, wall)
        box(X, sy + 13.2, 8, 7, 0.5, 12, n > 5 ? royalB : rock)
        box(X, sy + 13.8, 10, 2, 0.4, 8, n > 5 ? gold : wall)
        for o in [-4.6, 4.6] as [G] {
            box(X + o, sy + 13.8, 11, 1, 0.4, 6, n > 5 ? pearl : wall)
        }
        // the back hall
        let hz: G = n < 3 ? 20 : 70
        box(X - 6, Y - 32, z, 46, 15, hz, wall)
        box(X - 37, Y + 4, z, 14, 34, n < 3 ? 12 : 48, wall)
        if n < 3 {
            for i in idx(4) {
                box(X - 14 + i * 18, Y + 34, z, 4.6, 4.6, 3, rock)
            }
            for i in idx(2) {
                box(X + 40, Y - 6 + i * 20, z, 4.6, 4.6, 3, rock)
            }
            return
        }
        let on = n > 8
        let g = n > 6
        let h: G = 62
        if n > 3 {
            box(X - 6, Y - 32, z + hz, 48, 17, 4, wood)
            box(X - 6, Y - 32, z + hz + 4, 46, 15, 1.4, rock)
        }
        // Behind the columns: tiled wall and the throne
        win(X + 8, Y - 16.4, z, 16, 42, n > 4 ? purple : rock)
        if n > 4 {
            for o in [-12, -4, 4, 12] as [G] {
                win(X + 8 + o, Y - 15.4, z, 1, 42, flat(E.domeShade))
            }
            box(X + 8, Y - 9, z, 14, 7, 4, rock)
            box(X + 8, Y - 10, z + 4, 9, 5, 7, gold)
            box(X + 8, Y - 13, z + 11, 9, 1.6, 22, gold)
            box(X + 8, Y - 9, z + 11, 7, 4, 2, purple)
            for o in [-8, 8] as [G] {
                box(X + 8 + o, Y - 8, z + 11, 1.4, 5, 6, shine)
            }
        }
        if n > 5 {
            win(X - 22, Y - 16.4, z + 44, 20, 8, royalB)
            win(X + 30, Y - 16.4, z + 44, 6, 8, royalB)
        }
        bullCol(X - 14, Y + 4, z, h, g, false)
        bullCol(X + 40, Y - 14, z, h, g, true)
        bullCol(X + 40, Y + 8, z, h, g, true)
        for i in idx(4) {
            bullCol(X - 18 + i * 19.3, Y + 30, z, h, g, false)
        }
        // left wing
        if n > 3 {
            box(X - 37, Y + 4, z + 48, 16, 36, 4, wood)
            box(X - 37, Y + 4, z + 52, 14, 34, 1.2, rock)
            pane(X - 42, Y + 38.8, z + 14, 3.4, 16, on)
            pane(X - 31, Y + 38.8, z + 14, 3.4, 16, on)
        }
        if n > 3 {
            let R: G = z + h
            box(X + 10, Y + 10, R, 40, 28, 5, wood)
            box(X + 10, Y + 10, R + 5, 41, 29, 3, n > 5 ? gold : rock)
            if n > 5 {
                glaze(X + 10, Y + 10, R + 8, 39, 27, 8)
            } else {
                box(X + 10, Y + 10, R + 8, 39, 27, 8, wall)
            }
            box(X + 10, Y + 10, R + 16, 40.4, 28.4, 2.4, n > 5 ? gold : rock)
            let Q: G = R + 18.4
            if n > 6 { // upper hall
                box(X - 2, Y - 8, Q, 27, 20, 34, wall)
                for o in [-16, -5, 6, 17] as [G] {
                    pane(X - 2 + o, Y + 12.8, Q + 9, 3, 15, on)
                }
                for o in [-9, 5] as [G] {
                    paneR(X + 25.8, Y - 8 + o, Q + 9, 3, 15, on)
                }
                glaze(X - 2, Y - 8, Q + 27, 27, 20, 7)
                box(X - 2, Y - 8, Q + 34, 29, 22, 3.4, gold)
                for i in idx(4) {
                    merlon(X - 22 + i * 14, Y + 11, Q + 37.4, rem(i, 2) != 0 ? wall : royalB, false)
                }
                for o in [-22, -8] as [G] {
                    merlon(X + 24, Y + o, Q + 37.4, royalB, true)
                }
                if n > 9 {
                    roofC(X - 2, Y - 10, Q + 37.4, 18, 13, 18, purple, E.domeShade)
                    star(X - 2, Y - 10, Q + 60, 1)
                }
            }
            for i in idx(6) {
                merlon(X - 23 + i * 13.4, Y + 36, Q, n > 5 && rem(i, 2) != 0 ? royalB : wall, false)
            }
            for i in idx(4) {
                merlon(X + 48, Y - 12 + i * 13, Q, n > 5 && rem(i, 2) != 0 ? royalB : wall, true)
            }
        }
        // banners of violet, white and blue
        if n > 7 {
            for (iIndex, c) in [purple, linen, royalB].enumerated() {
                let x: G = X - 8 + G(iIndex) * 19.3
                box(x, Y + 33, z + 26, 6.6, 0.7, 30, c)
                box(x, Y + 34, z + 38, 2.4, 0.4, 8, gold)
                box(x, Y + 33, z + 56, 7.4, 1, 2, gold)
            }
            for (y, c) in [(-3, purple), (20, royalB)] as [(G, Faces)] {
                box(X + 43.4, y + Y, z + 26, 0.7, 6.4, 30, c)
                box(X + 44.4, y + Y, z + 38, 0.4, 2.4, 8, gold)
            }
        }
        if on {
            for x in [-26, 14] as [G] {
                box(x, sy + 2 - 6, z, 3, 3, 12, rock)
                flame(x, sy - 4, z + 12, 0.6)
            }
            for y in [-44, -14, 16] as [G] {
                flame(X + 51, y, z, 0.6)
            }
            garland(X, sy + 13.6, T + 1, 9, 5)
        }
        if n > 9 {
            for (x, y, c) in [(58, -46, red), (58, -20, gold), (58, 6, ripe), (58, 32, red), (-54, 57, gold), (48, 57, ripe)] as [(G, G, Faces)] {
                plant(x, y, 4, c)
            }
        }
    }

    /// The garden of the palace: four beds, four channels and a pool. k: 1 to 3.
    func royalGarden(_ k: G) {
        box(0, 0, 0, 63, 63, 1, k > 1 ? lawn : sandy)
        for (u, v, a, b) in [(0, -36, 4, 24), (-36, 0, 24, 4), (36, 0, 24, 4), (0, 36, 4, 24)] as [(G, G, G, G)] {
            box(u, v, 1, a + 2.4, b + (a < b ? 0 : 2.4), 1, rock)
            box(u, v, 2.1, a, b, 0.2, flat(k > 1 ? E.water : E.stoneShade))
        }
        box(0, 0, 1, 16, 16, 1.6, rock)
        box(0, 0, 2.7, 12.6, 12.6, 0.2, flat(k > 1 ? E.water : E.stoneShade))
        if k > 1 { box(-3, 2, 3, 4, 1, 0.2, pearl) }
        let C: [Faces] = [red, ripe, gold, linen]
        for (q, p) in ([(-34, -34), (34, -34), (-34, 34), (34, 34)] as [(G, G)]).enumerated() {
            let (x, y) = p
            box(x, y, 1, 21, 21, 1.4, k > 1 ? young : soil)
            for i in idx(4) {
                for j in idx(4) {
                    let u = x - 15 + i * 10
                    let v = y - 15 + j * 10
                    if k < 2 {
                        if rem(i + j, 2) != 0 { box(u, v, 2.4, 1.4, 1.4, 3, leaf) }
                    } else {
                        let o = k > 2 && rem(i * 2 + j, 3) < 2
                        box(u, v, 2.4, 2, 2, 4, leaf)
                        if o { box(u, v, 6.4, 3.4, 3.4, 3, C[q]) }
                    }
                }
            }
        }
    }

    /// The garden court ready for the king's feast. n: 2 with couches and cups.
    func gardenCourt(_ n: G) {
        box(0, 0, 0, 60, 50, 3, rock)
        let tint: [Color] = [E.wallTop, E.domeShine, E.waterShine, red.2]
        for i in idx(6) {
            for j in idx(5) {
                box(-50 + i * 20, -40 + j * 20, 3, 9.4, 9.4, 0.4, flat(tint[Int(rem(i + j * 2, 4))]))
            }
        }
        let h: G = 62
        for x in [-52, -17, 18, 52] as [G] {
            rd(x, -42, 3, 5, 3, rock)
            box(x, -42, 6, 3, 3, h - 6, linen)
            box(x, -42, h, 5, 5, 4, rock)
        }
        box(-52, 0, 3, 3, 3, h - 3, linen)
        for (x, c) in [(-34, linen), (0, royalB), (35, linen)] as [(G, Faces)] {
            box(x, -41, 26, 13, 1, 34, c)
            box(x, -41, 20, 8, 1, 6, c)
            for o in [-10, 0, 10] as [G] {
                box(x + o, -41, 60, 1.6, 1.6, 3, silver)
            }
        }
        box(-51, -21, 26, 1, 15, 34, purple)
        if n > 1 {
            func Q(_ x: G, _ y: G, _ c: Faces) {
                for (i, j) in [(-11, -5), (11, -5), (-11, 5), (11, 5)] as [(G, G)] {
                    box(x + i, y + j, 3.4, 1.6, 1.6, 5, gold)
                }
                box(x, y, 8.4, 14, 7, 3, gold)
                box(x, y, 11.4, 13, 6.4, 3, c)
                box(x - 12, y, 14.4, 2.6, 7, 9, gold)
                box(x - 7, y, 14.4, 3.6, 5.4, 3, linen)
            }
            Q(-24, -22, purple)
            Q(20, -22, royalB)
            rd(34, 10, 3.4, 11, 8, wood)
            rd(34, 10, 11.4, 13, 2, linen)
            for (i, j) in [(-4, -4), (4, -3), (0, 5)] as [(G, G)] {
                box(34 + i, 10 + j, 13.4, 1.4, 1.4, 3, gold)
                box(34 + i, 10 + j, 16.4, 2.6, 2.6, 4, gold)
            }
            Q(-14, 18, red)
        }
        box(-52, 44, 3, 3, 3, h - 3, linen)
        box(-52, 1, h, 5, 48, 4, rock)
        box(0, -42, h + 4, 56, 5, 3, rock)
        if n > 1 {
            box(-51, 22, 26, 1, 17, 34, linen)
            for (x, c) in [(14, red), (34, gold), (50, ripe)] as [(G, Faces)] {
                plant(x, 40, 3, c)
            }
        }
    }

    /// The king's gate. n: 2 with its doors, blue tiles and a seat for Mordecai.
    func susaGate(_ n: G) {
        box(0, 0, 0, 63, 34, 4, rock)
        let h: G = n < 2 ? 30 : 78
        let Z: G = 4
        for x in [-34, 34] as [G] {
            bricks(x, -4, Z, 19, 16, h, n < 2 ? 3 : 8, 3)
            if n > 1 {
                glaze(x, -4, Z + 44, 19, 16, 12)
                box(x, -4, Z + h, 21, 18, 4, gold)
                for o in [-13, 0, 13] as [G] {
                    merlon(x + o, 11, Z + h + 4, o != 0 ? wall : royalB, false)
                }
                merlon(x + 18, -10, Z + h + 4, royalB, true)
                // rosettes
                for o in [-9, 9] as [G] {
                    disc(x + o, 13, Z + 22, 5, 1, gold)
                }
            }
        }
        if n < 2 {
            box(0, -4, Z, 13, 10, 6, rock)
            box(6, 24, Z, 14, 5, 5, woodL)
            return
        }
        box(0, -8, Z, 15, 8, 60, hole)
        box(0, -4, Z + 52, 15, 13, 18, wall)
        glaze(0, -4, Z + 56, 15, 13, 9)
        box(0, -4, Z + 70, 16, 14, 3, gold)
        for o in [-8, 8] as [G] {
            merlon(o, 8, Z + 73, wall, false)
        }
        for s in [-1, 1] as [G] {
            box(s * 13, 8, Z, 1.2, 8, 48, wood)
            box(s * 7.4, 2, Z, 6.4, 1, 48, n > 1 ? wood : hole)
            for q in [8, 24, 40] as [G] {
                box(s * 7.4, 3.2, Z + q, 6.4, 0.5, 3, gold)
            }
        }
        box(-36, 22, Z, 14, 4, 7, wall)
        box(-36, 22, Z + 7, 15, 5, 2, rock)
        box(-36, 22, Z + 9, 8, 4, 1.6, purple)
        for x in [-14, 14] as [G] {
            box(x, 24, Z, 3, 3, 16, rock)
            flame(x, 24, Z + 16, 0.66)
        }
    }

    /// The cup of lots, thrown to choose a day.
    func lotsCup() {
        rd(0, 0, 0, 42, 3, sandy)
        rd(0, 0, 3, 26, 16, wood)
        rd(0, 0, 19, 32, 4, woodL)
        rd(0, 0, 23, 27, 0.6, flat(E.domeShine))
        rd(-10, -10, 23.6, 9, 4, clay)
        rd(-10, -10, 27.6, 11, 12, tile)
        rd(-10, -10, 39.6, 9, 0, hole)
        for (x, y, c) in [(12, -8, linen), (4, 10, gold), (17, 6, linen), (-8, 18, ripe)] as [(G, G, Faces)] {
            box(x, y, 23.6, 4, 4, 7.4, c)
            for o in [-1.6, 1.6] as [G] {
                box(x + o, y + 4.2, 26 + o, 0.8, 0.3, 1.4, hole)
            }
            box(x + 4.2, y, 26.4, 0.3, 0.9, 1.4, hole)
        }
    }

    /// The gold sceptre, held out on its stand.
    func goldSceptre() {
        rd(0, 0, 0, 40, 4, rock)
        rd(0, 0, 4, 31, 3, purple)
        box(0, 0, 7, 19, 13, 20, wall)
        for o in [-12, 0, 12] as [G] {
            box(o, 13.4, 11, 3.6, 0.5, 12, royalB)
        }
        box(0, 0, 27, 22, 16, 4, gold)
        box(0, 0, 31, 18, 12, 6, purple)
        for (i, j) in [(-18, -12), (18, -12), (-18, 12), (18, 12)] as [(G, G)] {
            box(i, j, 31, 2.6, 2.6, 4, gold)
        }
        for x in [-15, 15] as [G] {
            box(x, 0, 37, 2, 4, 13, gold)
        }
        box(-2, 0, 48, 30, 2.4, 4.4, gold)
        for x in [-18, -4, 10] as [G] {
            box(x, 0, 47.4, 1.8, 3.2, 5.6, shine)
        }
        box(30, 0, 46, 5, 5, 9, ripe)
        box(30, 0, 55, 3.4, 3.4, 4, gold)
        box(36, 0, 48, 2, 2, 5, shine)
    }

    /// Queen Esther's banquet, under a violet canopy.
    func queensBanquet() {
        box(0, 0, 0, 60, 50, 3, ripe)
        box(0, 0, 3, 56, 46, 0.5, flat(E.domeShine))
        for x in [-48, 48] as [G] {
            box(x, -38, 3, 2.2, 2.2, 74, gold)
        }
        box(0, -39, 30, 46, 1, 35, linen)
        for o in [-36, -12, 12, 36] as [G] {
            box(o, -37.6, 30, 3, 0.5, 35, purple)
        }
        for x in [-28, 0, 28] as [G] {
            box(x, -24, 3.5, 8, 7, 9, gold)
            box(x, -24, 12.5, 8.4, 7.4, 3, x != 0 ? royalB : purple)
            box(x, -31, 12.5, 8, 1.6, 17, gold)
        }
        for x in [-34, 34] as [G] {
            for y in [-7, 9] as [G] {
                box(x, y, 3.5, 2, 2, 14, wood)
            }
        }
        box(0, 1, 17.5, 42, 15, 3, woodL)
        box(0, 1, 20.5, 40, 13.4, 1, linen)
        box(0, 1, 21.5, 9, 14, 0.4, purple)
        for (x, c) in [(-28, clay), (26, gold)] as [(G, Faces)] {
            rd(x, 0, 21.5, 8, 3, gold)
            rd(x, 0, 24.5, 6, 5, c)
        }
        rd(0, 0, 22, 8, 4, gold)
        for (i, j, c) in [(-3, 0, ripe), (3, 2, ripe), (1, -4, red)] as [(G, G, Faces)] {
            box(i, j, 26, 2.8, 2.8, 5, c)
        }
        for x in [-15, 14] as [G] {
            amphora(x, -2, 21.5, 17, x < 0 ? gold : silver)
        }
        for x in [-34, -20, 18, 36] as [G] {
            box(x, 9, 21.5, 1, 1, 3, gold)
            box(x, 9, 24.5, 2.2, 2.2, 3.4, gold)
        }
        for x in [-48, 48] as [G] {
            box(x, -4, 3, 2.2, 2.2, 74, gold)
        }
        box(0, -22, 77, 53, 22, 3, purple)
        box(0, -22, 80, 53, 22, 1, purple, 12)
        for i in idx(9) {
            box(-47 + i * 11.7, 0.6, 71, 4.6, 0.7, 8, rem(i, 2) != 0 ? linen : purple)
        }
        for i in idx(4) {
            box(53.6, -38 + i * 11, 71, 0.7, 4.6, 8, rem(i, 2) != 0 ? linen : purple)
        }
        for (x, c) in [(-46, red), (46, gold)] as [(G, Faces)] {
            plant(x, 36, 3.5, c)
        }
    }

    /// The king's own horse, dressed for Mordecai.
    func kingsSteed() {
        rd(0, 0, 0, 58, 3, sandy)
        let c = linen
        let m = hyrax
        for i in [-24, 22] as [G] {
            for j in [-9, 9] as [G] {
                box(i, j, 3, 4, 4, 6, dark)
                box(i, j, 9, 3.6, 3.6, 26, c)
            }
        }
        box(-36, 0, 24, 3.4, 4, 30, m)
        box(0, 0, 33, 32, 14, 24, c)
        box(-2, 0, 40, 20, 15, 19, purple)
        box(-2, 15.4, 41, 20, 0.5, 3, gold)
        box(18.4, 0, 41, 0.6, 15, 3, gold)
        for o in [-12, 0, 12] as [G] {
            box(-2 + o, 15.6, 48, 2.4, 0.4, 6, gold)
        }
        box(-4, 0, 59, 11, 10, 4, gold)
        box(-4, 0, 63, 8, 7, 2, red)
        box(28, 0, 48, 10, 8, 13, c)
        box(33, 0, 58, 8, 7, 18, c)
        box(24, 0, 56, 3, 3.4, 24, m)
        box(44, 0, 64, 15, 6.6, 12, c)
        box(59, 0, 62, 4, 6, 10, m)
        for j in [-4, 4] as [G] {
            box(33, j, 76, 2, 2, 7, c)
        }
        box(33, 0, 76, 5.4, 5.4, 2.6, gold)
        let horns: [(G, G)] = [(-3.6, -3.6), (3.6, -3.6), (-3.6, 3.6), (3.6, 3.6)]
        for (i, j) in byDepth(horns, { ($0.0, $0.1) }) {
            box(33 + i, j, 78.6, 1.4, 1.4, 5, gold)
        }
        box(43, 6.9, 69, 1.8, 0.4, 3.2, hole)
        box(50, 6.9, 64, 1.6, 0.5, 9, red)
        box(40, 8.4, 55, 1.4, 0.5, 12, red)
    }

    /// Letters sealed with the king's ring, ready for the riders.
    func royalPost() {
        rd(0, 0, 0, 58, 3, sandy)
        for x in [-34, 18] as [G] {
            for y in [-18, 8] as [G] {
                box(x, y, 3, 2.2, 2.2, 21, wood)
            }
        }
        box(-8, -5, 24, 34, 19, 4, woodL)
        box(-8, -5, 28, 32, 17, 0.8, purple)
        func L(_ x: G, _ y: G, _ z: G, _ c: Faces) {
            box(x, y, z, 9, 6, 2.6, linen)
            box(x, y, z + 2.6, 1.4, 6, 0.3, c)
            box(x, y, z + 2.9, 2.2, 2.2, 1.4, red)
        }
        for (x, y) in [(-28, -12), (-28, 4)] as [(G, G)] {
            for i in idx(3) {
                L(x, y, 28.8 + i * 3, rem(i, 2) != 0 ? purple : royalB)
            }
        }
        L(-6, -12, 28.8, purple)
        rd(14, -8, 28.8, 6, 3, gold)
        box(14, -8, 31.8, 2.6, 2.6, 4, ripe)
        rd(-4, 6, 28.8, 4, 4, clay)
        flame(-4, 6, 32.8, 0.45)
        func bag(_ x: G, _ y: G) {
            box(x, y, 3, 12, 7, 14, wood)
            box(x, y, 17, 13, 8, 3, dark)
            box(x, y + 8.2, 10, 3, 0.6, 6, gold)
            for o in [-6, 0, 6] as [G] {
                box(x + o, y, 20, 2, 4, 7, linen)
            }
        }
        bag(34, 24)
        bag(2, 34)
        hornAt(-34, 30, 3, 0.9)
    }

    /// Food and presents carried from house to house at Purim. n: 2 with more baskets and streamers.
    func purimGifts(_ n: G) {
        rd(0, 0, 0, 70, 3, lawn)
        func bk(_ x: G, _ y: G, _ s: G, _ L: [(G, G, Faces)]) {
            rd(x, y, 3, 11 * s, 5 * s, wood)
            rd(x, y, 3 + 5 * s, 13 * s, 6 * s, gold)
            rd(x, y, 3 + 11 * s, 14 * s, 2 * s, wood)
            for (i, j, c) in byDepth(L, { ($0.0, $0.1) }) {
                box(x + i * s, y + j * s, 3 + 13 * s, 4 * s, 4 * s, 6 * s, c)
            }
        }
        bk(-26, -24, 1.1, [(-5, -5, red), (5, -4, gold), (-4, 5, ripe), (5, 5, red)])
        bk(24, -22, 1, [(-5, -4, linen), (4, -5, gold), (0, 5, linen)])
        bk(-30, 20, 0.95, [(-4, -4, ripe), (5, 0, ripe), (-2, 6, gold)])
        box(8, 14, 3, 14, 10, 3, rock)
        for (i, j) in [(-6, -4), (6, -4), (0, 4)] as [(G, G)] {
            box(8 + i, 14 + j, 6, 5, 4, 4, (E.goldShade, E.woodLight, E.goldDome))
        }
        if n > 1 {
            for x in [-54, 54] as [G] {
                box(x, -x * 0.4, 3, 1.8, 1.8, 60, wood)
            }
            let streamers: [Faces] = [purple, linen, royalB, gold, red]
            for i in idx(9) {
                let t = i / 8
                box(-54 + 108 * t, 21.6 - 43.2 * t, 58 - sin(t * G.pi) * 14, 3.4, 1.6, 8, streamers[Int(rem(i, 5))])
            }
            bk(32, 30, 0.9, [(-4, -4, red), (4, 2, gold)])
            box(-2, 42, 3, 8, 7, 9, purple)
            box(-2, 42, 12, 8.4, 1.6, 0.6, gold)
            box(-2, 42, 12, 1.6, 7.4, 0.6, gold)
            box(-16, 46, 3, 5, 5, 6, royalB)
            box(-16, 46, 9, 5.2, 1.4, 0.5, gold)
        }
    }

    func drawEsther(_ sprite: CodeSprite) {
        switch sprite {
        case .susaPalace1: susaPalace(1)
        case .susaPalace2: susaPalace(2)
        case .susaPalace3: susaPalace(3)
        case .susaPalace4: susaPalace(4)
        case .susaPalace5: susaPalace(5)
        case .susaPalace6: susaPalace(6)
        case .susaPalace7: susaPalace(7)
        case .susaPalace8: susaPalace(8)
        case .susaPalace9: susaPalace(9)
        case .susaPalace10: susaPalace(10)
        case .royalGarden1: royalGarden(1)
        case .royalGarden2: royalGarden(2)
        case .royalGarden3: royalGarden(3)
        case .gardenCourt1: gardenCourt(1)
        case .gardenCourt2: gardenCourt(2)
        case .susaGate1: susaGate(1)
        case .susaGate2: susaGate(2)
        case .lotsCup: lotsCup()
        case .goldSceptre: goldSceptre()
        case .kingsSteed: kingsSteed()
        case .queensBanquet: queensBanquet()
        case .royalPost: royalPost()
        case .purimGifts1: purimGifts(1)
        case .purimGifts2: purimGifts(2)
        default: break
        }
    }
}
