import SwiftUI

extension BatchTwelveArt {

    func locust(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        box(x, y, z, (8 * s), (2.6 * s), (4 * s), young)
        box((x + (8 * s)), y, (z + (1 * s)), (3 * s), (2.6 * s), (5 * s), leaf)
        box((x - (3 * s)), y, (z + (4 * s)), (8 * s), (2 * s), (2.4 * s), gold)
        box((x - (6 * s)), (y + (2.6 * s)), (z - (1 * s)), (1.4 * s), (1 * s), (9 * s), wood)
        box((x + (10 * s)), (y + (2.8 * s)), (z + (3 * s)), (1 * s), 0.4, (1.6 * s), hole)
    }

    func joelFarm(_ n: CGFloat) {
        seven.rd(0, 0, 0, 84, 4, ((n > 1) ? lawn : soil))
        let X: CGFloat = -34
        let Y: CGFloat = -34
        box(X, Y, 4, 30, 28, ((n > 1) ? 46 : 30), wall)
        if (n < 2) {
            box(X, Y, 34.1, 25, 23, 0, hole)
            box((X - 26), (Y - 4), 34, 4, 24, 14, wall)
            box((X - 6), (Y - 25), 34, 20, 3, 9, wall)
            for (x, y) in ([(-46, -10), (-10, -2), (-24, 2)] as [(CGFloat, CGFloat)]) {
                box(x, y, 4, 8, 6, 7, rock)
            }
            seven.win(X, (Y + 28), 4, 10, 24, hole)
            box((X + 6), (Y + 4), 40, 3, 30, 4, dark)
            box((X - 2), (Y - 4), 46, 26, 3, 4, dark)
        } else {
            seven.win(X, (Y + 28), 4, 12, 30, hole)
            if (n > 2) {
                for (x, z) in ([(-41, 4), (-28, 4), (-35, 14)] as [(CGFloat, CGFloat)]) {
                    box(x, -4, z, 7, 6, 10, gold)
                }
            } else {
                seven.win(X, (Y + 28), 4, 12, 30, dark)
            }
            seven.win(X, (Y + 28), 38, 5, 8, ((n > 2) ? shine : hole))
            seven.winR((X + 30), Y, 20, 6, 14, ((n > 2) ? lit : hole))
            ten.roofC(X, Y, 50, 35, 33, 26, clay, E.roofDark)
        }
        let k: CGFloat = ([0, 0, 1, 3] as [CGFloat])[Int(n)]
        rows(38, -34, 4, 26, 28, 4, k, 0.4)
        rows(-34, 38, 4, 28, 26, 4, k, 0.4)
        rows(34, 34, 4, 28, 28, 4, k, 0.4)
        if (n > 2) {
            sheafAt(2, -8, 4, 0.5)
            sheafAt(-6, 4, 4, 0.5)
        }
    }

    func drawJoel(_ sprite: CodeSprite) {
        switch sprite {
        case .joelFarm1:
            joelFarm(1)
        case .joelFarm2:
            joelFarm(2)
        case .joelFarm3:
            joelFarm(3)
        case .locustSwarm:
            let L = ([(-60, 0, 40), (-34, -20, 78), (-40, 14, 112), (-10, -10, 54), (-14, 10, 140), (6, -24, 100), (16, 12, 70), (26, -8, 128), (40, -20, 48), (44, 10, 96), (60, -6, 74), (2, 30, 24), (-24, 30, 8), (34, 34, 2), (56, 20, 150)] as [(CGFloat, CGFloat, CGFloat)])
            for (x, y, z) in L {
                locust(x, y, z, 1.35)
            }
        case .rainCloud:
            for (x, y, h) in ([(-46, -8, 46), (-26, 6, 64), (-8, -14, 40), (8, 14, 58), (26, -6, 44), (44, 8, 60), (-34, 26, 38), (20, 34, 36), (-6, 40, 52)] as [(CGFloat, CGFloat, CGFloat)]) {
                box(x, y, (112 - h), 1.6, 1.6, 26, blue)
            }
            eleven.cloud(0, 0, 118, 2, (E.waterShine, E.water, E.foam))
        case .wineVats:
            seven.rd(0, 0, 0, 80, 4, rock)
            for (x, y, c) in eight.byDepth(([(-36, -14, ripe), (28, -40, gold), (6, 24, ripe)] as [(CGFloat, CGFloat, Faces)]), coordinates: { ($0.0, $0.1) }) {
                seven.rd(x, y, 4, 25, 22, clay)
                seven.rd(x, y, 26, 27, 5, tile)
                seven.rd(x, y, 31.2, 22, 2.4, c)
                box((x - 4), (y + 27), 10, 4, 1, 24, c)
                box((x + 27), (y + 3), 14, 1, 4, 20, c)
            }
            seven.amphora(48, 4, 4, 36, wall)
            seven.amphora(58, 20, 4, 32, wall)
            seven.amphora(-44, 34, 4, 34, wall)
        case .bareFig:
            box(0, 0, 0, 9, 9, 5, dark)
            box(0, 0, 5, 6.4, 6.4, 26, dark)
            func limb(_ i: CGFloat, _ j: CGFloat, _ z: CGFloat, _ n: CGFloat, _ m: CGFloat, _ t: CGFloat) {
                for k in stride(from: CGFloat(0), to: n, by: 1) {
                    let w: CGFloat = (t * (1 - ((k / n) * 0.6)))
                    box((i * (3 + (k * m))), (j * (3 + (k * m))), (z + (k * 7)), (w + 1.6), (w + 1.6), 8.4, dark)
                    if ((k > 1) && (k.truncatingRemainder(dividingBy: 2) == 0)) {
                        let s: CGFloat = (k.truncatingRemainder(dividingBy: 4) != 0 ? 1 : -1)
                        for q in stride(from: CGFloat(1), to: 4, by: 1) {
                            box(((i * (3 + (k * m))) + (j != 0 ? ((s * q) * 3.6) : 0)), ((j * (3 + (k * m))) + (i != 0 ? ((s * q) * 3.6) : 0)), ((z + (k * 7)) + (q * 5)), 1.7, 1.7, 6, dark)
                        }
                    }
                }
            }
            limb(-1, 0, 26, 8, 5, 4.4)
            limb(0, -1, 24, 8, 5, 4.4)
            limb(-0.45, -0.45, 30, 10, 4, 4.6)
            limb(1, 0, 24, 8, 4.6, 4.4)
            limb(0, 1, 26, 8, 4.6, 4.4)
            for (x, y) in ([(-22, 20), (18, 24), (30, -8)] as [(CGFloat, CGFloat)]) {
                box(x, y, 0, 4, 3, 1.6, clay)
            }
        case .barePosts:
            for j in stride(from: CGFloat(0), to: 4, by: 1) {
                let y: CGFloat = (-42 + (j * 28))
                for x in ([-48, 0, 48] as [CGFloat]) {
                    box(x, y, 0, 3, 3, 40, wood)
                }
                box(0, y, 34, 50, 1.6, 2, dark)
                for x in ([-26, 22] as [CGFloat]) {
                    box(x, y, 0, 2.4, 2.4, 24, dark)
                    box((x + 5), y, 18, 5, 1.6, 2.4, dark)
                }
            }
        default: break
        }
    }
}
