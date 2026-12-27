import SwiftUI

extension BatchSeventeenArt {
    var ZR: [(G, G)] { [(-(64), -(14)), (-(54), -(10)), (-(44), -(7)), (-(33), -(6)), (-(22), -(7)), (-(11), -(8)), (0, -(7)), (11, -(3)), (21, 3), (31, 8), (42, 11), (53, 12), (64, 11)] }

    func mourningWall(_ n: G) {
        box(0, 0, 0, 63, 63, 4, ((n > 3) ? lawn : sandy))
        if ((n > 1) && (n < 4)) {
            for (x, y, r) in [(-(10), 34, 15), (36, 6, 13), (20, 44, 11)] as [(G, G, G)] {
                rd(x, y, 4, r, 0.3, lawn)
            }
        }
        let z: G = 4
        if (n > 2) {
            do {
                for i in stride(from: G(0), to: 7, by: 1) {
                    box((-(24) + (i * 9)), (-(24) + (i * 9)), ((z + 0.4) + (i * 0.02)), (13 - (i * 0.9)), (13 - (i * 0.9)), 0.1, flat((((i).truncatingRemainder(dividingBy: 2) != 0) ? E.goldShine : E.wallTop)))
                }
            }
        }
        func twr() {
            ragged(-(46), -(54), z, "u", 7, 7, [9, 10, 8], 9)
            ragged(-(55), -(34), z, "v", 7, 7, [9, 8], 9)
        }
        ragged(-(38), -(53), z, "u", 8, 7, [12, 11, 9], 9)
        ragged(-(53), -(26), z, "v", 8, 7, [11, 8], 9)
        ragged(11, -(53), z, "u", 7, 7, [7, 5, 3, 1], 9)
        ragged(50, -(53), z, "u", 7, 7, [8, 10], 9)
        ragged(-(53), 2, z, "v", 7, 7, [8, 5, 3, 1], 9)
        ragged(-(53), 46, z, "v", 7, 7, [6, 9, 7], 9)
        if (n > 2) {
            box(30, -(46), z, 9, 5, 6, rock)
            let s: G = ((n > 4) ? 1.12 : 1)
            disc(30, -(46), (z + 8), (17 * s), 2.4, gold)
            disc(30, -(43.4), (z + 12.4), (12.6 * s), 0.6, shine)
            ringXZ(30, -(46), ((z + 8) + (17 * s)), (25 * s), 12, 2.4, [gold, shine])
        }
        for y in [-(14), 12] as [G] {
            box(-(40), y, z, 5, 4.4, 40, wall)
        }
        box(-(40), -(1), (z + 40), 5.4, 18, 7, rock)
        box(-(40), -(14), (z + 47), 5, 5, 8, wall)
        box(-(40), -(3), (z + 47), 4.6, 4, 4, rock)
        for (x, y, a, h, c) in byDepth([(-(20), -(32), 9, 12, rock), (-(6), -(36), 7, 8, wall), (8, -(30), 8, 7, peach), (-(30), 30, 8, 9, rock), (-(22), 40, 7, 7, wall), (-(36), 44, 9, 12, wall), (46, -(26), 8, 9, rock), (52, -(12), 7, 6, wall)], { ($0.0, $0.1) }) as [(G, G, G, G, Faces)] {
            box(x, y, z, a, (a * 0.8), h, c)
        }
        col(44, 30, z, 46, 5)
        ragged(44, 30, (z + 46), "u", 4, 3, [1], 5)
        do {
            for i in stride(from: G(0), to: 4, by: 1) {
                box((-(6) + (i * 9)), 50, z, 4, 5, 9, (((i).truncatingRemainder(dividingBy: 2) != 0) ? wall : rock))
            }
        }
        rd(38, 50, z, 8, 6, wall)
        let L: [(G, G, G)] = [(-(20), -(32), 12), (-(30), 30, 9), (52, -(12), 6), (8, -(30), 7), (-(36), 44, 12), (46, -(26), 9), (38, 50, 6), (-(6), -(36), 8)]
        for (x, y, h) in byDepth(Array(L.prefix(Int([0, 1, 3, 5, 6, 8][Int(n)]))), { ($0.0, $0.1) }) as [(G, G, G)] {
            lampAt(x, y, (z + h), 1.15)
        }
        if (n > 1) {
            for (x, y) in [(-(10), 26), (34, 10), (20, 40), (-(2), 38), (40, 2)] as [(G, G)] {
                box(x, y, z, 1.4, 1.4, 8, leaf)
                box((x + 3), (y + 2), z, 1.4, 1.4, 5, leaf)
            }
        }
        if (n > 2) {
            for (x, y, c) in byDepth([(-(4), 30, white), (12, 14, gold), (26, 24, white), (-(24), 14, red), (14, 46, ripe)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
                flowerAt(x, y, z, c)
            }
        }
        if (n > 3) {
            for (x, q, h) in [(-(44), 48, 40), (-(30), 34, 26), (-(10), 30, 30), (50, 30, 34)] as [(G, G, G)] {
                box(x, -(44.4), (z + q), 5, 1, h, leaf)
                box((x + 3), -(43), ((z + q) + (h * 0.3)), 2.4, 0.8, 5, (((x).truncatingRemainder(dividingBy: 4) != 0) ? red : white))
            }
            for (y, q, h) in [(-(32), 44, 34), (-(8), 14, 22), (44, 16, 34)] as [(G, G, G)] {
                box(-(44.4), y, (z + q), 1, 5, h, leaf)
                box(-(43), (y + 2), ((z + q) + (h * 0.3)), 0.8, 2.4, 5, white)
            }
            box(-(34), -(1), (z + 44), 1, 14, 8, leaf)
            for y in [-(8), 6] as [G] {
                box(-(33), y, (z + 46), 0.8, 2.4, 4, red)
            }
        }
        if (n > 4) {
            fruitTree(-(12), -(6), z, 0.95, white)
            for (x, y, c) in byDepth([(24, 2, red), (50, 14, gold), (2, 54, white), (-(40), 56, gold), (-(14), 54, ripe), (56, 44, red), (10, 30, red)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
                flowerAt(x, y, z, c)
            }
            dove(44, 30, (z + 51), 0.85)
        }
    }

    func ragged(_ x: G, _ y: G, _ z: G, _ dir: String, _ t: G, _ s: G, _ hs: [G], _ rh: G = 9) {
        let u: Bool = (dir == "u")
        let n: G = G(hs.count)
        for (index, r) in (hs as [G]).enumerated() {
            let i = G(index)
            let o: G = (((i - ((n - 1) / 2)) * 2) * s)
            do {
                for k in stride(from: G(0), to: r, by: 1) {
                    let c: Faces = [wall, rock, wall, peach, rock][Int((((k * 2) + (i * 3))).truncatingRemainder(dividingBy: 5))]
                    if u {
                        box((x + o), y, (z + (k * rh)), (s - 0.4), t, (rh - 0.8), c)
                    } else {
                        box(x, (y + o), (z + (k * rh)), t, (s - 0.4), (rh - 0.8), c)
                    }
                }
            }
        }
    }

    func lampAt(_ x: G, _ y: G, _ z: G, _ s: G = 1) {
        rd(x, y, z, (4.4 * s), (2.4 * s), clay)
        box((x + (3.6 * s)), (y + (1 * s)), (z + (2.4 * s)), (2 * s), (1.6 * s), (1.6 * s), clay)
        flame((x + (3 * s)), (y + (1 * s)), (z + (3.4 * s)), (0.34 * s))
    }

    func zionRoad(_ k: G) {
        for (x, y) in ZR as [(G, G)] {
            rd(x, y, 0, 13, 1, ((k != 0) ? lawn : flat(E.goldShade)))
        }
        for (x, y) in ZR as [(G, G)] {
            rd(x, y, 1.1, 10, 0.3, flat(E.wallTop))
        }
        for (index, (x, y)) in (ZR as [(G, G)]).enumerated() {
            let i = G(index)
            box((x + (((i).truncatingRemainder(dividingBy: 3) - 1) * 2)), (y + (((i).truncatingRemainder(dividingBy: 2) != 0) ? -(4) : 3)), 1.5, 3.4, 2.4, 0.4, rock)
            if ((i).truncatingRemainder(dividingBy: 4) == 2) {
                box(x, (y + 10), 1, 4, 3, 4, rock)
            }
            if ((k != 0) && ((i).truncatingRemainder(dividingBy: 2) != 0)) {
                box((x - 3), (y - 12), 1, 1.4, 1.4, 5, leaf)
                box((x - 3), (y - 12), 6, 2.8, 2.8, 3, [white, gold, red][Int((i).truncatingRemainder(dividingBy: 3))])
            }
        }
    }

    func quietHouse(_ n: G) {
        box(0, 0, 0, 58, 50, 3, ((n > 1) ? lawn : sandy))
        bricks(-(10), -(14), 3, 32, 24, 46, 5, 4)
        win(-(20), 10.6, 3, 7, 30, ((n > 1) ? woodL : hole))
        pane(6, 10.6, 24, 5, 13, (n > 1))
        paneR(22.6, -(14), 22, 5, 13, (n > 1))
        box(-(10), -(14), 49, 28, 20, 0, hole)
        for (x, y, h) in [(-(38), -(14), 14), (-(24), -(36), 9), (8, -(36), 16)] as [(G, G, G)] {
            box(x, y, 49, 4, 3, h, wall)
        }
        box(-(10), 8, 49, 12, 3, 8, wall)
        do {
            for i in stride(from: G(0), to: 3, by: 1) {
                box((-(26) + (i * 14)), -(14), 50, 2, 24, 3, dark)
            }
        }
        box(34, -(24), 3, 8, 10, 12, rock)
        box(38, 6, 3, 9, 7, 7, wall)
        box(28, 28, 3, 12, 6, 7, rock)
        box(28, 28, 10, 13, 7, 2, wall)
        pot(-(38), 30, 3, 0.66, clay)
        if (n > 1) {
            lampAt(28, 28, 12, 1.5)
            for (x, y, c) in byDepth([(-(4), 30, white), (10, 38, gold), (46, 28, red), (-(24), 38, white)], { ($0.0, $0.1) }) as [(G, G, Faces)] {
                flowerAt(x, y, 3, c)
            }
            box(-(38), 11, 22, 4, 1, 26, leaf)
        }
    }

    func sunkGate(_ n: G) {
        box(0, 0, 0, 62, 36, 3, ((n > 1) ? lawn : sandy))
        for x in [-(40), 40] as [G] {
            bricks(x, -(6), 3, 15, 14, ((x < 0) ? 52 : 38), ((x < 0) ? 6 : 4), 2)
            box((x - 4), -(10), ((x < 0) ? 55 : 41), 8, 7, 8, wall)
        }
        box(-(24), -(6), 3, 3, 8, 34, rock)
        func P(_ x: G, _ h: G, _ t: G? = nil) {
            box(x, -(4), 3, 11, 2, h, wood)
            for q in [6, 18] as [G] {
                if (q < h) {
                    box(x, -(1.6), (3 + q), 11, 0.5, 2.6, bronze)
                }
            }
            box(x, -(4), (3 + h), 11, 2.4, 2, dark)
        }
        P(-(10), 26)
        P(14, 16)
        box(12, 18, 3, 19, 3.4, 3, dark)
        for (x, y, a, c) in byDepth([(-(22), 18, 8, rock), (34, 20, 7, wall), (-(4), 26, 5, rock), (48, 14, 6, rock)], { ($0.0, $0.1) }) as [(G, G, G, Faces)] {
            box(x, y, 3, a, (a * 0.8), a, c)
        }
        if (n > 1) {
            lampAt(-(22), 18, 11, 1.4)
            lampAt(34, 20, 10, 1.4)
            box(-(46), 8.8, 16, 5, 1, 38, leaf)
            box(-(34), 8.8, 28, 3.6, 1, 20, leaf)
            box(-(45), 10, 30, 2.4, 0.7, 5, red)
            box(-(34), 10, 36, 2.4, 0.7, 5, white)
            box(42, 8.8, 14, 5, 1, 24, leaf)
            box(43, 10, 24, 2.4, 0.7, 5, gold)
            for (x, c) in [(-(48), red), (2, white), (18, gold)] as [(G, Faces)] {
                flowerAt(x, 29, 3, c)
            }
        }
    }

    func quietHarps() {
        rd(0, 0, 0, 50, 3, sandy)
        box(-(14), -(18), 3, 22, 10, 12, rock)
        box(-(24), -(20), 15, 10, 8, 8, wall)
        lyre(-(8), -(2), 3, 0.62)
        lyre(24, 8, 3, 0.5)
        rd(-(22), 24, 3, 10, 5, clay)
        rd(-(22), 24, 8, 10.4, 0.6, linen)
        box(4, 32, 3, 14, 1.6, 1.8, woodL)
    }

    func tearBowl() {
        rd(0, 0, 0, 42, 3, lawn)
        rd(0, 0, 3, 18, 5, rock)
        rd(0, 0, 8, 11, 16, wall)
        rd(0, 0, 24, 20, 4, rock)
        rd(0, 0, 28, 25, 8, wall)
        rd(0, 0, 36, 26.4, 2.4, rock)
        rd(0, 0, 38.6, 21, 0, flat(E.water))
        for (x, y) in [(-(8), -(2)), (7, 6)] as [(G, G)] {
            box(x, y, 38.8, 5, 0.9, 0.2, pearl)
        }
        box(-(6), 26.6, 16, 2.4, 1, 22, blue)
        box(-(6), 30, 3.4, 6, 6, 0.4, flat(E.water))
        for (x, y) in [(28, 14), (14, 32)] as [(G, G)] {
            flowerAt(x, y, 3, white)
        }
    }

    func dimGold() {
        rd(0, 0, 0, 46, 3, sandy)
        let d: Faces = (E.goldShade, E.woodLight, E.stoneShade)
        for (x, y, a, h, c) in byDepth([(-(22), -(14), 9, 10, rock), (8, -(24), 8, 7, wall), (30, -(2), 7, 9, rock)], { ($0.0, $0.1) }) as [(G, G, G, G, Faces)] {
            box(x, y, 3, a, a, h, c)
        }
        rd(-(6), 4, 3, 7, 3, d)
        rd(-(6), 4, 6, 3, 6, d)
        rd(-(6), 4, 12, 9, 6, d)
        box(20, 20, 3, 10, 4, 5, d)
        rd(-(24), 24, 3, 6, 5, terra)
        rd(-(24), 24, 8, 7, 2, terra)
        for (x, y) in [(6, 26), (12, 8), (-(12), 30), (34, 18)] as [(G, G)] {
            rd(x, y, 3, 2.6, 1.2, d)
        }
    }

    func fallenCrown() {
        rd(0, 0, 0, 36, 3, sandy)
        box(0, 0, 3, 22, 20, 10, rock)
        box(0, 0, 13, 20, 18, 3, purple)
        box(0, 0, 16, 16, 14, 3, purple)
        rd(3, 2, 19, 12, 5, gold)
        for (i, j) in byDepth([(-(11), -(3)), (-(3), -(11)), (9, -(7)), (-(7), 9), (12, 2), (2, 12)], { ($0.0, $0.1) }) as [(G, G)] {
            box((3 + i), (2 + j), 24, 2.2, 2.2, 7, shine)
        }
        rd(3, 2, 24.1, 8, 0, flat(E.goldShade))
        box(3, 14.4, 20.4, 2, 0.5, 3, red)
        box(15.4, 2, 20.4, 0.5, 2, 3, blue)
    }

    func hopeLamps(_ n: G) {
        rd(0, 0, 0, 56, 3, ((n > 2) ? lawn : sandy))
        let R: [(G, G, G, G, G, Faces)] = [(-(6), -(20), 34, 7, 24, rock), (-(2), -(4), 38, 7, 16, wall), (2, 12, 42, 7, 8, rock)]
        for (index, (x, y, a, b, h, c)) in (R as [(G, G, G, G, G, Faces)]).enumerated() {
            let r = G(index)
            box(x, y, 3, a, b, h, c)
            let m: G = (4 + r)
            do {
                for i in stride(from: G(0), to: m, by: 1) {
                    let X: G = (((x - a) + (a / m)) + (((i * 2) * a) / m))
                    if ((((i * 2) + r)).truncatingRemainder(dividingBy: 3) < n) {
                        lampAt((X - 1), y, (3 + h), 1.05)
                    }
                }
            }
        }
        if (n > 2) {
            for (x, c) in [(-(28), red), (-(8), white), (14, gold), (34, white)] as [(G, Faces)] {
                flowerAt(x, 28, 3, c)
            }
        }
    }

    func drawLamentations(_ sprite: CodeSprite) {
        switch sprite {
            case .mourningWall1: mourningWall(1)
            case .mourningWall2: mourningWall(2)
            case .mourningWall3: mourningWall(3)
            case .mourningWall4: mourningWall(4)
            case .mourningWall5: mourningWall(5)
            case .zionRoad1: zionRoad(0)
            case .zionRoad2: zionRoad(1)
            case .quietHouse1: quietHouse(1)
            case .quietHouse2: quietHouse(2)
            case .sunkGate1: sunkGate(1)
            case .sunkGate2: sunkGate(2)
            case .hopeLamps1: hopeLamps(1)
            case .hopeLamps2: hopeLamps(2)
            case .hopeLamps3: hopeLamps(3)
            case .tearBowl: tearBowl()
            case .dimGold: dimGold()
            case .quietHarps: quietHarps()
            case .fallenCrown: fallenCrown()
            default: break
        }
    }
}
