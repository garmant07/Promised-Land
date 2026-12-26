import SwiftUI

extension BatchFourteenArt {
    var JR: [(G, G)] {
        ([
            (-54, 53), (-46, 44), (-38, 36), (-28, 29), (-18, 21), (-8, 12), (2, 3), (11, -7), (20, -17), (29, -26),
            (39, -34), (47, -43), (54, -52),
        ] as [(G, G)])
    }
    func jordan(_ k: G) {
        for (x, y) in JR {
            seven.rd(x, y, 0, (k != 0 ? 13.4 : 11), 1, (k != 0 ? lawn : seven.flat(E.goldShade)))
        }
        for (x, y) in JR {
            seven.rd(x, y, 1.2, (k != 0 ? 10.4 : 9), 0.3, seven.flat((k != 0 ? E.water : E.waterShine)))
        }
        for (i, (x, y)) in JR.enumerated() { if i % 2 != 0 { box(x - 2, y + 1, 1.7, 3.6, 0.8, 0.2, pearl) } }
        if k != 0 {
            for (x, y) in ([(-44, 58), (-24, 38), (4, 17), (23, -4), (43, -26)] as [(G, G)]) {
                box(x, y, 1, 0.8, 0.8, 6, leaf)
                box((x + 2.4), y, 1, 0.8, 0.8, 4.4, leaf)
                box((x - 2.2), y, 1, 0.8, 0.8, 5, leaf)
                box(x, y, 7, 1.1, 1.1, 2.6, wood)
            }
        }
    }
    var NP: [(G, G, G)] {
        ([
            (8, 8, 1), (7, 8, 1), (6, 8, 2), (5, 8, 3), (4, 8, 4), (3, 8, 5), (3, 7, 6), (4, 7, 6), (5, 7, 7),
            (6, 6, 7), (7, 5, 7), (7, 4, 8), (6, 4, 9), (5, 4, 10), (4, 4, 11), (3, 4, 12),
        ] as [(G, G, G)])
    }
    func nebo(_ n: G) {
        seven.rd(0, 0, 0, 84, 5, n > 3 ? lawn : sandy)
        let g = ([0, 0.12, 0.26, 0.4, 0.55, 0.7, 0.85, 1, 1, 1, 1] as [G])[Int(n)]
        let way = [0, 0, 0, 3, 5, 8, 11, 16, 16, 16, 16][Int(n)]
        var m: [Int: (G, Int)] = [:]
        for (q, (i, j, h)) in NP.enumerated() { m[Int(i) * 10 + Int(j)] = (h, q) }
        func top(_ i: G, _ j: G) -> Bool { i > 0 && i < 4 && j > 0 && j < 4 }
        twelve.vox(
            -6, -6, 5, 9, 8, 10,
            { i, j in
                if abs(i - j) > 6 { return 0 }
                let p = m[Int(i) * 10 + Int(j)]
                let d = hypot(i - 2, j - 2)
                let offset = ((i * 5 + j * 3).truncatingRemainder(dividingBy: 3) - 1) * 5
                let h = p.map { $0.0 * 10 } ?? (top(i, j) ? 130 : 128 - d * 15.5 + offset)
                return max(d > 8 ? 0 : 10, round(h * g / 10) * 10)
            },
            { k, i, j, t in
                let p = m[Int(i) * 10 + Int(j)]
                if t, let p, p.1 < way { return (E.stone, E.stoneShade, E.foam) }
                if t && top(i, j) && n > 7 { return (E.stone, E.stoneShade, E.wallTop) }
                if t && k < (n > 8 ? 9 : n > 5 ? 6 : n > 3 ? 3 : 0) {
                    return (i * 3 + j).truncatingRemainder(dividingBy: 4) != 0 ? lawn : young
                }
                return k.truncatingRemainder(dividingBy: 4) == 2
                    ? rock : (k * 2 + i + j).truncatingRemainder(dividingBy: 5) == 0 ? ash : sandy
            })
        let X: G = -38
        let Y: G = -38
        let Z: G = (5 + (round((13 * g)) * 10))
        if n > 7 {
            box(X, Y, Z, 25, 25, 3, rock)
            box(X, Y, (Z + 3), 23, 23, 0.4, seven.flat(E.foam))
            box(X, (Y - 22), (Z + 3), 25, 3, 9, wall)
            box((X - 22), Y, (Z + 3), 3, 25, 9, wall)
            if n > 8 {
                box((X - 8), (Y - 8), (Z + 3), 4.4, 4.4, 30, wood)
                seven.rd((X - 8), (Y - 8), (Z + 30), 24, 9, leaf)
                seven.rd((X - 10), (Y - 10), (Z + 39), 18, 8, leaf)
                seven.rd((X - 11), (Y - 11), (Z + 47), 10, 6, leaf)
            } else {
                box((X - 8), (Y - 8), (Z + 3), 2.4, 2.4, 16, young)
            }
            if n > 9 {
                box((X + 4), (Y + 11), (Z + 3), 11, 4.4, 6, rock)
                box((X + 4), (Y + 11), (Z + 9), 12, 5, 2, linen)
                box((X + 1), (Y + 11), (Z + 11), 6, 5.2, 2, ripe)
                box((X + 18), (Y + 6), (Z + 3), 1.2, 1.2, 32, wood)
                box((X + 20), (Y + 6), (Z + 34), 3, 1.2, 2, wood)
            }
            for o in ((n > 9) ? ([-18, -9, 9, 18] as [G]) : ([-18, 18] as [G])) {
                box((X + o), (Y + 22), (Z + 3), 3.4, 3, 9, wall)
            }
            for o in ((n > 9) ? ([-18, -9, 18] as [G]) : ([-18, 18] as [G])) {
                box((X + 22), (Y + o), (Z + 3), 3, 3.4, 9, wall)
            }
            if n > 9 {
                box((X - 14), (Y + 22), (Z + 12), 9, 3.4, 2.4, rock)
                box((X + 14), (Y + 22), (Z + 12), 9, 3.4, 2.4, rock)
                box((X + 22), (Y - 14), (Z + 12), 3.4, 9, 2.4, rock)
            }
        }
        if n > 5 {
            for (x, y, c) in eight.byDepth(
                Array(
                    ([(72, -14, gold), (30, 72, red), (-22, 76, ripe), (78, 22, ripe)] as [(G, G, Faces)]).prefix(
                        Int(((n > 8) ? 4 : 2)))), coordinates: { ($0.0, $0.1) })
            {
                box(x, y, 5, 2.6, 2.6, 7, leaf)
                box(x, y, 12, 5.4, 5.4, 5, c)
                box(x, y, 17, 2.4, 2.4, 2, linen)
            }
        }
    }
    func lawStones(_ n: G) {
        seven.rd(0, 0, 0, 58, 4, rock)
        let L = Array(([(-26, -14, 66), (6, -24, 82), (30, 4, 58)] as [(G, G, G)]).prefix(Int(((n > 1) ? 3 : 1))))
        for (x, y, h) in eight.byDepth(L, coordinates: { ($0.0, $0.1) }) {
            box(x, y, 4, 13, 7, h, linen)
            box(x, y, (4 + h), 10, 5.4, 5, linen)
            for iIndex in 0..<Int((floor((h / 10)) - 1)) {
                let i = G(iIndex)
                box(
                    x, (y + 7.2), (12 + (i * 10)), (9 - ((i).truncatingRemainder(dividingBy: 3) * 1.6)), 0.4, 2.6,
                    seven.flat(E.window))
            }
        }
        if n > 1 {
            box(-8, 32, 4, 20, 13, 14, rock)
            box(-8, 32, 18, 17, 10, 5, wall)
            ten.flame(-8, 32, 23, 1)
        }
    }
    func drawDeuteronomy(_ sprite: CodeSprite) {
        switch sprite {
        case .nebo1:
            nebo(1)
        case .nebo2:
            nebo(2)
        case .nebo3:
            nebo(3)
        case .nebo4:
            nebo(4)
        case .nebo5:
            nebo(5)
        case .nebo6:
            nebo(6)
        case .nebo7:
            nebo(7)
        case .nebo8:
            nebo(8)
        case .nebo9:
            nebo(9)
        case .nebo10:
            nebo(10)
        case .jordanLow:
            jordan(0)
        case .jordanFull:
            jordan(1)
        case .lawStones1:
            lawStones(1)
        case .lawStones2:
            lawStones(2)
        default: break
        }
    }
}
