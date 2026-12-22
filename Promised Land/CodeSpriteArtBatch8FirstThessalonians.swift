import SwiftUI

extension BatchEightArt {

    private func row(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        let homes: [(CGFloat, CGFloat, CGFloat)] = [(-68, 54, 0), (-24, 46, 1), (20, 70, 0), (66, 48, 1)]
        let on = ((n > 2) ? [0, 1, 2, 3] : ((n > 1) ? [0, 1, 2] : [1, 2]))
        let x0 = homes[on[0]].0 - 23
        let x1 = homes[on[on.count - 1]].0 + 22
        box(((x0 + x1) / 2), 2, 0, ((x1 - x0) / 2), 30, 5, rock)
        for i in on {
            let (x, h, g) = homes[i]
            box(x, -4, 5, 20, 22, h, wall)
            seven.win((x - 8), 18, 5, 6, 28, (E.woodDeep, E.woodDeep, E.woodDeep))
            seven.win((x + 9), 18, 20, 4.5, 12, w)
            seven.winR((x + 20), -4, (5 + (h * 0.5)), 5, 12, w)
            if h > 60 {
                for j in [-9, 8] as [CGFloat] {
                    seven.win((x + j), 18, 52, 4.5, 13, w)
                }
            }
            if g != 0 {
                seven.tiled(x, -4, (5 + h), 22, 26, 18)
            } else {
                box(x, -4, (5 + h), 22, 25, 6, clay)
                box(x, -4, (10 + h), 18, 21, 2, rock)
                if n > 2 {
                    box((x - 8), -8, (12 + h), 6, 6, 9, clay)
                    box((x - 8), -8, (21 + h), 7, 7, 8, leaf)
                }
            }
            if n > 2 {
                box((x + 1), 20, 31, 2, 2, 2, wood)
                box((x + 1), 21, 22, 3, 3, 9, lit)
                box((x - 8), 24, 36, 9, 6, 3, (i % 2 != 0 ? clay : grape))
            }
        }
    }

    private func lampPost(_ on: CGFloat) {
        seven.rd(0, 0, 0, 20, 7, rock)
        seven.rd(0, 0, 7, 13, 6, wall)
        box(0, 0, 13, 4, 4, 118, wood)
        box(0, 0, 44, 6, 6, 5, gold)
        box(0, 0, 122, 40, 4, 6, wood)
        for x in [-32, 32] as [CGFloat] {
            box(x, 0, 114, 1.4, 1.4, 8, dark)
            box(x, 0, 108, 11, 11, 5, clay)
            box(x, 0, 84, 9, 9, 24, (on != 0 ? lit : (E.window, E.woodDeep, E.window)))
            if on != 0 {
                box(x, 9.2, 88, 5, 0.6, 15, seven.flat(E.goldShine))
                box((x + 9.2), 0, 88, 0.6, 5, 15, seven.flat(E.goldShine))
            }
            for (i, j) in [
                (-9, 9),
                (9, 9),
                (9, -9),
            ] as [(CGFloat, CGFloat)] {
                box((x + i), j, 84, 1.4, 1.4, 24, wood)
            }
            box(x, 0, 79, 11, 11, 5, clay)
        }
        box(0, 0, 128, 8, 8, 8, gold)
        if on != 0 {
            seven.rd(0, 0, 136, 13, 5, clay)
            seven.rd(0, 0, 141, 10, 8, bronze)
            seven.rd(0, 0, 149, 7, 9, gold)
            box(0, 0, 158, 3.5, 3.5, 10, seven.flat(E.goldShine))
        } else {
            seven.rd(0, 0, 136, 13, 5, clay)
            seven.rd(0, 0, 141.2, 9, 0, hole)
        }
    }

    func lampStreet() {
        let s = (E.stoneShade, E.stoneShade, E.wallTop)
        box(0, 0, 0, 92, 25, 2, s)
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            for j in stride(from: CGFloat(0), to: 4, by: 1) {
                box(
                    (((i * 20) - 81) + (j.truncatingRemainder(dividingBy: 2) != 0 ? 1 : -1)), ((j * 10) - 15), 2, 9,
                    4.4, 0.5,
                    ((((i * 2) + j).truncatingRemainder(dividingBy: 5) == 0)
                        ? stoneF : ((i + j).truncatingRemainder(dividingBy: 3) != 0 ? rock : seven.flat(E.stone))))
            }
        }
        for y in [-23, 23] as [CGFloat] {
            for i in stride(from: CGFloat(0), to: 8, by: 1) {
                box(((i * 23) - 80.5), y, 2, 10.6, 2, 2.4, rock)
            }
        }
    }

    func streetHomes1() {
        row(1)
    }

    func streetHomes2() {
        row(2)
    }

    func streetHomes3() {
        row(3)
    }

    func streetLamp1() {
        lampPost(0)
    }

    func streetLamp2() {
        lampPost(1)
    }

    func trumpetStand() {
        box(0, 0, 0, 50, 20, 7, wood)
        box(0, 0, 7, 44, 14, 4, woodL)
        for x in [-30, 26] as [CGFloat] {
            box(x, 0, 11, 4, 4, 50, wood)
            for y in [-9, 9] as [CGFloat] {
                box(x, y, 58, 3, 3, 18, wood)
            }
            box(x, 0, 58, 4, 11, 5, wood)
        }
        box(-72, 0, 66, 3, 5, 10, gold)
        box(-24, 0, 68, 48, 4, 8, bronze)
        for x in [-44, -6, 20] as [CGFloat] {
            box(x, 0, 67, 3, 5.4, 10, clay)
        }
        func ring(_ x: CGFloat, _ t: CGFloat, _ q: CGFloat, _ c: Faces) {
            for (a, b) in [
                (1, 0.42),
                (0.76, 0.76),
                (0.42, 1),
            ] as [(CGFloat, CGFloat)] {
                box(x, 0, (72 - (q * b)), t, (q * a), ((q * b) * 2), c)
            }
        }
        for (x, q) in [
            (28, 6),
            (34, 8),
            (40, 11),
            (46, 15),
            (51, 20),
        ] as [(CGFloat, CGFloat)] {
            ring(x, 3.2, q, bronze)
        }
        ring(54.6, 0.2, 16, hole)
    }

    func cradle() {
        for x in [-40, 40] as [CGFloat] {
            box(x, 0, 0, 4, 20, 5, wood)
            for y in [-26, 26] as [CGFloat] {
                box(x, y, 3, 4, 8, 6, wood)
            }
            box(x, 0, 5, 4, 14, 10, wood)
        }
        box(0, 0, 14, 48, 24, 6, wood)
        box(0, -24, 20, 48, 3, 24, wood)
        box(-46, 0, 20, 3, 24, 50, wood)
        box(0, 0, 20, 44, 21, 8, linen)
        box(-30, 0, 28, 12, 15, 7, linen)
        box(10, 0, 28, 32, 20, 6, ripe)
        box(-18, 0, 28, 5, 20, 8, linen)
        for x in [2, 20, 36] as [CGFloat] {
            box(x, 0, 34, 2, 20, 0.6, seven.flat(E.foam))
        }
        box(0, 24, 20, 48, 3, 16, woodL)
        for x in [-30, -10, 10, 30] as [CGFloat] {
            box(x, 27.2, 24, 5, 0.5, 8, wood)
        }
        box(46, 0, 20, 3, 24, 22, wood)
        box(-34, 0, 66, 15, 26, 5, wood)
        box(-34, 0, 71, 12, 20, 5, woodL)
        for x in [-26, -34] as [CGFloat] {
            box(x, 27, 52, 1, 1, 14, linen)
        }
        box(-26, 27, 46, 3, 3, 7, clay)
        box(-34, 27, 44, 3, 3, 7, gold)
    }

    func travelPack() {
        for x in [-46, 40] as [CGFloat] {
            box(x, -6, 0, 6, 16, 22, rock)
        }
        box(-3, -6, 22, 56, 20, 6, wall)
        box(-28, -6, 28, 20, 13, 30, wood)
        box(-28, -6, 58, 21, 14, 5, dark)
        box(-28, 8, 42, 15, 1.4, 20, dark)
        box(-28, 9.6, 42, 4, 1, 6, gold)
        box(-28, -6, 63, 24, 9, 11, ripe)
        for x in [-44, -12] as [CGFloat] {
            box(x, -6, 62.5, 2, 9.8, 12, linen)
        }
        box(14, -6, 28, 10, 9, 20, red)
        box(14, -6, 48, 5, 5, 7, red)
        box(14, -6, 55, 3, 3, 5, wood)
        box(38, -4, 28, 10, 8, 7, (E.goldShade, E.woodLight, E.goldDome))
        box(52, 18, 0, 2.6, 2.6, 126, wood)
        box(48, 18, 122, 7, 2.6, 5, wood)
        box(52, 18, 60, 3.4, 3.4, 8, clay)
        for x in [-18, 0] as [CGFloat] {
            box(x, 32, 0, 6, 12, 3, dark)
            box(x, 28, 3, 6, 2, 4, clay)
            box(x, 38, 3, 6, 2, 3, clay)
        }
    }

    func fountain() {
        seven.rd(0, 0, 0, 62, 6, rock)
        seven.rd(0, 0, 6, 52, 20, wall)
        seven.rd(0, 0, 26, 55, 5, rock)
        seven.rd(0, 0, 31.2, 45, 0, water)
        for (x, y) in [
            (-26, 8),
            (22, -20),
            (-6, 30),
            (30, 14),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 31.4, 7, 1.2, 0.4, seven.flat(E.foam))
        }
        seven.rd(0, 0, 31, 13, 6, rock)
        box(0, 0, 37, 7, 7, 38, wall)
        seven.rd(0, 0, 75, 12, 4, rock)
        seven.rd(0, 0, 79, 26, 7, wall)
        seven.rd(0, 0, 86.2, 21, 0, water)
        box(0, 0, 86, 5, 5, 16, wall)
        seven.rd(0, 0, 102, 8, 6, gold)
        for (x, y) in [
            (-22, 22),
            (25, 6),
            (6, 25),
        ] as [(CGFloat, CGFloat)] {
            box(x, y, 32, 1.8, 1.8, 50, seven.flat(E.waterShine))
        }
        for (x, y) in [
            (-22, 22),
            (25, 6),
            (6, 25),
        ] as [(CGFloat, CGFloat)] {
            seven.rd(x, y, 31.6, 6, 0, seven.flat(E.foam))
        }
    }
}
