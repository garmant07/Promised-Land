import SwiftUI

extension BatchSeventeenArt {
    var HV: [(G, G)] { [(-(46), -(34)), (-(34), -(28)), (-(22), -(20)), (-(10), -(14)), (2, -(6)), (12, 3), (22, 13), (32, 22), (42, 32)] }

    func restoredFarm(_ n: G) {
        let g: Faces = ((n > 5) ? lawn : sandy)
        box(0, 0, 0, 63, 63, 4, g)
        let k: G = ((n < 4) ? -(1) : ((n < 5) ? 0 : ((n < 6) ? 1 : ((n < 9) ? 2 : 3))))
        let v: G = ((n < 7) ? -(1) : ((n < 8) ? 0 : ((n < 10) ? 1 : 2)))
        bricks(-(16), -(16), 4, 46, 46, 18, 2, 6)
        box(-(16), -(16), 22, 46.6, 46.6, 1.4, ((n > 4) ? lawn : sandy))
        bricks(-(30), -(30), 23.4, 31, 31, 16, 2, 4)
        box(-(30), -(30), 39.4, 31.6, 31.6, 1.4, g)
        let z: G = 40.8
        let hx: G = -(34)
        let hy: G = -(36)
        let hh: G = ((n < 2) ? 10 : 38)
        if (n < 2) {
            ragged(hx, (hy - 18), z, "u", 4, 6, [2, 1, 3, 2], 6)
            ragged((hx - 20), hy, z, "v", 4, 6, [3, 1, 2], 6)
            box((hx + 8), (hy + 10), z, 10, 2, 2.4, dark)
            box((hx - 4), (hy + 4), z, 6, 5, 5, rock)
        } else {
            bricks(hx, hy, z, 23, 19, hh, 4, 4)
            if (n < 3) {
                box(hx, hy, (z + hh), 19, 15, 0, hole)
            }
            win((hx - 6), (hy + 19.8), z, 5.4, 24, ((n > 8) ? woodL : hole))
            pane((hx + 11), (hy + 19.8), (z + 16), 4, 11, (n > 5))
            paneR((hx + 23.8), hy, (z + 15), 5, 12, (n > 5))
            if (n > 2) {
                if (n > 5) {
                    tiled(hx, hy, (z + hh), 27, 23, 20)
                } else {
                    thatch(hx, hy, (z + hh), 27, 23, 18)
                }
            }
            if (n > 8) {
                let T: G = ((z + hh) + 4)
                box((hx - 10), (hy - 4), T, 6, 6, 24, wall)
                box((hx - 10), (hy - 4), (T + 24), 7.4, 7.4, 3, clay)
                cloud((hx - 10), (hy - 4), (T + 30), 0.2)
            }
        }
        if (n > 7) {
            box(-(10), -(46), z, 8, 8, 15, wood)
            rd(-(10), -(46), (z + 15), 8, 3, gold)
            rd(-(9), -(26), z, 7, 4, gold)
            rd(-(9), -(26), (z + 4), 4.4, 3, gold)
        }
        if (n > 3) {
            pot(-(50), -(8), z, 0.5, tile)
            for x in [-(30), -(12)] as [G] {
                if (n > 8) {
                    flowerAt(x, -(6), z, ((x < -(20)) ? red : gold))
                }
            }
        }
        let M: G = 23.4
        for (d, x, y, a, b) in [("u", -(24), 16, 34, 9), ("v", 16, -(24), 9, 34)] as [(String, G, G, G, G)] {
            box(x, y, M, a, b, 1.6, ((v < 0) ? (E.goldShade, E.stoneShade, E.goldDome) : soil))
            if (v >= 0) {
                vineRow(x, y, (M + 1.6), 31, d, v, 1.1)
            }
        }
        if (n > 7) {
            box(20, 20, M, 3.6, 3.6, 18, wood)
            let s: G = ((n > 9) ? 1.12 : 0.8)
            rd(20, 20, (M + 15), (14 * s), (12 * s), leaf)
            rd(20, 20, ((M + 15) + (12 * s)), (11.4 * s), (12 * s), leaf)
            rd(20, 20, ((M + 15) + (24 * s)), (8.4 * s), (11 * s), leaf)
            rd(20, 20, ((M + 15) + (35 * s)), (5 * s), (9 * s), leaf)
            if (n > 9) {
                for (i, q) in [(-(6), 20), (4, 26), (-(1), 38)] as [(G, G)] {
                    box((20 + i), (20 + ((q > 30) ? 13 : 16)), (M + q), 2.2, 0.8, 4, clay)
                    box((20 + ((q > 30) ? 13 : 16)), (20 + i), ((M + q) + 3), 0.8, 2.2, 4, clay)
                }
            }
        } else {
            if (n > 4) {
                box(20, 20, M, 1.6, 1.6, 10, wood)
                rd(20, 20, (M + 8), 5, 6, leaf)
            }
        }
        strip(-(20), 46, 4, 40, 13, "u", k)
        strip(46, -(20), 4, 13, 40, "v", k)
        if (n > 4) {
            box(2, -(9), (M + 16.4), 5, 8, 0.4, flat(E.water))
            box(1.6, -(9), M, 1.2, 5, 16.6, blue)
            box(31.2, 10, 4, 1.4, 5, 19.6, blue)
            box(32.4, 8, 8, 0.6, 1, 11, pearl)
            do {
                for i in stride(from: G(0), to: 5, by: 1) {
                    box((3 + (i * 6.4)), (-(8) + (i * 4)), (M + 1.7), 4.2, 4.2, 0.2, flat(E.water))
                }
            }
            do {
                for i in stride(from: G(0), to: 4, by: 1) {
                    rd((38 + (i * 6)), (18 + (i * 7)), 4, 6, 0.6, flat(E.water))
                }
            }
        }
        if (n > 5) {
            flowerAt(28, 40, 4, red)
            if (n > 8) {
                for (x, y, c) in byDepth([(40, 30, white), (32, 54, gold), (54, 32, ripe), (28, 40, red)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
                    flowerAt(x, y, 4, c)
                }
            }
        }
        if (n > 8) {
            for (x, y) in byDepth([(42, 52), (52, 48)], { ($0.0, $0.1) }) as [(G, G)] {
                sheafAt(x, y, 4, 0.7)
            }
        }
        if (n > 9) {
            garland(hx, (hy + 24), ((z + hh) + 1), 22, 7)
            dove((hx + 12), hy, ((z + hh) + 24), 0.7)
            lilyAt(24, 54, 4, 1)
            lilyAt(56, 22, 4, 1)
        }
    }

    func strip(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ dir: String, _ k: G) {
        let u: Bool = (dir == "u")
        let W: G = (u ? a : b)
        let D: G = (u ? b : a)
        box(x, y, z, a, b, 2, ((k < 0) ? (E.goldShade, E.stoneShade, E.goldDome) : soil))
        func Q(_ o: G, _ p: G, _ e: G, _ l: G, _ w: G, _ h: G, _ c: Faces) {
            if u {
                box((x + o), (y + p), (z + e), l, w, h, c)
            } else {
                box((x + p), (y + o), (z + e), w, l, h, c)
            }
        }
        if (k < 0) {
            do {
                for i in stride(from: G(0), to: 5, by: 1) {
                    Q(((-(W) + (W / 5)) + (((i * 2) * W) / 5)), (((((i).truncatingRemainder(dividingBy: 2) != 0) ? 1 : -(1)) * D) * 0.3), 2, (W / 7), 0.5, 0.2, flat(E.woodLight))
                }
            }
            return
        }
        for p in [(-(D) * 0.5), (D * 0.5)] as [G] {
            let m: G = round((W / 5))
            do {
                for i in stride(from: G(0), to: m, by: 1) {
                    let o: G = ((-(W) + (W / m)) + (((i * 2) * W) / m))
                    if (k == 0) {
                        if ((i).truncatingRemainder(dividingBy: 2) != 0) {
                            Q(o, p, 2, 3, 1.2, 1.4, mud)
                        }
                    } else {
                        if (k == 1) {
                            Q(o, p, 2, 1.6, 1.6, (5 + ((i).truncatingRemainder(dividingBy: 2) * 2)), young)
                        } else {
                            if (k == 2) {
                                Q(o, p, 2, ((W / m) * 0.9), (D * 0.24), (9 + ((i).truncatingRemainder(dividingBy: 3) * 2)), (((i).truncatingRemainder(dividingBy: 2) != 0) ? leaf : young))
                            } else {
                                Q(o, p, 2, ((W / m) * 0.9), (D * 0.28), 14, gold)
                                Q(o, p, 16, ((W / m) * 0.5), (D * 0.2), (4 + ((i).truncatingRemainder(dividingBy: 2) * 4)), (E.goldShine, E.goldDome, E.foam))
                            }
                        }
                    }
                }
            }
        }
    }

    func hopeValley(_ k: G) {
        rd(0, 0, 0, 84, 1.4, ((k != 0) ? lawn : sandy))
        for (x, y) in HV as [(G, G)] {
            rd(x, y, 1.5, 13, 0.4, ((k != 0) ? rock : flat(E.goldShade)))
        }
        for (x, y) in HV as [(G, G)] {
            rd(x, y, 2, 9.4, 0.2, flat(((k != 0) ? E.water : E.goldDome)))
        }
        for (x, y) in HV.enumerated().filter({ index, _ in
            let i = G(index)
            return ((i).truncatingRemainder(dividingBy: 2) != 0)
        }).map({ $0.element }) as [(G, G)] {
            if (k != 0) {
                box(x, y, 2.3, 5, 1, 0.2, pearl)
            } else {
                box(x, y, 2.3, 3, 2.4, 2, rock)
            }
        }
        for (x, y, i) in byDepth([(-(10), -(46), 0), (12, -(40), 1), (34, -(34), 2), (24, -(14), 3), (46, -(10), 4), (56, 8, 5), (-(54), -(2), 6), (-(34), 8, 7), (-(50), 24, 8), (-(14), 16, 9), (-(28), 34, 10), (0, 34, 11), (14, 46, 12), (-(6), 58, 13), (62, -(20), 14)], { ($0.0, $0.1) }) as [(G, G, G)] {
            if (k < 1) {
                if ((i).truncatingRemainder(dividingBy: 2) != 0) {
                    box(x, y, 1.4, 4, 3, 3, rock)
                } else {
                    box(x, y, 1.4, 1.2, 1.2, 4, dark)
                }
            } else {
                if (k < 2) {
                    box(x, y, 1.4, 1.6, 1.6, 6, leaf)
                } else {
                    lilyAt(x, y, 1.4, 1.15, (((i).truncatingRemainder(dividingBy: 5) == 2) ? peach : white))
                }
            }
        }
    }

    func hopeDoor(_ n: G) {
        box(0, 0, 0, 58, 34, 3, ((n > 1) ? lawn : sandy))
        do {
            for i in stride(from: G(0), to: 3, by: 1) {
                box(0, (30 - (i * 5)), 3, 20, 2.6, (2 + (i * 2)), rock)
            }
        }
        for x in [-(27), 27] as [G] {
            bricks(x, -(6), 3, 10, 12, ((n < 2) ? ((x < 0) ? 34 : 22) : 66), ((n < 2) ? 3 : 7), 2)
        }
        if (n < 2) {
            box(4, 2, 3, 12, 7, 7, rock)
            box(40, 18, 3, 8, 6, 6, wall)
            return
        }
        if (n > 2) {
            box(0, -(15), 3, 17, 0.6, 60, flat(E.goldShine))
            box(0, -(14), 3, 11, 0.4, 46, pearl)
        } else {
            box(0, -(8), 3, 17, 2, 60, wood)
        }
        if (n < 3) {
            for o in [-(8), 8] as [G] {
                box(o, -(5.4), 5, 6.6, 0.6, 52, woodL)
            }
            for q in [14, 40] as [G] {
                box(0, -(4.6), q, 16, 0.4, 3, bronze)
            }
            box(3, -(4), 30, 1.6, 1, 4, gold)
        }
        box(0, -(6), 63, 18, 11, 8, wall)
        box(0, -(6), 69, 38, 13, 9, rock)
        box(0, -(6), 78, 28, 11, 7, wall)
        box(0, -(6), 85, 16, 9, 6, rock)
        box(0, 7.4, 71, 5, 0.6, 6, gold)
        if (n > 2) {
            for s in [-(1), 1] as [G] {
                box((s * 17), 4, 5, 1.4, 10, 52, woodL)
                for q in [14, 40] as [G] {
                    box(((s * 17) + 1.6), 4, q, 0.4, 10, 3, bronze)
                }
            }
            box(-(27), 6.8, 20, 8, 1, 46, leaf)
            box(27, 6.8, 34, 8, 1, 32, leaf)
            box(0, 7.8, 78, 26, 1.4, 7, leaf)
            box(0, -(6), 91, 17, 10, 5, leaf)
            for (x, z, c) in [(-(31), 28, red), (-(24), 40, white), (-(29), 54, gold), (24, 42, red), (30, 54, white), (-(16), 80, gold), (0, 82, red), (16, 79, white)] as [(G, G, Faces)] {
                box(x, 9.4, z, 2.8, 0.8, 5.4, c)
            }
            for (x, y, c) in byDepth([(-(44), 18, red), (-(32), 26, gold), (34, 26, ripe), (46, 16, red)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
                flowerAt(x, y, 3, c)
            }
            dove(8, -(6), 96, 0.8)
        }
    }

    func ploughOx() {
        rd(0, 0, 0, 62, 3, soil)
        do {
            for i in stride(from: G(0), to: 4, by: 1) {
                box(-(8), (-(34) + (i * 20)), 3, (44 - (abs((i - 1.5)) * 8)), 3, 2, mud)
            }
        }
        oxAt(16, -(8), 3, 0, 1.5)
        box(22, 2, 20, 2, 14, 3, wood)
        oxAt(16, 12, 3, 0, 1.5)
        box(-(22), 2, 14, 26, 1.6, 2.4, wood)
        box(-(44), 2, 6, 1.8, 1.8, 24, wood)
        box(-(46), 2, 30, 6, 1.8, 2.4, woodL)
        box(-(38), 2, 3, 7, 2.4, 4, silver)
    }

    func silverBarley() {
        rd(0, 0, 0, 42, 2, red)
        rd(-(14), -(6), 2, 12, 8, wood)
        rd(-(14), -(6), 10, 14, 3, gold)
        rd(-(14), -(6), 13, 10, 4, gold)
        rd(-(14), -(6), 17, 5, 3, shine)
        sheafAt(12, -(14), 2, 0.7)
        for (x, y, m) in [(14, 8, 5), (4, 16, 3), (22, 18, 4), (12, 24, 3)] as [(G, G, G)] {
            do {
                for i in stride(from: G(0), to: m, by: 1) {
                    rd(x, y, (2 + (i * 2.2)), 4.4, 1.8, (((i).truncatingRemainder(dividingBy: 2) != 0) ? silver : (E.waterShine, E.water, E.foam)))
                }
            }
        }
    }

    func kindCords() {
        rd(0, 0, 0, 48, 3, lawn)
        box(0, 0, 3, 38, 24, 1, linen)
        for y in [-(16), 16] as [G] {
            for x in [-(28), 0, 28] as [G] {
                box(x, y, 4, 1.8, 1.8, 20, wood)
            }
            box(0, y, 22, 30, 1.6, 2, woodL)
            do {
                for i in stride(from: G(0), to: 7, by: 1) {
                    box((-(27) + (i * 9)), (y + 2), (17 - (abs((i).truncatingRemainder(dividingBy: 2)) * 2)), 3.6, 0.8, 2, [red, gold, purple][Int((i).truncatingRemainder(dividingBy: 3))])
                }
            }
        }
        for (x, o) in [(-(18), -(3)), (-(8), 3), (2, -(3)), (12, 3)] as [(G, G)] {
            box(x, o, 4, 2.8, 1.6, 0.5, clay)
        }
        box(26, 0, 4, 5, 5, 5, red)
        box(26, 0, 9, 4, 4, 4, gold)
        box(26, 0, 13, 3, 3, 3, purple)
    }

    func halfLoaf() {
        rd(0, 0, 0, 36, 3, rock)
        for (x, y) in [(-(14), -(14)), (14, -(14)), (-(14), 14), (14, 14)] as [(G, G)] {
            box(x, y, 3, 5, 5, 8, rock)
        }
        rd(0, 0, 3, 12, 4, coal)
        flame(-(3), -(2), 6, 0.6)
        rd(0, 0, 13, 22, 2, iron)
        rd(0, 0, 15, 18, 4, (E.goldShade, E.woodLight, E.goldShine))
        box(-(6), 2, 19.2, 8, 10, 0.3, flat(E.wood))
        box(6, -(4), 19.2, 3, 3, 0.3, flat(E.goldDome))
    }

    func whirlWind() {
        rd(0, 0, 0, 48, 2, sandy)
        let L: [(G, G, G)] = [(8, 0, 0), (11, 2, -(1)), (14, 3, 2), (18, -(1), 3), (22, -(4), 0), (27, -(2), -(4)), (32, 3, -(3)), (30, 5, 1)]
        for (index, (r, x, y)) in (L as [(G, G, G)]).enumerated() {
            let i = G(index)
            rd(x, y, (2 + (i * 10)), r, 7, (((i).truncatingRemainder(dividingBy: 3) == 1) ? blue : (((i).truncatingRemainder(dividingBy: 3) != 0) ? ash : white)))
        }
        for (x, y, z) in [(26, 14, 20), (-(24), 10, 34), (30, -(12), 52), (-(10), 30, 62), (38, 12, 76)] as [(G, G, G)] {
            box(x, y, z, 4, 1.4, 2, gold)
        }
        for (x, y) in [(-(34), 14), (24, 30), (34, -(12))] as [(G, G)] {
            box(x, y, 2, 1.4, 1.4, 5, dark)
        }
    }

    func firstFigs() {
        rd(0, 0, 0, 40, 3, lawn)
        rd(0, 0, 3, 16, 8, wood)
        rd(0, 0, 11, 21, 7, gold)
        rd(0, 0, 18, 22, 3, wood)
        for (x, y, h) in byDepth([(-(10), -(8), 0), (4, -(11), 0), (12, 2, 0), (-(11), 7, 0), (2, 10, 0), (0, 0, 6)], { ($0.0, $0.1) }) as [(G, G, G)] {
            rd(x, y, (21 + h), 5, 6, ripe)
            box(x, y, (27 + h), 1.6, 1.6, 3, leaf)
        }
        box(26, 16, 3, 7, 5, 1, leaf)
        rd(26, 16, 4, 4.4, 5, ripe)
    }

    func morningDew() {
        rd(0, 0, 0, 54, 3, lawn)
        for (x, y, s) in byDepth([(-(24), -(20), 1.1), (8, -(26), 0.9), (26, -(4), 1.1), (-(28), 12, 0.9), (0, 6, 1.3), (14, 30, 1), (-(14), 34, 0.8)], { ($0.0, $0.1) }) as [(G, G, G)] {
            rd(x, y, 3, (9 * s), (3 * s), leaf)
            rd(x, y, (3 + (3 * s)), (6 * s), (5 * s), young)
            box(x, y, (3 + (8 * s)), (3 * s), (3 * s), (4 * s), leaf)
            for (i, j) in [(6, 0), (0, 6), (-(3), -(3))] as [(G, G)] {
                box((x + (i * s)), (y + (j * s)), (3 + (((i < 0) ? 12 : 8) * s)), 1.7, 1.7, 2.6, pearl)
            }
        }
        cloud(-(20), -(30), 28, 0.4)
        cloud(24, 16, 22, 0.32)
    }

    func drawHosea(_ sprite: CodeSprite) {
        switch sprite {
            case .restoredFarm1: restoredFarm(1)
            case .restoredFarm2: restoredFarm(2)
            case .restoredFarm3: restoredFarm(3)
            case .restoredFarm4: restoredFarm(4)
            case .restoredFarm5: restoredFarm(5)
            case .restoredFarm6: restoredFarm(6)
            case .restoredFarm7: restoredFarm(7)
            case .restoredFarm8: restoredFarm(8)
            case .restoredFarm9: restoredFarm(9)
            case .restoredFarm10: restoredFarm(10)
            case .hopeValley1: hopeValley(0)
            case .hopeValley2: hopeValley(1)
            case .hopeValley3: hopeValley(2)
            case .hopeDoor1: hopeDoor(1)
            case .hopeDoor2: hopeDoor(2)
            case .hopeDoor3: hopeDoor(3)
            case .silverBarley: silverBarley()
            case .halfLoaf: halfLoaf()
            case .whirlWind: whirlWind()
            case .firstFigs: firstFigs()
            case .ploughOx: ploughOx()
            case .kindCords: kindCords()
            case .morningDew: morningDew()
            default: break
        }
    }
}
