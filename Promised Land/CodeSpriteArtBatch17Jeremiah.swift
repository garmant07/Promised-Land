import SwiftUI

extension BatchSeventeenArt {
    func pottersHouse(_ n: G) {
        box(0, 0, 0, 63, 63, 4, ((n > 7) ? lawn : sandy))
        box(2, 2, 4, 58, 58, 1.4, ((n > 3) ? rock : sandy))
        let z: G = 5.4
        let X: G = -(8)
        let Y: G = -(32)
        let a: G = 46
        let b: G = 24
        let H: G = ((n < 2) ? 6 : ((n < 3) ? 22 : 56))
        if (n < 2) {
            bricks(X, (Y - 20), z, a, 4, 10, 1, 6)
            bricks((X - 42), Y, z, 4, b, 8, 1, 3)
            box((X + 30), (Y + b), z, 12, 4, 5, rock)
            rd(28, 22, z, 20, 7, mud)
            rd(27, 21, (z + 7), 14, 6, mud)
            rd(27, 20, (z + 13), 7, 4, mud)
            box(-(24), 26, z, 16, 3, 3, woodL)
            box(-(24), 33, z, 14, 3, 3, wood)
            rd(-(6), 46, z, 8, 6, wood)
            rd(-(6), 46, (z + 6.2), 6, 0, flat(E.water))
            return
        }
        box(X, Y, z, (a + 3), (b + 3), 4, rock)
        bricks(X, Y, (z + 4), a, b, H, round((H / 9)), 6)
        let on: Bool = (n > 10)
        let f: G = (Y + b)
        if (n < 4) {
            box(X, Y, ((z + 4) + H), (a - 5), (b - 5), 0, hole)
            if (n > 2) {
                win((X + 22), (f + 0.8), (z + 4), 8, 34, hole)
                win((X - 22), (f + 0.8), (z + 24), 6, 16, hole)
                winR(((X + a) + 0.8), Y, (z + 24), 6, 16, hole)
            }
            rd(32, 24, z, 18, 7, mud)
            rd(31, 23, (z + 7), 11, 6, mud)
            box(-(24), 30, z, 16, 3, 3, woodL)
            return
        }
        let R: G = ((z + 4) + H)
        win((X - 16), (f + 0.8), (z + 4), 26, 46, hole)
        box((X - 16), (f + 3), (z + 4), 27, 2.4, 2, wood)
        for q in [4, 20, 36] as [G] {
            box((X - 16), (f + 2.4), (z + q), 26, 3.4, 2, woodL)
            if (n > 5) {
                do {
                    for i in stride(from: G(0), to: 6, by: 1) {
                        shelfPot(((X - 37) + (i * 8.4)), (f + 3), ((z + q) + 2), [clay, tile, gold, red, ripe, clay][Int((((i * 2) + (q / 4))).truncatingRemainder(dividingBy: 6))], (i + (q / 4)))
                    }
                }
            }
        }
        for o in [-(28), 28] as [G] {
            box(((X - 16) + (o * 0.96)), (f + 3), (z + 4), 1.6, 3, 48, wood)
        }
        win((X + 27), (f + 0.8), (z + 4), 9, 36, rock)
        win((X + 27), (f + 1.8), (z + 4), 7, 33, ((n > 7) ? woodL : dark))
        for o in [-(14), 8] as [G] {
            paneR(((X + a) + 0.8), (Y + o), (z + 26), 4.4, 16, on)
        }
        box(X, Y, R, (a + 4), (b + 4), 5, clay)
        box(X, Y, (R + 5), (a + 1), (b + 1), 1.6, rock)
        if (n > 5) {
            do {
                for i in stride(from: G(0), to: 9, by: 1) {
                    box(((X - 42) + (i * 6.6)), (f + 8), (R - 6), 3.3, 8, 2.4, (((i).truncatingRemainder(dividingBy: 2) != 0) ? linen : clay))
                }
            }
            do {
                for i in stride(from: G(0), to: 9, by: 1) {
                    box(((X - 42) + (i * 6.6)), (f + 16.4), (R - 11), 3.3, 0.7, 7, (((i).truncatingRemainder(dividingBy: 2) != 0) ? linen : clay))
                }
            }
        }
        let T: G = (R + 6.6)
        if (n > 8) {
            let h: G = ((n > 9) ? 40 : 18)
            let ux: G = (X - 14)
            let uy: G = (Y - 3)
            bricks(ux, uy, T, 26, 17, h, ((n > 9) ? 4 : 2), 4)
            if (n > 9) {
                pane((ux - 12), (uy + 17.6), (T + 14), 4, 15, on)
                pane((ux + 10), (uy + 17.6), (T + 14), 4, 15, on)
                paneR((ux + 26.6), uy, (T + 14), 5, 15, on)
                tiled(ux, uy, (T + h), 30, 21, 18)
            } else {
                box(ux, uy, (T + h), 22, 13, 0, hole)
            }
        }
        if (n > 6) {
            for (x, y, s, c) in byDepth([(30, -(10), 0.5, clay), (18, 10, 0.42, gold), (34, 12, 0.55, red)], { ($0.0, $0.1) }) as [(G, G, G, Faces)] {
                pot((X + x), (Y + y), T, s, c)
            }
        }
        let kx: G = 43
        let ky: G = 16
        if (n > 6) {
            rd(kx, ky, z, 17, 6, rock)
            roundTop(kx, ky, (z + 6), 16, terra)
            rd(kx, ky, (z + 22), 9, 6, terra)
            box(kx, ky, (z + 28), 5, 5, 16, terra)
            box(kx, ky, (z + 44), 6.4, 6.4, 3, clay)
            win(kx, (ky + 17.4), (z + 2), 7, 14, rock)
            win(kx, (ky + 18.4), (z + 2), 5, 11, ((n > 7) ? clay : hole))
            if (n > 7) {
                win(kx, (ky + 19), (z + 2), 3.4, 7, gold)
                win(kx, (ky + 19.4), (z + 2), 1.8, 4, shine)
                cloud(kx, ky, (z + 54), 0.24)
            }
        } else {
            rd((kx - 4), (ky + 2), z, 16, 6, mud)
            rd((kx - 5), ky, (z + 6), 10, 5, mud)
        }
        let wx: G = -(16)
        let wy: G = 32
        if (n > 4) {
            rd(wx, wy, z, 21, 2.4, wood)
            rd(wx, wy, (z + 2.4), 17, 6, woodL)
            box(wx, wy, (z + 8), 4, 4, 12, dark)
            rd(wx, wy, (z + 20), 13, 4, rock)
            let s: G = ((n > 5) ? 1 : 0.6)
            rd(wx, wy, (z + 24), (6 * s), (4 * s), terra)
            rd(wx, wy, ((z + 24) + (4 * s)), (8.4 * s), (8 * s), terra)
            rd(wx, wy, ((z + 24) + (12 * s)), (6 * s), (4 * s), terra)
            if (n > 5) {
                rd(wx, wy, (z + 40), 4, 5, terra)
                rd(wx, wy, (z + 45), 6, 2.4, clay)
                rd(wx, wy, (z + 47.6), 4, 0, hole)
            }
            box((wx - 29), (wy + 2), z, 7, 7, 11, wood)
            box((wx - 29), (wy + 2), (z + 11), 8, 8, 2.4, purple)
            rd((wx + 27), (wy + 6), z, 6.6, 7, wood)
            rd((wx + 27), (wy + 6), (z + 7.2), 5, 0, flat(E.water))
        }
        if (n > 7) {
            box(18, 50, z, 20, 6, 3, wood)
            for (x, c, k) in [(4, red, 1), (14, clay, 0), (24, gold, 1), (33, terra, 2)] as [(G, Faces, G)] {
                shelfPot(x, 50, (z + 3), c, k)
            }
        }
        if (n > 10) {
            flowerAt(-(48), 52, 4, red)
            flowerAt(-(32), 56, 4, gold)
            flowerAt(56, 46, 4, ripe)
            palmAt(56, -(26), 4, 0.5)
        }
        if (n > 11) {
            let jx: G = (X + 28)
            let jy: G = (Y - 2)
            rd(jx, jy, T, 17, 4, wood)
            for (r, h, d, c) in [(10, 4, 0, terra), (13.4, 5, 4, terra), (16, 5, 9, terra), (16.6, 3, 14, gold), (16.6, 6, 17, linen), (16.6, 3, 23, gold), (15, 5, 26, terra), (11.6, 4, 31, terra), (8, 7, 35, terra), (10.6, 4, 42, clay)] as [(G, G, G, Faces)] {
                rd(jx, jy, ((T + 4) + d), r, h, c)
            }
            rd(jx, jy, (T + 50.1), 7.6, 0, hole)
            garland((X + 4), (f + 4), (R - 2), 40, 3)
        }
    }

    func shelfPot(_ x: G, _ y: G, _ z: G, _ c: Faces, _ k: G) {
        if ((k).truncatingRemainder(dividingBy: 3) != 0) {
            rd(x, y, z, 3, 2, c)
            rd(x, y, (z + 2), 4, 5, c)
            rd(x, y, (z + 7), 2.4, 2.4, c)
        } else {
            rd(x, y, z, 2.4, 3, c)
            rd(x, y, (z + 3), 3.8, 3, c)
            rd(x, y, (z + 6), 4.4, 1.4, c)
        }
    }

    func anathothField(_ k: G) {
        box(0, 0, 0, 63, 60, 1.4, ((k != 0) ? lawn : sandy))
        for (x, y) in [(-(31), -(29)), (31, -(29)), (-(31), 29), (31, 29)] as [(G, G)] {
            rows(x, y, 1.4, 28, 25, 4, [0, 2, 3][Int(k)], 0.45)
        }
        for (x, y) in [(-(61), -(58)), (61, -(58)), (-(61), 58), (61, 58), (0, 0)] as [(G, G)] {
            box(x, y, 1.4, 2.4, 2.4, 5, rock)
        }
    }

    func gardenHomes(_ n: G) {
        box(0, 0, 0, 63, 56, 3, ((n > 1) ? lawn : sandy))
        let L: [(G, G, G, G, G, G)] = [(-(34), -(30), 16, 14, 30, 1), (4, -(34), 14, 12, 24, 2), (-(38), 12, 13, 14, 26, 0)]
        for (x, y, a, b, h, k) in byDepth(Array(L.prefix(Int(n))), { ($0.0, $0.1) }) as [(G, G, G, G, G, G)] {
            home(x, y, 3, a, b, h, k, (n > 2))
        }
        func bed(_ x: G, _ y: G, _ k: G) {
            box(x, y, 3, 11, 14, 2.4, wood)
            box(x, y, 5.4, 9.6, 12.6, 0.6, soil)
            do {
                for i in stride(from: G(0), to: 2, by: 1) {
                    do {
                        for j in stride(from: G(0), to: 3, by: 1) {
                            let X: G = ((x - 4.6) + (i * 9))
                            let Y: G = ((y - 8) + (j * 8))
                            if (k != 0) {
                                rd(X, Y, 6, 3.4, 4, leaf)
                                box(X, Y, 10, 1.8, 1.8, 2.4, [red, gold, ripe][Int(((i + j)).truncatingRemainder(dividingBy: 3))])
                            } else {
                                box(X, Y, 6, 1.2, 1.2, 3, young)
                            }
                        }
                    }
                }
            }
        }
        if (n > 1) {
            bed(38, -(28), ((n > 2) ? G(1) : G(0)))
            bed(2, 14, ((n > 2) ? G(1) : G(0)))
        }
        if (n > 2) {
            bed(32, 14, 1)
            fruitTree(44, 42, 3, 0.62, clay)
            pot(-(14), 40, 3, 0.6, tile)
            box(-(30), 42, 3, 9, 4, 5, wood)
        } else {
            box(28, 34, 3, 14, 3, 3, woodL)
            pot(-(8), 38, 3, 0.55, tile)
        }
    }

    func muddyCistern(_ n: G) {
        rd(0, 0, 0, 66, 3, sandy)
        rd(0, 0, 3, 46, 7, rock)
        rd(0, 0, 10, 48, 4, wall)
        rd(0, 0, 14.1, 36, 0, flat(E.woodDeep))
        rd(4, 4, 14.2, 29, 0, flat(E.woodDark))
        rd(8, 8, 14.3, 20, 0, flat(E.wood))
        for (x, y) in [(2, 12), (18, 4)] as [(G, G)] {
            box(x, y, 14.4, 4, 1.4, 0.2, flat(E.woodLight))
        }
        for (x, y) in [(-(46), -(18)), (48, -(22))] as [(G, G)] {
            box(x, y, 3, 8, 7, 8, rock)
        }
        if (n < 2) {
            return
        }
        for x in [-(42), 42] as [G] {
            box(x, 0, 3, 3.4, 3.4, 72, wood)
        }
        box(0, 0, 72, 46, 3.4, 5, woodL)
        rd(0, 0, 64, 6, 8, wood)
        for o in [-(7), 7] as [G] {
            box(o, 0, 18, 1.2, 1.2, 47, linen)
        }
        box(0, 0, 15, 10, 4, 4, red)
        box(0, 0, 19, 8, 3.6, 3, purple)
        rd(44, 40, 3, 9, 3, linen)
        rd(44, 40, 6, 7, 3, linen)
        box(34, 48, 3, 7, 5, 3, red)
    }

    func twoFigs() {
        rd(0, 0, 0, 48, 3, sandy)
        for (x, y, c) in [(-(20), -(6), ripe), (20, 10, mud)] as [(G, G, Faces)] {
            rd(x, y, 3, 14, 7, wood)
            rd(x, y, 10, 18, 7, gold)
            rd(x, y, 17, 19.4, 3, wood)
            for (i, j, h) in [(-(8), -(6), 0), (4, -(9), 0), (10, 2, 0), (-(9), 6, 0), (2, 8, 0), (0, 0, 5)] as [(G, G, G)] {
                box((x + i), (y + j), (20 + h), 4, 4, 5, c)
                box((x + i), (y + j), (25 + h), 1.4, 1.4, 2, ((x < 0) ? leaf : hole))
            }
        }
        box(-(34), 16, 3, 3, 3, 3, ripe)
    }

    func livingSpring() {
        rd(0, 0, 0, 68, 3, lawn)
        box(-(30), -(26), 3, 18, 16, 16, rock)
        box(-(34), -(30), 19, 12, 10, 12, wall)
        box(-(26), -(9.4), 10, 3, 1.4, 3, hole)
        box(-(26), -(7.4), 4, 3, 1.4, 9, blue)
        rd(-(12), 6, 3, 24, 3, rock)
        rd(-(12), 6, 6.1, 20, 0, flat(E.water))
        for (x, y) in [(-(20), 2), (-(6), 14)] as [(G, G)] {
            box(x, y, 6.3, 5, 1, 0.2, pearl)
        }
        for (x, y) in [(34, -(20)), (40, 20)] as [(G, G)] {
            rd(x, y, 3, 17, 8, terra)
            rd(x, y, 11, 18, 3, clay)
            rd(x, y, 14.1, 13, 0, flat(E.woodDark))
            box((x + 9), (y + 14), 3, 4, 5, 12, hole)
            box((x + 4), (y + 20), 3, 4, 3, 3, terra)
        }
        for (x, y, c) in [(-(44), 22, red), (-(24), 38, gold), (4, 38, ripe)] as [(G, G, Faces)] {
            flowerAt(x, y, 3, c)
        }
    }

    func brokenJar() {
        rd(0, 0, 0, 46, 3, sandy)
        rd(-(4), -(4), 3, 14, 4, terra)
        rd(-(4), -(4), 7, 18, 8, terra)
        rd(-(4), -(4), 15, 18, 0.2, flat(E.woodDark))
        box(-(16), -(10), 15, 4, 9, 14, terra)
        box(-(8), -(18), 15, 9, 4, 9, terra)
        for (x, y, a, b, h, c) in byDepth([(24, -(14), 8, 3, 9, terra), (28, 8, 5, 7, 3, clay), (12, 24, 9, 5, 3, terra), (-(14), 26, 4, 6, 8, clay), (-(30), 12, 6, 3, 4, terra), (36, -(2), 3, 3, 3, terra), (2, 36, 3, 4, 2, clay)], { ($0.0, $0.1) }) as [(G, G, G, G, G, Faces)] {
            box(x, y, 3, a, b, h, c)
        }
    }

    func heartLaw() {
        rd(0, 0, 0, 42, 4, rock)
        rd(0, 0, 4, 30, 4, wall)
        let W: [G] = [2, 6, 11, 16, 20, 23, 25, 26]
        for (index, w) in (W as [G]).enumerated() {
            let i = G(index)
            box(0, 0, (8 + (i * 6)), w, 6, 6.2, peach)
        }
        for s in [-(1), 1] as [G] {
            box((s * 13.4), 0, 56, 12, 6, 6, peach)
            box((s * 13.4), 0, 62, 7.4, 6, 4, peach)
        }
        do {
            for i in stride(from: G(0), to: 5, by: 1) {
                for s in [-(1), 1] as [G] {
                    box((s * 8), 6.4, (28 + (i * 6)), ((i < 1) ? 4 : ((i < 2) ? 5.4 : 7)), 0.4, 2.2, (((i).truncatingRemainder(dividingBy: 2) != 0) ? gold : inkC))
                }
            }
        }
        for x in [-(30), 30] as [G] {
            flowerAt(x, 14, 4, ((x < 0) ? red : gold))
        }
        flowerAt(0, 34, 2, ripe)
    }

    func winterScroll() {
        rd(0, 0, 0, 56, 3, sandy)
        rd(-(20), -(14), 3, 13, 5, rock)
        rd(-(20), -(14), 8, 8, 8, bronze)
        rd(-(20), -(14), 16, 15, 6, bronze)
        flame(-(20), -(14), 22, 1.6)
        for (x, y) in [(-(4), -(4)), (-(32), 4)] as [(G, G)] {
            box(x, y, 3, 4, 3, 1, linen)
        }
        for x in [4, 42] as [G] {
            for y in [2, 26] as [G] {
                box(x, y, 3, 2, 2, 17, wood)
            }
        }
        box(23, 14, 20, 23, 15, 3.4, woodL)
        box(23, 14, 23.4, 16, 9, 1, linen)
        for x in [7, 39] as [G] {
            box(x, 14, 23.4, 2.4, 10, 5, linen)
        }
        do {
            for i in stride(from: G(0), to: 5, by: 1) {
                box(22, (7 + (i * 3.4)), 24.5, (((i).truncatingRemainder(dividingBy: 2) != 0) ? 11 : 13), 0.7, 0.2, inkC)
            }
        }
        box(40, 26, 23.4, 2.6, 2.6, 4, hole)
        box(40, 26, 27.4, 0.7, 0.7, 10, linen)
    }

    func deedJar() {
        rd(0, 0, 0, 44, 3, sandy)
        pot(-(10), -(6), 3, 1.5, terra)
        rd(-(10), -(6), 52.5, 8, 3, wood)
        box(24, 2, 3, 15, 11, 9, wood)
        box(24, 2, 12, 16, 12, 2, woodL)
        roll(24, -(2), 14, 11, red)
        roll(24, 7, 14, 11, purple)
        disc(24, 11.6, 15, 3.4, 0.6, red)
        for (x, y) in [(-(2), 30), (8, 34), (14, 28)] as [(G, G)] {
            rd(x, y, 3, 3, 1.4, silver)
        }
    }

    func hiddenStones() {
        box(0, 0, 0, 48, 40, 3, sandy)
        do {
            for i in stride(from: G(0), to: 4, by: 1) {
                do {
                    for j in stride(from: G(0), to: 3, by: 1) {
                        let x: G = (-(35) + (i * 23.4))
                        let y: G = (-(26) + (j * 26))
                        if (((i == 1) && (j > 0)) || ((i == 2) && (j == 1))) {
                            if !((i == 2)) {
                                box(x, y, 3, 9, 9, 2, flat(E.woodDark))
                            }
                            continue
                        }
                        box(x, y, 3, 10.6, 12, 4, ((((i + j)).truncatingRemainder(dividingBy: 2) != 0) ? tile : terra))
                    }
                }
            }
        }
        for (x, y, a, h) in byDepth([(-(14), 0, 8, 9), (10, 0, 8, 8), (-(12), 26, 7, 7)], { ($0.0, $0.1) }) as [(G, G, G, G)] {
            box(x, y, 3, a, a, h, rock)
        }
        box(24, 30, 7, 1.6, 16, 2, wood)
        box(24, 12, 7, 5, 4, 2, silver)
    }

    func sunkScroll() {
        rd(0, 0, 0, 66, 3, lawn)
        rd(0, 0, 3, 57, 1.4, rock)
        rd(0, 0, 4.5, 52, 0.4, flat(E.water))
        for (r, c) in [(31, E.waterShine), (27, E.water), (19, E.waterShine), (15, E.water)] as [(G, Color)] {
            rd(0, 0, 5, r, 0.05, flat(c))
        }
        box(0, 0, 5, 12, 9, 7, rock)
        box(0, 0, 12, 10, 4, 7, linen)
        for x in [-(5), 5] as [G] {
            box(x, 0, 11, 1, 9.4, 8.6, wood)
        }
        for (x, y, l) in [(-(34), -(8), 6), (26, -(22), 7), (-(12), 34, 6), (30, 20, 5)] as [(G, G, G)] {
            box(x, y, 5, l, 1, 0.3, pearl)
        }
        for (x, y, h) in byDepth([(-(36), -(38), 30), (-(44), -(28), 22), (46, -(26), 28), (38, 38, 22)], { ($0.0, $0.1) }) as [(G, G, G)] {
            box(x, y, 3, 1.6, 1.6, h, leaf)
            box(x, y, (3 + h), 2.4, 2.4, 7, wood)
        }
    }

    func storkNest() {
        rd(0, 0, 0, 36, 3, lawn)
        do {
            for i in stride(from: G(0), to: 7, by: 1) {
                box(0, 0, (3 + (i * 10)), (6 - (i * 0.4)), (6 - (i * 0.4)), 10, (((i).truncatingRemainder(dividingBy: 2) != 0) ? wood : woodL))
            }
        }
        box(10, 4, 40, 8, 2, 3, wood)
        rd(18, 4, 42, 6, 4, leaf)
        rd(0, 0, 73, 17, 4, dark)
        rd(0, 0, 77, 20, 5, wood)
        rd(0, 0, 82.1, 14, 0, flat(E.goldShade))
        for y in [-(3), 3] as [G] {
            box(-(2), y, 82, 1, 1, 16, red)
        }
        box(-(3), 0, 98, 9, 5, 8, white)
        box(-(11), 0, 99, 4, 4.4, 5, coal)
        box(6, 0, 104, 2, 2, 12, white)
        box(8, 0, 114, 3.6, 3, 5, white)
        box(15, 0, 115, 4, 1, 2, red)
        box(8, 3.2, 116.4, 0.7, 0.3, 1.4, hole)
        box(12, 10, 82, 3.4, 3, 5, white)
        box(16, 10, 85, 2, 0.8, 1.2, red)
    }

    func balmJars() {
        rd(0, 0, 0, 42, 3, lawn)
        box(-(6), -(6), 3, 24, 14, 10, rock)
        box(-(6), -(6), 13, 25, 15, 2, wall)
        pot(-(18), -(6), 15, 0.6, white)
        amphora(0, -(8), 15, 26, gold)
        rd(12, -(4), 15, 6, 5, clay)
        rd(12, -(4), 20, 5, 2, leaf)
        box(18, 20, 3, 12, 7, 3, linen)
        box(18, 20, 6, 3, 7.4, 3, red)
        for (x, y) in byDepth([(-(28), 20), (-(16), 28), (30, 0)], { ($0.0, $0.1) }) as [(G, G)] {
            rd(x, y, 3, 6, 6, leaf)
            box(x, y, 9, 2.6, 2.6, 4, gold)
        }
    }

    func linenBelt() {
        rd(0, 0, 0, 44, 3, lawn)
        box(-(12), -(14), 3, 18, 12, 14, rock)
        box(10, -(8), 3, 10, 12, 9, wall)
        box(-(14), -(1.4), 10, 5, 1, 7, hole)
        box(-(14), 2, 9, 3.6, 4, 1.4, linen)
        do {
            for i in stride(from: G(0), to: 7, by: 1) {
                box((-(14) + (i * 5)), (8 + (i * 2.4)), (3.4 + ((i < 1) ? 4 : 0)), 4, 3.6, 1.6, linen)
            }
        }
        box(18, 24, 3.4, 5, 5, 3, purple)
        for (x, y, h) in [(-(32), 10, 20), (-(26), 18, 14)] as [(G, G, G)] {
            box(x, y, 3, 1.4, 1.4, h, leaf)
            box(x, y, (3 + h), 2, 2, 5, wood)
        }
    }

    func drawJeremiah(_ sprite: CodeSprite) {
        switch sprite {
            case .pottersHouse1: pottersHouse(1)
            case .pottersHouse2: pottersHouse(2)
            case .pottersHouse3: pottersHouse(3)
            case .pottersHouse4: pottersHouse(4)
            case .pottersHouse5: pottersHouse(5)
            case .pottersHouse6: pottersHouse(6)
            case .pottersHouse7: pottersHouse(7)
            case .pottersHouse8: pottersHouse(8)
            case .pottersHouse9: pottersHouse(9)
            case .pottersHouse10: pottersHouse(10)
            case .pottersHouse11: pottersHouse(11)
            case .pottersHouse12: pottersHouse(12)
            case .anathothField1: anathothField(0)
            case .anathothField2: anathothField(1)
            case .anathothField3: anathothField(2)
            case .gardenHomes1: gardenHomes(1)
            case .gardenHomes2: gardenHomes(2)
            case .gardenHomes3: gardenHomes(3)
            case .muddyCistern1: muddyCistern(1)
            case .muddyCistern2: muddyCistern(2)
            case .livingSpring: livingSpring()
            case .storkNest: storkNest()
            case .linenBelt: linenBelt()
            case .brokenJar: brokenJar()
            case .twoFigs: twoFigs()
            case .balmJars: balmJars()
            case .heartLaw: heartLaw()
            case .deedJar: deedJar()
            case .winterScroll: winterScroll()
            case .hiddenStones: hiddenStones()
            case .sunkScroll: sunkScroll()
            default: break
        }
    }
}
