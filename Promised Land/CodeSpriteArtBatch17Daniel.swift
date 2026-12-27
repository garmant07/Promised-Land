import SwiftUI

extension BatchSeventeenArt {
    var TR: [(G, G)] { [(-(64), 24), (-(53), 20), (-(42), 18), (-(31), 18), (-(20), 19), (-(9), 17), (2, 12), (13, 6), (24, 1), (35, -(2)), (46, -(3)), (57, -(3)), (66, -(5))] }

    func exileCourt(_ n: G) {
        box(0, 0, 0, 63, 63, 4, ((n > 4) ? lawn : sandy))
        let X: G = -(6)
        let Y: G = -(6)
        let blueW: Faces = (E.water, E.sea, E.waterShine)
        if (n < 2) {
            bricks(X, Y, 4, 54, 54, 8, 1, 7)
            box(X, Y, 12, 48, 48, 0, flat(E.goldShade))
            for (x, y) in [(-(40), -(40)), (-(10), -(34)), (26, -(38)), (-(36), 0)] as [(G, G)] {
                box(x, y, 12, 8, 7, 7, wall)
            }
            box(6, 20, 12, 16, 4, 3, woodL)
            return
        }
        bricks(X, Y, 4, 54, 54, 30, 3, 7)
        box(X, Y, 34, 56, 56, 3, rock)
        box(X, Y, 37, 53, 53, 0.4, flat(E.wallTop))
        let A: G = 37.4
        let f: G = (Y + 54)
        if (n > 6) {
            band17(X, Y, 20, 54, 54, 8)
        }
        let on: Bool = (n > 8)
        if (n > 3) {
            let h: G = 30
            bricks((X - 10), (Y - 10), A, 38, 38, h, 3, 5)
            box((X - 10), (Y - 10), (A + h), 40, 40, 3, rock)
            let B: G = ((A + h) + 3)
            for o in [-(26), -(10), 6] as [G] {
                pane((X + o), (Y + 28.6), (A + 9), 3.6, 15, on)
            }
            if (n > 6) {
                band17((X - 10), (Y - 10), ((A + h) - 7), 38, 38, 6)
            }
            if (n < 6) {
                box((X - 18), (Y - 18), B, 8, 7, 7, wall)
                box((X + 4), (Y - 20), B, 12, 3, 3, woodL)
            }
            if (n > 5) {
                bricks((X - 16), (Y - 16), B, 24, 24, 42, 4, 4)
                let wy: G = (Y - 16)
                let wx: G = (X + 8.8)
                winR(wx, wy, (B + 9), 11, 26, wood)
                winR((wx + 0.9), wy, (B + 11), 9, 22, shine)
                box((wx + 4), (wy - 13), (B + 10), 5, 1.4, 24, woodL)
                box((wx + 4), (wy + 13), (B + 10), 5, 1.4, 24, woodL)
                box((wx + 3), wy, (B + 7), 4, 13, 2.4, rock)
                box((wx + 3), (wy + 5), (B + 9.4), 2, 2.6, 3, gold)
                flame((wx + 3), (wy + 5), (B + 12.4), 0.36)
                for o in [-(12), 6] as [G] {
                    pane(((X - 16) + o), (Y + 8.6), (B + 14), 4, 17, on)
                }
                box((X - 16), (Y - 16), (B + 42), 27, 27, 4, wood)
                if (n > 6) {
                    glaze((X - 16), (Y - 16), (B + 46), 25, 25, 7)
                } else {
                    box((X - 16), (Y - 16), (B + 46), 25, 25, 7, wall)
                }
                let C: G = (B + 53)
                box((X - 16), (Y - 16), C, 26, 26, 2, rock)
                for (i, j, d) in byDepth([(-(20), -(23), 0), (0, -(23), 0), (20, -(23), 0), (-(23), 0, 1), (-(23), 20, 1)], { ($0.0, $0.1) }) as [(G, G, G)] {
                    merlon(((X - 16) + i), ((Y - 16) + j), (C + 2), ((n > 6) ? blueW : wall), (d != 0))
                }
                if (n > 7) {
                    fruitTree((X - 18), (Y - 18), (C + 2), 0.72, clay)
                    hang((X - 16), (Y + 11), (C + 2), 22, "u", 2)
                    hang((X + 11), (Y - 16), (C + 2), 22, "v", 1)
                } else {
                    for (i, j, d) in byDepth([(-(18), 23, 0), (0, 23, 0), (18, 23, 0), (23, -(18), 1), (23, 0, 1), (23, 18, 1)], { ($0.0, $0.1) }) as [(G, G, G)] {
                        merlon(((X - 16) + i), ((Y - 16) + j), (C + 2), ((n > 6) ? blueW : wall), (d != 0))
                    }
                }
            }
            if (n > 4) {
                for (x, y) in byDepth([((X + 20), (Y - 40)), ((X - 40), (Y + 20)), ((X + 19), (Y + 19))], { ($0.0, $0.1) }) as [(G, G)] {
                    if ((n > 6) && ((x + y) < (X + Y))) {
                        palmAt(x, y, B, 0.4)
                    } else {
                        rd(x, y, B, 6, 6, leaf)
                        if (n > 6) {
                            rd(x, y, (B + 6), 4, 3, young)
                            box(x, y, (B + 9), 2, 2, 3, red)
                        }
                    }
                }
                hang((X - 10), (Y + 30.6), B, 36, "u", ((n > 6) ? 2 : 1))
                hang((X + 30.6), (Y - 10), B, 36, "v", ((n > 6) ? 2 : 1))
            }
            if (n > 7) {
                box((X + 31), (Y + 20), A, 1.4, 5, h, blue)
                box((X + 31.8), (Y + 18), (A + 6), 0.8, 1, 18, pearl)
                box((X + 42), (Y + 20), A, 12, 5, 0.5, flat(E.water))
                box((X + 55.4), (Y + 20), 4, 1.4, 5, 33, blue)
                box((X + 56.4), (Y + 22), 10, 0.8, 1, 18, pearl)
                rd((X + 61), (Y + 20), 4, 7, 2, flat(E.water))
            }
        } else {
            for (x, y) in [(-(34), -(36)), (0, -(38)), (-(36), 6)] as [(G, G)] {
                box(x, y, A, 9, 8, 8, wall)
            }
        }
        if (n > 4) {
            for (x, y) in byDepth([((X + 44), (Y - 40)), ((X + 44), (Y - 6)), ((X - 42), (Y + 43))], { ($0.0, $0.1) }) as [(G, G)] {
                palmAt(x, y, A, 0.46)
            }
            hang((X + 55.4), (Y - 24), A, 26, "v", ((n > 6) ? 2 : 1))
            if (n > 5) {
                flowerAt((X + 42), (Y - 24), A, red)
                flowerAt((X + 44), (Y + 36), A, gold)
            }
        }
        if (n > 2) {
            let h: G = ((n > 6) ? 72 : 58)
            let c: Faces = ((n > 3) ? blueW : wall)
            func G(_ x: G) {
                box(x, (f + 2), 4, 10, 9, h, c)
                if (n > 3) {
                    for q in [16, 34, 52] as [G] {
                        if (q < (h - 6)) {
                            box(x, (f + 11.4), (4 + q), 6, 0.5, 8, gold)
                            box((x + 10.4), (f + 2), (4 + q), 0.5, 5, 8, gold)
                            box((x + 1), (f + 12), (6 + q), 3, 0.3, 4, shine)
                        }
                    }
                }
                box(x, (f + 2), (4 + h), 11.4, 10.4, 3, gold)
                for (i, j) in byDepth([(-(8), -(7)), (8, -(7)), (-(8), 7), (8, 7)], { ($0.0, $0.1) }) as [(G, G)] {
                    box((x + i), ((f + 2) + j), (7 + h), 2.8, 2.8, 6, c)
                }
            }
            G((X - 24))
            box(X, (f + 1), 4, 15, 6, 46, hole)
            for o in [-(7), 7] as [G] {
                box((X + o), (f + 7.4), 4, 6.6, 0.8, 38, ((n > 8) ? gold : wood))
            }
            for q in [10, 28] as [G] {
                box(X, (f + 8.4), q, 13, 0.4, 2.6, bronze)
            }
            box(X, (f + 2), 46, 15, 8, 14, c)
            if (n > 3) {
                for o in [-(10), 0, 10] as [G] {
                    box((X + o), (f + 10.4), 50, 2.4, 0.4, 6, gold)
                }
            }
            box(X, (f + 2), 60, 15.6, 9, 3, gold)
            for o in [-(10), 0, 10] as [G] {
                box((X + o), (f + 9), 63, 2.8, 2.6, 5, c)
            }
            G((X + 24))
            if (n > 8) {
                for x in [-(24), 24] as [G] {
                    flame((X + x), (f + 2), (h + 8), 0.95)
                }
            }
        }
        if (n > 9) {
            for (x, c) in [((X - 44), purple), ((X + 44), red)] as [(G, Faces)] {
                box(x, (f + 1), 9, 5, 0.6, 24, c)
                box(x, (f + 1.8), 17, 2.4, 0.4, 7, gold)
            }
            for (x, y, c) in [(-(54), 57, red), (54, 57, gold), (57, -(40), ripe)] as [(G, G, Faces)] {
                flowerAt(x, y, 4, c)
            }
        }
    }

    func band17(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G) {
        box(x, ((y + b) + 0.5), z, a, 0.5, h, royalB)
        box(((x + a) + 0.5), y, z, 0.5, b, h, royalB)
        let m: G = round((a / 6))
        let q: G = round((b / 6))
        do {
            for i in stride(from: G(0), to: m, by: 1) {
                box(((x - a) + ((((i + 0.5) * 2) * a) / m)), ((y + b) + 1.2), (z + (h * 0.24)), 2, 0.3, (h * 0.52), (((i).truncatingRemainder(dividingBy: 2) != 0) ? gold : pearl))
            }
        }
        do {
            for i in stride(from: G(0), to: q, by: 1) {
                box(((x + a) + 1.2), ((y - b) + ((((i + 0.5) * 2) * b) / q)), (z + (h * 0.24)), 0.3, 2, (h * 0.52), (((i).truncatingRemainder(dividingBy: 2) != 0) ? gold : pearl))
            }
        }
    }

    func hang(_ x: G, _ y: G, _ z: G, _ l: G, _ dir: String, _ k: G) {
        let u: Bool = (dir == "u")
        let m: G = round((l / 7))
        do {
            for i in stride(from: G(0), to: m, by: 1) {
                let o: G = ((-(l) + (l / m)) + (((i * 2) * l) / m))
                let d: G = ([14, 8, 17, 10, 12][Int((i).truncatingRemainder(dividingBy: 5))] * ((k > 1) ? 1 : 0.6))
                if u {
                    box((x + o), y, (z - d), ((l / m) * 0.8), 1.4, d, (((i).truncatingRemainder(dividingBy: 2) != 0) ? leaf : young))
                } else {
                    box(x, (y + o), (z - d), 1.4, ((l / m) * 0.8), d, (((i).truncatingRemainder(dividingBy: 2) != 0) ? leaf : young))
                }
                if u {
                    box((x + o), (y - 3), z, ((l / m) * 0.94), 3.6, ((k > 1) ? 6 : 4), (((i).truncatingRemainder(dividingBy: 2) != 0) ? young : leaf))
                } else {
                    box((x - 3), (y + o), z, 3.6, ((l / m) * 0.94), ((k > 1) ? 6 : 4), (((i).truncatingRemainder(dividingBy: 2) != 0) ? young : leaf))
                }
                if ((k > 1) && ((i).truncatingRemainder(dividingBy: 2) != 0)) {
                    if u {
                        box((x + o), (y + 1.8), (z - (d * 0.5)), 2, 0.6, 4, red)
                    } else {
                        box((x + 1.8), (y + o), (z - (d * 0.5)), 0.6, 2, 4, gold)
                    }
                }
            }
        }
    }

    func tigrisRiver(_ k: G) {
        for (x, y) in TR as [(G, G)] {
            rd(x, y, 0, 17, 1, ((k != 0) ? lawn : sandy))
        }
        for (x, y) in TR as [(G, G)] {
            rd(x, y, 1.1, 13, 0.3, flat(E.water))
        }
        for (index, (x, y)) in (TR as [(G, G)]).enumerated() {
            let i = G(index)
            if ((i).truncatingRemainder(dividingBy: 2) != 0) {
                box(x, (y + (((i).truncatingRemainder(dividingBy: 4) - 2) * 3)), 1.5, 6, 1, 0.2, pearl)
            }
            if ((k != 0) && ((i).truncatingRemainder(dividingBy: 3) == 1)) {
                for o in [0, 4] as [G] {
                    box((x + o), (y - 16), 1, 1.3, 1.3, (12 - o), leaf)
                    box((x + o), (y - 16), (13 - o), 2, 2, 4, wood)
                }
            }
        }
    }

    func dreamStatue(_ n: G) {
        rd(0, 0, 0, 58, 3, sandy)
        if (n > 1) {
            vox(-(2), -(2), 3, 6, 8.6, 11, { (i: G, j: G) -> G in
                let d: G = hypot((i - 2.2), (j - 2.2))
                return ((d > 4) ? 0 : max(11, (86 - (d * 21))))
            }, { (k: G, i: G, j: G, t: Bool) -> Faces in
                return ((t && (k > 1)) ? lawn : ((((((k * 2) + i) + j)).truncatingRemainder(dividingBy: 4) != 0) ? rock : wall))
            })
            for (x, y, c) in [(46, 8, gold), (36, 34, silver), (6, 48, terra), (-(26), 46, bronze)] as [(G, G, Faces)] {
                box(x, y, 3, 5, 4, 4, c)
            }
            flowerAt(24, 44, 3, red)
            flowerAt(48, -(10), 3, gold)
            return
        }
        box(0, 0, 3, 26, 18, 8, rock)
        for s in [-(9), 9] as [G] {
            box(s, 2, 11, 7, 8, 7, ((s < 0) ? terra : iron))
            box(s, 0, 18, 5, 5, 26, iron)
        }
        box(0, 0, 44, 15, 8, 20, bronze)
        for o in [-(9), 0, 9] as [G] {
            box(o, 8.4, 46, 2.6, 0.5, 12, gold)
        }
        box(0, 0, 64, 17, 8.6, 22, silver)
        for s in [-(20), 20] as [G] {
            box(s, 0, 56, 3.6, 5, 28, silver)
        }
        box(0, 0, 86, 5, 5, 4, gold)
        box(0, 0, 90, 9, 8.4, 16, gold)
        for o in [-(3.6), 3.6] as [G] {
            box(o, 8.7, 98, 1.4, 0.4, 2, hole)
        }
        box(0, 0, 106, 10.4, 9.6, 3.4, shine)
        for (i, j) in [(-(8), -(7)), (8, -(7)), (-(8), 7), (8, 7), (0, 8)] as [(G, G)] {
            box(i, j, 109.4, 2, 2, 5, shine)
        }
    }

    func fieryFurnace(_ n: G) {
        rd(0, 0, 0, 70, 3, sandy)
        box(-(4), -(8), 3, 46, 36, 8, rock)
        let L: [(G, G, G)] = [(42, 32, 26), (37, 28, 22), (31, 23, 16), (24, 18, 12)]
        var z: G = 11
        for (index, (a, b, h)) in (L as [(G, G, G)]).enumerated() {
            let i = G(index)
            if !(((n < 2) && (i > 1))) {
                bricks(-(4), -(8), z, a, b, h, max(1, round((h / 9))), (4 - ((i > 1) ? G(1) : G(0))))
            }
            z += h
        }
        if (n < 2) {
            box(-(4), -(8), 59, 32, 23, 0, hole)
            box(-(10), 24.8, 11, 13, 0.8, 30, hole)
            box(32, 40, 3, 12, 5, 4, woodL)
            return
        }
        box(-(4), -(8), z, 17, 12, 10, terra)
        flame(-(4), -(8), (z + 10), 1.7)
        let f: G = 24.4
        win(-(8), (f + 0.4), 11, 19, 38, rock)
        win(-(8), (f + 1.4), 11, 16, 34, clay)
        win(-(8), (f + 2.2), 11, 16, 22, gold)
        win(-(8), (f + 3), 11, 16, 9, shine)
        for o in [-(11.4), -(3.8), 3.8, 11.4] as [G] {
            box((-(8) + o), (f + 4), 20, 1.8, 0.5, 9, pearl)
            box((-(8) + o), (f + 4), 29, 1, 0.5, 3, shine)
        }
        paneR(38.4, -(12), 24, 8, 14, (0 != 0))
        winR(39.6, -(12), 25, 6.4, 10, gold)
        for x in [-(50), 38] as [G] {
            box(x, 36, 3, 9, 7, 6, dark)
            box(x, 36, 9, 7, 5, 5, wood)
        }
    }

    func greatTree(_ n: G) {
        rd(0, 0, 0, 60, 3, lawn)
        box(0, 0, 3, 17, 15, 6, wood)
        for (x, y, a, b) in [(-(20), 6, 8, 4), (20, 4, 8, 4), (4, 20, 4, 8)] as [(G, G, G, G)] {
            box(x, y, 3, a, b, 4, wood)
        }
        if (n == 2) {
            rd(0, 0, 9, 12, 15, wood)
            rd(0, 0, 14, 13, 3, iron)
            rd(0, 0, 19, 13, 3, bronze)
            rd(0, 0, 24.2, 9, 0, flat(E.goldDome))
            rd(0, 0, 24.3, 4, 0, flat(E.woodLight))
            for (x, y) in [(-(34), 14), (26, -(24)), (30, 26), (-(8), 38)] as [(G, G)] {
                box(x, y, 3, 1.5, 1.5, 10, leaf)
                box((x + 4), y, 3, 1.5, 1.5, 6, leaf)
            }
            return
        }
        let s: G = ((n > 2) ? 1 : 0.86)
        do {
            for i in stride(from: G(0), to: 4, by: 1) {
                box(0, 0, (9 + ((i * 14) * s)), (9 - i), (9 - i), (14 * s), (((i).truncatingRemainder(dividingBy: 2) != 0) ? woodL : wood))
            }
        }
        let Z: G = (9 + (44 * s))
        rd(0, 0, Z, (48 * s), (15 * s), leaf)
        rd(-(2), -(2), (Z + (15 * s)), (42 * s), (14 * s), young)
        rd(-(2), -(2), (Z + (29 * s)), (33 * s), (13 * s), leaf)
        rd(-(3), -(3), (Z + (42 * s)), (22 * s), (11 * s), young)
        rd(-(3), -(3), (Z + (53 * s)), (11 * s), (8 * s), leaf)
        for (i, k) in [(-(22), 4), (-(6), 7), (10, 3)] as [(G, G)] {
            box((i * s), (48 * s), (Z + (k * s)), 3, 1, 6, red)
            box((48 * s), (i * s), (Z + (k * s)), 1, 3, 6, gold)
        }
        if (n > 2) {
            dove(6, 32, (Z + 15), 0.7)
            dove(-(3), -(3), (Z + 61), 0.8)
            lambAt(-(26), 30, 3, 0.62)
            flowerAt(28, 32, 3, red)
        }
    }

    func wallWriting() {
        box(0, 0, 0, 48, 34, 3, rock)
        box(0, -(18), 3, 44, 6, 72, wall)
        box(0, -(18), 75, 46, 8, 4, gold)
        box(0, -(11.6), 24, 37, 0.6, 42, linen)
        do {
            for r in stride(from: G(0), to: 3, by: 1) {
                do {
                    for i in stride(from: G(0), to: 6, by: 1) {
                        let x: G = (-(27) + (i * 11))
                        let z: G = (55 - (r * 13))
                        box(x, -(10.6), z, 3.4, 0.4, 2, gold)
                        if (((i + r)).truncatingRemainder(dividingBy: 2) != 0) {
                            box((x + 2.4), -(10.6), (z - 5), 1, 0.4, 5, gold)
                        } else {
                            box((x - 2.4), -(10.6), (z - 6), 1, 0.4, 6, gold)
                        }
                        if ((((i * 2) + r)).truncatingRemainder(dividingBy: 3) != 0) {
                            box(x, -(10.6), (z - 6), 2.6, 0.4, 1.6, gold)
                        }
                    }
                }
            }
        }
        for x in [-(36), 36] as [G] {
            rd(x, 2, 3, 6, 4, gold)
            box(x, 2, 7, 1.8, 1.8, 34, gold)
            rd(x, 2, 41, 6, 3, gold)
            flame(x, 2, 44, 0.8)
        }
        box(0, 14, 3, 22, 8, 14, wood)
        box(0, 14, 17, 24, 10, 2, purple)
        for (x, c) in [(-(12), gold), (0, silver), (12, gold)] as [(G, Faces)] {
            rd(x, 14, 19, 3, 4, c)
            rd(x, 14, 23, 4.4, 4, c)
        }
    }

    func lionsDen(_ n: G) {
        rd(0, 0, 0, 84, 3, ((n > 1) ? lawn : sandy))
        box(-(8), -(40), 3, 50, 14, 30, rock)
        box(-(44), 2, 3, 14, 44, 30, rock)
        box(-(30), -(42), 33, 24, 12, 20, wall)
        box(-(46), -(22), 33, 12, 20, 20, wall)
        box(20, -(40), 33, 16, 11, 9, rock)
        box(-(46), 22, 33, 11, 14, 10, rock)
        win(2, -(25.4), 3, 17, 24, (E.woodDeep, E.woodDeep, E.woodDeep))
        winR(-(29.4), 8, 3, 13, 22, (E.woodDeep, E.woodDark, E.woodDeep))
        box(8, 14, 3.2, 34, 32, 0.4, flat(E.goldShade))
        if (n < 2) {
            box(30, 30, 3, 10, 8, 8, rock)
            box(48, -(18), 3, 8, 9, 12, wall)
            box(-(4), 30, 3, 12, 2.4, 2.4, woodL)
            return
        }
        func rest(_ x: G, _ y: G, _ s: G, _ d: G) {
            func q(_ i: G, _ j: G, _ k: G, _ a: G, _ b: G, _ h: G, _ c: Faces) {
                if (d != 0) {
                    box((x + (j * s)), (y + (i * s)), (3.6 + (k * s)), (b * s), (a * s), (h * s), c)
                } else {
                    box((x + (i * s)), (y + (j * s)), (3.6 + (k * s)), (a * s), (b * s), (h * s), c)
                }
            }
            let m: Faces = (E.woodLight, E.wood, E.goldShade)
            q(-(18), 5, 0, 5, 1.6, 2.4, gold)
            q(0, 0, 0, 15, 7, 10, gold)
            q(15, 4, 0, 7, 2.2, 3.4, shine)
            q(13, 0, 4, 6.4, 8.6, 15, m)
            q(19, 0, 6, 4, 5.4, 10, gold)
            q(23.4, 0, 6, 1, 3, 4, linen)
            for j in [-(5.4), 5.4] as [G] {
                q(13, j, 19, 1.8, 2, 2.6, m)
            }
            q(20, 5.5, 11, 1.6, 0.3, 0.8, hole)
        }
        for f in byDepth([(-(4), -(8), 0.95, 0), (-(2), 38, 0.95, 0), (40, 4, 0.9, 1)], { ($0.0, $0.1) }) as [(G, G, G, G)] {
            rest(f.0, f.1, f.2, f.3)
        }
        dove(-(30), -(42), 53, 0.9)
        box(48, -(28), 3, 8, 7, 9, rock)
        for (x, y, c) in byDepth([(52, 38, red), (-(24), 56, gold), (62, -(10), ripe)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
            flowerAt(x, y, 3, c)
        }
        rd(44, 48, 3, 9, 4, rock)
        rd(44, 48, 7.1, 7, 0, flat(E.water))
    }

    func gardenPlate() {
        rd(0, 0, 0, 44, 2, royalB)
        for x in [-(22), 22] as [G] {
            for y in [-(12), 12] as [G] {
                box(x, y, 2, 2.4, 2.4, 18, wood)
            }
        }
        box(0, 0, 20, 30, 18, 4, woodL)
        rd(-(8), 0, 24, 13, 3, terra)
        for (i, j, c) in byDepth([(-(6), -(4), leaf), (3, -(6), red), (7, 2, gold), (-(3), 5, young), (2, 0, ripe)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
            rd((-(8) + i), j, 27, 3.6, 5, c)
        }
        amphora(18, -(6), 24, 24, blue)
        for y in [6, 13] as [G] {
            rd(14, y, 24, 3, 6, silver)
        }
        rd(24, 8, 24, 4, 3, wood)
        box(24, 8, 27, 2.4, 2.4, 2, gold)
    }

    func ramGoat() {
        rd(0, 0, 0, 58, 3, lawn)
        func A(_ x: G, _ y: G, _ s: G, _ c: Faces, _ d: G, _ h: G) {
            func q(_ i: G, _ j: G, _ k: G, _ a: G, _ b: G, _ e: G, _ f: Faces) {
                box((x + ((i * d) * s)), (y + (j * s)), (3 + (k * s)), (a * s), (b * s), (e * s), f)
            }
            for i in [-(10), 10] as [G] {
                for j in [-(5), 5] as [G] {
                    q(i, j, 0, 2.4, 2.4, 14, dark)
                }
            }
            q(0, 0, 13, 15, 8, 14, c)
            q(14, 0, 22, 5, 6, 14, c)
            q(20, 0, 25, 4, 4.4, 7, c)
            if (h != 0) {
                for j in [-(6), 6] as [G] {
                    q(12, j, 34, 3, 2, 5, gold)
                    q(8, j, 32, 2.4, 2, 6, gold)
                    q(8, j, 28, 2.4, 2, 4, gold)
                }
                q(12, -(6), 39, 3, 2, 5, gold)
            } else {
                q(16, 0, 36, 1.8, 1.8, 18, gold)
                q(17, 0, 54, 1.2, 1.2, 5, shine)
            }
            q(17, 6.2, 29, 1, 0.3, 2, hole)
        }
        A(-(26), -(24), 1, white, 1, 1)
        A(26, 20, 1, (E.woodLight, E.wood, E.goldShade), -(1), 0)
        box(-(4), 44, 3, 30, 3, 1, flat(E.water))
    }

    func threePrayers() {
        box(0, 0, 0, 40, 34, 1.6, purple)
        box(0, 0, 1.6, 36, 30, 0.3, flat(E.domeShine))
        box(0, 4, 1.9, 13, 16, 3, red)
        box(0, 4, 4.9, 11, 14, 1, gold)
        box(-(24), -(14), 1.9, 7, 6, 14, wood)
        box(-(24), -(14), 15.9, 9, 8, 2, woodL)
        roll(-(24), -(14), 17.9, 7, red)
        for x in [14, 22, 30] as [G] {
            rd(x, -(18), 1.9, 4, 3, gold)
            box(x, -(18), 4.9, 1.2, 1.2, ((x == 22) ? 22 : 16), gold)
            flame(x, -(18), ((x == 22) ? 26.9 : 20.9), 0.5)
        }
    }

    func cloudThrone() {
        rd(0, 0, 0, 58, 2, flat(E.water))
        for (x, y, l) in [(-(36), 6, 9), (30, -(22), 8), (34, 18, 9), (-(8), 42, 8)] as [(G, G, G)] {
            box(x, y, 2, l, 2.4, 3, blue)
            box(x, y, 5, (l * 0.7), 1.6, 1.4, pearl)
        }
        cloud(0, 0, 14, 1.35)
        cloud(-(20), 12, 10, 0.7)
        cloud(24, 6, 12, 0.7)
        let z: G = 42
        box(0, 0, z, 17, 14, 5, gold)
        box(0, 2, (z + 5), 12, 9, 8, linen)
        box(0, -(9), (z + 5), 12, 2.4, 34, gold)
        box(0, -(6.4), (z + 13), 9, 0.4, 22, shine)
        for x in [-(13), 13] as [G] {
            box(x, 1, (z + 5), 2, 10, 15, gold)
        }
        star(0, -(9), (z + 39), 1)
    }

    func twoKings() {
        rd(0, 0, 0, 50, 3, sandy)
        for (x, y, c, _) in [(-(20), -(10), royalB, blue), (20, 10, red, red)] as [(G, G, Faces, Faces)] {
            box(x, y, 3, 11, 11, 18, rock)
            box(x, y, 21, 12.4, 12.4, 4, c)
            box(x, (y + 12.6), 6, 6, 0.4, 12, c)
            rd(x, y, 25, 9, 4, gold)
            for (i, j) in byDepth([(-(8), -(2)), (-(2), -(8)), (6, -(5)), (-(5), 6), (8, 2), (2, 8)], { ($0.0, $0.1) }) as [(G, G)] {
                box((x + i), (y + j), 29, 1.8, 1.8, 6, shine)
            }
        }
        box(-(4), 24, 3, 1.6, 1.6, 20, wood)
        box(3, 24, 16, 6, 1, 7, linen)
    }

    func shiningStars() {
        rd(0, 0, 0, 56, 3, night)
        rd(0, 0, 3, 48, 2, purple)
        for (x, y, h) in byDepth([(-(28), -(22), 44), (2, -(34), 60), (28, -(20), 38), (-(34), 12, 30), (0, 0, 74), (32, 14, 46), (-(10), 32, 28), (18, 36, 20)], { ($0.0, $0.1) }) as [(G, G, G)] {
            box(x, y, 5, 1.5, 1.5, h, gold)
            star(x, y, (5 + h), ((h > 60) ? 1.5 : 0.95))
        }
    }
}
