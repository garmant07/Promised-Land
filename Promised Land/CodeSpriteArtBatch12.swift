import SwiftUI

struct BatchTwelveArt {
    typealias Faces = BatchSevenArt.Faces
    typealias E = Earthy
    let drawBox: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces, CGFloat) -> Void
    var seven: BatchSevenArt { BatchSevenArt(drawBox: drawBox) }
    var eight: BatchEightArt { BatchEightArt(drawBox: drawBox) }

    func box(
        _ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
        _ h: CGFloat, _ colors: Faces, _ pitch: CGFloat = 0
    ) {
        drawBox(u, v, z, a, b, h, colors, pitch)
    }

    var leaf: Faces { seven.leaf }
    var wood: Faces { seven.wood }
    var rock: Faces { seven.rock }
    var gold: Faces { seven.gold }
    var clay: Faces { seven.clay }
    var linen: Faces { seven.linen }
    var wall: Faces { seven.wall }
    var dark: Faces { seven.dark }
    var hole: Faces { seven.hole }
    var water: Faces { seven.water }
    var grape: Faces { seven.grape }
    var red: Faces { seven.red }
    var lit: Faces { seven.lit }
    var woodL: Faces { seven.woodL }
    var young: Faces { seven.young }
    var bronze: Faces { seven.bronze }
    var soil: Faces { seven.soil }
    var nine: BatchNineArt { BatchNineArt(drawBox: drawBox) }
    var peach: Faces { seven.peach }
    var white: Faces { nine.white }
    var iron: Faces { nine.iron }
    var ripe: Faces { nine.ripe }
    var stoneF: Faces { nine.stoneF }

    var ten: BatchTenArt { BatchTenArt(drawBox: drawBox) }
    var six: BatchSixArt { BatchSixArt(drawBox: drawBox) }
    var eleven: BatchElevenArt { BatchElevenArt(drawBox: drawBox) }
    var lawn: Faces { eleven.lawn }
    var shine: Faces { eleven.shine }
    var pearl: Faces { eleven.pearl }
    var silver: Faces { nine.silver }
    var tile: Faces { seven.tile }
    var ash: Faces { (E.clothShade, E.stoneShade, E.cloth) }
    var sandy: Faces { (E.goldShade, E.goldShade, E.wallTop) }
    var blue: Faces { (E.water, E.sea, E.waterShine) }
    var granite: Faces { seven.red }
    var terra: Faces { (E.roofLight, E.roofDark, E.walls(.clay).top) }

    func vox(
        _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ N: Int, _ c: CGFloat, _ L: CGFloat,
        _ hf: (CGFloat, CGFloat) -> CGFloat, _ cf: (CGFloat, CGFloat, CGFloat, Bool) -> Faces
    ) {
        var h = Array(repeating: Array(repeating: CGFloat.zero, count: N + 1), count: N + 1)
        for i in 0...N {
            for j in 0...N {
                h[i][j] = i < N && j < N ? max(0, hf(CGFloat(i), CGFloat(j))) : 0
            }
        }
        let o = CGFloat(N - 1) * c
        // Draw back to front, starting at the first layer visible above either neighbour.
        for s in 0..<(2 * N - 1) {
            for i in 0..<N {
                let j = s - i
                if j < 0 || j >= N || h[i][j] == 0 { continue }
                let lo = min(h[i + 1][j], h[i][j + 1], h[i][j] - 1)
                var k = floor(lo / L)
                while k * L < h[i][j] {
                    box(x - o + CGFloat(i) * 2 * c, y - o + CGFloat(j) * 2 * c, z + k * L,
                        c, c, min(L, h[i][j] - k * L), cf(k, CGFloat(i), CGFloat(j), (k + 1) * L >= h[i][j]))
                    k += 1
                }
            }
        }
    }

    func sinai(_ n: CGFloat) {
        seven.rd(0, 0, 0, 84, 6, sandy)
        let g: CGFloat = ([0, 0.14, 0.26, 0.38, 0.5, 0.62, 0.74, 0.87, 1, 1, 1] as [CGFloat])[Int(n)]
        let N = 9
        func bump(_ i: CGFloat, _ j: CGFloat) -> CGFloat {
            ((((i * 7) + (j * 11)) + ((i * j) * 3)).truncatingRemainder(dividingBy: 5) * 5)
        }
        vox(-6, -6, 6, N, 8, 13, { i, j in
            let a: CGFloat = (i - 3.4)
            let b: CGFloat = (j - 3.4)
            let d: CGFloat = (sqrt(((a * a) + (b * b))) / 5.2)
            if (d > 1.02) {
                return 0
            }
            let peak: CGFloat = ((pow((1 - (d * 0.93)), 1.15) * 176) + bump(i, j))
            return max(7, (round(((peak * g) / 6.5)) * 6.5))
        }, { k, i, j, top in
            let path = (((i == j) && (i > 4)) || (((i == (j + 1)) && (i > 4)) && (i < 8)))
            return ((path && top) ? (E.stone, E.stoneShade, E.foam) : ((k.truncatingRemainder(dividingBy: 4) == 3) ? rock : ((((k + i) + j).truncatingRemainder(dividingBy: 7) == 0) ? terra : granite)))
        })
        if (n > 7) {
            let q: CGFloat = ((n > 9) ? 1.12 : ((n > 8) ? 1 : 0.8))
            eleven.cloud(-44, 16, 104, q)
            if (n > 8) {
                eleven.cloud(18, -46, 112, q)
            }
            if (n > 9) {
                eleven.cloud(18, 26, 78, 0.86)
            }
        }
        if (n > 9) {
            let z: CGFloat = 172
            ten.flame(-22, -22, z, 2.3)
            ten.flame(-36, -14, (z - 14), 1.3)
            ten.flame(-12, -34, (z - 12), 1.3)
        }
    }

    func redSea(_ on: CGFloat) {
        if !(on != 0) {
            seven.rd(0, 0, 0, 84, 3, seven.flat(E.goldShine))
            seven.rd(0, 0, 3.1, 79, 6, water)
            for (x, y, l) in ([(-50, -22, 12), (-14, -50, 11), (24, -36, 12), (-52, 26, 10), (-20, 10, 14), (18, 4, 12), (-10, 54, 12), (34, 38, 12), (60, -6, 9)] as [(CGFloat, CGFloat, CGFloat)]) {
                box(x, y, 9.2, l, 1.4, 0.3, pearl)
            }
            return
        }
        seven.rd(0, 0, 0, 84, 3, seven.flat(E.goldShine))
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            let y: CGFloat = (-70 + (i * 20))
            let w: CGFloat = (([24, 37, 46, 50, 50, 46, 39, 24] as [CGFloat])[Int(i)] * 0.55)
            let x: CGFloat = (-22 - w)
            box(x, y, 3, w, 10, (30 + (i.truncatingRemainder(dividingBy: 2) * 5)), blue)
            box(-25, y, (33 + (i.truncatingRemainder(dividingBy: 2) * 5)), 4, 10, 6, white)
            box((-34 - (i.truncatingRemainder(dividingBy: 3) * 9)), (y + 2), (33.1 + (i.truncatingRemainder(dividingBy: 2) * 5)), 7, 1.4, 0.3, pearl)
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            box(0, (-70 + (i * 20)), 3, 20, 10, 0.8, (i.truncatingRemainder(dividingBy: 2) != 0 ? (E.stoneShade, E.stoneShade, E.goldShine) : seven.flat(E.wallTop)))
        }
        for (x, y) in ([(-8, -46), (7, -14), (-6, 22), (9, 52)] as [(CGFloat, CGFloat)]) {
            box(x, y, 3.9, 4, 3, 2, rock)
        }
        for i in stride(from: CGFloat(0), to: 8, by: 1) {
            let y: CGFloat = (-70 + (i * 20))
            let w: CGFloat = (([24, 37, 43, 43, 41, 36, 28, 19] as [CGFloat])[Int(i)] * 0.55)
            let x: CGFloat = (22 + w)
            box(x, y, 3, w, 10, (9 + (i.truncatingRemainder(dividingBy: 2) * 3)), blue)
            box(24, y, (12 + (i.truncatingRemainder(dividingBy: 2) * 3)), 4, 10, 4, white)
            box((38 + (i.truncatingRemainder(dividingBy: 3) * 9)), (y + 2), (12.1 + (i.truncatingRemainder(dividingBy: 2) * 3)), 7, 1.4, 0.3, pearl)
        }
    }

    func campTent(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat, _ c: Faces, _ s: Faces) {
        box(x, y, z, a, b, 5, c)
        box(x, y, (z + 5), a, b, 1, (c.0, c.1, c.0), h)
        for i in stride(from: CGFloat(1), to: 4, by: 1) {
            let t: CGFloat = (i / 4)
            box(x, ((y + (b * (1 - t))) + 0.4), (((z + 6) + (h * t)) - 1), a, 0.7, 2.4, s)
        }
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            let t: CGFloat = (i / 5)
            box(((x + a) + 0.4), y, (z + ((h * 0.13) * i)), 0.6, ((b * 0.42) * (1 - t)), (h * 0.14), hole)
        }
        box((x + a), y, ((z + h) + 4), 1.6, 1.6, 7, wood)
        box((x - a), y, ((z + h) + 4), 1.6, 1.6, 7, wood)
    }

    func acacia(_ n: CGFloat) {
        if (n < 2) {
            box(0, 0, 0, 5, 5, 44, wood)
            box(8, 0, 30, 7, 2.4, 4, wood)
            seven.rd(0, 0, 44, 26, 9, young)
            seven.rd(-2, -2, 53, 16, 7, young)
            return
        }
        box(0, 0, 0, 8, 8, 34, wood)
        for (i, j) in ([(-1, 0), (0, -1)] as [(CGFloat, CGFloat)]) {
            for k in stride(from: CGFloat(0), to: 4, by: 1) {
                box((i * (8 + (k * 7))), (j * (8 + (k * 7))), (34 + (k * 9)), 6, 6, 11, wood)
            }
        }
        box(0, 0, 34, 6, 6, 52, wood)
        for (i, j) in ([(1, 0), (0, 1)] as [(CGFloat, CGFloat)]) {
            for k in stride(from: CGFloat(0), to: 4, by: 1) {
                box((i * (8 + (k * 7))), (j * (8 + (k * 7))), (34 + (k * 9)), 6, 6, 11, wood)
            }
        }
        seven.rd(0, 0, 74, 60, 11, leaf)
        seven.rd(-3, -3, 85, 48, 10, leaf)
        seven.rd(-6, -6, 95, 26, 8, leaf)
    }

    func tablets(_ on: CGFloat, _ broken: CGFloat = 0) {
        vox(0, 0, 0, 5, 11, 8, { i, j in
            let d: CGFloat = hypot((i - 2), (j - 2))
            return ((d > 2.5) ? 0 : ((d > 1.5) ? 10 : 22))
        }, { k, i, j, _ in
            (((k + i) + j).truncatingRemainder(dividingBy: 3) != 0 ? rock : wall)
        })
        if broken != 0 {
            for (x, y, z, a, h) in ([(-20, 2, 22, 11, 20), (14, 2, 22, 11, 13), (-32, 34, 10, 10, 5), (4, 40, 10, 9, 5), (34, 22, 10, 8, 6), (24, 38, 8, 5, 4)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)]) {
                box(x, y, z, a, ((y > 10) ? 7 : 4), h, rock)
            }
            for (x, z) in ([(-20, 34), (-20, 27), (14, 28)] as [(CGFloat, CGFloat)]) {
                box(x, 6.2, z, 7, 0.5, 2.6, seven.flat(E.window))
            }
            return
        }
        for x in ([-15, 15] as [CGFloat]) {
            let c = (on != 0 ? (E.wallTop, E.stone, E.foam) : rock)
            box(x, 2, 22, 12.4, 4, 44, c)
            box(x, 2, 66, 9, 4, 6, c)
            box(x, 2, 72, 5, 4, 4, c)
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box(x, 6.2, (58 - (i * 8)), (8 - (i.truncatingRemainder(dividingBy: 2) * 2)), 0.5, 2.6, (on != 0 ? seven.flat(E.goldShade) : seven.flat(E.window)))
            }
        }
        if on != 0 {
            eleven.star(0, 0, 82, 1.6)
            eleven.star(-34, 0, 64, 0.8)
            eleven.star(34, 0, 60, 0.8)
        }
    }

    func gifts(_ n: CGFloat) {
        box(0, 0, 0, 50, 40, 2, ripe)
        box(0, 0, 2, 45, 35, 0.5, linen)
        box(-20, -16, 2.6, 15, 11, 16, wood)
        box(-20, -16, 18.6, 13, 9, 4, gold)
        for (x, y) in ([(14, -20), (30, -14)] as [(CGFloat, CGFloat)]) {
            seven.rd(x, y, 2.6, 8, 14, gold)
        }
        if (n > 1) {
            box(-20, -16, 22.6, 9, 6, 6, gold)
            seven.rd(14, -20, 16.7, 6, 9, gold)
            seven.rd(30, -14, 16.7, 6, 7, silver)
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                box(28, 14, (2.6 + (i * 7)), (13 - i), 10, 6.8, [red, ripe, blue, linen][Int(i)])
            }
            for i in stride(from: CGFloat(0), to: 3, by: 1) {
                box(-24, (14 + (i * 7)), 2.6, 20, 3, 6, woodL)
            }
            box(-24, 17, 8.6, 18, 5, 5, wood)
        } else {
            box(28, 14, 2.6, 13, 10, 7, red)
            box(28, 14, 9.6, 12, 10, 7, ripe)
            box(-22, 18, 2.6, 18, 3, 6, woodL)
        }
    }

    func drawExodus(_ sprite: CodeSprite) {
        switch sprite {
        case .sinai1:
            sinai(1)
        case .sinai2:
            sinai(2)
        case .sinai3:
            sinai(3)
        case .sinai4:
            sinai(4)
        case .sinai5:
            sinai(5)
        case .sinai6:
            sinai(6)
        case .sinai7:
            sinai(7)
        case .sinai8:
            sinai(8)
        case .sinai9:
            sinai(9)
        case .sinai10:
            sinai(10)
        case .redSea1:
            redSea(0)
        case .redSea2:
            redSea(1)
        case .desertTrail:
            let P = ([(-64, 30), (-54, 22), (-43, 15), (-31, 10), (-19, 6), (-7, 2), (5, -3), (17, -8), (29, -14), (41, -21), (52, -29), (62, -38)] as [(CGFloat, CGFloat)])
            for (x, y) in P {
                seven.rd(x, y, 0, 17, 1, seven.flat(E.goldShade))
            }
            for (x, y) in P {
                seven.rd(x, y, 1.2, 14, 0.3, seven.flat(E.wallTop))
            }
            for (index, (x, y)) in P.enumerated() {
                let i = CGFloat(index)
                if i.truncatingRemainder(dividingBy: 2) != 0 {
                    box((x + ((i.truncatingRemainder(dividingBy: 4) - 2) * 2)), (y + 4), 1.6, 3.4, 2.4, 1.4, rock)
                }
            }
        case .reedBasket:
            seven.rd(0, 0, 0, 60, 2, seven.flat(E.waterShine))
            seven.rd(0, 0, 2.1, 54, 0.4, seven.flat(E.water))
            for (x, y, h) in ([(-36, -14, 50), (-24, -28, 62), (-8, -36, 46), (14, -34, 56)] as [(CGFloat, CGFloat, CGFloat)]) {
                box(x, y, 2, 2, 2, h, leaf)
                box(x, y, (2 + h), 3.4, 3.4, 13, wood)
            }
            seven.rd(6, 8, 3, 28, 12, wood)
            seven.rd(6, 8, 15, 31, 5, gold)
            seven.rd(6, 8, 20.2, 25, 0, hole)
            box(2, 6, 20.4, 17, 12, 5, linen)
            box(-8, 6, 25.4, 6, 9, 3, white)
            box(8, 8, 25.4, 10, 11, 1.6, blue)
            for (x, y, h) in ([(-34, 34, 30), (-24, 42, 40)] as [(CGFloat, CGFloat, CGFloat)]) {
                box(x, y, 2, 2, 2, h, leaf)
                box(x, y, (2 + h), 3.2, 3.2, 10, wood)
            }
        case .burningBush:
            seven.rd(0, 0, 0, 58, 5, rock)
            for (i, j) in ([(-1, 0), (0, -1), (1, 0), (0, 1)] as [(CGFloat, CGFloat)]) {
                for k in stride(from: CGFloat(0), to: 3, by: 1) {
                    box((i * (6 + (k * 8))), (j * (6 + (k * 8))), (5 + (k * 9)), 3, 3, 13, dark)
                }
            }
            box(0, 0, 5, 5, 5, 42, dark)
            for (x, y, z, s) in eight.byDepth(([(-26, -8, 24, 17), (-8, -26, 24, 17), (24, -4, 22, 16), (-4, 24, 22, 16), (4, 4, 36, 20)] as [(CGFloat, CGFloat, CGFloat, CGFloat)]), coordinates: { ($0.0, $0.1) }) {
                seven.rd(x, y, z, s, 14, leaf)
            }
            ten.flame(-24, -6, 38, 1.7)
            ten.flame(-4, -22, 40, 1.9)
            ten.flame(24, -2, 36, 1.5)
            ten.flame(4, 4, 50, 2.7)
            ten.flame(-4, 26, 34, 1.4)
            box(38, 34, 5, 4, 7, 4, wood)
            box(28, 42, 5, 4, 7, 4, wood)
        case .passoverLamb:
            ten.lamb(-34, 2, 1.6)
            ten.lamb(38, 8, 1.25)
        case .cloudPillar:
            seven.rd(0, 0, 0, 40, 4, sandy)
            for i in stride(from: CGFloat(0), to: 8, by: 1) {
                let r: CGFloat = (17 + ([6, 2, 0, 2, 0, 3, 6, 10] as [CGFloat])[Int(i)])
                let o: CGFloat = ([0, 3, -2, 2, -3, 1, -1, 0] as [CGFloat])[Int(i)]
                seven.rd(o, -o, (4 + (i * 21)), r, 21.4, (i.truncatingRemainder(dividingBy: 2) != 0 ? white : linen))
            }
            for (x, z) in ([(-7, 18), (8, 46), (-5, 84), (7, 116)] as [(CGFloat, CGFloat)]) {
                box(x, 20, z, 3.6, 1, 15, gold)
                box(x, 21, (z + 3), 1.6, 0.6, 8, shine)
            }
            for (y, z) in ([(4, 32), (-6, 68), (5, 102)] as [(CGFloat, CGFloat)]) {
                box(20, y, z, 1, 3.6, 15, clay)
                box(21, y, (z + 3), 0.6, 1.6, 8, gold)
            }
        case .elimPalms:
            seven.rd(0, 0, 0, 82, 3, lawn)
            eleven.palmAt(-44, -34, 3, 1.15)
            eleven.palmAt(-2, -52, 3, 0.95)
            seven.rd(6, 8, 3, 46, 3, rock)
            seven.rd(6, 8, 6.2, 40, 0, seven.flat(E.water))
            for (x, y, l) in ([(-10, 0, 9), (18, 18, 10), (20, -8, 7)] as [(CGFloat, CGFloat, CGFloat)]) {
                box(x, y, 6.4, l, 1.3, 0.3, pearl)
            }
            eleven.palmAt(-46, 28, 3, 0.9)
            for (x, y) in ([(52, -22), (58, 6), (-6, 62)] as [(CGFloat, CGFloat)]) {
                box(x, y, 3, 6, 6, 10, leaf)
            }
        case .mannaGround:
            seven.rd(0, 0, 0, 56, 1.4, seven.flat(E.wallTop))
            for i in stride(from: CGFloat(0), to: 26, by: 1) {
                let x: CGFloat = ((i * 37).truncatingRemainder(dividingBy: 90) - 45)
                let y: CGFloat = ((i * 53).truncatingRemainder(dividingBy: 90) - 45)
                if ((abs(x) + abs(y)) < 66) {
                    box(x, y, 1.5, 3, 2.6, 1.6, pearl)
                }
            }
        case .waterRock:
            seven.rd(0, 0, 0, 66, 4, sandy)
            vox(-14, -14, 4, 5, 10, 11, { i, j in
                let d: CGFloat = hypot((i - 1.4), (j - 1.4))
                return ((d > 3.2) ? 0 : max(12, ((112 - (d * 34)) + (((i * 3) + (j * 5)).truncatingRemainder(dividingBy: 3) * 7))))
            }, { k, i, j, _ in
                (((k + (i * 2)) + j).truncatingRemainder(dividingBy: 4) != 0 ? granite : rock)
            })
            seven.rd(26, 30, 4, 28, 0.6, seven.flat(E.water))
            box(4, 37.4, 4, 5, 1, 40, water)
            box(4, 38.6, 6, 1.4, 0.4, 34, pearl)
            box(37, 2, 4, 1, 4, 28, water)
            for (x, y) in ([(20, 34), (36, 22)] as [(CGFloat, CGFloat)]) {
                box(x, y, 4.8, 7, 1.2, 0.3, pearl)
            }
        case .tentTan:
            campTent(0, 0, 0, 48, 34, 58, (E.goldDome, E.goldShade, E.goldShine), seven.flat(E.woodLight))
        case .tentLinen:
            campTent(0, 0, 0, 48, 34, 58, linen, seven.flat(E.roofLight))
        case .tentDark:
            campTent(0, 0, 0, 48, 34, 58, (E.woodLight, E.wood, E.goldDome), seven.flat(E.goldShine))
        case .meetingTent:
            seven.rd(0, 0, 0, 66, 3, sandy)
            campTent(0, 0, 3, 46, 36, 66, ripe, seven.flat(E.goldDome))
            for x in ([-46, 46] as [CGFloat]) {
                eleven.star(x, 0, 82, 0.9)
            }
            box(56, -20, 3, 2, 2, 60, wood)
            eleven.cloud(4, 0, 96, 0.95)
        case .lawTablets1:
            tablets(0)
        case .brokenTablets:
            tablets(0, 1)
        case .lawTablets2:
            tablets(1)
        case .twelvePillars:
            seven.rd(0, 0, 0, 74, 4, sandy)
            var L: [(CGFloat, CGFloat, CGFloat)] = []
            for i in stride(from: CGFloat(0), to: 12, by: 1) {
                let t: CGFloat = (((i / 12) * 6.283) + 0.26)
                L.append(((cos(t) * 54), (sin(t) * 54), i))
            }
            for (x, y, i) in eight.byDepth(L.filter { $0.0 + $0.1 <= 0 }, coordinates: { ($0.0, $0.1) }) {
                box(x, y, 4, 5, 5, (32 + (i.truncatingRemainder(dividingBy: 3) * 5)), (i.truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
            }
            box(0, 0, 4, 24, 20, 9, rock)
            box(0, 0, 13, 22, 18, 9, wall)
            box(0, 0, 22, 20, 16, 9, rock)
            ten.flame(0, 0, 31, 1.6)
            for (x, y, i) in eight.byDepth(L.filter { $0.0 + $0.1 > 0 }, coordinates: { ($0.0, $0.1) }) {
                box(x, y, 4, 5, 5, (30 + (i.truncatingRemainder(dividingBy: 3) * 5)), (i.truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
            }
        case .goldGifts1:
            gifts(1)
        case .goldGifts2:
            gifts(2)
        case .acaciaYoung:
            acacia(1)
        case .acaciaTree:
            acacia(2)
        default: break
        }
    }
}
