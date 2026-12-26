import SwiftUI

extension BatchFifteenArt {

    func scrollBays(_ x: G, _ y: G, _ z: G, _ m: G, _ r: G, _ w: G, _ h: G, _ f: G) {
        for iIndex in 0..<Int(m) {
            let i = G(iIndex)
            for jIndex in 0..<Int(r) {
                let j = G(jIndex)
                let X: G = (x + ((i - ((m - 1) / 2)) * w))
                let Z: G = (z + (j * h))
                box(X, y, Z, ((w / 2) - 0.7), 0.6, (h - 1.6), hole)
                if f != 0 {
                    for qIndex in 0..<Int(3) {
                        let q = G(qIndex)
                        if (((((i * 3) + (j * 5)) + q)).truncatingRemainder(dividingBy: 7) == 0) {
                            continue
                        }
                        let c = ([linen, gold, ripe, red, white] as [Faces])[Int(((((i * 2) + j) + q)).truncatingRemainder(dividingBy: 5))]
                        box(((X - (w / 3)) + ((q * w) / 3)), (y + 0.8), (Z + 0.4), (w / 7), 0.8, (h * 0.62), c)
                        box(((X - (w / 3)) + ((q * w) / 3)), (y + 1.8), (Z + (h * 0.2)), (w / 20), 0.3, (h * 0.2), seven.flat(E.window))
                    }
                }
            }
        }
    }

    func roller(_ x: G, _ y: G, _ z: G, _ r: G, _ b: G, _ c: Faces) {
        let k: G = 7
        for iIndex in 0..<Int(k) {
            let i = G(iIndex)
            let m: G = ((((i + 0.5) / k) * 2) - 1)
            let w: G = (sqrt((1 - (m * m))) * r)
            box(x, y, (z + (((i * 2) * r) / k)), w, b, (((2 * r) / k) + 0.2), c)
        }
        for _ in ([1] as [G]) {
            box(x, ((y + b) + 3), (z + (r * 0.55)), (r * 0.45), 3, (r * 0.9), wood)
            box(x, ((y + b) + 7), (z + (r * 0.4)), (r * 0.62), 2, (r * 1.2), gold)
        }
    }

    func recordHouse(_ n: G) {
        box(0, 0, 0, 63, 63, 4, ((n > 8) ? lawn : sandy))
        let X: G = -8
        let Y: G = -10
        let a: G = 50
        let b: G = 34
        let z: G = 12
        box((X + 2), (Y + 4), 4, 55, 43, 4, rock)
        if (n > 1) {
            box(X, Y, 8, 52, 38, 4, wall)
        }
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            if (n > 1) {
                box(X, (34 + (i * 4.4)), 4, 16, 2.4, (8 - (i * 2.6)), rock)
            }
        }
        if (n < 2) {
            for (x, y) in ([(-50, -40), (-20, -40), (10, -40), (36, -40), (-50, -10), (-50, 18)] as [(G, G)]) {
                box(x, y, 8, 6, 6, 8, wall)
            }
            box(26, 20, 8, 12, 8, 10, wall)
            box(-10, 20, 8, 10, 7, 4, woodL)
            box(-10, 20, 12, 9, 3, 3, linen)
            return
        }
        let H: G = ((n < 3) ? 20 : 48)
        box(X, ((Y - b) + 2), z, a, 2.4, H, wall)
        box(((X - a) + 2), Y, z, 2.4, b, H, wall)
        if (n < 3) {
            box(((X + a) - 2), Y, z, 2.4, b, (H - 8), wall)
            return
        }
        let y: G = ((Y + b) - 12)
        box(X, (((Y - b) + y) / 2), z, (a - 2), (((y - Y) + b) / 2), H, wood)
        scrollBays(X, (y + 0.8), (z + 3), 8, 4, 11.6, 11, (n > 3 ? 1 : 0))
        if (n > 3) {
            box(X, (y + 3), z, 9, 1.4, 34, rock)
            seven.win(X, (y + 4.6), z, 7, 31, ((n > 7) ? shine : dark))
        }
        seven.bricks(((X + a) - 3), Y, z, 3, b, H, Int(5), Int(4))
        for o in ([-20, -2, 16] as [G]) {
            paneR(((X + a) + 0.8), (Y + o), (z + 16), 4.4, 16, (n > 7))
        }
        func col(_ x: G) {
            box(x, ((Y + b) - 3), z, 4.6, 4.6, 4, rock)
            box(x, ((Y + b) - 3), (z + 4), 3.2, 3.2, (H - 9), linen)
            box(x, ((Y + b) - 3), ((z + H) - 5), 4.6, 4.6, 5, gold)
        }
        if (n > 4) {
            for iIndex in 0..<Int(6) {
                let i = G(iIndex)
                col(((X - 46) + (i * 18.2)))
            }
            box(X, Y, (z + H), (a + 3), (b + 3), 5, rock)
            box(X, Y, ((z + H) + 5), (a + 1), (b + 1), 2, wall)
        } else {
            for iIndex in 0..<Int(6) {
                let i = G(iIndex)
                box(((X - 46) + (i * 18.2)), ((Y + b) - 3), z, 4.6, 4.6, 4, rock)
            }
            return
        }
        let Z: G = ((z + H) + 7)
        let A: G = 38
        let B: G = 23
        let h: G = 30
        box((X - 3), (Y - 4), Z, A, B, h, wall)
        scrollBays((X - 3), (((Y - 4) + B) + 0.8), (Z + 4), 5, 2, 14, 12, 1)
        for o in ([-10, 8] as [G]) {
            paneR((((X - 3) + A) + 0.8), ((Y - 4) + o), (Z + 8), 4, 13, (n > 7))
        }
        box((X - 3), (Y - 4), (Z + h), (A + 2.4), (B + 2.4), 3.4, wood)
        if (n > 5) {
            for (index, c) in ([purple, gold, red, leaf, clay] as [Faces]).enumerated() {
                let i = G(index)
                let x: G = ((X - 37) + (i * 18.2))
                if ((i == 2) && (n > 7)) {
                    continue
                }
                box(x, (Y + b), ((z + H) - 3), 6.4, 1, 2, wood)
                box(x, (Y + b), ((z + H) - 25), 5, 0.8, 22, c)
                box(x, ((Y + b) + 1), ((z + H) - 16), 2.4, 0.4, 6, ((c == gold) ? clay : gold))
            }
        }
        if (n > 6) {
            let T: G = ((Z + h) + 3.4)
            box((X - 3), (Y - 4), T, (A - 2), (B + 4), 4, linen)
            box((X - 3), (Y - 4), (T + 4), (A - 4), (B + 4), 0.4, seven.flat(E.foam))
            for iIndex in 0..<Int(6) {
                let i = G(iIndex)
                for jIndex in 0..<Int(2) {
                    let j = G(jIndex)
                    box((((X - 3) - 14) + (j * 28)), (((Y - 4) - 20) + (i * 8)), (T + 4.4), ((((i * 3) + j)).truncatingRemainder(dividingBy: 4) != 0 ? 11 : 7), 1.1, 0.3, inkC)
                }
            }
            roller((((X - 3) - A) + 1), (Y - 4), (T - 1), 9, (B + 6), (E.cloth, E.clothShade, E.foam))
            roller((((X - 3) + A) - 1), (Y - 4), (T - 1), 9, (B + 6), (E.cloth, E.clothShade, E.foam))
            if (n > 9) {
                eleven.star((X - 3), (Y - 4), (T + 5), 1.1)
            }
        }
        if (n > 8) {
            for (x, q, c) in ([(-54, 48, red), (-36, 50, gold), (24, 50, ripe), (42, 50, red)] as [(G, G, Faces)]) {
                ten.plant(x, q, 4, c)
            }
            for x in ([-28, 12] as [G]) {
                box(x, 50, 4, 3.4, 3.4, 14, rock)
                ten.flame(x, 50, 18, 0.8)
            }
        }
        if (n > 9) {
            seven.garland(X, ((Y + b) + 3), ((z + H) + 1), 46, 13)
            eleven.palmAt(54, -44, 4, 0.5)
            eleven.palmAt(54, 16, 4, 0.42)
        }
    }

    func arkTent(_ n: G) {
        box(0, 0, 0, 60, 50, 3, ((n > 1) ? lawn : sandy))
        box(0, 0, 3, 48, 38, 2, ripe)
        box(0, 0, 5, 44, 34, 0.5, seven.flat(E.goldShine))
        let h: G = 60
        box(0, -34, 5, 44, 1.4, h, (E.water, E.sea, E.waterShine))
        box(-44, 0, 5, 1.4, 34, h, linen)
        for x in ([-44, -15, 15, 44] as [G]) {
            box(x, -34, 5, 2.2, 2.2, h, gold)
        }
        if (n > 1) {
            box(-2, 8, 5.5, 30, 17, 4, rock)
            arkAt(-2, 8, 9.5, 0.95)
            for x in ([-36, 33] as [G]) {
                box(x, 14, 5.5, 2, 2, 20, gold)
                ten.flame(x, 14, 25, 0.7)
            }
        } else {
            box(-8, 6, 5.5, 12, 8, 8, wood)
            box(-8, 6, 13.5, 10, 7, 3, linen)
        }
        for x in ([-44, 44] as [G]) {
            box(x, 22, 5, 2.4, 2.4, h, gold)
        }
        let Z: G = (5 + h)
        let p: G = 22
        box(0, -6, Z, 50, 31, 4, linen)
        box(0, -6, (Z + 4), 50, 31, 1, (E.cloth, E.clothShade, E.cloth), p)
        for iIndex in 0..<Int(4) {
            let i = G(iIndex)
            for qIndex in 0..<Int(14) {
                let q = G(qIndex)
                let t: G = ((q + 0.5) / 14)
                box((-37.5 + (i * 25)), (-6 + (31 * (1 - t))), (((Z + 4) + (p * t)) - 1), 6, 1.7, 2.2, ((i).truncatingRemainder(dividingBy: 2) != 0 ? purple : blue))
            }
        }
        for iIndex in 0..<Int(8) {
            let i = G(iIndex)
            box((-43.7 + (i * 12.5)), 25.5, (Z - 7), 5.6, 0.8, 11, ((i).truncatingRemainder(dividingBy: 2) != 0 ? purple : linen))
        }
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            box(50.5, (-31 + (i * 12.5)), (Z - 7), 0.8, 6, 11, ((i).truncatingRemainder(dividingBy: 2) != 0 ? purple : linen))
        }
        for x in ([-50, 50] as [G]) {
            box(x, -6, ((Z + p) + 2), 2, 2, 10, gold)
        }
    }

    func singers(_ n: G) {
        box(0, 0, 0, 56, 46, 3, sandy)
        box(-4, -8, 3, 48, 34, 8, wood)
        box(-4, -20, 11, 48, 22, 9, woodL)
        box(-4, -20, 20, 46, 20, 1, ripe)
        box(-4, 16, 11, 46, 9, 1, ripe)
        thirteen.lyre(-26, -22, 21, 0.62, true)
        thirteen.lyre(18, -22, 21, 0.62, true)
        if (n < 2) {
            return
        }
        fourteen.hornAt(-14, -10, 21, 1.1)
        for x in ([-34, -2] as [G]) {
            box(x, 14, 12, 1.6, 1.6, 20, wood)
            seven.disc(x, 17, 20, 11, 1.6, bronze)
            seven.disc(x, 18.8, 27, 4, 1, shine)
        }
        seven.rd(26, 14, 12, 12, 13, clay)
        seven.rd(26, 14, 25, 12.6, 2.4, linen)
        for (x, _) in ([(20, 0), (30, 0)] as [(G, G)]) {
            box(x, 24.4, 15, 1, 0.4, 8, gold)
        }
        for (x, y) in ([(-51, 36), (50, -36)] as [(G, G)]) {
            box(x, y, 3, 1.6, 1.6, 66, wood)
            box((x + 7), y, 48, 7, 1, 20, ((x < 0) ? purple : red))
            box((x + 7), (y + 1), 54, 2.4, 0.4, 7, gold)
        }
    }

    func templeStores(_ n: G) {
        box(0, 0, 0, 63, 55, 3, sandy)
        func lg(_ x: G, _ y: G, _ z: G) {
            box(x, y, z, 24, 5, 9, (E.roofDark, E.woodDark, E.walls(.clay).right))
            box((x + 24.4), y, (z + 1.6), 0.5, 3.4, 6, seven.flat(E.goldDome))
        }
        for y in ([-44, -33, -22] as [G]) {
            lg(-32, y, 3)
        }
        for y in ([-38, -27] as [G]) {
            lg(-32, y, 12)
        }
        lg(-32, -33, 21)
        if (n > 1) {
            for (x, y, z) in ([(14, -38, 3), (36, -38, 3), (36, -16, 3), (14, -16, 3), (14, -38, 15), (36, -38, 15), (24, -36, 27)] as [(G, G, G)]) {
                box(x, y, z, 10, 9, 11, (((x + z)).truncatingRemainder(dividingBy: 4) != 0 ? rock : wall))
            }
            for (x, y) in ([(-46, 2), (-26, 2)] as [(G, G)]) {
                box(x, y, 3, 9, 9, 10, bronze)
                box(x, y, 13, 9.6, 9.6, 2, clay)
            }
            box(-36, 2, 15, 8, 8, 9, bronze)
        }
        if (n > 2) {
            func g(_ x: G, _ y: G, _ z: G, _ c: Faces) {
                box(x, y, z, 6, 3.4, 4, c)
            }
            for (c, X, Y) in ([(gold, -42, 32), (silver, -14, 32)] as [(Faces, G, G)]) {
                for j in ([0, 1, 2] as [G]) {
                    for i in ([0, 1] as [G]) {
                        g(((X + (i * 13)) - 6), ((Y - 8) + (j * 8)), 3, c)
                    }
                }
                for j in ([0, 1] as [G]) {
                    g(X, ((Y - 4) + (j * 8)), 7, c)
                }
                g(X, Y, 11, c)
            }
            box(16, 24, 3, 11, 9, 9, wood)
            box(16, 24, 12, 9, 7, 0, seven.flat(E.domeShade))
            for (x, y, c) in eight.byDepth(([(10, 20, purple), (18, 20, blue), (14, 28, red), (21, 27, shine)] as [(G, G, Faces)]), coordinates: { ($0.0, $0.1) }) {
                box(x, y, 12, 3, 3, 4, c)
            }
            box(42, 22, 3, 10, 14, 5, purple)
            box(42, 22, 8, 9, 13, 5, linen)
            box(42, 22, 13, 8, 12, 4, red)
        }
    }

    func lineBanners(_ n: G) {
        box(0, 0, 0, 56, 40, 2, ((n > 1) ? lawn : sandy))
        box(0, 0, 2, 52, 8, 0.4, seven.flat(E.goldShine))
        let C = ([purple, gold, red, leaf, clay, blue] as [Faces])
        func f(_ x: G, _ y: G, _ i: G) {
            seven.rd(x, y, 2, 5, 3, rock)
            fourteen.standard(x, y, 5, (56 + (((i * 7)).truncatingRemainder(dividingBy: 3) * 6)), C[Int((i).truncatingRemainder(dividingBy: 6))], true)
        }
        for iIndex in 0..<Int(6) {
            let i = G(iIndex)
            f((-50 + (i * 17)), -28, i)
        }
        if (n > 1) {
            for iIndex in 0..<Int(6) {
                let i = G(iIndex)
                f((-50 + (i * 17)), 28, (i + 3))
            }
        }
    }

    func drawFirstChronicles(_ sprite: CodeSprite) {
        switch sprite {
            case .recordHouse1: recordHouse(1)
            case .recordHouse2: recordHouse(2)
            case .recordHouse3: recordHouse(3)
            case .recordHouse4: recordHouse(4)
            case .recordHouse5: recordHouse(5)
            case .recordHouse6: recordHouse(6)
            case .recordHouse7: recordHouse(7)
            case .recordHouse8: recordHouse(8)
            case .recordHouse9: recordHouse(9)
            case .recordHouse10: recordHouse(10)
            case .lineBanners1: lineBanners(1)
            case .lineBanners2: lineBanners(2)
            case .arkTent1: arkTent(1)
            case .arkTent2: arkTent(2)
            case .singersStand1: singers(1)
            case .singersStand2: singers(2)
            case .templeStores1: templeStores(1)
            case .templeStores2: templeStores(2)
            case .templeStores3: templeStores(3)
            default: break
        }
    }
}
