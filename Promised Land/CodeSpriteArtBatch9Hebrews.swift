import SwiftUI

extension BatchNineArt {

    func hall(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        let H: CGFloat = ((n > 1) ? 66 : 0)
        for i in stride(from: CGFloat(0), to: 3, by: 1) {
            box(0, 0, (i * 5), (66 - (i * 4)), (60 - (i * 4)), 5, (CGFloat(Int(i) % 2) != 0 ? wall : rock))
        }
        box(-6, -16, 15, 46, 32, (H != 0 ? H : 24), wall)
        if (n < 2) {
            box(-6, -16, 39, 40, 26, 0.3, rock)
            for (x, y) in [(-34, -36), (20, -36), (-40, 2)] as [(CGFloat, CGFloat)] {
                box(x, y, 39.3, 11, 9, 9, rock)
            }
        }
        if (n < 2) {
            for (x, y) in eight.byDepth([(-46, 40), (-15, 40), (16, 40), (47, 40), (47, 8), (47, -26)] as [(CGFloat, CGFloat)], coordinates: { ($0.0, $0.1) }) {
                box(x, y, 15, 7, 7, 5, rock)
                seven.rd(x, y, 20, 5.4, (((x == 16) || (x == -46)) ? 26 : 14), wall)
            }
            box(-6, 16.2, 15, 11, 0.6, 22, hole)
            box(10, 56, 10, 12, 5, 8, wall)
            return
        }
        seven.win(-6, 16, 15, 11, 44, w)
        for x in [-36, 24] as [CGFloat] {
            seven.win(x, 16, 34, 7, 22, w)
        }
        for y in [-30, -4] as [CGFloat] {
            seven.winR(40, y, 34, 6, 20, w)
        }
        for x in [-22, 10] as [CGFloat] {
            box(x, 17, 15, 3, 2, 46, rock)
        }
        box(-6, 17, 61, 20, 2, 5, rock)
        for (x, y) in eight.byDepth([(-46, 40), (-15, 40), (16, 40), (47, 40), (47, 10), (47, -20), (47, -46)] as [(CGFloat, CGFloat)], coordinates: { ($0.0, $0.1) }) {
            box(x, y, 15, 7, 7, 4, rock)
            seven.rd(x, y, 19, 4.6, (H - 8), wall)
            box(x, y, ((15 + H) - 4), 7, 7, 4, gold)
        }
        if (n > 2) {
            let c = [grape, clay, ripe]
            for i in stride(from: CGFloat(0), to: 3, by: 1) {
                let x: CGFloat = (-30.5 + (i * 31))
                box(x, 40, 34, 7.5, 1, 46, c[Int(i)])
                box(x, 41.2, 40, 7.5, 0.4, 4, linen)
                box(x, 41.2, 58, 3.4, 0.4, 7, gold)
                box(x, 40, 31, 3.6, 1, 4, gold)
            }
            for (y, k) in [(-33, gold), (-5, clay), (25, grape)] as [(CGFloat, Faces)] {
                box(47, y, 34, 1, 7, 46, k)
                box(48.2, y, 40, 0.4, 7, 4, linen)
                box(48.2, y, 58, 0.4, 3.2, 7, linen)
            }
        }
        box(0, -2, (15 + H), 56, 52, 8, rock)
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-45 + (i * 15)), 50.2, (17 + H), 4, 0.6, 4, stoneF)
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box(56.2, (-44 + (i * 14)), (17 + H), 0.6, 4, 4, seven.flat(E.goldShade))
        }
        if (n < 3) {
            box(0, -2, (23 + H), 50, 46, 2, wall)
            return
        }
        if (n < 4) {
            seven.tiled(0, -2, (23 + H), 60, 56, 26)
            return
        }
        box(0, -2, (23 + H), 60, 56, 5, clay)
        box(0, -2, (28 + H), 56, 52, 2, rock)
        box(0, -4, (30 + H), 42, 36, 30, wall)
        for x in [-30, -10, 10, 30] as [CGFloat] {
            seven.win(x, 32, (38 + H), 5, 16, lit)
        }
        for y in [-26, -4, 18] as [CGFloat] {
            seven.winR(42, y, (38 + H), 5, 16, lit)
        }
        seven.tiled(0, -4, (60 + H), 48, 42, 28)
        for (x, y) in [(-50, 46), (50, 46), (50, -46)] as [(CGFloat, CGFloat)] {
            box(x, y, (30 + H), 4, 4, 8, gold)
            box(x, y, (38 + H), 3, 3, 8, seven.flat(E.goldShine))
        }
    }

    func faith(_ c: Faces, _ trim: Faces, _ mark: ((CGFloat, CGFloat, CGFloat, CGFloat, Faces) -> Void) -> Void) {
        seven.rd(0, -4, 0, 24, 6, rock)
        seven.rd(0, -4, 6, 17, 5, wall)
        box(0, -4, 11, 4, 4, 132, wood)
        box(0, -4, 143, 6, 6, 6, gold)
        box(0, 0, 130, 38, 3, 5, wood)
        for x in [-38, 38] as [CGFloat] {
            box(x, 0, 129, 3, 4, 7, gold)
        }
        box(0, 2, 44, 32, 1.4, 86, c)
        box(0, 3.6, 120, 32, 0.4, 5, trim)
        box(0, 3.6, 48, 32, 0.4, 5, trim)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box((-24 + (i * 16)), 2, 36, 5, 1.4, 8, (CGFloat(Int(i) % 2) != 0 ? c : trim))
        }
        mark({ x, z, a, h, k in
            box(x, 4, z, a, 0.5, h, k)
        })
    }

    func faithHall1() {
        hall(1)
    }

    func faithHall2() {
        hall(2)
    }

    func faithHall3() {
        hall(3)
    }

    func faithHall4() {
        hall(4)
    }

    func mosaicCourt() {
        box(0, 0, 0, 63, 63, 2, (E.stoneShade, E.stoneShade, E.wallTop))
        for i in stride(from: CGFloat(0), to: 10, by: 1) {
            for j in stride(from: CGFloat(0), to: 10, by: 1) {
                let e = min(i, j, (9 - i), (9 - j))
                if (e == 1) {
                    continue
                }
                box((-54 + (i * 12)), (-54 + (j * 12)), 2, 5.4, 5.4, 0.4, ((e == 0) ? seven.flat((CGFloat(Int((i + j)) % 2) != 0 ? red.0 : E.goldShine)) : (CGFloat(Int((i + j)) % 2) != 0 ? rock : seven.flat(E.stone))))
            }
        }
        for (a, b) in [(44, 3), (3, 44)] as [(CGFloat, CGFloat)] {
            for s in [-42, 42] as [CGFloat] {
                ((a > b) ? box(0, s, 2, a, b, 0.5, seven.flat(E.water)) : box(s, 0, 2, a, b, 0.5, seven.flat(E.water)))
            }
        }
        for (a, b) in [(24, 8), (8, 24), (17, 17)] as [(CGFloat, CGFloat)] {
            box(0, 0, 2.5, a, b, 0.4, seven.flat(E.domeShine))
        }
        for (a, b) in [(15, 5), (5, 15), (10.6, 10.6)] as [(CGFloat, CGFloat)] {
            box(0, 0, 3, a, b, 0.4, seven.flat(E.goldDome))
        }
        box(0, 0, 3.5, 5, 5, 0.4, seven.flat(E.foam))
    }

    func anchorStand() {
        box(0, 0, 0, 58, 34, 8, rock)
        box(0, 0, 8, 50, 26, 8, wall)
        box(0, 0, 16, 44, 20, 3, rock)
        for s in [-1, 1] as [CGFloat] {
            for (x, z, a, h) in [(12, 22, 8, 11), (25, 28, 7, 12), (36, 37, 6, 14), (43, 49, 5, 16)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                box((s * x), 0, z, a, 5, h, iron)
            }
        }
        for s in [-1, 1] as [CGFloat] {
            box((s * 43), 0, 64, 9, 7, 6, iron)
            box((s * 43), 0, 70, 5, 5, 8, iron)
            box((s * 43), 0, 78, 2.4, 2.4, 6, iron)
        }
        box(0, 0, 19, 7, 6, 112, iron)
        box(0, 0, 19, 10, 7, 12, iron)
        box(0, 0, 106, 38, 6, 9, wood)
        for x in [-34, 34] as [CGFloat] {
            box(x, 0, 105, 3.4, 7, 11, gold)
        }
        box(0, 0, 104, 9, 8, 13, gold)
        seven.ringXZ(0, 0, 144, 12, 12, 3.4, [iron])
        for z in [90, 96] as [CGFloat] {
            box(0, 0, z, 8.6, 7.6, 4, linen)
        }
        box(14, 16, 19, 22, 3, 4, linen)
        box(34, 12, 19, 3, 7, 4, linen)
        seven.rd(-26, 14, 19, 9, 4, linen)
        seven.rd(-26, 14, 23, 6, 4, linen)
    }

    func arkBanner() {
        faith(ripe, gold, { b in
            b(0, 70, 20, 5, wood)
            b(0, 75, 24, 7, wood)
            b(0, 82, 14, 9, woodL)
            b(0, 91, 17, 3, clay)
            b(-6, 84, 2, 5, hole)
            b(6, 84, 2, 5, hole)
            for x in [-18, -6, 6, 18] as [CGFloat] {
                b(x, 64, 4, 3, seven.flat(E.water))
            }
            b(14, 102, 4, 3, seven.flat(E.foam))
            b(17, 105, 2, 3, seven.flat(E.foam))
        })
    }

    func starBanner() {
        faith((E.domeShade, E.domeShade, E.dome), linen, { b in
            let g = seven.flat(E.goldShine)
            b(0, 82, 3, 22, g)
            b(0, 90, 11, 6, g)
            b(0, 87, 7, 12, g)
            for (x, z) in [(-20, 106), (-8, 110), (14, 108), (22, 98), (-22, 86), (-14, 68), (4, 64), (20, 72), (-22, 60)] as [(CGFloat, CGFloat)] {
                b(x, z, 2, 4, seven.flat(E.goldDome))
            }
        })
    }

    func seaBanner() {
        faith(clay, linen, { b in
            for s in [-1, 1] as [CGFloat] {
                b((s * 20), 58, 9, 46, seven.flat(E.water))
                b((s * 14), 58, 4, 34, seven.flat(E.sea))
                b((s * 24), 100, 5, 8, seven.flat(E.waterShine))
                for z in [66, 78, 90] as [CGFloat] {
                    b((s * 20), z, 6, 1.6, seven.flat(E.foam))
                }
            }
            b(0, 58, 8, 3, seven.flat(E.goldShine))
            b(0, 64, 1.6, 44, wood)
            b(3, 106, 4, 3, wood)
        })
    }

    func wallBanner() {
        faith(gold, clay, { b in
            b(0, 60, 24, 34, rock)
            for x in [-20, -4, 12] as [CGFloat] {
                b((x + 4), 94, 4, 7, rock)
            }
            for (x, z) in [(-16, 66), (6, 66), (-6, 76), (16, 78), (-18, 86), (4, 86)] as [(CGFloat, CGFloat)] {
                b(x, z, 5, 4, seven.flat(E.stoneShade))
            }
            b(8, 74, 5, 12, hole)
            b(8, 62, 1.4, 14, seven.flat(E.roofDark))
            b(11, 60, 1.4, 10, seven.flat(E.roofDark))
        })
    }

    func crownStand() {
        seven.rd(0, 0, 0, 38, 6, rock)
        seven.rd(0, 0, 6, 28, 6, wall)
        seven.rd(0, 0, 12, 18, 46, wall)
        for x in [-8, 0, 8] as [CGFloat] {
            box(x, 18.2, 16, 1.4, 0.4, 38, stoneF)
        }
        seven.rd(0, 0, 58, 27, 6, rock)
        box(0, 0, 64, 25, 25, 10, ripe)
        for (x, y) in [(-24, 24), (24, 24), (24, -24)] as [(CGFloat, CGFloat)] {
            box(x, y, 67, 3.4, 3.4, 4, gold)
        }
        var q: [(CGFloat, CGFloat, CGFloat)] = []
        for i in stride(from: CGFloat(0), to: 12, by: 1) {
            let t: CGFloat = (((i / 12) * CGFloat.pi) * 2)
            q.append(((cos(t) * 17), (sin(t) * 17), i))
        }
        for (x, y, i) in eight.byDepth(q, coordinates: { ($0.0, $0.1) }) {
            box(x, y, 74, 5, 5, 11, bronze)
            if (CGFloat(Int(i) % 2) == 0) {
                box(x, y, 85, 3.2, 3.2, 10, bronze)
                box(x, y, 95, 3.4, 3.4, 4, (CGFloat(Int(i) % 4) != 0 ? clay : grape))
            }
        }
    }

    func restSeat() {
        box(0, 0, 0, 62, 38, 5, rock)
        box(0, -26, 5, 56, 4, 54, wood)
        for x in [-46, 46] as [CGFloat] {
            for y in [-14, 18] as [CGFloat] {
                box(x, y, 5, 4, 4, 12, wood)
            }
        }
        box(0, 2, 17, 54, 24, 7, woodL)
        box(0, 2, 24, 51, 22, 8, linen)
        box(-42, 2, 32, 9, 20, 14, ripe)
        box(42, 2, 32, 9, 20, 14, ripe)
        for (x, c) in [(-20, clay), (2, gold), (24, grape)] as [(CGFloat, Faces)] {
            box(x, -14, 32, 10, 5, 18, c)
            box(x, -8.8, 38, 10, 0.4, 4, linen)
        }
        box(8, 10, 32, 16, 14.6, 2.4, clay)
        box(8, 24.8, 16, 16, 0.8, 18, clay)
        box(8, 25.8, 18, 16, 0.3, 4, gold)
        box(-52, -26, 59, 3, 5, 42, wood)
        box(52, -26, 59, 3, 5, 42, wood)
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-51 + (i * 17)), -8, 98, 8.6, 26, 4, (CGFloat(Int(i) % 2) != 0 ? linen : clay))
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box((-51 + (i * 17)), 18.4, 91, 8.6, 0.8, 9, (CGFloat(Int(i) % 2) != 0 ? linen : clay))
        }
    }

    func milkTable() {
        for x in [-34, 34] as [CGFloat] {
            for y in [-22, 22] as [CGFloat] {
                box(x, y, 0, 4, 4, 28, wood)
            }
        }
        box(0, 0, 28, 44, 30, 5, woodL)
        box(0, 0, 33, 43, 12, 0.8, linen)
        seven.pot(-20, -12, 34, 1.3, linen)
        seven.rd(16, -12, 34, 14, 6, tile)
        seven.rd(16, -12, 40, 16, 4, tile)
        seven.rd(16, -12, 44.2, 12.5, 0, linen)
        seven.rd(-22, 18, 33, 8, 9, peach)
        seven.rd(-22, 18, 42.2, 6, 0, linen)
        box(12, 16, 33, 20, 10, 3, wood)
        for x in [2, 14, 25] as [CGFloat] {
            box(x, 16, 36, 5.4, 7, 8, ((x == 14) ? gold : (E.goldShade, E.woodLight, E.goldDome)))
        }
    }

    func titheBaskets() {
        basket(-28, -26, 1.1, E.goldShade)
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            let x: CGFloat = (-44 + (CGFloat(Int(i) % 3) * 15))
            let y: CGFloat = (-40 + (CGFloat(Int((i / 3))) * 14))
            box(x, y, 24, 2, 2, 22, gold)
            box(x, y, 44, 3.6, 3.6, 11, bronze)
        }
        basket(32, -22, 1, E.roofDark)
        for (x, y, z, c) in [(22, -32, 22, clay), (38, -34, 22, ripe), (24, -14, 22, ripe), (42, -16, 22, clay), (32, -24, 32, red)] as [(CGFloat, CGFloat, CGFloat, Faces)] {
            seven.rd(x, y, z, 8.4, 11, c)
        }
        basket(4, 34, 0.95, E.goldShade)
        for (x, y, z) in [(-6, 26, 21), (14, 26, 21), (-4, 44, 21), (14, 42, 21), (4, 34, 28)] as [(CGFloat, CGFloat, CGFloat)] {
            seven.rd(x, y, z, 8, 5, bronze)
            seven.rd(x, y, (z + 5), 8, 4, gold)
        }
    }

    func incenseAltar() {
        box(0, 0, 0, 46, 46, 8, rock)
        box(0, 0, 8, 34, 34, 6, bronze)
        box(0, 0, 14, 28, 28, 66, bronze)
        for x in [-14, 14] as [CGFloat] {
            box(x, 28.2, 22, 10, 0.5, 48, seven.flat(E.goldShine))
        }
        for y in [-14, 14] as [CGFloat] {
            box(28.2, y, 22, 0.5, 10, 48, seven.flat(E.goldDome))
        }
        box(0, 0, 80, 33, 33, 7, bronze)
        box(0, 0, 87, 26, 26, 0.5, hole)
        for (x, y) in [(-28, -28), (28, -28), (-28, 28)] as [(CGFloat, CGFloat)] {
            box(x, y, 87, 5, 5, 14, gold)
        }
        for (x, y) in [(-10, -8), (10, -6), (-6, 10), (10, 10)] as [(CGFloat, CGFloat)] {
            box(x, y, 87.5, 7, 6, 6, ((x > 0) ? clay : dark))
        }
        for (x, y, z, r) in [(0, 0, 96, 11), (-4, -3, 110, 9), (3, 2, 123, 7), (-1, 0, 135, 5)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            seven.rd(x, y, z, r, 8, white)
        }
        box(28, 28, 87, 5, 5, 14, gold)
        for y in [-37, 37] as [CGFloat] {
            if (y > 0) {
                box(0, y, 46, 44, 2.4, 4, wood)
            }
        }
    }

    func openCurtain() {
        box(0, 0, 0, 62, 26, 7, rock)
        for x in [-52, 52] as [CGFloat] {
            box(x, -6, 7, 6, 6, 6, gold)
        }
        box(0, -10, 7, 44, 1, 112, seven.flat(E.goldShine))
        box(0, -8.6, 7, 30, 0.4, 104, seven.flat(E.goldDome))
        box(0, -7.8, 7, 18, 0.4, 92, seven.flat(E.foam))
        for x in [-52, 52] as [CGFloat] {
            seven.rd(x, -6, 13, 5, 108, bronze)
        }
        box(0, -6, 121, 62, 7, 8, bronze)
        box(0, -6, 129, 64, 9, 3, gold)
        for s in [-1, 1] as [CGFloat] {
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                box((s * (44 - (i * 7))), 0, 70, 3.6, 3, 51, (CGFloat(Int(i) % 2) != 0 ? grape : ripe))
            }
            for i in stride(from: CGFloat(0), to: 3, by: 1) {
                box((s * (46 - (i * 6))), 0, 7, 3.2, 3, 63, (CGFloat(Int(i) % 2) != 0 ? grape : ripe))
            }
            box((s * 41), 0.6, 66, 10, 4, 6, gold)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box((-44 + (i * 11)), 3.4, 112, 5.4, 0.8, 9, (CGFloat(Int(i) % 2) != 0 ? linen : clay))
        }
        box(0, 14, 7, 20, 8, 0.5, seven.flat(E.goldShine))
    }

    func finishLine() {
        box(0, 0, 0, 66, 42, 2, seven.flat(E.goldShade))
        for y in [-26, 0, 26] as [CGFloat] {
            box(0, y, 2, 66, 1.4, 0.5, seven.flat(E.foam))
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            for j in stride(from: CGFloat(0), to: 2, by: 1) {
                box((-8 + (j * 9)), (-36.7 + (i * 10.5)), 2, 4.4, 5.2, 0.6, (CGFloat(Int((i + j)) % 2) != 0 ? seven.flat(E.foam) : seven.flat(E.wood)))
            }
        }
        func post(_ y: CGFloat) {
            seven.rd(-3, y, 2, 10, 6, rock)
            box(-3, y, 8, 4, 4, 104, wood)
            box(-3, y, 112, 6, 6, 5, gold)
        }
        post(-40)
        box(-3, 0, 100, 3, 38, 6, wood)
        for i in stride(from: CGFloat(0), to: 6, by: 1) {
            box(0.6, (-31 + (i * 12.4)), 82, 0.8, 6.2, 20, (CGFloat(Int(i) % 2) != 0 ? linen : clay))
        }
        box(-3, 0, 46, 0.8, 38, 5, ripe)
        post(40)
        for i in stride(from: CGFloat(0), to: 10, by: 1) {
            let t: CGFloat = (((i / 10) * CGFloat.pi) * 2)
            box(3, (cos(t) * 11), (64 + (sin(t) * 11)), 2, 3.6, 7, leaf)
        }
    }
}
