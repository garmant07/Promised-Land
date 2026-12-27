import SwiftUI

extension BatchSixteenArt {

    // MARK: Nehemiah: the wall, built by many families side by side, in ten steps

    /// One family's stretch of wall. u: runs along u or v, l: half length, h: height, c: its stone.
    func stretch(_ x: G, _ y: G, _ z: G, _ l: G, _ h: G, _ c: Faces, _ u: Bool, _ t: Bool) {
        let a: G = u ? l : 5
        let b: G = u ? 5 : l
        let r: G = max(1, round(h / 8))
        if h <= 0 { return }
        box(x, y, z, a, b, h, c)
        let d: Faces = c == wall ? rock : c == rock ? wall : c == linen ? rock : linen
        for i in idx(r) {
            for j in idx(2) {
                if rem(i + j, 2) == 0 {
                    let o = (j - 0.5) * l
                    if u {
                        box(x + o, y + 5, z + i * h / r + 0.6, l * 0.4, 0.5, h / r - 1.2, d)
                    } else {
                        box(x + 5, y + o, z + i * h / r + 0.6, 0.5, l * 0.4, h / r - 1.2, d)
                    }
                }
            }
        }
        if t {
            for o in [-0.6, 0.1, 0.75] as [G] {
                if u {
                    cren(x + o * l, y, z + h, 3)
                } else {
                    cren(x, y + o * l, z + h, 3)
                }
            }
        }
    }

    func hananel(_ x: G, _ y: G, _ z: G, _ h: G, _ n: G) {
        for i in idx(Int(floor(h / 9))) {
            rd(x, y, z + i * 9, 13, 9.1, rem(i, 2) != 0 ? rock : wall)
        }
        if n < 5 { return }
        let t: G = z + floor(h / 9) * 9
        pane(x - 3, y + 13.6, z + 22, 2.2, 11, n > 9)
        paneR(x + 13.6, y - 3, z + 22, 2.2, 11, n > 9)
        rd(x, y, t, 16, 4, rock)
        let posts: [(G, G)] = [(-13, -4), (-4, -13), (8, -10), (-10, 8), (13, 3), (3, 13)]
        for (i, j) in byDepth(posts, { ($0.0, $0.1) }) {
            box(x + i, y + j, t + 4, 3.4, 3.4, 6, wall)
        }
        if n > 5 { pennant(x, y, t + 4, 34, red) }
    }

    func cityWall(_ n: G) {
        box(0, 0, 0, 63, 63, 4, n > 6 ? lawn : sandy)
        let K: G = 52
        let z: G = 4
        let H: G = ([0, 0, 0, 9, 18, 36, 36, 36, 36, 36, 36] as [G])[Int(n)]
        let top = n > 4
        let C: [Faces] = [wall, peach, rock, linen, gold]
        let F: G = H > 30 ? 27 : H
        let P: [G] = [-41, -15, 11, 37] // stretches along each side
        func hs(_ i: G, _ s: G) -> G {
            let k = Int(rem(i + s * 3, 8))
            if n < 2 { return ([14, 3, 20, 6, 9, 24, 4, 12] as [G])[k] }
            if n < 3 { return ([8, 3, 9, 5, 7, 8, 3, 6] as [G])[k] }
            if n < 4 { return ([18, 9, 0, 14, 9, 20, 9, 16] as [G])[k] }
            return s > 1 ? F : H
        }
        // far sides
        for (iIndex, p) in P.enumerated() {
            let i = G(iIndex)
            stretch(p, -K, z, 12.6, hs(i, 0) * (top ? 1.1 : 1), C[(iIndex * 2) % 5], true, top)
            stretch(-K, p, z, 12.6, hs(i, 1) * (top ? 1.1 : 1), C[(iIndex * 2 + 1) % 5], false, top)
        }
        box(-K, -K, z, 9, 9, top ? 50 : hs(1, 2), wall)
        if top {
            pane(-K - 2, -K + 9.6, z + 34, 2.6, 10, n > 9)
            paneR(-K + 9.6, -K, z + 34, 2.6, 10, n > 9)
            box(-K, -K, z + 50, 11, 11, 4, rock)
            for (i, j) in [(-1, -1), (1, -1), (-1, 1), (1, 1)] as [(G, G)] {
                cren(-K + i * 8, -K + j * 8, z + 54, 3)
            }
        }
        if n < 3 {
            let rubble: [(G, G, G, Faces)] = [
                (-30, -24, 8, rock), (-4, -32, 10, wall), (22, -26, 7, rock), (-26, 8, 9, wall),
                (6, 2, 11, rock), (30, 8, 8, wall), (-8, 30, 7, rock), (24, 32, 9, rock), (-34, 34, 6, wall),
            ]
            for (x, y, a, c) in byDepth(rubble, { ($0.0, $0.1) }).prefix(n < 2 ? 9 : 5) {
                box(x, y, z, a, a * 0.8, a * 0.8, c)
            }
        }
        // the city inside
        if n > 6 {
            box(-8, -8, z, 38, 38, 18, rock)
            box(-8, -8, z + 18, 36.6, 36.6, 0.4, n > 8 ? lawn : sandy)
            box(-16, -16, z + 18, 26, 26, 16, rock)
            let A: [(G, G, G, G, G, G, G)] = [
                (-24, -24, z + 34, 13, 12, 30, 2), (0, -28, z + 34, 8, 9, 20, 0),
                (-28, 0, z + 34, 9, 8, 22, 1), (-4, -4, z + 34, 9, 9, 16, 1),
                (20, -30, z + 18.4, 8, 9, 26, 1), (-32, 20, z + 18.4, 9, 8, 22, 0),
                (20, -6, z + 18.4, 8, 9, 18, 0), (-8, 20, z + 18.4, 10, 8, 20, 1),
                (14, 16, z + 18.4, 9, 9, 14, 2),
            ]
            let q = n < 8 ? 4 : n < 9 ? 7 : 9
            let pieces: [Piece] = A.prefix(q).map { t in
                let (x, y, e, a, b, h, k) = t
                return (x + e * 0.5, y + e * 0.5, { home(x, y, e, a, b, h, k, n > 9) })
            }
            pile(pieces)
            if n > 8 {
                flowerAt(-24, 32, z + 18.4, red)
                flowerAt(28, -18, z + 18.4, gold)
            }
        }
        // right corner tower and left corner tower
        func ovens() {
            box(K, -K, z, 10, 10, top ? 44 : hs(2, 3), peach)
            if top {
                box(K, -K, z + 44, 12, 12, 4, rock)
                for (i, j) in [(-5, -4), (5, 4)] as [(G, G)] {
                    roundTop(K + i, -K + j, z + 48, 6, clay)
                    box(K + i, -K + j, z + 56, 2, 2, 3, hole)
                }
                win(K, -K + 10.6, z + 26, 2.6, 11, n > 9 ? shine : hole)
                winR(K + 10.6, -K, z + 26, 2.6, 11, n > 9 ? shine : hole)
            }
        }
        func left() {
            box(-K, K, z, 9, 9, top ? 40 : hs(3, 1), rock)
            if top {
                box(-K, K, z + 40, 11, 11, 4, wall)
                for (i, j) in [(-1, -1), (1, -1), (-1, 1), (1, 1)] as [(G, G)] {
                    cren(-K + i * 8, K + j * 8, z + 44, 3)
                }
                pane(-K, K + 9.6, z + 20, 2.6, 11, n > 9)
                if n > 5 { pennant(-K, K, z + 44, 30, purple) }
            }
        }
        ovens()
        // near right side with the Fish Gate
        func gateU() {
            let x: G = -13
            for o in [-15, 15] as [G] {
                let h: G = n < 2 ? 16 : n < 4 ? 12 : n < 5 ? 24 : 42
                bricks(x + o, K + 1, z, 6, 7, h, Int(max(1, round(h / 9))), 2)
                if top {
                    box(x + o, K + 1, z + h, 7.6, 8.6, 4, rock)
                    for j in [-5, 5] as [G] {
                        for i in [-4, 4] as [G] {
                            cren(x + o + i, K + 1 + j, z + h + 4, 2.4)
                        }
                    }
                }
            }
            if n < 2 {
                box(x - 3, K, z, 1.6, 3, 14, dark)
                box(x + 5, K + 4, z, 6, 1.6, 3, dark)
                return
            }
            if top {
                box(x, K, z, 9, 4, 26, hole)
                box(x, K + 1, z + 26, 9.4, 5, 10, wall)
                box(x, K + 6.4, z + 28, 7, 0.5, 5, rock)
                if n > 5 {
                    for o in [-4.5, 4.5] as [G] {
                        box(x + o, K + 4.6, z, 4.2, 0.8, 25, n > 9 ? gold : wood)
                        for q in [6, 18] as [G] {
                            box(x + o, K + 5.6, z + q, 4.2, 0.4, 2.4, bronze)
                        }
                    }
                } else {
                    box(x, K + 4.4, z + 12, 8, 0.8, 3, wood)
                }
            }
        }
        func gateV() {
            let y: G = -2
            for o in [-15, 15] as [G] {
                let h: G = n < 2 ? 10 : n < 4 ? 14 : n < 5 ? 24 : 42
                bricks(K + 1, y + o, z, 7, 6, h, Int(max(1, round(h / 9))), 2)
                if top {
                    box(K + 1, y + o, z + h, 8.6, 7.6, 4, rock)
                    for j in [-4, 4] as [G] {
                        for i in [-5, 5] as [G] {
                            cren(K + 1 + i, y + o + j, z + h + 4, 2.4)
                        }
                    }
                }
                if o < 0 {
                    if n < 2 {
                        box(K + 2, y, z, 3, 1.6, 12, dark)
                        continue
                    }
                    if top {
                        box(K, y, z, 4, 9, 26, hole)
                        box(K + 1, y, z + 26, 5, 9.4, 10, wall)
                        box(K + 6.4, y, z + 28, 0.5, 7, 5, rock)
                        if n > 5 {
                            for q in [-4.5, 4.5] as [G] {
                                box(K + 4.6, y + q, z, 0.8, 4.2, 25, n > 9 ? gold : wood)
                                for e in [6, 18] as [G] {
                                    box(K + 5.6, y + q, z + e, 0.4, 4.2, 2.4, bronze)
                                }
                            }
                        } else {
                            box(K + 4.4, y, z + 12, 0.8, 8, 3, wood)
                        }
                    }
                }
            }
        }
        stretch(K, -31, z, 12, hs(2, 2), C[2], false, top)
        gateV()
        stretch(K, 30, z, 11, hs(4, 2), C[3], false, top)
        left()
        stretch(-37, K, z, 8, hs(1, 3), C[4], true, top)
        gateU()
        stretch(23, K, z, 16, hs(6, 3), C[1], true, top)
        hananel(K, K, z, n < 2 ? 9 : n < 4 ? 18 : n < 5 ? 27 : 45, n)
        if n == 3 || n == 4 {
            scaffold(24, K + 10, z, 13, n > 3 ? 46 : 40)
            box(-40, 60, z, 8, 3, 5, rock)
        }
        if n == 4 {
            for (x, c) in [(-44, red), (-34, gold), (14, purple), (34, red)] as [(G, Faces)] {
                box(x, K, z + 18, 1, 1, 30, wood)
                box(x, K, z + 48, 1.8, 1.2, 6, silver)
                disc(x + 4, K + 4, z + 19, 5, 1, c)
            }
        }
        if n > 8 {
            garland(24, K + 5.8, z + 34, 14, 7)
            for (x, c) in [(14, purple), (32, royalB)] as [(G, Faces)] {
                box(x, K + 5.8, z + 8, 4.6, 0.5, 22, c)
                box(x, K + 6.4, z + 16, 2, 0.4, 5, gold)
            }
            for (y, c) in [(-36, red), (-26, purple), (26, royalB)] as [(G, Faces)] {
                box(K + 5.8, y, z + 8, 0.5, 4.2, 22, c)
                box(K + 6.4, y, z + 16, 0.4, 2, 5, gold)
            }
        }
        if n > 9 {
            for (x, y) in [(-28, 63), (2, 63)] as [(G, G)] {
                box(x, 61, z, 2, 2, 12, rock)
                flame(x, 61, z + 12, 0.5)
            }
        }
    }

    /// The king's golden cup on its table.
    func kingsCup() {
        rd(0, 0, 0, 40, 3, sandy)
        rd(0, 0, 3, 24, 3, purple)
        for (i, j) in [(-14, -14), (14, -14), (-14, 14), (14, 14)] as [(G, G)] {
            box(i, j, 6, 2.4, 2.4, 18, wood)
        }
        box(0, 0, 24, 20, 20, 4, woodL)
        box(0, 0, 28, 18, 18, 1, linen)
        rd(-2, -2, 29, 8, 3, gold)
        rd(-2, -2, 32, 3.4, 12, gold)
        rd(-2, -2, 44, 8, 4, gold)
        rd(-2, -2, 48, 11, 14, gold)
        rd(-2, -2, 62, 12, 3, shine)
        rd(-2, -2, 65.2, 9, 0, ripe)
        for (i, c) in [(-6, red), (0, ripe), (6, red)] as [(G, Faces)] {
            box(-2 + i, 9.4, 53, 1.8, 0.5, 4, c)
        }
        amphora(13, 10, 29, 22, tile)
    }

    /// A builder's place: trowel, sword, spear and shield.
    func buildersPost() {
        rd(0, 0, 0, 58, 3, sandy)
        box(-20, -22, 3, 20, 10, 12, rock)
        box(-26, -22, 15, 10, 9, 10, wall)
        box(-8, -20, 15, 7, 8, 10, peach)
        rd(24, -20, 3, 13, 9, wood)
        rd(24, -20, 12.2, 11, 0, flat(E.stone))
        box(24, -20, 12, 1.4, 1.4, 16, wood)
        for x in [-34, -14, 6] as [G] {
            box(x, 12, 3, 1.6, 1.6, 64, wood)
            box(x, 12, 67, 2.6, 1.6, 9, silver)
        }
        box(-14, 12, 30, 24, 1.2, 3, woodL)
        for (x, c) in [(-24, red), (-4, purple)] as [(G, Faces)] {
            disc(x, 15, 12, 11, 1.6, c)
            disc(x, 17, 19, 4, 1, gold)
        }
        box(30, 16, 3, 14, 9, 9, wood)
        box(30, 16, 12, 15, 10, 2, woodL)
        box(24, 14, 14, 1.6, 7, 2, wood)
        box(24, 22, 14, 4, 3, 1.6, silver)
        box(36, 16, 14, 1.8, 9, 1.8, silver)
        box(36, 6, 14, 4, 1.4, 2, gold)
        hornAt(-2, 36, 3, 1.1)
    }

    /// The high wooden platform where Ezra read. n: 2 with the open scroll.
    func readPlatform(_ n: G) {
        box(0, 0, 0, 58, 46, 2, rock)
        let z: G = 2
        let h: G = 30
        for x in [-34, -11, 12, 34] as [G] {
            for y in [-22, 20] as [G] {
                box(x, y, z, 2.6, 2.6, h, wood)
            }
        }
        for x in [-22, 22] as [G] {
            box(x, 20.6, z + 13, 11, 1.2, 2.4, woodL)
        }
        box(0, 0, z + h, 42, 27, 4, woodL)
        for i in idx(7) {
            box(-36 + i * 12, 0, z + h + 4, 5.4, 26.4, 0.6, rem(i, 2) != 0 ? wood : woodL)
        }
        let Z: G = z + h + 4.6
        box(0, -25.4, Z, 41, 1.2, 3, wood)
        box(0, -25.4, Z + 15, 41, 1.2, 2.4, woodL)
        for i in idx(6) {
            box(-40 + i * 16, -25.4, Z, 1.4, 1.4, 16, wood)
        }
        for i in idx(4) {
            box(-40, -16 + i * 12, Z, 1.4, 1.4, 16, wood)
        }
        box(-40, 0, Z + 15, 1.2, 26, 2.4, woodL)
        for i in idx(6) {
            box(47 + i * 3.6 - 3, 4, z, 1.8, 9, h - i * 5, rem(i, 2) != 0 ? wood : woodL)
        }
        if n < 2 { return }
        box(0, 2, Z, 7, 6, 18, wood)
        box(0, 2, Z + 18, 20, 9, 2.6, woodL)
        box(0, 2, Z + 20.6, 17, 7.4, 1, linen)
        for x in [-19, 19] as [G] {
            box(x, 2, Z + 19, 2.4, 9.6, 5, linen)
        }
        for i in idx(5) {
            for x in [-8, 8] as [G] {
                box(x, -3 + i * 2.6, Z + 21.7, rem(i, 2) != 0 ? 5 : 6, 0.6, 0.2, inkC)
            }
        }
        for x in [-34, 34] as [G] {
            box(x, -18, Z, 1.6, 1.6, 46, wood)
            box(x + (x < 0 ? 7 : -7), -18, Z + 24, 6, 1, 20, x < 0 ? purple : royalB)
            box(x + (x < 0 ? 7 : -7), -16.8, Z + 30, 2.2, 0.4, 7, gold)
        }
        for (x, c) in [(-30, red), (-22, gold), (24, ripe)] as [(G, Faces)] {
            flowerAt(x, 34, z, c)
        }
    }

    /// Shelters made from branches for the feast.
    func leafyBooths() {
        rd(0, 0, 0, 76, 3, lawn)
        func B(_ x: G, _ y: G, _ s: G, _ c: Faces) {
            for (i, j) in [(-15, -12), (15, -12)] as [(G, G)] {
                box(x + i * s, y + j * s, 3, 1.6, 1.6, 34 * s, wood)
            }
            box(x, y - 12 * s, 3, 14 * s, 1, 28 * s, young)
            box(x, y, 3, 12 * s, 8 * s, 5, c)
            box(x - 6 * s, y, 8, 5 * s, 6 * s, 4, linen)
            for (i, j) in [(-15, 12), (15, 12)] as [(G, G)] {
                box(x + i * s, y + j * s, 3, 1.6, 1.6, 34 * s, wood)
            }
            box(x, y, 3 + 34 * s, 19 * s, 16 * s, 4, leaf)
            rd(x - 5 * s, y - 3 * s, 7 + 34 * s, 12 * s, 5, leaf)
            rd(x + 8 * s, y + 2 * s, 7 + 34 * s, 9 * s, 4, young)
            for (o, f) in [(-10, ripe), (0, gold), (10, red)] as [(G, Faces)] {
                box(x + o * s, y + 16.4 * s, 3 + 27 * s, 2.2, 1, 6, f)
            }
            for o in [-7, 6] as [G] {
                box(x + 19.4 * s, y + o * s, 3 + 27 * s, 1, 2.2, 6, o < 0 ? gold : ripe)
            }
        }
        B(-24, -26, 1.05, red)
        B(30, -14, 0.95, purple)
        B(-12, 26, 0.95, gold)
        palmAt(34, 32, 3, 0.42)
        rd(12, 46, 3, 7, 5, wood)
        for (i, j, c) in [(-2, -2, ripe), (3, 0, gold), (0, 3, red)] as [(G, G, Faces)] {
            box(12 + i, 46 + j, 8, 2.4, 2.4, 4, c)
        }
    }

    /// The storerooms, filled again. n: 2 full.
    func storeRooms(_ n: G) {
        box(0, 0, 0, 63, 50, 4, rock)
        box(0, -40, 4, 58, 5, 54, wall)
        box(-53, -8, 4, 5, 37, 54, wall)
        for x in [-18, 20] as [G] {
            box(x, -10, 4, 2, 25, 50, wall)
        }
        if n > 1 {
            for (x, y, z) in [(-42, -24, 4), (-28, -24, 4), (-36, -24, 30), (-40, -2, 4)] as [(G, G, G)] {
                box(x, y, z, 7, 7, z > 20 ? 10 : 26, linen)
            }
            for y in [-24, -4] as [G] {
                for x in [-6, 8] as [G] {
                    pot(x, y, 4, 0.72, y < -10 ? tile : clay)
                }
            }
            for (x, y, c) in [(32, -26, gold), (46, -26, ripe), (32, -6, ripe), (46, -6, gold)] as [(G, G, Faces)] {
                rd(x, y, 4, 7, 9, wood)
                rd(x, y, 13, 6, 5, c)
            }
        }
        for x in [-53, -18, 20, 55] as [G] {
            box(x, 17, 4, 3.4, 3.4, 52, wood)
        }
        box(2, 17, 56, 58, 4, 4, wood)
        if n < 2 {
            for i in idx(9) {
                box(-48 + i * 13, -11, 60, 1.8, 31, 3, woodL)
            }
            box(34, 34, 4, 14, 5, 5, woodL)
            sack(-30, 32, 4)
            return
        }
        thatch(1, -11, 60, 61, 35, 20)
        for (x, c) in [(-36, gold), (0, clay), (37, ripe)] as [(G, Faces)] {
            box(x, 21.4, 50, 8, 0.6, 7, c)
            box(x, 22.2, 52, 3, 0.3, 3, linen)
        }
        for (x, y) in [(-40, 34), (44, 36)] as [(G, G)] {
            flowerAt(x, y, 4, x < 0 ? red : gold)
        }
        box(8, 36, 4, 12, 8, 8, wood)
        box(8, 36, 12, 10, 6, 4, gold)
    }

    /// The Pool of Shelah, with steps down from the City of David.
    func shelahPool() {
        box(0, 0, 0, 60, 54, 4, lawn)
        box(-6, -4, 4, 46, 40, 8, rock)
        box(-6, -4, 12, 46, 40, 1, wall)
        box(-2, 2, 13.1, 33, 28, 0, flat(E.water))
        for (x, y, l) in [(-16, -10, 7), (8, 4, 8), (-10, 18, 6)] as [(G, G, G)] {
            box(x, y, 13.4, l, 1, 0.2, pearl)
        }
        for i in idx(6) {
            box(-46 + i * 4, -4, 12, 2, 16, 24 - i * 4, rem(i, 2) != 0 ? wall : rock)
        }
        box(-2, -40, 13, 38, 3, 16, wall)
        box(-2, -40, 29, 39, 4, 3, rock)
        for x in [-22, -2, 18] as [G] {
            box(x, -36.6, 13, 4, 0.5, 11, rock)
        }
        box(18, -34.6, 18, 1.8, 2, 3, gold)
        box(18, -32.4, 13.4, 1.4, 0.6, 7, royalB)
        let beds: [(G, G, Faces)] = [(50, -30, red), (50, -6, gold), (50, 18, ripe), (-28, 46, gold), (0, 46, red), (28, 46, ripe)]
        for (x, y, c) in byDepth(beds, { ($0.0, $0.1) }) {
            flowerAt(x, y, 4, c)
        }
        palmAt(50, 42, 4, 0.4)
    }

    func drawNehemiah(_ sprite: CodeSprite) {
        switch sprite {
        case .cityWall1: cityWall(1)
        case .cityWall2: cityWall(2)
        case .cityWall3: cityWall(3)
        case .cityWall4: cityWall(4)
        case .cityWall5: cityWall(5)
        case .cityWall6: cityWall(6)
        case .cityWall7: cityWall(7)
        case .cityWall8: cityWall(8)
        case .cityWall9: cityWall(9)
        case .cityWall10: cityWall(10)
        case .kingsCup: kingsCup()
        case .buildersPost: buildersPost()
        case .readPlatform1: readPlatform(1)
        case .readPlatform2: readPlatform(2)
        case .leafyBooths: leafyBooths()
        case .storeRooms1: storeRooms(1)
        case .storeRooms2: storeRooms(2)
        case .shelahPool: shelahPool()
        default: break
        }
    }
}
