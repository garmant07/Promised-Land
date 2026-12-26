import SwiftUI

struct BatchFifteenArt {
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
    typealias G = CGFloat
    var twelve: BatchTwelveArt { BatchTwelveArt(drawBox: drawBox) }
    var ash: Faces { twelve.ash }
    var sandy: Faces { twelve.sandy }
    var blue: Faces { twelve.blue }
    var granite: Faces { twelve.granite }
    typealias Piece = (G, G, () -> Void)

    var thirteen: BatchThirteenArt { BatchThirteenArt(drawBox: drawBox) }
    var fourteen: BatchFourteenArt { BatchFourteenArt(drawBox: drawBox) }
    var purple: Faces { (E.dome, E.domeShade, E.domeShine) }
    var inkC: Faces { seven.flat(E.window) }

    func pane(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ on: Bool) {
        seven.win(x, y, z, a, h, hole)
        if on {
            seven.win(x, (y + 0.9), (z + 1.2), (a - 1), (h - 2.4), shine)
        }
    }

    func paneR(_ x: G, _ y: G, _ z: G, _ b: G, _ h: G, _ on: Bool) {
        seven.winR(x, y, z, b, h, hole)
        if on {
            seven.winR((x + 0.9), y, (z + 1.2), (b - 1), (h - 2.4), shine)
        }
    }

    func home(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G, _ k: G, _ on: Bool) {
        box(x, y, z, a, b, h, (k != 0 ? wall : linen))
        seven.win((x - (a * 0.35)), (y + b), z, (a * 0.26), (h * 0.5), hole)
        pane((x + (a * 0.45)), (y + b), (z + (h * 0.5)), (a * 0.2), (h * 0.26), on)
        paneR((x + a), y, (z + (h * 0.45)), (b * 0.24), (h * 0.3), on)
        box(x, y, (z + h), (a + 1.8), (b + 1.8), 3.6, ((k > 1) ? purple : (k != 0 ? clay : rock)))
        box(x, y, ((z + h) + 3.6), (a - 1.4), (b - 1.4), 0.8, rock)
    }

    func flowerAt(_ x: G, _ y: G, _ z: G, _ c: Faces) {
        box(x, y, z, 2.4, 2.4, 6, leaf)
        box(x, y, (z + 6), 5, 5, 4.6, c)
        box(x, y, (z + 10.6), 2.2, 2.2, 1.8, ((c == gold) ? linen : gold))
    }

    func cren(_ x: G, _ y: G, _ z: G, _ s: G = 4) {
        box(x, y, z, s, s, 6, wall)
    }

    func wallTower(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ on: Bool) {
        seven.bricks(x, y, z, a, a, h, Int(max(2, round((h / 9)))), Int(2))
        pane(x, ((y + a) + 0.6), (z + (h * 0.55)), 2.4, 9, on)
        paneR(((x + a) + 0.6), y, (z + (h * 0.55)), 2.4, 9, on)
        box(x, y, (z + h), (a + 2), (a + 2), 4, rock)
        for (i, j) in ([(-1, -1), (1, -1), (-1, 1), (1, 1)] as [(G, G)]) {
            cren((x + (i * (a - 1.6))), (y + (j * (a - 1.6))), ((z + h) + 4), (a * 0.36))
        }
    }

    func arkAt(_ x: G, _ y: G, _ z: G, _ s: G) {
        box(x, y, z, (24 * s), (12 * s), (20 * s), gold)
        for o in ([-16, 0, 16] as [G]) {
            box((x + (o * s)), (y + (12 * s)), (z + (4 * s)), (5 * s), 0.5, (12 * s), shine)
        }
        box(x, y, (z + (20 * s)), (26 * s), (14 * s), (3 * s), shine)
        for o in ([-16, 16] as [G]) {
            let d: G = ((o < 0) ? 1 : -1)
            box((x + (o * s)), y, (z + (23 * s)), (3.4 * s), (6 * s), (17 * s), gold)
            box((x + ((o + (d * 6)) * s)), y, (z + (35 * s)), (7 * s), (7 * s), (2.6 * s), shine)
            box((x + (o * s)), y, (z + (40 * s)), (2.6 * s), (3 * s), (5 * s), gold)
        }
        box(x, (y + (14.6 * s)), (z + (7 * s)), (38 * s), (1.4 * s), (2.6 * s), dark)
    }

    func davidCity(_ n: G) {
        let K: G = 55
        let H: G = ((n < 3) ? 0 : ((n < 4) ? 12 : 22))
        if (n < 2) {
            seven.rd(0, 0, 0, 84, 4, sandy)
            twelve.vox(-8, -8, 4, 7, 9, 8, { i, j in
                max(0, (round((((62 - (hypot((i - 2.3), (j - 2.3)) * 13)) + ((((i * 3) + (j * 5))).truncatingRemainder(dividingBy: 3) * 4)) / 8)) * 8))
            }, { k, i, j, t in
                ((t && (((i + j)).truncatingRemainder(dividingBy: 3) == 0)) ? lawn : (((((k * 2) + i) + j)).truncatingRemainder(dividingBy: 4) != 0 ? rock : sandy))
            })
            return
        }
        box(0, 0, 0, 63, 63, 4, ((n > 3) ? lawn : sandy))
        func T(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ g: Bool) {
            seven.bricks(x, y, z, a, a, h, Int(round((h / 8))), Int(round((a / 7))))
            box(x, y, (z + h), a, a, 2.4, (g ? lawn : rock))
        }
        if H != 0 {
            seven.bricks(0, -K, 4, 60, 5, H, Int(round((H / 9))), Int(6))
            seven.bricks(-K, 0, 4, 5, 60, H, Int(round((H / 9))), Int(6))
            if (n > 3) {
                for iIndex in 0..<Int(7) {
                    let i = G(iIndex)
                    cren((-42 + (i * 15)), -K, (4 + H))
                    cren(-K, (-42 + (i * 15)), (4 + H))
                }
            }
        }
        T(-6, -6, 4, 43, 18, (n > 3))
        T(-15, -15, 24.4, 30, 18, false)
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            box(-10, (38 + (i * 2.6)), 4, 8, 1.4, (17 - (i * 3.4)), rock)
        }
        for iIndex in 0..<Int(5) {
            let i = G(iIndex)
            box(-10, (16 + (i * 2.6)), 24.4, 7, 1.4, (17 - (i * 3.4)), rock)
        }
        var A: [Piece] = []
        func put(_ x: G, _ y: G, _ f: @escaping () -> Void) { A.append((x, y, f)) }
        let z1: G = 24.4
        let z2: G = 44.8
        if (n > 3) {
            put(-24, -24, {
                let h: G = ((n > 5) ? 28 : 26)
                box(-23, -24, z2, 20, 17, h, wall)
                for o in ([-14, 14] as [G]) {
                    box((-23 + o), -6, z2, 2, 2, h, wood)
                }
                seven.win(-23, -6.6, z2, 6, 19, dark)
                if (n > 5) {
                    seven.win(-23, -5.6, z2, 4, 16, ((n > 9) ? shine : gold))
                }
                for o in ([-11, 11] as [G]) {
                    pane((-23 + o), -6.6, (z2 + 11), 2.6, 9, (n > 8))
                }
                for o in ([-9, 7] as [G]) {
                    paneR(-2.6, (-24 + o), (z2 + 11), 2.6, 9, (n > 8))
                }
                box(-23, -24, (z2 + h), 23, 20, 3.4, wood)
                box(-23, -24, ((z2 + h) + 3.4), 21, 18, 1.6, rock)
                if (n < 6) {
                    for iIndex in 0..<Int(4) {
                        let i = G(iIndex)
                        box((-36 + (i * 8.6)), -24, ((z2 + h) + 5), 1.8, 17, 2.6, woodL)
                    }
                    return
                }
                let z: G = ((z2 + h) + 5)
                box(-27, -28, z, 15, 12.6, 24, wall)
                for o in ([-8, 0, 8] as [G]) {
                    pane((-27 + o), -15, (z + 7), 2.4, 10, (n > 8))
                }
                paneR(-11.6, -28, (z + 7), 3, 10, (n > 8))
                for o in ([-13, -4.4, 4.4, 13] as [G]) {
                    box((-27 + o), -14, z, 1.4, 1.4, 24, wood)
                }
                if (n < 9) {
                    box(-27, -28, (z + 24), 17, 14.6, 3.4, wood)
                    box(-27, -28, (z + 27.4), 15, 12.6, 1, rock)
                } else {
                    ten.roofC(-27, -28, (z + 24), 18, 16, 19, purple, E.domeShade)
                    for o in ([-1, 1] as [G]) {
                        box((-27 + (o * 18)), -28, (z + 44), 2.6, 2.6, 5, gold)
                    }
                }
                if (n > 8) {
                    box(-6, -10, z, 1.4, 1.4, 34, wood)
                    box(1, -10, (z + 17), 7, 0.9, 15, purple)
                    box(1, -9, (z + 22), 2.6, 0.4, 5, gold)
                }
            })
        }
        if (n > 4) {
            put(9, -18, {
                let x: G = 7
                let y: G = -20
                box(x, y, z2, 11, 15, 1, ripe)
                box(x, (y - 13), (z2 + 1), 10, 1, 17, linen)
                for (i, j) in ([(-9, -13), (9, -13), (-9, 13)] as [(G, G)]) {
                    box((x + i), (y + j), z2, 1.3, 1.3, 18, gold)
                }
                arkAt((x - 1), (y + 2), (z2 + 1), 0.3)
                box((x + 9), (y + 13), z2, 1.3, 1.3, 18, gold)
                box(x, y, (z2 + 18), 12, 16, 2, (E.sea, E.water, E.sea))
                box(x, y, (z2 + 20), 12, 16, 1, (E.cloth, E.clothShade, E.foam), 13)
                for iIndex in 0..<Int(5) {
                    let i = G(iIndex)
                    box(((x - 9.6) + (i * 4.8)), (y + 16.2), (z2 + 13), 2.2, 0.6, 6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : purple))
                }
                for iIndex in 0..<Int(6) {
                    let i = G(iIndex)
                    box((x + 12.2), ((y - 13) + (i * 5.2)), (z2 + 13), 0.6, 2.4, 6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? linen : purple))
                }
            })
        }
        let L = ([(27, -36, z1, 8, 9, 24, 1), (27, -14, z1, 8, 8, 18, 0), (-38, 25, z1, 8, 8, 22, 1), (-24, 26, z1, 6, 7, 15, 0), (27, 8, z1, 8, 9, 28, 1), (8, 27, z1, 8, 7, 20, 0), (28, 28, z1, 8, 8, 17, 1)] as [(G, G, G, G, G, G, G)])
        if (n > 6) {
            for (x,y,z,a,b,h,k) in L.prefix(n > 7 ? 7 : 4) {
                put(x + 14, y + 14) { home(x,y,z,a,b,h,k,n > 8) }
            }
        }
        if (n > 8) {
            for (x, y, z, c) in ([(-34, 6, z2, red), (-26, 9, z2, gold), (6, 8, z2, ripe)] as [(G, G, G, Faces)]) {
                put(x, y, {
                    flowerAt(x, y, z, c)
                })
            }
        }
        if (n > 9) {
            put(27, -2, {
                ten.plant(17, 18, z1, red)
            })
            for (x, y) in ([(-18, 6), (-2, 6)] as [(G, G)]) {
                put(x, y, {
                    box(x, y, z2, 2.4, 2.4, 9, rock)
                    ten.flame(x, y, (z2 + 9), 0.6)
                })
            }
        }
        if (n > 9) {
            for (x, y, s) in ([(44, -40, 1), (44, -8, 0.8), (-42, 45, 0.9)] as [(G, G, G)]) {
                put((x + 20), (y + 10), {
                    box(x, y, 4, 1.8, 1.8, (14 * s), wood)
                    seven.rd(x, y, (4 + (12 * s)), (8 * s), (7 * s), leaf)
                    seven.rd(x, y, (4 + (19 * s)), (5 * s), (5 * s), leaf)
                })
            }
        }
        fourteen.pile(A)
        if !(H != 0) {
            return
        }
        func seg(_ x: G, _ y: G, _ a: G, _ b: G) {
            seven.bricks(x, y, 4, a, b, H, Int(max(1, round((H / 9)))), Int(max(2, round((max(a, b) / 9)))))
        }
        if (n < 4) {
            seg(K, 0, 5, 58)
            seg(-32, K, 28, 5)
            seg(32, K, 28, 5)
            return
        }
        wallTower(K, -K, 4, 7, 46, (n > 8))
        seg(K, 0, 5, 46)
        for iIndex in 0..<Int(6) {
            let i = G(iIndex)
            cren(K, (-38 + (i * 15)), (4 + H))
        }
        wallTower(-K, K, 4, 7, 46, (n > 8))
        seg(-42, K, 5, 5)
        box(-10, K, 4, 13, 6, 30, rock)
        seven.win(-10, (K + 6.2), 4, 10.4, 27, hole)
        for o in ([-5, 5] as [G]) {
            seven.win((-10 + o), (K + 6.9), 4, 4.6, 25, ((n > 8) ? gold : wood))
            for q in ([5, 17] as [G]) {
                seven.win((-10 + o), (K + 7.4), (4 + q), 4.6, 1.6, ((n > 8) ? clay : bronze))
            }
        }
        box(-10, K, 34, 14, 7, 12, wall)
        box(-10, (K + 7.2), 37, 7, 0.4, 5, rock)
        for x in ([-19, -10, -1] as [G]) {
            cren(x, (K + 3), 46)
        }
        for x in ([-31, 11] as [G]) {
            wallTower(x, (K + 1), 4, 7, 46, (n > 8))
        }
        seg(32, K, 14, 5)
        for x in ([24, 38] as [G]) {
            cren(x, K, (4 + H))
        }
        wallTower(K, K, 4, 9, 50, (n > 8))
        if (n > 8) {
            for x in ([-31, 11] as [G]) {
                box(x, (K + 8.8), 16, 4, 0.6, 22, purple)
                box(x, (K + 9.6), 24, 2, 0.4, 5, gold)
            }
        }
        if (n > 9) {
            seven.garland(-10, (K + 8.4), 36, 10, 6)
            box(K, K, (59 + 4), 1.4, 1.4, 28, wood)
            box((K + 7), K, (59 + 16), 7, 1, 14, red)
            box((K + 7), (K + 1.2), (59 + 21), 2.4, 0.4, 5, gold)
        }
    }

    func gateRoad() {
        for iIndex in 0..<Int(9) {
            let i = G(iIndex)
            seven.rd((((i).truncatingRemainder(dividingBy: 3) - 1) * 1.4), (-54 + (i * 13.4)), 0, 14, 1, lawn)
        }
        for iIndex in 0..<Int(9) {
            let i = G(iIndex)
            seven.rd((((i).truncatingRemainder(dividingBy: 3) - 1) * 1.4), (-54 + (i * 13.4)), 1.2, 11, 0.3, seven.flat(E.goldShine))
        }
        for iIndex in 0..<Int(10) {
            let i = G(iIndex)
            box(-4, (-56 + (i * 12.4)), 1.6, 3.6, 4.4, 0.5, rock)
            box(4.6, (-50 + (i * 12.4)), 1.6, 3.4, 4.4, 0.5, ((i).truncatingRemainder(dividingBy: 2) != 0 ? wall : rock))
        }
    }

    func araunahFloor(_ k: G) {
        seven.rd(0, 0, 0, 84, 3, lawn)
        seven.rd(0, 0, 3, 76, 4, rock)
        seven.rd(0, 0, 7, 66, 1.4, seven.flat(E.goldShine))
        for iIndex in 0..<Int(12) {
            let i = G(iIndex)
            let t: G = ((i / 12) * 6.28)
            if ((cos(t) + sin(t)) < 0.2) {
                box((cos(t) * 69), (sin(t) * 69), 7, 7, 7, 6, ((i).truncatingRemainder(dividingBy: 2) != 0 ? rock : wall))
            }
        }
        if !(k != 0) {
            seven.rd(-18, -22, 8.4, 30, 8, gold)
            seven.rd(-18, -22, 16.4, 22, 8, gold)
            seven.rd(-18, -22, 24.4, 12, 7, gold)
            for (x, y) in ([(34, -26), (-30, 30)] as [(G, G)]) {
                twelve.sheafAt(x, y, 8.4, 0.8)
            }
            box(26, 26, 8.4, 18, 10, 3, wood)
            for o in ([-10, 0, 10] as [G]) {
                box((26 + o), 26, 11.4, 2, 10, 1.4, woodL)
            }
            box(48, 26, 9, 6, 1.4, 2, wood)
            return
        }
        seven.rd(-32, -34, 8.4, 20, 7, gold)
        seven.rd(-32, -34, 15.4, 12, 6, gold)
        twelve.sheafAt(38, -32, 8.4, 0.8)
        box(4, 4, 8.4, 30, 30, 6, rock)
        seven.bricks(4, 4, 14.4, 23, 23, 22, Int(3), Int(3))
        box(4, 4, 36.4, 26, 26, 4, rock)
        for (i, j) in ([(-1, -1), (1, -1), (-1, 1)] as [(G, G)]) {
            box((4 + (i * 21)), (4 + (j * 21)), 40.4, 4, 4, 6, wall)
        }
        for o in ([-9, 0, 9] as [G]) {
            box(4, (4 + o), 40.4, 17, 3, 4, wood)
        }
        for o in ([-9, 9] as [G]) {
            box((4 + o), 4, 44.4, 3, 16, 4, woodL)
        }
        ten.flame(4, 4, 48, 2)
        box(25, 25, 40.4, 4, 4, 6, wall)
        for iIndex in 0..<Int(3) {
            let i = G(iIndex)
            box(4, (40 - (i * 4)), 8.4, 9, 2.4, (5 + (i * 5)), rock)
        }
    }

    func goldShields() {
        box(0, 0, 0, 48, 16, 4, wood)
        for x in ([-44, 44] as [G]) {
            box(x, 0, 4, 3, 3, 56, wood)
        }
        for z in ([26, 54] as [G]) {
            box(0, 0, z, 46, 2, 4, woodL)
        }
        for (x, z) in ([(-26, 34), (0, 34), (26, 34), (-13, 6), (13, 6)] as [(G, G)]) {
            seven.disc(x, 4, z, 12, 1.4, gold)
            seven.disc(x, 5.6, (z + 4), 8, 1, shine)
            box(x, 7, (z + 10), 2.6, 1, 4, clay)
        }
    }

    func kingsTable() {
        box(0, 0, 0, 56, 42, 1.4, ripe)
        box(0, 0, 1.4, 52, 38, 0.3, seven.flat(E.domeShine))
        for x in ([-28, 0, 28] as [G]) {
            box(x, -24, 1.7, 7, 6, 9, wood)
            box(x, -24, 10.7, 7.4, 6.4, 3, (x != 0 ? red : purple))
        }
        box(0, -31, 1.7, 9, 2, 30, gold)
        for x in ([-34, 34] as [G]) {
            box(x, 0, 1.7, 3, 11, 15, wood)
        }
        box(0, 0, 16, 42, 14, 3, woodL)
        box(0, 0, 19, 40, 12.4, 1, linen)
        box(0, 0, 20, 12, 12.6, 0.4, purple)
        for (x, c) in ([(-28, gold), (24, gold)] as [(G, Faces)]) {
            seven.rd(x, 0, 20, 8, 3, wood)
            seven.rd(x, 0, 23, 6, 4, c)
        }
        seven.rd(0, 0, 20.4, 8, 4, clay)
        for (i, j) in ([(-3, 0), (3, 2), (1, -4)] as [(G, G)]) {
            box(i, j, 24, 2.6, 2.6, 4, ripe)
        }
        for x in ([-14, 14] as [G]) {
            box(x, 4, 20, 2, 2, 7, gold)
        }
        for x in ([-22, 22] as [G]) {
            box(x, 26, 1.7, 7, 6, 9, wood)
            box(x, 26, 10.7, 7.4, 6.4, 3, gold)
        }
    }

    func drawSecondSamuel(_ sprite: CodeSprite) {
        switch sprite {
            case .davidCity1: davidCity(1)
            case .davidCity2: davidCity(2)
            case .davidCity3: davidCity(3)
            case .davidCity4: davidCity(4)
            case .davidCity5: davidCity(5)
            case .davidCity6: davidCity(6)
            case .davidCity7: davidCity(7)
            case .davidCity8: davidCity(8)
            case .davidCity9: davidCity(9)
            case .davidCity10: davidCity(10)
            case .gateRoad: gateRoad()
            case .araunahFloor1: araunahFloor(0)
            case .araunahFloor2: araunahFloor(1)
            case .goldShields: goldShields()
            case .kingsTable: kingsTable()
            default: break
        }
    }
}
