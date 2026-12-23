import SwiftUI

extension BatchTwelveArt {

    func rows(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ m: CGFloat, _ k: CGFloat, _ t: CGFloat = 1) {
        box(x, y, z, a, b, 3, soil)
        let w: CGFloat = (b / m)
        for j in stride(from: CGFloat(0), to: m, by: 1) {
            let Y: CGFloat = (((y - b) + w) + ((j * 2) * w))
            if (k == 3) {
                box(x, Y, (z + 3), (a - 2), (w * 0.62), (17 * t), gold)
                let q: CGFloat = max(3, round((a / 6)))
                for i in stride(from: CGFloat(0), to: q, by: 1) {
                    box((((x - a) + (a / q)) + (((i * 2) * a) / q)), Y, ((z + 3) + (17 * t)), ((a / q) * 0.55), (w * 0.5), ((4 + ((i + j).truncatingRemainder(dividingBy: 2) * 4)) * t), (E.goldShine, E.goldDome, E.foam))
                }
            } else {
                if (k == 2) {
                    box(x, Y, (z + 3), (a - 2), (w * 0.4), 11, (E.leaf, E.leafShade, E.bush))
                } else {
                    let q: CGFloat = max(3, round((a / 7)))
                    for i in stride(from: CGFloat(0), to: q, by: 1) {
                        if k != 0 {
                            box((((x - a) + (a / q)) + (((i * 2) * a) / q)), Y, (z + 3), 2.4, 2.4, ((6 + ((i + j).truncatingRemainder(dividingBy: 2) * 3)) * ((t < 1) ? 0.6 : 1)), leaf)
                        } else {
                            if ((i * 3) + (j * 2)).truncatingRemainder(dividingBy: 4) != 0 {
                                box((((x - a) + (a / q)) + (((i * 2) * a) / q)), Y, (z + 3), 1.6, 1.6, (3 + ((i + j).truncatingRemainder(dividingBy: 3) * 2)), dark)
                            }
                        }
                    }
                }
            }
        }
    }

    func farm(_ n: CGFloat) {
        seven.rd(0, 0, 0, 84, 5, ((n > 1) ? lawn : sandy))
        let lt = ((n > 2) ? shine : hole)
        let H: CGFloat = ((n > 1) ? 48 : 42)
        box(-18, -24, 5, 42, 32, H, wall)
        for (x, z) in ([(-50, 14), (-30, 30), (4, 12), (14, 34), (-6, 40)] as [(CGFloat, CGFloat)]) {
            seven.win(x, 8, (5 + z), 5, 5, rock)
        }
        for (y, z) in ([(-44, 12), (-8, 32)] as [(CGFloat, CGFloat)]) {
            seven.winR(24, y, (5 + z), 5, 5, seven.flat(E.stoneShade))
        }
        ten.doorway(-12, 8, 5, 9, 32, ((n > 1) ? dark : hole))
        seven.win(-42, 8, 26, 6, 13, lt)
        if (n > 1) {
            seven.win(-42, 9, 22, 8, 3, wood)
        }
        seven.win(12, 8, 26, 5, 12, lt)
        seven.winR(24, -24, 24, 7, 13, lt)
        if (n > 3) {
            box(-22, -28, 53, 34, 25, 30, wall)
            for x in ([-42, -22, -2] as [CGFloat]) {
                seven.win(x, -3, 62, 5, 13, shine)
                seven.win(x, -2, 59, 7, 2.6, wood)
            }
            seven.winR(12, -28, 62, 6, 13, lit)
            six.thatch(-22, -28, 83, 40, 31, 28)
            box(-46, -40, 96, 5, 5, 22, rock)
            box(-46, -40, 118, 6.4, 6.4, 3, clay)
        } else {
            six.thatch(-18, -24, (5 + H), 47, 37, ((n > 1) ? 34 : 28))
            if (n < 2) {
                for (x, y, z) in ([(-40, -6, 60), (6, -10, 57)] as [(CGFloat, CGFloat, CGFloat)]) {
                    box(x, y, z, 8, 3, 3, hole)
                }
            }
        }
        if (n > 2) {
            box(44, -34, 5, 19, 24, 28, wall)
            box(44, -9.6, 5, 11, 0.8, 21, dark)
            box(44, -8.8, 5, 0.8, 0.5, 21, seven.flat(E.woodDeep))
            seven.winR(63, -34, 14, 6, 11, lt)
            six.thatch(44, -34, 33, 21, 27, 16)
        }
        if (n > 3) {
            for x in ([-54, 18] as [CGFloat]) {
                box(x, 34, 5, 2.6, 2.6, 36, wood)
            }
            box(-18, 22, 41, 42, 14, 4, wood)
            box(-18, 22, 45, 43, 15, 8, leaf)
            box(-30, 22, 53, 20, 10, 6, leaf)
            for x in ([-46, -28, -8, 10] as [CGFloat]) {
                box(x, 37, 34, 4, 2, 9, ripe)
            }
        }
        if (n > 1) {
            seven.pot(-40, 42, 5, 0.9, tile)
            seven.pot(-26, 48, 5, 0.7, clay)
        } else {
            box(-40, 40, 5, 7, 6, 8, rock)
        }
        if (n > 1) {
            sheafAt(32, 26, 5, 0.6)
        }
        if (n > 2) {
            sheafAt(46, 16, 5, 0.6)
            sheafAt(50, 32, 5, 0.6)
        }
        if (n > 3) {
            ten.plant(4, 46, 5, red)
            ten.plant(20, 52, 5, gold)
            ten.plant(-58, 30, 5, ripe)
            box(-10, 56, 5, 12, 5, 5, woodL)
        }
    }

    func townGate(_ n: CGFloat) {
        box(0, 0, 0, 63, 24, 5, rock)
        for x in ([-46, 46] as [CGFloat]) {
            seven.bricks(x, -2, 5, 16, 18, 66, 6, 2)
        }
        box(0, -14, 5, 30, 3, 54, hole)
        for x in ([-15, 15] as [CGFloat]) {
            box(x, -10, 5, 14, 1.6, 50, ((n > 1) ? woodL : dark))
        }
        box(0, -2, 57, 31, 18, 14, wall)
        for x in ([-46, 46] as [CGFloat]) {
            box(x, -2, 71, 18, 20, 5, rock)
            for i in ([-11, 11] as [CGFloat]) {
                for j in ([-13, 13] as [CGFloat]) {
                    box((x + i), (-2 + j), 76, 5, 5, 8, wall)
                }
            }
        }
        for x in ([-20, 0, 20] as [CGFloat]) {
            for j in ([-15, 11] as [CGFloat]) {
                box(x, j, 71, 5, 4, 8, wall)
            }
        }
        if (n > 1) {
            for x in ([-46, 46] as [CGFloat]) {
                box(x, 18, 30, 8, 0.8, 32, ((x < 0) ? ripe : clay))
                box(x, 18.8, 38, 5, 0.5, 4, gold)
            }
            for x in ([-46, 46] as [CGFloat]) {
                box(x, 30, 5, 14, 6, 10, rock)
                box(x, 30, 15, 15, 7, 3, wall)
            }
        }
    }

    func threshFloor() {
        seven.rd(0, 0, 0, 80, 4, rock)
        seven.rd(0, 0, 4, 70, 1.6, seven.flat(E.goldShine))
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            let t: CGFloat = ((i / 9) * 6.28)
            box((cos(t) * 62), (sin(t) * 62), 5, 8, 6, 5, rock)
        }
        seven.rd(-12, -12, 5.6, 38, 10, gold)
        seven.rd(-12, -12, 15.6, 28, 9, gold)
        seven.rd(-12, -12, 24.6, 17, 8, gold)
        seven.rd(-12, -12, 32.6, 8, 5, gold)
        box(34, -16, 5.6, 2, 2, 50, wood)
        box(34, -16, 55, 2, 12, 3, wood)
        for k in ([-10, 0, 10] as [CGFloat]) {
            box(34, (-16 + k), 58, 1.6, 1.6, 14, woodL)
        }
        box(-8, 44, 5.6, 8, 7, 12, linen)
        box(-8, 44, 17.6, 4, 4, 3, wood)
        box(12, 46, 5.6, 8, 7, 12, linen)
        box(12, 46, 17.6, 4, 4, 3, wood)
        box(44, 18, 5.6, 12, 9, 3, ripe)
        box(44, 18, 8.6, 9, 6, 4, linen)
    }

    func ruthField(_ k: CGFloat) {
        seven.rd(0, 0, 0, 84, 2, lawn)
        if (k < 4) {
            rows(0, 0, 2, 56, 56, 6, k)
        } else {
            rows(-24, 0, 2, 32, 56, 6, 3)
            rows(33, 0, 2, 23, 56, 6, 0)
            for (x, y) in ([(24, -36), (42, -8), (24, 18), (42, 42)] as [(CGFloat, CGFloat)]) {
                sheafAt(x, y, 5, 1.05)
            }
        }
    }

    func drawRuth(_ sprite: CodeSprite) {
        switch sprite {
        case .ruthFarm1:
            farm(1)
        case .ruthFarm2:
            farm(2)
        case .ruthFarm3:
            farm(3)
        case .ruthFarm4:
            farm(4)
        case .bethlehemGate1:
            townGate(1)
        case .bethlehemGate2:
            townGate(2)
        case .farmLane:
            let P = ([(-60, -54), (-50, -46), (-40, -38), (-30, -29), (-21, -19), (-13, -8), (-5, 3), (4, 13), (14, 22), (25, 30), (36, 37), (48, 43), (60, 50)] as [(CGFloat, CGFloat)])
            for (x, y) in P {
                seven.rd(x, y, 0, 15, 1, seven.flat(E.stoneShade))
            }
            for (x, y) in P {
                seven.rd(x, y, 1.2, 12.4, 0.3, seven.flat(E.wallTop))
            }
            for (index, (x, y)) in P.enumerated() {
                let i = CGFloat(index)
                if i.truncatingRemainder(dividingBy: 2) != 0 {
                    box((x + ((i.truncatingRemainder(dividingBy: 4) - 2) * 2)), y, 1.6, 4, 3, 0.6, rock)
                }
            }
        case .grainShoots:
            ruthField(1)
        case .grainGreen:
            ruthField(2)
        case .grainRipe:
            ruthField(3)
        case .grainCut:
            ruthField(4)
        case .threshFloor:
            threshFloor()
        case .barleyShawl:
            box(0, 0, 0, 48, 40, 2, ripe)
            box(0, 0, 2, 42, 34, 1, linen)
            seven.rd(0, 0, 3, 28, 8, gold)
            seven.rd(0, 0, 11, 19, 7, gold)
            seven.rd(0, 0, 18, 9, 5, gold)
            for (x, y) in ([(-44, 36), (44, -36), (44, 36)] as [(CGFloat, CGFloat)]) {
                box(x, y, 2, 6, 5, 5, ripe)
            }
        default: break
        }
    }
}
