import SwiftUI

/// Batch 17: Song of Songs, Jeremiah, Lamentations, Daniel and Hosea.
/// Geometry and drawing order follow reference/sprite-batch-17/mockup.html.
struct BatchSeventeenArt {
    typealias Faces = BatchSevenArt.Faces
    typealias E = Earthy
    typealias G = CGFloat
    let drawBox: (G, G, G, G, G, G, Faces, G) -> Void
    var six: BatchSixArt { BatchSixArt(drawBox: drawBox) }
    var seven: BatchSevenArt { BatchSevenArt(drawBox: drawBox) }
    var eight: BatchEightArt { BatchEightArt(drawBox: drawBox) }
    var nine: BatchNineArt { BatchNineArt(drawBox: drawBox) }
    var ten: BatchTenArt { BatchTenArt(drawBox: drawBox) }
    var eleven: BatchElevenArt { BatchElevenArt(drawBox: drawBox) }
    var twelve: BatchTwelveArt { BatchTwelveArt(drawBox: drawBox) }
    var thirteen: BatchThirteenArt { BatchThirteenArt(drawBox: drawBox) }
    var fourteen: BatchFourteenArt { BatchFourteenArt(drawBox: drawBox) }
    var fifteen: BatchFifteenArt { BatchFifteenArt(drawBox: drawBox) }
    var sixteen: BatchSixteenArt { BatchSixteenArt(drawBox: drawBox) }

    func box(_ u: G, _ v: G, _ z: G, _ a: G, _ b: G, _ h: G, _ c: Faces, _ pitch: G = 0) {
        drawBox(u, v, z, a, b, h, c, pitch)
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
    var red: Faces { seven.red }
    var grape: Faces { seven.grape }
    var tile: Faces { seven.tile }
    var young: Faces { seven.young }
    var peach: Faces { seven.peach }
    var soil: Faces { seven.soil }
    var bronze: Faces { seven.bronze }
    var woodL: Faces { seven.woodL }
    var white: Faces { nine.white }
    var silver: Faces { nine.silver }
    var iron: Faces { nine.iron }
    var ripe: Faces { nine.ripe }
    var lawn: Faces { eleven.lawn }
    var shine: Faces { eleven.shine }
    var pearl: Faces { eleven.pearl }
    var night: Faces { eleven.night }
    var sandy: Faces { twelve.sandy }
    var blue: Faces { twelve.blue }
    var terra: Faces { twelve.terra }
    var ash: Faces { twelve.ash }
    var purple: Faces { fifteen.purple }
    var inkC: Faces { fifteen.inkC }
    var royalB: Faces { sixteen.royalB }
    var cedarC: Faces { (E.roofDark, E.woodDark, seven.red.1) }
    var mud: Faces { (E.wood, E.woodDark, E.woodLight) }
    var coal: Faces { (E.woodDeep, E.window, E.woodDark) }

    func rd(_ x: G, _ y: G, _ z: G, _ r: G, _ h: G, _ c: Faces) { seven.rd(x, y, z, r, h, c) }
    func flat(_ c: Color) -> Faces { seven.flat(c) }
    func win(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ c: Faces? = nil) { seven.win(x, y, z, a, h, c ?? hole) }
    func winR(_ x: G, _ y: G, _ z: G, _ b: G, _ h: G, _ c: Faces? = nil) { seven.winR(x, y, z, b, h, c ?? hole) }
    func bricks(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G, _ rows: G, _ n: G) { seven.bricks(x, y, z, a, b, h, Int(rows), Int(n)) }
    func garland(_ x: G, _ y: G, _ z: G, _ w: G, _ n: G) { seven.garland(x, y, z, w, n) }
    func disc(_ x: G, _ y: G, _ z: G, _ r: G, _ t: G, _ c: Faces) { seven.disc(x, y, z, r, t, c) }
    func col(_ x: G, _ y: G, _ z: G, _ h: G, _ r: G = 3) { seven.col(x, y, z, h, r) }
    func pot(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces) { seven.pot(x, y, z, s, c) }
    func tiled(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ p: G) { seven.tiled(x, y, z, a, b, p) }
    func amphora(_ x: G, _ y: G, _ z: G, _ h: G, _ c: Faces) { seven.amphora(x, y, z, h, c) }
    func ringXZ(_ x: G, _ y: G, _ z: G, _ r: G, _ n: G, _ s: G, _ cs: [Faces]) { seven.ringXZ(x, y, z, r, n, s, cs) }
    func roundTop(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces) { seven.roundTop(x, y, z, s, c) }
    func thatch(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ p: G) { six.thatch(x, y, z, a, b, p) }
    func roll(_ x: G, _ y: G, _ z: G, _ a: G, _ c: Faces) { nine.roll(x, y, z, a, c) }
    func flame(_ x: G, _ y: G, _ z: G, _ s: G) { ten.flame(x, y, z, s) }
    func dove(_ x: G, _ y: G, _ z: G, _ s: G) { ten.dove(x, y, z, s) }
    func roofC(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ p: G, _ c: Faces, _ d: Color) { ten.roofC(x, y, z, a, b, p, c, d) }
    func fruitTree(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces) { eleven.fruitTree(x, y, z, s, c) }
    func cloud(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces? = nil) { eleven.cloud(x, y, z, s, c) }
    func star(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces? = nil) { eleven.star(x, y, z, s, c) }
    func palmAt(_ x: G, _ y: G, _ z: G, _ s: G) { eleven.palmAt(x, y, z, s) }
    func sheafAt(_ x: G, _ y: G, _ z: G, _ s: G) { twelve.sheafAt(x, y, z, s) }
    func lambAt(_ x: G, _ y: G, _ z: G, _ s: G) { twelve.lambAt(x, y, z, s) }
    func rows(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ m: G, _ k: G, _ t: G = 1) { twelve.rows(x, y, z, a, b, m, k, t) }
    func lyre(_ x: G, _ y: G, _ z: G, _ s: G) { thirteen.lyre(x, y, z, s, false) }
    typealias Piece = (G, G, () -> Void)
    func pile(_ pieces: [Piece]) { fourteen.pile(pieces) }
    func byDepth<T>(_ pieces: [T], _ coordinates: (T) -> (G, G)) -> [T] { eight.byDepth(pieces, coordinates: coordinates) }
    func pane(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ on: Bool) { fifteen.pane(x, y, z, a, h, on) }
    func paneR(_ x: G, _ y: G, _ z: G, _ b: G, _ h: G, _ on: Bool) { fifteen.paneR(x, y, z, b, h, on) }
    func home(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G, _ k: G, _ on: Bool) { fifteen.home(x, y, z, a, b, h, k, on) }
    func flowerAt(_ x: G, _ y: G, _ z: G, _ c: Faces) { fifteen.flowerAt(x, y, z, c) }
    func oxAt(_ x: G, _ y: G, _ z: G, _ d: G, _ s: G = 1) { fifteen.oxAt(x, y, z, d, s) }
    func pennant(_ x: G, _ y: G, _ z: G, _ h: G, _ c: Faces) { sixteen.pennant(x, y, z, h, c) }
    func merlon(_ x: G, _ y: G, _ z: G, _ c: Faces, _ d: Bool) { sixteen.merlon(x, y, z, c, d) }
    func glaze(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G) { sixteen.glaze(x, y, z, a, b, h) }
    func vox(_ x: G, _ y: G, _ z: G, _ n: G, _ c: G, _ l: G, _ hf: (G, G) -> G, _ cf: (G, G, G, Bool) -> Faces) {
        twelve.vox(x, y, z, Int(n), c, l, hf, cf)
    }
    func lilyAt(_ x: G, _ y: G, _ z: G, _ s: G = 1, _ c: Faces? = nil) {
        let c = c ?? white
        box(x, y, z, (1.5 * s), (1.5 * s), (9 * s), leaf)
        box(x, y, (z + (9 * s)), (3 * s), (3 * s), (3 * s), c)
        for (i, j) in [(-(1), 0), (0, -(1)), (1, 0), (0, 1)] as [(G, G)] {
            box((x + ((i * 4) * s)), (y + ((j * 4) * s)), (z + (11 * s)), (2.2 * s), (2.2 * s), (4 * s), c)
        }
        box(x, y, (z + (12 * s)), (1.6 * s), (1.6 * s), (3.4 * s), gold)
    }

    func vineRow(_ x: G, _ y: G, _ z: G, _ l: G, _ dir: String, _ k: G, _ s: G = 1) {
        let u: Bool = (dir == "u")
        func b(_ o: G, _ p: G, _ e: G, _ a: G, _ c: G, _ h: G, _ f: Faces) {
            if u {
                box((x + o), (y + p), (z + e), a, c, h, f)
            } else {
                box((x + p), (y + o), (z + e), c, a, h, f)
            }
        }
        let m: G = max(2, round((l / 9)))
        do {
            for i in stride(from: G(0), to: m, by: 1) {
                let o: G = ((-(l) + (l / m)) + (((i * 2) * l) / m))
                b(o, 0, 0, 1.5, 1.5, (20 * s), wood)
                if (k != 0) {
                    b(o, 0, (9 * s), ((l / m) * 0.86), 3.6, ((9 + ((i).truncatingRemainder(dividingBy: 2) * 3)) * s), leaf)
                }
                if (k > 1) {
                    for q in [-(0.4), 0.35] as [G] {
                        b((o + ((q * l) / m)), 4, (8 * s), 1.9, 1, (6 * s), ripe)
                    }
                }
            }
        }
        b(0, 0, (18 * s), l, 1, 1.6, wood)
        if (k != 0) {
            b(0, 0, (19.6 * s), (l * 0.9), 2.8, 3, young)
        }
    }

    func lockedGarden(_ n: G) {
        box(0, 0, 0, 63, 63, 4, lawn)
        box(0, 0, 4, 54, 54, 0.4, flat(E.bush))
        let z: G = 4.4
        let K: G = 57
        let H: G = ((n < 2) ? 10 : ((n < 3) ? 20 : 34))
        bricks(0, -(K), 4, 60, 4, H, round((H / 8)), 8)
        bricks(-(K), 0, 4, 4, 60, H, round((H / 8)), 8)
        if (n > 2) {
            box(0, -(K), (4 + H), 61, 5.4, 3.4, rock)
            box(-(K), 0, (4 + H), 5.4, 61, 3.4, rock)
        }
        if (n > 4) {
            for o in [-(18), 8, 36] as [G] {
                box(o, (-(K) + 4.8), 20, 9, 1, 20, leaf)
                box((o + 3), (-(K) + 5.8), 24, 2, 0.8, 5, red)
                box((-(K) + 4.8), o, 18, 1, 9, 22, leaf)
                box((-(K) + 5.8), (o + 3), 28, 0.8, 2, 5, red)
            }
        }
        if (n > 1) {
            do {
                for i in stride(from: G(0), to: 9, by: 1) {
                    box(0, (-(44) + (i * 12)), z, 7, 5.6, 0.5, (((i).truncatingRemainder(dividingBy: 2) != 0) ? rock : wall))
                    if (i != 4) {
                        box((-(44) + (i * 12)), 0, z, 5.6, 7, 0.5, (((i).truncatingRemainder(dividingBy: 2) != 0) ? rock : wall))
                    }
                }
            }
        }
        let X: G = -(30)
        let Y: G = -(30)
        box(X, Y, z, 22, 22, 5, rock)
        let Z: G = (z + 5)
        box((X - 17), (Y - 17), Z, 2.6, 2.6, 56, cedarC)
        box((X + 17), (Y - 17), Z, 2.6, 2.6, 56, cedarC)
        box((X - 17), (Y + 17), Z, 2.6, 2.6, 56, cedarC)
        if (n > 2) {
            box((X - 3), (Y - 3), Z, 12, 10, 6, wood)
            box((X - 3), (Y - 3), (Z + 6), 12, 10, 3, purple)
            box((X - 9), (Y - 3), (Z + 9), 3, 8, 5, linen)
        }
        box((X + 17), (Y + 17), Z, 2.6, 2.6, 56, cedarC)
        if (n < 2) {
            for o in [-(17), 17] as [G] {
                box(X, (Y + o), (Z + 56), 21, 2, 4, cedarC)
            }
            do {
                for i in stride(from: G(0), to: 4, by: 1) {
                    box(((X - 15) + (i * 10)), Y, (Z + 60), 1.8, 21, 2.6, woodL)
                }
            }
        } else {
            box(X, Y, (Z + 56), 22, 22, 4, cedarC)
            roofC(X, Y, (Z + 60), 23, 23, 14, purple, E.domeShade)
            if (n > 5) {
                box(X, (Y + 22.6), (Z + 46), 20, 1.4, 9, leaf)
                box((X + 22.6), Y, (Z + 46), 1.4, 20, 9, leaf)
                if (n > 6) {
                    for o in [-(14), -(5), 4, 13] as [G] {
                        box((X + o), (Y + 24), (Z + 39), 2.4, 1.4, 10, grape)
                        box((X + 24), (Y + o), (Z + 39), 1.4, 2.4, 10, grape)
                    }
                }
            }
            if (n > 7) {
                box(X, Y, (Z + 75), 9, 9, 12, wall)
                pane(X, (Y + 9.4), (Z + 77), 3, 7, (1 != 0))
                paneR((X + 9.4), Y, (Z + 77), 3, 7, (1 != 0))
                rd(X, Y, (Z + 87), 11, 3, rock)
                roundTop(X, Y, (Z + 90), 10, grape)
                box(X, Y, (Z + 104), 1.6, 1.6, 7, gold)
            }
        }
        func T(_ x: G, _ y: G, _ s: G) {
            if (n < 2) {
                box(x, y, z, 2, 2, 7, leaf)
            } else {
                if (n < 4) {
                    box(x, y, z, 2.6, 2.6, 14, wood)
                    rd(x, y, (z + 13), 10, 9, leaf)
                } else {
                    if (n < 6) {
                        box(x, y, z, 3.4, 3.4, 20, wood)
                        rd(x, y, (z + 18), (17 * s), 11, leaf)
                        rd(x, y, (z + 29), (12 * s), 9, leaf)
                        if (n > 4) {
                            for (i, j) in [(-(6), 17), (5, 17)] as [(G, G)] {
                                box((x + i), (y + (j * s)), (z + 22), 2.4, 0.8, 4, linen)
                                box((x + (j * s)), (y + i), (z + 23), 0.8, 2.4, 4, linen)
                            }
                        }
                    } else {
                        fruitTree(x, y, z, s, ((n > 6) ? clay : linen))
                    }
                }
            }
        }
        func bed(_ x: G, _ y: G, _ q: G) {
            box(x, y, z, 12, 12, 3, rock)
            box(x, y, (z + 3), 10, 10, 0.4, flat(E.goldShade))
            for (i, j) in [(-(6), -(6)), (6, -(6)), (-(6), 6), (6, 6)] as [(G, G)] {
                if (n > 4) {
                    lilyAt((x + i), (y + j), (z + 3.4), 1, (((((i + j) + q)).truncatingRemainder(dividingBy: 5) != 0) ? white : red))
                } else {
                    box((x + i), (y + j), (z + 3.4), 1.4, 1.4, 5, leaf)
                }
            }
        }
        func F() {
            if (n < 3) {
                return
            }
            rd(0, 0, z, 22, 7, rock)
            rd(0, 0, (z + 7), 23, 2.4, wall)
            rd(0, 0, (z + 9.6), 18.6, 0, flat(((n > 3) ? E.water : E.stoneShade)))
            box(0, 0, (z + 9), 4, 4, 16, wall)
            rd(0, 0, (z + 25), 12, 4, rock)
            if (n > 3) {
                rd(0, 0, (z + 29.2), 9.6, 0, flat(E.water))
                box(0, 0, (z + 28), 2.6, 2.6, 12, wall)
                rd(0, 0, (z + 40), 6, 3, gold)
                box(0, 0, (z + 43), 1.6, 1.6, 7, blue)
                for (i, j) in [(12.6, 0), (0, 12.6)] as [(G, G)] {
                    box(i, j, (z + 10), ((i != 0) ? 1 : 2.4), ((j != 0) ? 1 : 2.4), 17, blue)
                }
            }
        }
        pile([(32, -(34), { () -> Void in
            T(32, -(36), 0.86)
        })] + [(-(34), 32, { () -> Void in
            T(-(36), 32, 0.86)
        })] + [(0, 0, F)] + ((n > 2) ? [(34, 30, { () -> Void in
            bed(34, 20, 1)
        }), (20, 34, { () -> Void in
            bed(18, 36, 0)
        })] : []))
        if (n > 2) {
            let h: G = ((n > 3) ? 16 : 9)
            bricks(K, 0, 4, 4, 60, h, 2, 8)
            if (n > 3) {
                box(K, 0, (4 + h), 5, 61, 3, rock)
            }
            for x in [-(37), 37] as [G] {
                bricks(x, K, 4, 23, 4, h, 2, 4)
                if (n > 3) {
                    box(x, K, (4 + h), 23, 5, 3, rock)
                }
            }
            for x in [-(14), 14] as [G] {
                bricks(x, K, 4, 5, 6, ((n > 3) ? 42 : 20), ((n > 3) ? 5 : 2), 1)
                if (n > 3) {
                    box(x, K, 46, 6.4, 7.4, 4, rock)
                }
            }
            if (n > 3) {
                box(0, K, 4, 9, 2, 32, dark)
                for o in [-(4.6), 4.6] as [G] {
                    box(o, (K + 2.4), 5, 4, 0.6, 30, woodL)
                }
                for q in [10, 28] as [G] {
                    box(0, (K + 3.2), q, 9, 0.5, 2.6, bronze)
                }
                box(0, (K + 4), 17, 3.4, 1.2, 6, gold)
                box(0, (K + 5.4), 18.6, 0.9, 0.3, 2.6, hole)
                box(0, K, 36, 9.4, 4.6, 8, wall)
                box(0, K, 44, 9.4, 5, 3, rock)
            }
            if (n > 5) {
                box(0, K, 50, 20, 6, 5, leaf)
                for o in [-(14), -(5), 5, 14] as [G] {
                    box(o, (K + 6.4), 49, 2.6, 0.8, 5, (((o).truncatingRemainder(dividingBy: 2) != 0) ? red : linen))
                }
            }
            if (n > 7) {
                for x in [-(14), 14] as [G] {
                    flame(x, K, 55, 0.5)
                }
                for x in [-(46), -(28), 28, 46] as [G] {
                    box(x, (K + 4.8), 7, 6, 1, 11, leaf)
                    box(x, (K + 6), 11, 2, 0.6, 4, red)
                }
                dove(36, K, 23, 0.7)
            }
        }
    }

    func lilyMeadow(_ k: G) {
        let P: [(G, G)] = [(-(50), 8), (-(34), 12), (-(18), 10), (-(3), 3), (12, -(5)), (28, -(8)), (44, -(4))]
        rd(0, 0, 0, 82, 1.4, lawn)
        for (x, y) in P as [(G, G)] {
            rd(x, y, 1.5, 9, 0.3, flat(E.goldShine))
        }
        for (x, y, i) in byDepth([(-(40), -(28), 0), (-(20), -(40), 1), (6, -(34), 2), (30, -(38), 3), (-(30), -(8), 4), (-(6), -(16), 5), (52, -(24), 6), (-(46), 32, 7), (-(26), 36, 8), (-(6), 24, 9), (14, 18, 10), (34, 14, 11), (54, 20, 12), (-(8), 50, 13), (14, 42, 14), (36, 40, 15), (-(24), 54, 16), (20, 62, 17)], { ($0.0, $0.1) }) as [(G, G, G)] {
            if ((k < 1) || ((k < 2) && ((i).truncatingRemainder(dividingBy: 2) != 0))) {
                box(x, y, 1.4, 1.6, 1.6, 5, leaf)
            } else {
                lilyAt(x, y, 1.4, 1.1, (((i).truncatingRemainder(dividingBy: 4) == 2) ? peach : (((i).truncatingRemainder(dividingBy: 7) == 3) ? purple : white)))
            }
        }
    }

    func songVineyard(_ n: G) {
        box(0, 0, 0, 63, 50, 3, ((n > 1) ? lawn : sandy))
        let k: G = (n - 1)
        box(-(38), -(26), 3, 17, 15, 14, rock)
        for (i, j) in [(-(13), -(11)), (13, -(11)), (-(13), 11), (13, 11)] as [(G, G)] {
            box((-(38) + i), (-(26) + j), 17, 1.8, 1.8, 26, wood)
        }
        box(-(38), -(26), 17, 12, 10, 3, purple)
        thatch(-(38), -(26), 43, 19, 17, 12)
        do {
            for i in stride(from: G(0), to: 4, by: 1) {
                box(-(38), (-(8) + (i * 3)), 3, 5, 1.6, (12 - (i * 3)), woodL)
            }
        }
        for (x, y, l) in [(22, -(32), 34), (22, -(14), 34), (2, 6, 54), (2, 24, 54), (2, 42, 54)] as [(G, G, G)] {
            box(x, y, 3, (l + 3), 5, 1.4, soil)
            vineRow(x, y, 4.4, l, "u", k)
        }
    }

    func spiceHill(_ n: G) {
        rd(0, 0, 0, 76, 3, lawn)
        let C: [Faces] = [rock, wall, peach]
        for (r, z, x, y) in [(58, 3, -(4), -(4)), (44, 17, -(8), -(8)), (30, 31, -(12), -(12)), (17, 45, -(14), -(14))] as [(G, G, G, G)] {
            rd(x, y, z, r, 14, C[Int((round((z / 14))).truncatingRemainder(dividingBy: 3))])
            rd(x, y, (z + 14), (r - 1), 1, ((n > 1) ? lawn : flat(E.wallTop)))
        }
        for (x, y, z, c) in byDepth([(30, -(30), 18, red), (36, 2, 18, gold), (4, 36, 18, purple), (-(30), 30, 18, red), (20, -(22), 32, ripe), (20, 8, 32, gold), (-(6), 20, 32, red), (-(34), 14, 32, ripe)], { ($0.0, $0.1) }) as [(G, G, G, Faces)] {
            rd(x, y, z, 6, 6, leaf)
            if (n > 1) {
                rd(x, y, (z + 6), 4, 3, c)
                box(x, y, (z + 9), 1.4, 1.4, 3, ((c == gold) ? linen : gold))
            }
        }
        if (n > 1) {
            let X: G = -(14)
            let Y: G = -(14)
            let Z: G = 61
            func b(_ i: G, _ j: G, _ k: G, _ a: G, _ c: G, _ h: G, _ f: Faces) {
                box((X + i), (Y + j), (Z + k), a, c, h, f)
            }
            for i in [-(7), 6] as [G] {
                for j in [-(3), 3] as [G] {
                    b(i, j, 0, 1.2, 1.2, 14, dark)
                }
            }
            b(0, 0, 13, 10, 4.4, 9, wood)
            b(0, 4.5, 13, 8, 0.3, 3, linen)
            b(9, 0, 19, 2.6, 2.6, 12, wood)
            b(12, 0, 29, 5, 3, 6, wood)
            b(17, 0, 29, 1.2, 2.2, 3, dark)
            for j in [-(2), 2] as [G] {
                b(9, j, 35, 1, 1, 10, dark)
                b(7.6, j, 44, 1, 1, 5, dark)
            }
        }
    }

    func spiceTable() {
        rd(0, 0, 0, 48, 2, purple)
        for x in [-(24), 24] as [G] {
            for y in [-(12), 12] as [G] {
                box(x, y, 2, 2.4, 2.4, 18, wood)
            }
        }
        box(0, 0, 20, 30, 17, 4, woodL)
        pot(-(16), -(4), 24, 0.62, white)
        amphora(2, -(6), 24, 28, gold)
        box(18, -(4), 24, 6, 6, 9, ripe)
        box(18, -(4), 33, 7, 7, 2, gold)
        box(18, -(4), 35, 2, 2, 4, gold)
        for (x, c) in [(-(20), red), (-(8), gold), (4, leaf), (16, soil)] as [(G, Faces)] {
            rd(x, 10, 24, 4, 2, wood)
            rd(x, 10, 26, 3, 2.4, c)
        }
        rd(34, 28, 2, 8, 7, wood)
        for (i, j, c) in [(-(3), -(2), red), (3, 0, white), (0, 3, gold)] as [(G, G, Faces)] {
            box((34 + i), (28 + j), 9, 2.6, 2.6, 4, c)
        }
    }

    func littleFoxes() {
        rd(0, 0, 0, 58, 3, lawn)
        func fox(_ x: G, _ y: G, _ d: G, _ s: G) {
            func q(_ i: G, _ j: G, _ k: G, _ a: G, _ b: G, _ h: G, _ c: Faces) {
                if (d != 0) {
                    box((x + (j * s)), (y + (i * s)), (3 + (k * s)), (b * s), (a * s), (h * s), c)
                } else {
                    box((x + (i * s)), (y + (j * s)), (3 + (k * s)), (a * s), (b * s), (h * s), c)
                }
            }
            q(-(20), 0, 8, 8, 3, 5, tile)
            q(-(29), 0, 9, 2.4, 2.4, 4, linen)
            for i in [-(8), 8] as [G] {
                for j in [-(3), 3] as [G] {
                    q(i, j, 0, 1.7, 1.7, 8, dark)
                }
            }
            q(0, 0, 7, 12, 5, 9, tile)
            q(14, 0, 12, 5.4, 5.4, 10, tile)
            q(21, 0, 12, 3, 2.4, 4, linen)
            q(24.4, 0, 14, 0.8, 1, 1.6, hole)
            for j in [-(3.4), 3.4] as [G] {
                q(13, j, 22, 1.5, 1.7, 4.4, dark)
            }
            q(16, 5.5, 17, 0.8, 0.3, 1.8, hole)
        }
        box(-(30), -(34), 3, 2.4, 2.4, 34, wood)
        box(16, -(34), 3, 2.4, 2.4, 34, wood)
        box(-(7), -(34), 30, 28, 2, 2.6, wood)
        box(-(7), -(32), 18, 24, 4, 15, leaf)
        for x in [-(24), -(7), 10] as [G] {
            box(x, -(27), 12, 2.6, 1.6, 9, grape)
        }
        fox(4, -(10), 0, 1.05)
        fox(-(22), 24, 0, 1.05)
    }

    func weddingCarriage() {
        rd(0, 0, 0, 62, 2, sandy)
        for y in [-(22), 22] as [G] {
            box(0, y, 20, 58, 2, 3, woodL)
        }
        for x in [-(26), 26] as [G] {
            for y in [-(15), 15] as [G] {
                box(x, y, 2, 2.6, 2.6, 16, cedarC)
            }
        }
        box(0, 0, 18, 32, 18, 6, cedarC)
        box(0, 0, 24, 30, 16, 1.4, gold)
        for x in [-(28), 28] as [G] {
            box(x, -(14), 25, 2, 2, 38, silver)
        }
        box(-(6), 0, 25.4, 18, 13, 6, purple)
        box(-(24), 0, 25.4, 3, 14, 18, purple)
        for y in [-(6), 6] as [G] {
            box(-(15), y, 31.4, 4, 5, 5, red)
        }
        for x in [-(28), 28] as [G] {
            box(x, 14, 25, 2, 2, 38, silver)
        }
        box(0, 0, 63, 33, 19, 3, gold)
        roofC(0, 0, 66, 32, 18, 11, purple, E.domeShade)
        do {
            for i in stride(from: G(0), to: 8, by: 1) {
                box((-(28) + (i * 8)), 19.4, 57, 3.4, 0.6, 6, (((i).truncatingRemainder(dividingBy: 2) != 0) ? linen : red))
            }
        }
        do {
            for i in stride(from: G(0), to: 4, by: 1) {
                box(33.4, (-(13) + (i * 8.6)), 57, 0.6, 3.4, 6, (((i).truncatingRemainder(dividingBy: 2) != 0) ? linen : red))
            }
        }
    }

    func shieldTower() {
        rd(0, 0, 0, 50, 4, lawn)
        box(0, 0, 4, 32, 32, 7, rock)
        bricks(0, 0, 11, 26, 26, 88, 10, 3)
        for (q, o) in [(30, 0), (52, 1), (74, 0)] as [(G, G)] {
            box(0, 26.8, (q - 3), 25, 0.6, 2, wood)
            box(26.8, 0, (q - 3), 0.6, 25, 2, wood)
            for p in ((o != 0) ? [-(10), 10] : [-(18), 0, 18]) as [G] {
                let c: Faces = [gold, red, purple, royalB][Int((((p + 18) + q)).truncatingRemainder(dividingBy: 4))]
                disc(p, 27.4, (q - 1), 6, 1, c)
                disc(p, 28.6, (q + 2.6), 2.4, 0.5, shine)
                let k: G = 9
                do {
                    for i in stride(from: G(0), to: k, by: 1) {
                        let m: G = ((((i + 0.5) / k) * 2) - 1)
                        let w: G = (sqrt((1 - (m * m))) * 6)
                        box(27.4, p, ((q - 1) + ((i * 12) / k)), 1, w, ((12 / k) + 0.3), c)
                    }
                }
                box(28.6, p, (q + 3), 0.5, 2, 4, shine)
            }
        }
        win(0, 26.8, 11, 6, 15, dark)
        box(0, 0, 99, 30, 30, 5, rock)
        for (i, j) in byDepth([(-(26), -(26)), (0, -(26)), (26, -(26)), (-(26), 0), (-(26), 26), (26, 0), (0, 26), (26, 26)], { ($0.0, $0.1) }) as [(G, G)] {
            box(i, j, 104, 5, 5, 8, wall)
        }
        pennant(-(6), -(6), 104, 38, purple)
    }

    func doveRock() {
        rd(0, 0, 0, 56, 3, lawn)
        box(-(8), -(10), 3, 34, 28, 18, rock)
        box(-(14), -(14), 21, 26, 22, 18, wall)
        box(-(18), -(18), 39, 17, 15, 14, rock)
        for (x, y, z) in [(-(20), 18.6, 8), (8, 18.6, 7), (-(22), 8.6, 26)] as [(G, G, G)] {
            win(x, y, z, 6, 10, hole)
        }
        winR(26.6, -(14), 7, 7, 11, hole)
        winR(12.6, -(18), 25, 5, 10, hole)
        dove(-(20), -(18), 53, 0.95)
        dove(8, 22, 7, 0.8)
        dove(-(2), -(10), 39, 0.85)
        dove(32, 28, 3, 1)
        dove(38, -(2), 3, 0.85)
        for (x, y, c) in [(-(34), 32, red), (12, 42, gold)] as [(G, G, Faces)] {
            flowerAt(x, y, 3, c)
        }
    }

    func nutOrchard() {
        rd(0, 0, 0, 72, 3, lawn)
        func N(_ x: G, _ y: G, _ s: G) {
            box(x, y, 3, (4 * s), (4 * s), (26 * s), wood)
            rd(x, y, (3 + (22 * s)), (20 * s), (10 * s), leaf)
            rd(x, y, (3 + (32 * s)), (16 * s), (9 * s), young)
            rd(x, y, (3 + (41 * s)), (9 * s), (6 * s), leaf)
            for (i, k) in [(-(8), 24), (4, 28)] as [(G, G)] {
                box((x + (i * s)), (y + (20.4 * s)), (3 + (k * s)), (2.6 * s), 0.8, (5 * s), wood)
            }
            for (i, k) in [(-(6), 28), (6, 24)] as [(G, G)] {
                box((x + (20.4 * s)), (y + (i * s)), (3 + (k * s)), 0.8, (2.6 * s), (5 * s), wood)
            }
        }
        N(-(28), -(28), 1.05)
        N(26, -(26), 0.95)
        N(-(24), 26, 1)
        rd(28, 26, 3, 13, 8, wood)
        rd(28, 26, 11, 11, 3, soil)
        for (i, j) in [(-(5), -(4)), (4, -(5)), (0, 4), (7, 3)] as [(G, G)] {
            box((28 + i), (26 + j), 14, 2.6, 2.6, 3.4, woodL)
        }
        for (x, y) in [(2, 40), (12, 48), (48, 8)] as [(G, G)] {
            box(x, y, 3, 2.4, 2.4, 3, woodL)
        }
    }
}
