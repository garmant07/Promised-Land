import SwiftUI

extension BatchFourteenArt {
    func tower(_ x: G, _ y: G, _ z: G, _ s: G, _ f: Bool, _ on: Bool) {
        let H: G = (62 * s)
        seven.bricks(x, y, z, (17 * s), (17 * s), H, Int(6), Int(2))
        seven.win(x, ((y + (17 * s)) + 0.6), z, (5 * s), (16 * s), (on ? dark : hole))
        seven.winR(((x + (17 * s)) + 0.6), y, (z + (34 * s)), (3 * s), (10 * s), (on ? lit : hole))
        seven.win((x + 2), ((y + (17 * s)) + 0.6), (z + (38 * s)), (3 * s), (10 * s), (on ? shine : hole))
        box(x, y, (z + H), (21 * s), (21 * s), (5 * s), wood)
        if !f {
            return
        }
        for i in ([-17, 17] as [G]) {
            for j in ([-17, 17] as [G]) {
                if (i + j) < 30 {
                    box((x + (i * s)), (y + (j * s)), ((z + H) + (5 * s)), (2 * s), (2 * s), (26 * s), woodL)
                }
            }
        }
        if on {
            ten.flame(x, y, ((z + H) + (5 * s)), (1.1 * s))
        }
        box((x + (17 * s)), (y + (17 * s)), ((z + H) + (5 * s)), (2 * s), (2 * s), (26 * s), woodL)
        for j in ([19] as [G]) {
            box(x, (y + (j * s)), ((z + H) + (13 * s)), (19 * s), (1 * s), (3 * s), wood)
            box((x + (j * s)), y, ((z + H) + (13 * s)), (1 * s), (19 * s), (3 * s), wood)
        }
        six.thatch(x, y, ((z + H) + (31 * s)), (22 * s), (22 * s), (16 * s))
    }
    func bigPalm(_ x: G, _ y: G, _ z: G, _ s: G) {
        for iIndex in 0..<Int(9) {
            let i = G(iIndex)
            let r: G = ((8.4 - (i * 0.42)) * s)
            box(
                (x + ((i * 0.5) * s)), (y - ((i * 0.5) * s)), (z + ((i * 11) * s)), r, r, (8 * s),
                ((i).truncatingRemainder(dividingBy: 2) != 0 ? wood : woodL))
            box(
                (x + ((i * 0.5) * s)), (y - ((i * 0.5) * s)), (z + (((i * 11) + 8) * s)), (r + (1.4 * s)),
                (r + (1.4 * s)), (3 * s), dark)
        }
        let X: G = (x + (4 * s))
        let Y: G = (y - (4 * s))
        let Z: G = (z + (99 * s))
        let F =
            ([(-1, 0), (0, -1), (-0.72, -0.72), (0.75, -0.75), (-0.75, 0.75), (1, 0), (0, 1), (0.72, 0.72)] as [(G, G)])
        box(X, Y, (Z - (4 * s)), (8 * s), (8 * s), (10 * s), leaf)
        for (i, j) in F {
            for kIndex in 0..<Int(5) {
                let k = G(kIndex)
                let w: G = (((k > 3) ? 5 : 8) * s)
                let d: G = (6 + (k * 9.6))
                box(
                    (X + ((i * d) * s)), (Y + ((j * d) * s)), (Z + (([4, 9, 8, 2, -8] as [G])[Int(k)] * s)),
                    max(w, ((abs(i) * 6.4) * s)), max(w, ((abs(j) * 6.4) * s)), (((k > 3) ? 10 : 6) * s),
                    (((k + (i > 0 ? 1 : 0))).truncatingRemainder(dividingBy: 2) != 0 ? leaf : lawn))
            }
        }
        box(X, Y, (Z + (10 * s)), (8 * s), (8 * s), (5 * s), young)
        for (i, j) in ([(12, 4), (4, 12), (13, 13)] as [(G, G)]) {
            box(
                (X + (i * s)), (Y + (j * s)), (Z - (13 * s)), (4.4 * s), (4.4 * s), (12 * s),
                ((i == j) ? clay : (E.roofDark, E.woodDark, E.roofLight)))
        }
    }
    func judgesHill(_ n: G) {
        func T(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G) {
            seven.bricks(x, y, z, a, a, h, Int(2), Int(round((a / 8))))
            box(x, y, (z + h), a, a, 3, lawn)
        }
        if n < 2 {
            seven.rd(0, 0, 0, 84, 5, lawn)
            twelve.vox(
                -8, -8, 5, 7, 9, 7,
                { i, j in
                    max(0, (round(((40 - (hypot((i - 2.6), (j - 2.6)) * 9)) / 7)) * 7))
                },
                { k, i, j, t in
                    (t ? lawn : ((((k + i) + j)).truncatingRemainder(dividingBy: 3) != 0 ? rock : wall))
                })
            return
        }
        box(0, 0, 0, 63, 63, 3, lawn)
        T(-4, -4, 3, 56, 12)
        T(-14, -14, 18, 40, 14)
        if n > 2 {
            T(-24, -24, 35, 27, 12)
            if n < 4 {
                box(-26, -26, 50, 3, 3, 20, wood)
                for (i, j) in ([(-1, 0), (0, -1), (1, 0), (0, 1)] as [(G, G)]) {
                    box((-26 + (i * 8)), (-26 + (j * 8)), 66, 7, 7, 5, leaf)
                }
            }
        }
        if n > 2 {
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                box(-24, (5 + (i * 3.4)), 35, 8, 2, (12 - (i * 3)), rock)
            }
            for iIndex in 0..<Int(5) {
                let i = G(iIndex)
                box(-16, (28 + (i * 3.4)), 18, 8, 2, (15 - (i * 3)), rock)
            }
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                box(-8, (54 + (i * 2.4)), 3, 9, 1.4, (12 - (i * 3)), rock)
            }
        }
        var A: [Piece] = []
        if n > 3 {
            A.append(
                (
                    -26, -26,
                    {
                        bigPalm(-27, -27, 50, ((n > 4) ? 1.12 : 0.8))
                    }
                ))
        }
        if n > 3 {
            A.append(
                (
                    -12, -10,
                    {
                        box(-9, -14, 50, 9, 8, 7, rock)
                        box(-9, -20, 57, 9, 2, 12, rock)
                        box(-9, -13, 57, 8, 6, 2, ripe)
                    }
                ))
        }
        if n > 5 {
            A.append(
                (
                    26, -32,
                    {
                        tower(27, -32, 21, 0.62, (n > 6), (n > 7))
                    }
                ))
        }
        if n > 6 {
            A.append(
                (
                    -34, 30,
                    {
                        tower(-40, 28, 18, 0.52, true, (n > 7))
                    }
                ))
        }
        if n > 4 {
            for (x, y, z, c) in Array(
                ([
                    (14, 14, 35, red), (18, -2, 35, gold), (2, 18, 35, ripe), (44, 20, 18, gold), (44, -4, 18, ripe),
                    (24, 44, 18, red), (8, 46, 18, gold),
                ] as [(G, G, G, Faces)]).prefix(Int(((n > 6) ? 7 : 4))))
            {
                A.append(
                    (
                        (x + 20), (y + 20),
                        {
                            box(x, y, z, 2.6, 2.6, 6, leaf)
                            box(x, y, (z + 6), 6, 6, 5, c)
                            box(x, y, (z + 11), 2.6, 2.6, 2, ((c == gold) ? linen : gold))
                        }
                    ))
            }
        }
        if n > 7 {
            for (x, y, z) in ([(-12, 42, 18), (2, 42, 18), (42, 42, 18)] as [(G, G, G)]) {
                A.append(
                    (
                        (x + 30), (y + 30),
                        {
                            box(x, y, z, 3, 3, 10, rock)
                            ten.flame(x, y, (z + 10), 0.6)
                        }
                    ))
            }
        }
        pile(A)
    }
    func winepress(_ on: Bool) {
        seven.rd(0, 0, 0, 74, 3, lawn)
        box(-6, -6, 3, 50, 44, 14, rock)
        box(-6, -6, 17, 50, 44, 3, wall)
        box(-14, -14, 20.1, 32, 26, 0, seven.flat((on ? E.goldDome : E.domeShade)))
        box(-14, -39, 20, 34, 2, 6, rock)
        box(-47, -14, 20, 2, 27, 6, rock)
        box(-14, 13, 20, 34, 2, 6, rock)
        box(19, -14, 20, 2, 27, 6, rock)
        if on {
            for (x, y) in ([(-30, -24), (-6, -22), (-24, 0)] as [(G, G)]) {
                twelve.sheafAt(x, y, 20, 0.72)
            }
            box(6, -4, 20, 8, 5, 6, gold)
            box(8, 4, 20, 1.4, 1.4, 34, wood)
            box(8, 4, 52, 8, 1.4, 3, wood)
        } else {
            for (x, y) in ([(-30, -24), (-12, -20), (2, -28), (-26, -2), (-4, 0), (8, -10)] as [(G, G)]) {
                box(x, y, 20, 5, 5, 6, ripe)
            }
        }
        box(44, 14, 3, 16, 18, 8, rock)
        box(44, 14, 11.2, 12, 14, 0, seven.flat(E.domeShade))
        box(26, 8, 14, 10, 3, 4, wood)
        seven.pot(30, 46, 3, 0.7, tile)
        if !on {
            seven.pot(10, 54, 3, 0.55, clay)
        }
    }
    func fleeceFloor(_ k: G) {
        seven.rd(0, 0, 0, 82, 3, lawn)
        seven.rd(0, 0, 3, 74, 4, rock)
        seven.rd(0, 0, 7, 64, 1.4, seven.flat(E.goldShine))
        for iIndex in 0..<Int(10) {
            let i = G(iIndex)
            let t: G = ((i / 10) * 6.28)
            if (cos(t) + sin(t)) < 0.3 {
                box(
                    (cos(t) * 66), (sin(t) * 66), 7, 8, 7, 6,
                    ((i).truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
            }
        }
        seven.rd(-28, -28, 8.4, 26, 9, gold)
        seven.rd(-28, -28, 17.4, 18, 8, gold)
        seven.rd(-28, -28, 25.4, 10, 7, gold)
        if k != 0 {
            let Z: G = 8.6
            for (x, y, a, b)
                in ([(-6, 2, 5, 5), (34, 2, 5, 5), (-6, 38, 5, 5), (34, 38, 5, 5), (36, 20, 8, 5)] as [(G, G, G, G)])
            {
                box(x, y, Z, (a + 3), (b + 3), 5, linen)
            }
            seven.rd(14, 20, Z, 28, 8, white)
            seven.rd(14, 20, (Z + 8), 20, 4, linen)
            seven.rd(10, 16, (Z + 12), 11, 3, white)
            for (x, y, z)
                in ([(-2, 14, 8), (8, 34, 8), (26, 30, 8), (30, 12, 8), (12, 6, 12), (20, 22, 12), (6, 20, 15)]
                as [(G, G, G)])
            {
                box(x, y, (Z + z), 2.4, 2.4, 2.4, blue)
            }
        }
        if k != 0 {
            box(54, -22, 8.4, 11, 11, 7, wood)
            box(54, -22, 15.6, 8, 8, 0, seven.flat(E.water))
        } else {
            box(48, -26, 8.4, 2, 2, 44, wood)
            box(48, -26, 50, 2, 11, 3, wood)
            for o in ([-9, 0, 9] as [G]) {
                box(48, (-26 + o), 53, 1.6, 1.6, 11, woodL)
            }
        }
    }
    func torchJars() {
        seven.rd(0, 0, 0, 62, 3, sandy)
        for (x, y, s) in eight.byDepth(
            ([(-30, -20, 1), (4, -34, 1.1), (-8, 8, 1.05), (-34, 24, 0.9)] as [(G, G, G)]),
            coordinates: { ($0.0, $0.1) })
        {
            seven.pot(x, y, 3, s, (((x + y)).truncatingRemainder(dividingBy: 4) != 0 ? tile : clay))
            ten.flame(x, y, (3 + (33 * s)), (1.15 * s))
        }
        hornAt(14, 30, 3, 1.5)
        box(38, -6, 3, 7, 2, 4, tile)
        box(30, 2, 3, 3, 5, 5, clay)
    }
    func honeyRock() {
        seven.rd(0, 0, 0, 58, 3, lawn)
        twelve.vox(
            -6, -6, 3, 5, 9, 9,
            { i, j in
                let d: G = hypot((i - 1.6), (j - 1.6))
                return ((d > 3) ? 0 : max(9, (58 - (d * 18))))
            },
            { k, i, j, _ in
                ((((k + (i * 2)) + j)).truncatingRemainder(dividingBy: 4) != 0 ? rock : wall)
            })
        for (x, z) in ([(-18, 14), (-6, 14), (6, 14), (-12, 23), (0, 23), (-6, 32)] as [(G, G)]) {
            box(
                x, 24, z, 5.4, 1.4, 8,
                (((x + z)).truncatingRemainder(dividingBy: 4) != 0 ? gold : (E.goldShade, E.woodLight, E.goldDome)))
        }
        for (x, z) in ([(-12, 6), (4, 4)] as [(G, G)]) {
            box(x, 25, z, 1.8, 1, 10, shine)
        }
        seven.rd(8, 36, 3, 14, 5, wood)
        seven.rd(8, 36, 8.2, 11, 1.4, gold)
        for (x, y, z) in ([(-30, 30, 40), (26, 18, 52), (34, -10, 34), (-4, 28, 58)] as [(G, G, G)]) {
            box(x, y, z, 2.6, 1.8, 2.6, gold)
            box((x + 1.4), y, z, 0.8, 1.9, 2.6, dark)
            box(x, y, (z + 2.6), 1.4, 2.8, 1, white)
        }
    }
    func twoPillars() {
        box(0, 0, 0, 60, 40, 4, rock)
        box(0, 0, 4, 56, 36, 3, wall)
        func P(_ x: G, _ y: G, _ h: G, _ t: G) {
            seven.rd(x, y, 7, 17, 5, rock)
            for iIndex in 0..<Int(floor((h / 12))) {
                let i = G(iIndex)
                seven.rd(x, y, (12 + (i * 12)), 12.4, 11.4, linen)
            }
            if t != 0 {
                seven.rd(x, y, (12 + h), 17, 6, rock)
            }
        }
        P(-28, -10, 96, 1)
        P(24, -10, 36, 0)
        box(22, -8, 48, 7, 6, 6, linen)
        box(30, -14, 48, 4, 5, 9, wall)
        for (x, y, a, b, h) in eight.byDepth(
            ([(4, 24, 16, 8, 13), (36, 22, 9, 8, 9), (-26, 26, 8, 6, 7), (50, 6, 7, 8, 7)] as [(G, G, G, G, G)]),
            coordinates: { ($0.0, $0.1) })
        {
            box(x, y, 7, a, b, h, ((x).truncatingRemainder(dividingBy: 4) != 0 ? linen : wall))
        }
        box(4, 24, 20, 16, 5, 2, seven.flat(E.foam))
    }
    func drawJudges(_ sprite: CodeSprite) {
        switch sprite {
        case .judgesHill1:
            judgesHill(1)
        case .judgesHill2:
            judgesHill(2)
        case .judgesHill3:
            judgesHill(3)
        case .judgesHill4:
            judgesHill(4)
        case .judgesHill5:
            judgesHill(5)
        case .judgesHill6:
            judgesHill(6)
        case .judgesHill7:
            judgesHill(7)
        case .judgesHill8:
            judgesHill(8)
        case .winepress1:
            winepress(false)
        case .winepress2:
            winepress(true)
        case .fleeceFloor1:
            fleeceFloor(0)
        case .fleeceFloor2:
            fleeceFloor(1)
        case .torchJars:
            torchJars()
        case .honeyRock:
            honeyRock()
        case .twoPillars:
            twoPillars()
        default: break
        }
    }
}
