import SwiftUI

extension BatchTenArt {

    func bright(_ n: CGFloat) {
        let cream = (E.cloth, E.clothShade, E.foam)
        func pane(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ h: CGFloat, _ k: CGFloat) {
            box(x, y, (z - 2), (a + 2), 0.8, (h + 4), wood)
            seven.win(x, (y + 1), z, a, h, ((k > n) ? hole : seven.flat(E.goldShine)))
            if k <= n {
                seven.win(x, (y + 1.8), (z + 3), (a * 0.5), (h - 8), seven.flat(E.foam))
            }
        }
        func paneR(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ b: CGFloat, _ h: CGFloat, _ k: CGFloat) {
            box(x, y, (z - 2), 0.8, (b + 2), (h + 4), dark)
            seven.winR((x + 1), y, z, b, h, ((k > n) ? hole : lit))
            if k <= n {
                seven.winR((x + 1.8), y, (z + 3), (b * 0.5), (h - 8), seven.flat(E.goldShine))
            }
        }
        box(0, 0, 0, 66, 62, 6, rock)
        box(-10, -14, 6, 40, 32, 54, cream)
        box(-14, 18, 6, 12, 1, 42, wood)
        seven.win(-14, 19.2, 6, 9, 37, ((n > 1) ? seven.flat(E.goldShine) : hole))
        if n > 1 {
            seven.win(-14, 20, 6, 5, 28, seven.flat(E.foam))
        }
        pane(-37, 18, 26, 6, 20, 1)
        pane(14, 18, 26, 8, 20, 2)
        paneR(30, -32, 26, 6, 20, 1)
        paneR(30, -4, 26, 6, 20, 2)
        if n < 3 {
            roofC(-10, -14, 60, 46, 38, 28, gold, E.goldShade)
        } else {
            box(-10, -14, 60, 44, 36, 5, gold)
            box(-10, -18, 65, 34, 26, 42, cream)
            for (x, k) in [(-32, 3), (-10, 3), (12, 4)] as [(CGFloat, CGFloat)] {
                pane(x, 8, 76, 6, 22, k)
            }
            for (y, k) in [(-32, 3), (-8, 4)] as [(CGFloat, CGFloat)] {
                paneR(24, y, 76, 6, 22, k)
            }
            if n < 5 {
                roofC(-10, -18, 107, 40, 32, 24, gold, E.goldShade)
            } else {
                box(-10, -18, 107, 38, 30, 5, gold)
                box(-10, -18, 112, 34, 26, 2, cream)
                for (x, y) in [(-26, -34), (6, -34), (-26, -2)] as [(CGFloat, CGFloat)] {
                    box(x, y, 114, 2.6, 2.6, 34, wood)
                }
                box(-10, -18, 114, 12, 12, 32, seven.flat(E.goldShine))
                box(-10, -18, 114, 8, 13, 30, lit)
                box(6, -2, 114, 2.6, 2.6, 34, wood)
                box(-10, -18, 148, 21, 21, 5, gold)
                seven.roundTop(-10, -18, 153, 17, gold)
                box(-10, -18, 176, 2.4, 2.4, 14, seven.flat(E.goldShine))
                box(-10, -18, 181, 8, 2.4, 4, seven.flat(E.goldShine))
            }
        }
        if n > 3 {
            box(48, -22, 6, 14, 24, 40, cream)
            pane(48, 2, 22, 6, 16, 4)
            paneR(62, -22, 22, 8, 16, 4)
            roofC(48, -22, 46, 17, 27, 16, gold, E.goldShade)
        }
        if n > 1 {
            for x in [-28, 0] as [CGFloat] {
                box(x, 21, 38, 1.4, 3, 2, wood)
                box(x, 23, 28, 3.4, 3.4, 10, lit)
                box(x, 23, 38, 4.2, 4.2, 2.4, clay)
            }
        }
        box(-14, 30, 6, 14, 8, 3, wall)
        if n > 4 {
            box(-14, 34, 9, 10, 14, 0.4, seven.flat(E.goldShine))
        }
        if n > 2 {
            plant(-44, 30, 6, gold)
            plant(22, 30, 6, red)
        }
        if n > 3 {
            plant(50, 16, 6, gold)
            plant(-44, 50, 6, red)
        }
        if n > 4 {
            for (x, y) in [(58, 36), (38, 56)] as [(CGFloat, CGFloat)] {
                box(x, y, 6, 5, 5, 20, rock)
                box(x, y, 26, 7, 7, 3, clay)
                flame(x, y, 29, 0.8)
            }
        }
    }

    func brightHouse1() {
        bright(1)
    }

    func brightHouse2() {
        bright(2)
    }

    func brightHouse3() {
        bright(3)
    }

    func brightHouse4() {
        bright(4)
    }

    func brightHouse5() {
        bright(5)
    }

    func glowGround() {
        seven.rd(0, 0, 0, 83, 1, seven.flat(E.goldDome))
        seven.rd(0, 0, 1.2, 75, 0.4, seven.flat(E.goldShine))
        seven.rd(0, 0, 1.8, 56, 0.4, seven.flat(E.wallTop))
        seven.rd(0, 0, 2.4, 38, 0.4, seven.flat(E.foam))
        for i in stride(from: CGFloat(0), to: 12, by: 1) {
            let t: CGFloat = ((((i + 0.5) / 12) * CGFloat.pi) * 2)
            seven.rd(
                (cos(t) * 66), (sin(t) * 66), 2, 5, 0.6, (CGFloat(Int(i) % 2) != 0 ? seven.flat(E.foam) : gold))
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            let t: CGFloat = (((i / 8) * CGFloat.pi) * 2)
            box((cos(t) * 48), (sin(t) * 48), 2.4, 3.4, 3.4, 0.6, seven.flat(E.goldDome))
        }
    }

    func lanternArch() {
        for x in [-52, 52] as [CGFloat] {
            box(x, 0, 0, 10, 10, 8, rock)
            box(x, 0, 8, 4.6, 4.6, 102, wood)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            let t: CGFloat = ((i / 8) * CGFloat.pi)
            box((cos((CGFloat.pi - t)) * 52), 0, (108 + (sin(t) * 30)), 8, 5, 8, wood)
        }
        for (x, z, h) in [(-32, 92, 36), (0, 84, 54), (32, 92, 36)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, 0, (z + 22), 1, 1, (h - 22), dark)
            box(x, 0, z, 8, 8, 20, lit)
            box(x, 8.2, (z + 3), 4.4, 0.6, 13, seven.flat(E.goldShine))
            box((8.2 + x), 0, (z + 3), 0.6, 4.4, 13, seven.flat(E.goldShine))
            box(x, 0, (z + 20), 10, 10, 4, clay)
            box(x, 0, (z - 3), 9, 9, 3, clay)
        }
        for x in [-52, 52] as [CGFloat] {
            box(x, 12, 0, 8, 6, 8, leaf)
            box(x, 12, 8, 5, 4, 5, gold)
        }
    }

    func oilStand() {
        for x in [-40, 40] as [CGFloat] {
            for y in [-20, 20] as [CGFloat] {
                box(x, y, 0, 4, 4, 36, wood)
            }
        }
        box(0, 0, 10, 42, 20, 3, wood)
        box(0, 0, 36, 50, 28, 5, woodL)
        box(0, 0, 41, 20, 28.6, 1, ripe)
        box(0, 28.8, 22, 20, 0.6, 19, ripe)
        seven.pot(-30, -6, 41, 1.25, tile)
        seven.pot(32, -8, 41, 1, bronze)
        box(0, 0, 42, 14, 5, 5, wood)
        for (x, z, r) in [(-15, 58, 4), (-10, 53, 5), (-3, 50, 6), (5, 50, 7), (13, 53, 8)]
            as [(CGFloat, CGFloat, CGFloat)]
        {
            box(x, 0, z, 5, r, (r * 1.6), linen)
        }

        box(19, 0, 55, 2, 9, 14, gold)
        seven.rd(-28, 18, 41, 9, 4, bronze)
        seven.rd(-28, 18, 45.2, 7, 0, seven.flat(E.goldShine))
        for x in [-22, 0, 22] as [CGFloat] {
            seven.amphora(x, 2, 13, 20, (x != 0 ? peach : tile))
        }
        seven.rd(30, 16, 41, 8, 3, clay)
        flame(30, 16, 44, 0.7)
    }

    func childSwing() {
        for x in [-50, 50] as [CGFloat] {
            box(x, -22, 0, 4, 4, 116, wood)
            box(x, 22, 0, 4, 4, 116, wood)
            box(x, 0, 112, 5, 28, 6, wood)
            box(x, 0, 48, 3, 22, 4, woodL)
        }
        box(0, 0, 118, 58, 5, 7, woodL)
        for (x, z, c) in [(-22, 30, clay), (20, 36, ripe)] as [(CGFloat, CGFloat, Faces)] {
            for i in [-10, 10] as [CGFloat] {
                box((x + i), 0, (z + 4), 1, 1, 84, linen)
            }
            box(x, 0, z, 13, 8, 4, wood)
            box(x, 0, (z + 4), 11, 7, 2.4, c)
        }
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box((-36 + (i * 18)), 6, 108, 5, 0.8, 9, [clay, gold, linen, ripe, clay][Int(i)])
        }
        seven.rd(12, 44, 0, 9, 5, red)
        seven.rd(12, 44, 5, 11, 8, linen)
        seven.rd(12, 44, 13, 8, 5, red)
        box(-22, 44, 0, 7, 7, 11, gold)
        box(-36, 46, 0, 6, 6, 10, ripe)
        box(-28, 45, 11, 6, 6, 9, clay)
    }

    func heartGarden() {
        seven.rd(0, 0, 0, 82, 5, (E.leafShade, E.leafShade, E.bush))
        for j in stride(from: CGFloat(0), to: 13, by: 1) {
            for i in stride(from: CGFloat(0), to: 13, by: 1) {
                let x: CGFloat = (-60 + (i * 10))
                let y: CGFloat = (-60 + (j * 10))
                let p: CGFloat = ((x - y) / 62)
                let q: CGFloat = (((12 - x) - y) / 62)
                let k: CGFloat = (((p * p) + (q * q)) - 1)
                if (((k * k) * k) - ((((p * p) * q) * q) * q)) < 0 {
                    let e: CGFloat = CGFloat(Int((i + j)) % 3)
                    box(x, y, 5, 4.6, 4.6, (5 + e), leaf)
                    box(x, y, (10 + e), 4.2, 4.2, 5, ((e == 1) ? red : (e != 0 ? clay : tile)))
                }
            }
        }
    }

    func threeWitnesses() {
        box(0, 0, 0, 64, 34, 6, rock)
        box(0, 0, 6, 58, 28, 4, wall)
        for (x, h) in [(-40, 54), (0, 68), (40, 54)] as [(CGFloat, CGFloat)] {
            seven.rd(x, -2, 10, 14, 6, rock)
            seven.rd(x, -2, 16, 10, h, wall)
            seven.rd(x, -2, (16 + h), 17, 6, rock)
        }
        seven.rd(-40, -2, 76, 9, 3, peach)
        seven.rd(-40, -2, 79, 17, 9, peach)
        seven.rd(-40, -2, 88.2, 14, 0, water)
        box(-40, -2, 88.4, 6, 1.4, 0.3, seven.flat(E.foam))
        box(0, -2, 90, 3, 3, 5, gold)
        dove(0, -2, 94, 1.7)
        seven.rd(40, -2, 76, 9, 3, bronze)
        box(40, -2, 79, 3, 3, 9, bronze)
        seven.rd(40, -2, 88, 12, 14, bronze)
        seven.rd(40, -2, 102.2, 9.5, 0, red)
        for x in [-20, 20] as [CGFloat] {
            box(x, 24, 10, 5, 5, 6, leaf)
            box(x, 24, 16, 3.6, 3.6, 4, gold)
        }
    }
}
