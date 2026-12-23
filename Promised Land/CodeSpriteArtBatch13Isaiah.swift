import SwiftUI

extension BatchThirteenArt {
    func lordsHill(_ n: Int) {
        seven.rd(0, 0, 0, 84, 5, n > 5 ? lawn : sandy)
        let g: G = [0, 0.14, 0.25, 0.36, 0.47, 0.58, 0.69, 0.79, 0.89, 1, 1, 1, 1][n]
        let size = 9
        let gr = [0, 0, 0, 0, 0, 1, 3, 5, 7, 99, 99, 99, 99][n]
        twelve.vox(
            -6, -6, 5, size, 8, 10,
            { i, j in
                if abs(i - j) > 7 { return 0 }
                let d = max(hypot(i - 3.5, j - 3.5) - 0.8, 0) / (2.7 + 2.2 * g)
                if d > 1.02 { return 0 }
                let offset = (Int(i) * 5 + Int(j) * 3) % 3 - 1
                let h = (1 - d) * 122 + G(offset) * 5 * (d > 0.02 ? 1 : 0)
                return max(10, (h * g / 10).rounded() * 10)
            },
            { level, row, column, top in
                let k = Int(level)
                let i = Int(row)
                let j = Int(column)
                let way = i == j && i > 3
                let fall = (j == 3 || j == 2) && i > 4 && n > 6
                if way && top { return (E.stone, E.stoneShade, E.foam) }
                if fall { return j == 3 ? blue : (top && k < gr ? lawn : sandy) }
                if top && k < gr { return (i * 3 + j) % 4 != 0 ? lawn : (E.leaf, E.leafShade, E.leaf) }
                return k % 3 == 1 ? rock : (k + i + j) % 5 == 0 ? granite : sandy
            })
        let z = 5 + (122 * g / 10).rounded() * 10
        let x: G = -14
        let y: G = -14
        if n == 9 {
            for (u, v) in [(-24, -14), (-6, -24), (-14, -2)] as [(G, G)] {
                box(x + u * 0.3, y + v * 0.3, z, 7, 7, 6, linen)
            }
        }
        if n > 9 {
            let h: G = n > 10 ? 46 : 18
            box(x, y, z, 24, 24, 5, rock)
            box(x - 3, y - 3, z + 5, 18, 18, h, linen)
            if n > 10 {
                seven.win(x - 3, y + 15, z + 5, 6, 24, n > 11 ? shine : dark)
                for o in [-12, 12] as [G] {
                    seven.win(x - 3 + o, y + 15, z + 26, 2.4, 10, n > 11 ? shine : hole)
                }
                for o in [-9, 5] as [G] {
                    seven.winR(x + 15, y - 3 + o, z + 20, 2.8, 14, n > 11 ? lit : hole)
                }
                box(x - 3, y - 3, z + 5 + h, 20.5, 20.5, 5, gold)
                box(x - 3, y - 3, z + 10 + h, 18, 18, 4, linen)
                for o in [-13, 9] as [G] {
                    box(x - 3 + o, y + 17, z + 5, 2.4, 2.4, 34, gold)
                    box(x - 3 + o, y + 17, z + 39, 3.6, 3.6, 4, clay)
                }
            }
            if n > 11 {
                box(x - 3, y - 3, z + 14 + h, 11, 11, 10, linen)
                box(x - 3, y - 3, z + 24 + h, 12.6, 12.6, 4, gold)
                twelve.ten.flame(x - 3, y - 3, z + 28 + h, 1.1)
            }
        }
        if n > 7 {
            let flowers: [(G, G, G, Faces)] = [
                (-30, 64, 5, red), (8, 70, 5, gold), (44, 52, 5, ripe), (66, 34, 5, red), (72, -20, 5, gold),
            ]
            for (x, y, z, c) in eight.byDepth(
                Array(flowers.prefix((n - 7) * 2)), coordinates: { ($0.0, $0.1) })
            {
                box(x, y, z, 3, 3, 7, leaf)
                box(x, y, z + 7, 6, 6, 5, c)
                box(x, y, z + 12, 2.6, 2.6, 2, linen)
            }
        }
    }

    var hp: [(G, G)] {
        [
            (-62, -62), (-50, -51), (-38, -39), (-26, -26), (-14, -14), (-2, -1), (11, 11), (24, 23),
            (36, 36), (49, 48), (61, 61),
        ]
    }

    func highway(_ k: Int) {
        for (x, y) in hp { seven.rd(x, y, 0, k != 0 ? 19 : 15, 1, k > 1 ? lawn : seven.flat(E.goldShade)) }
        for (x, y) in hp {
            seven.rd(x, y, 1.2, k != 0 ? 14.4 : 11, 0.3, seven.flat(k != 0 ? E.stone : E.wallTop))
        }
        if k != 0 {
            for (i, (x, y)) in hp.enumerated() {
                box(x - 5, y + 5, 1.6, 4.6, 4.2, 0.8, i % 2 == 1 ? linen : rock)
                box(x + 5, y - 5, 1.6, 4.6, 4.2, 0.8, i % 2 == 1 ? rock : linen)
            }
        } else {
            for (i, (x, y)) in hp.enumerated() where i % 2 == 1 {
                box(x + G(i % 4 - 2) * 2, y, 1.6, 3.4, 2.4, 1.4, rock)
            }
        }
        if k > 1 {
            for (i, (x, y)) in hp.enumerated() {
                let c = [red, gold, ripe][i % 3]
                for o in [-1, 1] as [G] {
                    box(x + o * 13, y - o * 13, 1.6, 1.6, 1.6, 3, leaf)
                    box(x + o * 13, y - o * 13, 4.6, 3, 3, 2.6, c)
                }
            }
        }
    }

    func wolfAt(_ x: G, _ y: G, _ z: G) {
        let c = (E.stoneShade, E.woodLight, E.stone)
        box(x - 22, y + 4, z, 11, 3, 4, c)
        box(x, y, z, 20, 9, 15, c)
        box(x + 8, y + 13, z, 9, 3.4, 5, c)
        box(x + 22, y, z + 8, 8, 8, 13, c)
        box(x + 31, y, z + 9, 5, 4.4, 6, c)
        box(x + 36.2, y, z + 13, 0.6, 2, 2.2, dark)
        for j in [-5, 5] as [G] { box(x + 21, y + j, z + 21, 2.4, 2, 5, c) }
        box(x + 27, y + 8.2, z + 15, 1.3, 0.4, 2.2, dark)
    }

    func drawIsaiah(_ sprite: CodeSprite) {
        switch sprite {
        case .lordsHill1: lordsHill(1)
        case .lordsHill2: lordsHill(2)
        case .lordsHill3: lordsHill(3)
        case .lordsHill4: lordsHill(4)
        case .lordsHill5: lordsHill(5)
        case .lordsHill6: lordsHill(6)
        case .lordsHill7: lordsHill(7)
        case .lordsHill8: lordsHill(8)
        case .lordsHill9: lordsHill(9)
        case .lordsHill10: lordsHill(10)
        case .lordsHill11: lordsHill(11)
        case .lordsHill12: lordsHill(12)
        case .highway1: highway(0)
        case .highway2: highway(1)
        case .highway3: highway(2)
        case .plainStump:
            seven.rd(0, 0, 0, 36, 3, soil)
            seven.rd(0, 0, 3, 16, 24, wood)
            seven.rd(0, 0, 27.1, 13, 0, seven.flat(E.goldDome))
            seven.rd(0, 0, 27.3, 7, 0, seven.flat(E.woodLight))
            for (x, y, a, b) in [(20, 6, 10, 4), (4, 20, 4, 10), (-18, 14, 7, 4)] as [(G, G, G, G)] {
                box(x, y, 3, a, b, 7, wood)
            }
        case .wolfLamb:
            seven.rd(0, 0, 0, 70, 3, lawn)
            wolfAt(0, -30, 3)
            twelve.lambAt(-14, 32, 3, 1.15)
            for (x, y, c) in [(-52, 2, red), (52, 4, gold), (36, 36, ripe)] as [(G, G, Faces)] {
                box(x, y, 3, 2, 2, 5, leaf)
                box(x, y, 8, 4, 4, 4, c)
            }
        default: break
        }
    }
}
