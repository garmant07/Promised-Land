import SwiftUI

extension BatchFourteenArt {
    func jericho(_ n: G) {
        let G9 = (n > 5)
        seven.rd(0, 0, 0, 84, 6, (G9 ? lawn : sandy))
        seven.rd(0, 0, 6, 76, 6, rock)
        seven.rd(0, 0, 12.1, 72, 0, seven.flat(((n > 6) ? E.bush : E.wallTop)))
        let z: G = 12
        let H: G = n < 5 ? [0, 10, 28, 50, 58][Int(n)] : 0
        let K: G = 48
        let up = (n < 5)
        func cren(_ x: G, _ y: G) {
            box(x, y, (z + H), 4.4, 4.4, 7, wall)
        }
        func seg(_ x: G, _ y: G, _ a: G, _ b: G) {
            if H > 20 {
                seven.bricks(x, y, z, a, b, H, Int(round((H / 9))), Int((((min(a, b) < 8) && (b > a)) ? 2 : 5)))
            } else {
                box(x, y, z, a, b, H, rock)
            }
        }
        func house(_ x: G, _ y: G, _ a: G, _ b: G, _ h: G, _ k: G) {
            box(x, y, z, a, b, h, wall)
            seven.win((x - (a * 0.4)), (y + b), (z + (h * 0.45)), 3, 8, hole)
            seven.winR((x + a), y, (z + (h * 0.45)), 3, 8, hole)
            box(x, y, (z + h), (a + 2), (b + 2), 4, (k != 0 ? clay : rock))
            box(x, y, ((z + h) + 4), (a - 1), (b - 1), 1, rock)
        }
        func rubble(_ L: [[G]]) {
            for entry in eight.byDepth(L, coordinates: { ($0[0], $0[1]) }) {
                let x = entry[0]
                let y = entry[1]
                let a = entry[2]
                let b = entry[3]
                let h = entry[4]
                let q: G = entry.count > 5 ? entry[5] : 0
                box(x, y, z + q, a, b, h, (x * 3 + y).truncatingRemainder(dividingBy: 4) != 0 ? wall : rock)
            }
        }
        func palmy(_ x: G, _ y: G, _ s: G) {
            eleven.palmAt(x, y, z, s)
        }
        if up {
            seg(0, -K, (K + 4), 6)
            seg(-K, 0, 6, (K + 4))
            if n > 3 {
                for o in ([-44, -28, -12, 4, 20, 36] as [G]) {
                    cren(o, -K)
                }
                for o in ([-28, -12, 4, 20, 36] as [G]) {
                    cren(-K, o)
                }
            }
        } else {
            if n < 7 {
                rubble([
                    [-46, -44, 10, 8, 26], [-30, -48, 9, 6, 16], [-12, -46, 12, 7, 9], [10, -50, 8, 6, 13],
                    [28, -46, 10, 8, 7], [-48, -24, 7, 10, 15], [-46, -2, 8, 9, 8], [-50, 18, 6, 9, 12],
                    [-44, 36, 8, 8, 6],
                ])
            } else {
                rubble([
                    [-46, -46, 10, 8, 24], [-30, -48, 9, 6, 14], [-48, -26, 7, 10, 13], [2, -50, 12, 5, 7],
                    [-50, 10, 5, 12, 7],
                ])
                palmy(-24, -28, ((n > 8) ? 1.15 : ((n > 7) ? 0.95 : 0.7)))
                if n > 7 {
                    palmy(8, -34, ((n > 8) ? 0.95 : 0.7))
                }
            }
        }
        if n == 3 {
            house(-16, -14, 15, 12, 30, 0)
        }
        if n == 4 {
            for (x, y, a, b, h, k) in eight.byDepth(
                ([(-24, -24, 14, 12, 58, 1), (6, -26, 13, 11, 46, 0), (-26, 4, 12, 12, 44, 0), (2, 2, 14, 12, 36, 1)]
                    as [(G, G, G, G, G, G)]), coordinates: { ($0.0, $0.1) })
            {
                house(x, y, a, b, h, k)
            }
        }
        if n == 5 {
            rubble([
                [-20, -18, 10, 8, 14], [2, -24, 8, 10, 9], [-24, 8, 9, 8, 8], [-2, 2, 12, 9, 11], [8, -6, 7, 6, 18],
                [-10, 24, 9, 6, 6], [20, -10, 8, 7, 8],
            ])
        }
        if n > 6 {
            if n > 7 {
                seven.rd(-12, 2, z, 17, 4, rock)
                seven.rd(-12, 2, (z + 4.2), 13, 0, seven.flat(E.water))
                box(-12, 2, (z + 4), 2.4, 2.4, 10, rock)
                seven.rd(-12, 2, (z + 14), 5.4, 2.4, blue)
            }
            for (x, y, c) in eight.byDepth(
                Array(
                    ([(-34, 20, red), (-32, -8, gold), (8, -12, ripe), (-14, 30, gold), (14, 6, red), (2, 24, ripe)]
                        as [(G, G, Faces)]).prefix(Int(((n > 7) ? 6 : 3)))), coordinates: { ($0.0, $0.1) })
            {
                box(x, y, z, 2.6, 2.6, 7, leaf)
                box(x, y, (z + 7), 6, 6, 5, c)
                box(x, y, (z + 12), 2.6, 2.6, 2, ((c == gold) ? linen : gold))
            }
        }
        func rahab() {
            let h: G = ((n > 2) ? 50 : 28)
            seven.bricks(K, -22, z, 9, 17, h, Int(5), Int(3))
            if n < 3 {
                box(K, -22, (z + h), 12, 19, 18, wall)
                seven.winR((K + 12), -22, ((z + h) + 5), 4, 8, hole)
                box(K, -22, ((z + h) + 18), 14, 21, 4, clay)
                box((K + 12.6), -22, ((z + h) - 16), 0.6, 1.6, 20, clay)
                return
            }
            box(K, -22, (z + h), 12, 19, 32, wall)
            box(K, -22, ((z + h) + 32), 14.4, 21.4, 5, clay)
            box(K, -22, ((z + h) + 37), 11, 18, 1.4, rock)
            seven.win((K - 4), -2.8, ((z + h) + 11), 3.4, 11, ((n > 8) ? shine : hole))
            let w = ((n > 8) ? lit : hole)
            seven.winR((K + 12), -30, ((z + h) + 10), 4, 12, w)
            seven.winR((K + 12), -13, ((z + h) + 10), 4, 12, w)
            box((K + 13), -13, ((z + h) + 8), 1, 5.4, 2.4, wood)
            box((K + 13.6), -13, ((z + h) - 36), 0.8, 1.8, 45, (E.roofDark, E.roofDark, E.roofLight))
            box((K + 13.8), -13, ((z + h) - 39), 1, 2.8, 4, clay)
            if n > 7 {
                for y in ([-34, -24] as [G]) {
                    ten.plant((K - 3), y, ((z + h) + 38), ((y < -30) ? red : ripe))
                }
                box(K, -12, ((z + h) + 38), 1.4, 1.4, 18, wood)
                box(K, -33, ((z + h) + 38), 1.4, 1.4, 18, wood)
                box(K, -22, ((z + h) + 56), 13, 16, 2.6, linen)
            }
        }
        if n > 1 {
            if up {
                seg(K, -45, 6, 7)
            }
            rahab()
        } else {
            seg(K, -22, 6, 24)
        }
        if up {
            seg(K, 24, 6, 28)
            if n > 3 {
                for o in ([4, 20, 36] as [G]) {
                    cren(K, o)
                }
            }
        } else {
            rubble(
                n > 6
                    ? [[50, 18, 8, 9, 14], [56, 36, 8, 7, 6]]
                    : [
                        [48, 8, 8, 8, 20], [50, 26, 9, 8, 12], [60, 18, 8, 9, 6], [46, 42, 9, 8, 8], [62, 36, 7, 7, 5],
                    ])
        }
        func gate() {
            let h = ([0, 14, 34, 62, 72, 72, 72, 72, 72, 72] as [G])[Int(n)]
            func T(_ x: G) {
                seven.bricks(x, K, z, 12, 11, h, Int(max(2, round((h / 11)))), Int(2))
                if n > 2 {
                    box(x, K, (z + h), 14, 13, 5, rock)
                    if n > 3 {
                        for i in ([-9, 9] as [G]) {
                            for j in ([-8, 8] as [G]) {
                                box((x + i), (K + j), ((z + h) + 5), 4, 4, 7, wall)
                            }
                        }
                    }
                }
            }
            T(-28)
            if n > 2 {
                box(-4, (K - 3), z, 13, 2, 44, hole)
                if n < 6 {
                    for o in ([-6.4, 6.4] as [G]) {
                        box((-4 + o), (K + 1), z, 6, 1.4, 42, dark)
                        for q in ([10, 28] as [G]) {
                            box((-4 + o), (K + 2.6), (z + q), 6, 0.4, 2.4, bronze)
                        }
                    }
                } else {
                    box(-4, (K - 0.8), z, 12, 0.6, 40, seven.flat(E.goldShine))
                    for o in ([-12, 12] as [G]) {
                        box((-4 + o), (K + 8), z, 1.4, 7, 40, woodL)
                    }
                }
                box(-4, K, (z + 44), 13, 9, 18, wall)
                box(-4, (K + 9.2), (z + 50), 8, 0.4, 6, rock)
            }
            T(20)
            if n > 8 {
                seven.garland(-4, (K + 10), (z + 46), 13, 7)
                for x in ([-28, 20] as [G]) {
                    box(x, (K + 11.4), (z + 30), 6, 0.7, 28, ((x < 0) ? ripe : gold))
                    box(x, (K + 12.2), (z + 37), 3.4, 0.4, 4, ((x < 0) ? gold : clay))
                }
            }
        }
        if up {
            seg(-46, K, 7, 6)
            gate()
            seg(42, K, 10, 6)
            if n > 3 {
                cren(-48, K)
                cren(42, K)
            }
        } else {
            rubble([[-50, 46, 8, 8, n > 6 ? 10 : 18]])
            gate()
            rubble([[42, 50, 9, 7, n > 6 ? 9 : 18], [40, 60, 7, 5, 5]])
        }
        if n == 5 {
            rubble([[-42, 62, 8, 6, 7, -6], [-14, 68, 9, 6, 6, -6], [14, 66, 8, 6, 8, -6], [66, -4, 7, 8, 6, -6]])
        }
        if n > 5 {
            for (x, y) in ([(-58, 50), (56, 52)] as [(G, G)]) {
                box(x, y, 6, 7, 6, 8, leaf)
            }
            if n > 7 {
                for (x, y, c) in eight.byDepth(
                    ([(-40, 66, red), (34, 70, gold), (72, 18, ripe), (70, -22, gold)] as [(G, G, Faces)]),
                    coordinates: { ($0.0, $0.1) })
                {
                    box(x, y, 6, 2.6, 2.6, 7, leaf)
                    box(x, y, 13, 6, 6, 5, c)
                }
            }
        }
    }
    func tribeFields(_ k: G) {
        box(0, 0, 0, 63, 63, 2, (k != 0 ? lawn : sandy))
        for jIndex in 0..<Int(4) {
            let j = G(jIndex)
            for iIndex in 0..<Int(3) {
                let i = G(iIndex)
                let x: G = (-41 + (i * 41))
                let y: G = (-46.5 + (j * 31))
                let q: G = ((i + (j * 2))).truncatingRemainder(dividingBy: 4)
                box(x, y, 2, 18, 13, 1.4, soil)
                if k < 1 {
                    for rIndex in 0..<Int(3) {
                        let r = G(rIndex)
                        box(x, ((y - 8) + (r * 8)), 3.4, 16, 1, 0.5, seven.flat(E.wood))
                    }
                    continue
                }
                let c =
                    ((k < 2)
                        ? ([leaf, young, leaf, young] as [Faces])[Int(q)]
                        : ([gold, leaf, (E.goldShine, E.goldDome, E.foam), young] as [Faces])[Int(q)])
                for rIndex in 0..<Int(3) {
                    let r = G(rIndex)
                    box(x, ((y - 8) + (r * 8)), 3.4, 16.6, 2.4, ((k < 2) ? 5 : 8), c)
                    if (k > 1) && (q).truncatingRemainder(dividingBy: 2) != 0 {
                        for o in ([-11, -3, 5, 13] as [G]) {
                            box((x + o), ((y - 8) + (r * 8)), 11.4, 2, 2, 3, ((q > 2) ? ripe : clay))
                        }
                    }
                }
            }
        }
        for jIndex in 0..<Int(5) {
            let j = G(jIndex)
            for iIndex in 0..<Int(4) {
                let i = G(iIndex)
                if ((i + j)).truncatingRemainder(dividingBy: 2) != 0 || (k < 1) {
                    box((-60.5 + (i * 40.4)), (-60.5 + (j * 30.3)), 2, 2.4, 2.4, 8, rock)
                }
            }
        }
    }
    func twelveStones(_ n: G) {
        seven.rd(0, 0, 0, 52, 3, ((n > 1) ? lawn : sandy))
        var L: [(G, G, G)] = []
        for iIndex in 0..<Int(12) {
            let i = G(iIndex)
            let t: G = (((i / 12) * 6.283) + 0.2)
            L.append(((cos(t) * 37), (sin(t) * 37), i))
        }
        for (x, y, i) in eight.byDepth(L, coordinates: { ($0.0, $0.1) }) {
            let h: G = (20 + (((i * 5)).truncatingRemainder(dividingBy: 4) * 6))
            let c = ([rock, wall, granite] as [Faces])[Int((i).truncatingRemainder(dividingBy: 3))]
            box(
                x, y, 3, (8.4 - (i).truncatingRemainder(dividingBy: 2)),
                (7 + ((i).truncatingRemainder(dividingBy: 3) * 0.8)), h, c)
            box((x - 1), (y - 1), (3 + h), 5.6, 5, 5, c)
        }
    }
    func hornAt(_ x: G, _ y: G, _ z: G, _ s: G) {
        for (o, h, r) in ([(0, 0, 3), (5, 1, 3.6), (11, 3, 4.4), (17, 7, 5.4), (22, 13, 6.8)] as [(G, G, G)]) {
            box(
                (x + (o * s)), y, (z + (h * s)), (3.6 * s), ((r * 0.6) * s), ((r * 1.5) * s),
                ((o > 20) ? gold : (E.stone, E.stoneShade, E.goldShine)))
        }
    }
    func drawJoshua(_ sprite: CodeSprite) {
        switch sprite {
        case .jericho1:
            jericho(1)
        case .jericho2:
            jericho(2)
        case .jericho3:
            jericho(3)
        case .jericho4:
            jericho(4)
        case .jericho5:
            jericho(5)
        case .jericho6:
            jericho(6)
        case .jericho7:
            jericho(7)
        case .jericho8:
            jericho(8)
        case .jericho9:
            jericho(9)
        case .jordanPath:
            jordan(1)
            for (x, y) in ([(-28, 29), (-18, 21), (-8, 12)] as [(G, G)]) {
                seven.rd(x, y, 1.6, 13.6, 0.6, seven.flat(E.goldShine))
            }
            for (x, y) in ([(-29, 23), (-20, 28), (-13, 12), (-7, 18)] as [(G, G)]) {
                box(x, y, 2.4, 2.8, 2, 1.4, rock)
            }
            for (x, y) in ([(-38, 36), (2, 4)] as [(G, G)]) {
                box(x, y, 1.6, ((x < 0) ? 2 : 3), 9, 7, blue)
            }
        case .twelveStones:
            twelveStones(1)
        case .twelveStonesGreen:
            twelveStones(2)
        case .hornRow:
            seven.rd(0, 0, 0, 52, 3, sandy)
            box(0, 0, 3, 40, 20, 9, rock)
            box(0, 0, 12, 42, 22, 3, ripe)
            hornAt(-26, -8, 15, 1.9)
            hornAt(-14, 14, 15, 1.9)
        case .tribeFields1:
            tribeFields(0)
        case .tribeFields2:
            tribeFields(1)
        case .tribeFields3:
            tribeFields(2)
        case .covenantOak:
            seven.rd(0, 0, 0, 68, 3, lawn)
            box(-12, -12, 3, 12, 12, 10, wood)
            box(-12, -12, 13, 9, 9, 58, wood)
            box(-28, -10, 52, 12, 5, 7, wood)
            box(-10, -28, 54, 5, 12, 7, wood)
            seven.rd(-12, -12, 68, 54, 15, leaf)
            seven.rd(-14, -14, 83, 46, 15, leaf)
            seven.rd(-16, -16, 98, 32, 13, leaf)
            seven.rd(-17, -17, 111, 17, 9, leaf)
            seven.rd(30, 30, 3, 16, 5, rock)
            box(30, 30, 8, 11, 8, 40, wall)
            box(30, 30, 48, 8, 6, 5, wall)
            for iIndex in 0..<Int(3) {
                let i = G(iIndex)
                box(
                    30, 38.4, (20 + (i * 9)), (7 - ((i).truncatingRemainder(dividingBy: 2) * 2)), 0.5, 2.6,
                    seven.flat(E.window))
            }
        default: break
        }
    }
}
