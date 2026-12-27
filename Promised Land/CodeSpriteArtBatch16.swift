import SwiftUI

/// Batch 16: Ezra, Nehemiah, Esther, Proverbs and Ecclesiastes.
/// This file holds the shared set-up, the helpers and the Ezra drawings.
struct BatchSixteenArt {
    typealias Faces = BatchSevenArt.Faces
    typealias E = Earthy
    typealias G = CGFloat
    let drawBox: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces, CGFloat) -> Void
    var seven: BatchSevenArt { BatchSevenArt(drawBox: drawBox) }
    var eight: BatchEightArt { BatchEightArt(drawBox: drawBox) }
    var nine: BatchNineArt { BatchNineArt(drawBox: drawBox) }
    var ten: BatchTenArt { BatchTenArt(drawBox: drawBox) }
    var six: BatchSixArt { BatchSixArt(drawBox: drawBox) }
    var eleven: BatchElevenArt { BatchElevenArt(drawBox: drawBox) }
    var twelve: BatchTwelveArt { BatchTwelveArt(drawBox: drawBox) }
    var fourteen: BatchFourteenArt { BatchFourteenArt(drawBox: drawBox) }
    var fifteen: BatchFifteenArt { BatchFifteenArt(drawBox: drawBox) }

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
    var red: Faces { seven.red }
    var woodL: Faces { seven.woodL }
    var young: Faces { seven.young }
    var bronze: Faces { seven.bronze }
    var soil: Faces { seven.soil }
    var peach: Faces { seven.peach }
    var tile: Faces { seven.tile }
    var white: Faces { nine.white }
    var silver: Faces { nine.silver }
    var ripe: Faces { nine.ripe }
    var lawn: Faces { eleven.lawn }
    var shine: Faces { eleven.shine }
    var pearl: Faces { eleven.pearl }
    var sandy: Faces { twelve.sandy }
    var blue: Faces { twelve.blue }
    var purple: Faces { fifteen.purple }
    var inkC: Faces { fifteen.inkC }

    // New in batch 16.
    var royalB: Faces { (E.water, E.sea, E.waterShine) }
    var hyrax: Faces { (E.woodLight, E.wood, E.goldShade) }
    var snowy: Faces { (E.foam, E.clothShade, E.foam) }

    // Calls into the helpers that are already in the app.
    func rd(_ x: G, _ y: G, _ z: G, _ r: G, _ h: G, _ c: Faces) { seven.rd(x, y, z, r, h, c) }
    func win(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ c: Faces? = nil) { seven.win(x, y, z, a, h, c ?? hole) }
    func winR(_ x: G, _ y: G, _ z: G, _ b: G, _ h: G, _ c: Faces? = nil) { seven.winR(x, y, z, b, h, c ?? hole) }
    func flat(_ c: Color) -> Faces { seven.flat(c) }
    func bricks(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G, _ rows: Int, _ n: Int) {
        seven.bricks(x, y, z, a, b, h, rows, n)
    }
    func garland(_ x: G, _ y: G, _ z: G, _ w: G, _ n: G) { seven.garland(x, y, z, w, n) }
    func disc(_ x: G, _ y: G, _ z: G, _ r: G, _ t: G, _ c: Faces) { seven.disc(x, y, z, r, t, c) }
    func pot(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces) { seven.pot(x, y, z, s, c) }
    func tiled(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ p: G) { seven.tiled(x, y, z, a, b, p) }
    func amphora(_ x: G, _ y: G, _ z: G, _ h: G, _ c: Faces) { seven.amphora(x, y, z, h, c) }
    func ringXZ(_ x: G, _ y: G, _ z: G, _ r: G, _ n: G, _ s: G, _ cs: [Faces]) { seven.ringXZ(x, y, z, r, n, s, cs) }
    func roundTop(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces) { seven.roundTop(x, y, z, s, c) }
    func thatch(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ p: G) { six.thatch(x, y, z, a, b, p) }
    func flame(_ x: G, _ y: G, _ z: G, _ s: G) { ten.flame(x, y, z, s) }
    func plant(_ x: G, _ y: G, _ z: G, _ c: Faces) { ten.plant(x, y, z, c) }
    func roofC(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ p: G, _ c: Faces, _ d: Color) {
        ten.roofC(x, y, z, a, b, p, c, d)
    }
    func star(_ x: G, _ y: G, _ z: G, _ s: G) { eleven.star(x, y, z, s) }
    func palmAt(_ x: G, _ y: G, _ z: G, _ s: G) { eleven.palmAt(x, y, z, s) }
    func sheafAt(_ x: G, _ y: G, _ z: G, _ s: G) { twelve.sheafAt(x, y, z, s) }
    func hornAt(_ x: G, _ y: G, _ z: G, _ s: G) { fourteen.hornAt(x, y, z, s) }
    func sack(_ x: G, _ y: G, _ z: G) { nine.sack(x, y, z) }
    typealias Piece = (G, G, () -> Void)
    func pile(_ pieces: [Piece]) { fourteen.pile(pieces) }
    func byDepth<T>(_ pieces: [T], _ coordinates: (T) -> (G, G)) -> [T] {
        eight.byDepth(pieces, coordinates: coordinates)
    }
    func vox(
        _ x: G, _ y: G, _ z: G, _ N: Int, _ c: G, _ L: G,
        _ hf: (G, G) -> G, _ cf: (G, G, G, Bool) -> Faces
    ) {
        twelve.vox(x, y, z, N, c, L, hf, cf)
    }
    func pane(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G, _ on: Bool) { fifteen.pane(x, y, z, a, h, on) }
    func paneR(_ x: G, _ y: G, _ z: G, _ b: G, _ h: G, _ on: Bool) { fifteen.paneR(x, y, z, b, h, on) }
    func home(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ h: G, _ k: G, _ on: Bool) {
        fifteen.home(x, y, z, a, b, h, k, on)
    }
    func flowerAt(_ x: G, _ y: G, _ z: G, _ c: Faces) { fifteen.flowerAt(x, y, z, c) }
    func cren(_ x: G, _ y: G, _ z: G, _ s: G = 4) { fifteen.cren(x, y, z, s) }

    // Plain loop counters and the JavaScript remainder.
    func idx(_ n: Int) -> [G] { (0..<max(0, n)).map { G($0) } }
    func idx(_ n: G) -> [G] { idx(Int(n)) }
    func rem(_ a: G, _ b: G) -> G { a.truncatingRemainder(dividingBy: b) }

    // MARK: Shared pieces

    /// A short timber mast with a pennant. c: cloth.
    func pennant(_ x: G, _ y: G, _ z: G, _ h: G, _ c: Faces) {
        box(x, y, z, 1.4, 1.4, h, wood)
        box(x + 8, y, z + h - 14, 7, 1, 12, c)
        box(x + 8, y + 1.2, z + h - 10, 2.4, 0.4, 4, c == gold ? clay : gold)
        box(x, y, z + h, 2.4, 2.4, 2.8, gold)
    }

    /// Two poles and planks standing against a wall that faces left.
    func scaffold(_ x: G, _ y: G, _ z: G, _ a: G, _ h: G) {
        for o in [-a, 0, a] {
            for q in [-5, 5] as [G] {
                box(x + o, y + q, z, 1.3, 1.3, h, wood)
            }
        }
        var k: G = 1
        while k * 22 < h {
            box(x, y, z + k * 22, a + 2, 6, 2, woodL)
            k += 1
        }
        for i in idx(Int(floor(h / 6))) {
            box(x - a * 0.5, y + 6.4, z + 3 + i * 6, 4, 1, 1.6, woodL)
        }
    }

    // MARK: Ezra: the second temple with the rebuilt altar in front, in nine steps

    /// Three rows of great stones, then one row of timber. m: how many times.
    func stoneTimber(_ x: G, _ y: G, _ z: G, _ a: G, _ b: G, _ m: G) {
        for i in idx(m) {
            bricks(x, y, z + i * 22, a, b, 18.6, 2, 5)
            box(x, y, z + i * 22 + 18.6, a + 0.7, b + 0.7, 3.4, wood)
        }
    }

    func stoneAltar(_ x: G, _ y: G, _ z: G, _ n: G) {
        let s: G = 1.22
        box(x, y, z, 20 * s, 18 * s, 7 * s, rock)
        for i in idx(4) {
            box(x + (-13.5 + i * 9) * s, y + 18.2 * s, z + 0.8, 4 * s, 0.5, 5.4 * s, rem(i, 2) != 0 ? wall : rock)
        }
        bricks(x, y, z + 7 * s, 16 * s, 14.5 * s, 17 * s, 2, 3)
        box(x, y, z + 24 * s, 18.4 * s, 16.8 * s, 3.4 * s, rock)
        for (i, j) in [(-1, -1), (1, -1), (-1, 1)] as [(G, G)] {
            box(x + i * 15.4 * s, y + j * 13.8 * s, z + 27.4 * s, 3 * s, 3 * s, 6 * s, wall)
        }
        for o in [-7, 0, 7] as [G] {
            box(x, y + o * s, z + 27.4 * s, 11 * s, 2.4 * s, 3.4 * s, wood)
        }
        flame(x, y, z + 31 * s, n > 4 ? 2.2 : 1.9)
        box(x + 15.4 * s, y + 13.8 * s, z + 27.4 * s, 3 * s, 3 * s, 6 * s, wall)
        for i in idx(5) {
            box(x + 22.6 * s + i * 5, y, z, 2.5, 10, (24 - i * 4.8) * s, rem(i, 2) != 0 ? wall : rock)
        }
    }

    func secondTemple(_ n: G) {
        box(0, 0, 0, 63, 63, 4, n > 5 ? lawn : sandy)
        if n > 1 { box(-3, 2, 4, 56, 57, 2, rock) }
        let z: G = 6, X: G = 0, Y: G = -28, a: G = 38, b: G = 26
        if n < 2 {
            let ruins: [(G, G, G, G, G, Faces)] = [
                (-44, -46, 10, 8, 30, wall), (-20, -50, 12, 7, 18, rock), (8, -48, 9, 9, 26, wall),
                (34, -44, 11, 8, 12, rock), (-48, -16, 8, 11, 20, rock), (-26, -20, 9, 7, 9, wall),
                (-2, -22, 12, 9, 14, rock), (26, -14, 9, 9, 8, wall), (48, -12, 7, 10, 16, rock),
                (-42, 18, 11, 8, 8, wall), (-14, 10, 8, 8, 10, rock), (12, 16, 13, 8, 7, wall),
                (40, 22, 9, 11, 11, rock), (-24, 42, 9, 8, 7, rock), (8, 44, 8, 7, 9, wall),
                (34, 50, 11, 6, 6, rock),
            ]
            for (x, y, w, d, h, c) in byDepth(ruins, { ($0.0, $0.1) }) {
                box(x, y, 4, w, d, h, c)
            }
            box(-2, -22, 18, 8, 6, 5, wall)
            box(-26, 2, 4, 18, 2.4, 3, dark)
            box(24, 34, 4, 3, 16, 3, dark)
            for (x, y) in [(-32, 30), (20, 0), (50, 44), (-52, 46)] as [(G, G)] {
                box(x, y, 4, 2, 2, 7, leaf)
            }
            return
        }
        // rooms along the back of the court
        if n > 7 {
            box(2, -59, 4, 58, 3, 30, wall)
            box(2, -59, 34, 59, 4, 3, rock)
            box(-59, -4, 4, 3, 56, 30, wall)
            box(-59, -4, 34, 4, 57, 3, rock)
        }
        if n < 3 {
            for (x, y, q) in [(-40, -40, 2), (-14, -44, 3), (14, -42, 2), (40, -40, 3), (42, -14, 2)] as [(G, G, Int)] {
                for k in idx(q) {
                    box(x, y, z + k * 8, 10 - k, 8 - k, 7.4, rem(k, 2) != 0 ? wall : rock)
                }
            }
            box(-14, -12, z, 16, 3, 3, woodL)
            box(-14, -6, z, 16, 3, 3, wood)
            box(-32, 36, z, 22, 20, 1.6, wall)
            return
        }
        // the house: great stones and timber
        box(X + 2, Y + 3, z, a + 4, b + 5, 5, rock)
        let Z: G = z + 5
        let m: G = n < 4 ? 0 : n < 5 ? 2 : 3
        if m == 0 {
            bricks(X, Y, Z, a, b, 11, 1, 5)
            box(X, Y, Z + 11, a - 6, b - 6, 0, flat(E.stoneShade))
            for (x, y) in [(36, 30), (48, 18)] as [(G, G)] {
                box(x, y, z, 8, 6, 8, wall)
            }
        } else {
            stoneTimber(X, Y, Z, a, b, m)
            if n < 5 {
                box(X, Y, Z + m * 22, a - 5, b - 5, 0, hole)
                win(X, Y + b + 0.8, Z, 10, 40, hole)
                scaffold(26, Y + b + 9, z, 14, 62)
                box(X - 20, Y + 4, Z + 44, 6, 5, 7, rock)
                box(X + 14, Y + 18, Z + 44, 7, 4, 7, wall)
            } else {
                let H: G = Z + 66
                let on = n > 5
                box(X, Y, H, a + 3, b + 3, 5, rock)
                box(X, Y, H + 5, a + 0.6, b + 0.6, 4, wall)
                box(X, Y, H + 9, a + 2.4, b + 2.4, 2.4, n > 7 ? gold : rock)
                box(X, Y, H + 11.4, a - 2, b - 2, 0.3, flat(E.wallTop))
                box(X, Y - 4, H + 11.7, a - 12, b - 12, 5, wall)
                box(X, Y - 4, H + 16.7, a - 10.6, b - 10.6, 2.4, n > 7 ? gold : rock)
                for o in [-28, 28] as [G] {
                    for q in [27, 49] as [G] {
                        pane(X + o, Y + b + 0.8, Z + q - 1, 3.4, 12, on)
                    }
                }
                for o in [-15, 3] as [G] {
                    for q in [27, 49] as [G] {
                        paneR(X + a + 0.8, Y + o, Z + q - 1, 3.2, 12, on)
                    }
                }
                // porch with its gold doors, facing the altar
                bricks(X, Y + b + 4, Z - 3, 18, 5, 82, 8, 2)
                box(X, Y + b + 4, Z + 79, 20, 7, 4, n > 7 ? gold : rock)
                for o in [-14, 0, 14] as [G] {
                    box(X + o, Y + b + 4, Z + 83, 4, 4, 6, wall)
                }
                win(X, Y + b + 9.8, Z - 3, 12, 52, rock)
                win(X, Y + b + 10.8, Z - 3, 9.6, 48, n > 6 ? gold : wood)
                for o in [-4.8, 4.8] as [G] {
                    for q in [4, 19, 34] as [G] {
                        win(X + o, Y + b + 11.4, Z - 3 + q, 3, 10, n > 6 ? shine : woodL)
                    }
                }
                for o in [-7, 7] as [G] {
                    pane(X + o, Y + b + 9.8, Z + 54, 2.8, 13, on)
                }
                if n > 6 { win(X, Y + b + 9.8, Z + 70, 12, 4, gold) }
            }
        }
        if n > 3 {
            for i in idx(3) {
                box(X, Y + b + 13 + i * 3.4, z, 16, 1.8, 7 - i * 2.2, rock)
            }
        }
        // rooms on the right side for the temple treasure
        if n > 5 {
            box(49, -24, z, 9, 24, 26, wall)
            box(49, -24, z + 26, 10.6, 25.6, 3.4, wood)
            box(49, -24, z + 29.4, 8.6, 23.6, 0.8, rock)
            for y in [-38, -24, -10] as [G] {
                paneR(58.8, y, z + 8, 3.6, 11, true)
            }
        }
        stoneAltar(-34, 33, z, n)
        if n > 6 { // gold and silver vessels
            box(34, 20, z, 14, 8, 9, wood)
            box(34, 20, z + 9, 15, 9, 1.4, purple)
            for (x, y, c) in [(24, 17, gold), (33, 17, silver), (42, 17, gold), (28, 24, silver), (38, 24, gold)] as [(G, G, Faces)] {
                rd(x, y, z + 10.4, 3.2, 3, c)
                rd(x, y, z + 13.4, 4, 4, c)
            }
        }
        if n > 8 {
            for (x, y, c) in [(14, 40, red), (28, 44, gold), (42, 44, ripe)] as [(G, G, Faces)] {
                plant(x, y, z, c)
            }
            garland(X, Y + b + 11.6, Z + 77, 16, 6)
            for x in [-2, -52] as [G] {
                box(x, 56, z, 3.4, 3.4, 18, rock)
                flame(x, 56, z + 18, 0.7)
            }
            star(X, Y + b + 4, Z + 89, 0.9)
        }
    }

    /// The road home from Babylon. k: 1 green at the edges.
    var HR: [(G, G)] {
        [(-64, -10), (-55, -6), (-46, -4), (-37, -4), (-28, -6), (-19, -9), (-10, -11), (-1, -11),
         (8, -9), (17, -5), (26, 0), (35, 5), (44, 8), (53, 10), (62, 10)]
    }

    func homeRoad(_ k: G) {
        for (x, y) in HR {
            rd(x, y, 0, 12, 1, k != 0 ? lawn : flat(E.goldShade))
        }
        for (x, y) in HR {
            rd(x, y, 1.1, 9.4, 0.3, flat(k != 0 ? E.wallTop : E.goldShine))
        }
        for (i, p) in HR.enumerated() {
            let (x, y) = p
            if i % 2 != 0 {
                box(x, y + G(i % 4 - 2) * 2, 1.5, 2.6, 1.6, 0.4, k != 0 ? rock : flat(E.goldDome))
            }
            if k != 0 && i % 4 == 1 {
                box(x + 3, y - 11, 1, 2, 2, 5, leaf)
            }
        }
    }

    /// Homes for the families who came back. n: 1 to 3.
    func returnHomes(_ n: G) {
        box(0, 0, 0, 63, 56, 3, n > 1 ? lawn : sandy)
        let L: [(G, G, G, G, G, G)] = [
            (-30, -28, 17, 15, 32, 1), (14, -32, 14, 13, 24, 0), (42, -10, 13, 14, 30, 2),
            (-34, 16, 14, 13, 24, 0), (6, 14, 14, 13, 28, 1),
        ]
        if n < 2 {
            home(L[0].0, L[0].1, 3, 17, 15, 32, 1, false)
            for (x, y) in [(14, -32), (34, -28)] as [(G, G)] {
                box(x, y, 3, 9, 7, 8, rock)
            }
            box(14, 2, 3, 18, 3, 3, woodL)
            box(16, 9, 3, 16, 3, 3, wood)
            sack(-26, 18, 3)
            return
        }
        for (x, y, a, b, h, k) in byDepth(Array(L.prefix(n > 2 ? 5 : 3)), { ($0.0, $0.1) }) {
            home(x, y, 3, a, b, h, k, n > 2)
        }
        if n > 2 {
            box(-30, -28, 38.6, 11, 9, 2, wood)
            plant(-24, -22, 38, red)
            box(34, 32, 3, 3, 3, 26, wood)
            rd(34, 32, 27, 15, 9, leaf)
            rd(34, 32, 36, 10, 7, leaf)
            for x in [-34, -10] as [G] {
                flowerAt(x, 42, 3, x < -20 ? gold : red)
            }
            pot(8, 42, 3, 0.6, tile)
        } else {
            pot(-24, 22, 3, 0.7, tile)
            pot(-4, 28, 3, 0.55, clay)
        }
    }

    /// King Cyrus's clay record, on a stand.
    func cyrusRecord() {
        rd(0, 0, 0, 40, 4, sandy)
        box(0, 0, 4, 30, 16, 5, rock)
        for x in [-22, 22] as [G] {
            box(x, 0, 9, 4, 10, 18, wood)
        }
        for i in idx(9) {
            let m = (i + 0.5) / 9 * 2 - 1
            let w = sqrt(1 - m * m) * 17
            box(0, 0, 18 + i * 3.8, 30 - abs(m) * 4, w, 4, peach)
            if i > 1 && i < 8 {
                for j in idx(6) {
                    if rem(i * 3 + j, 5) != 0 {
                        box(-20 + j * 8, w + 0.4, 19.4 + i * 3.8, 2.8, 0.3, 1.3, flat(E.woodDark))
                    }
                }
            }
        }
    }

    /// The gold and silver bowls that Cyrus gave back.
    func vesselChest() {
        rd(0, 0, 0, 56, 3, sandy)
        box(-14, -14, 3, 26, 15, 5, dark)
        box(-14, -14, 8, 24, 13, 16, wood)
        for x in [-32, -14, 4] as [G] {
            box(x, -0.4, 8, 2.4, 0.8, 16, gold)
        }
        box(-14, -14, 24, 22, 11, 2, purple)
        func V(_ x: G, _ y: G, _ z: G, _ s: G, _ c: Faces) {
            rd(x, y, z, 3 * s, 3 * s, c)
            rd(x, y, z + 3 * s, 6 * s, 5 * s, c)
            rd(x, y, z + 8 * s, 7 * s, 1.6 * s, c == gold ? shine : pearl)
        }
        V(-28, -14, 26, 1, gold)
        V(-13, -15, 26, 1.2, silver)
        V(2, -13, 26, 1, gold)
        let loose: [(G, G, G, Faces)] = [(24, -22, 1.3, silver), (32, 2, 1.2, gold), (-30, 22, 1.4, gold), (-6, 26, 1.2, silver), (16, 24, 1.4, gold)]
        for (x, y, s, c) in byDepth(loose, { ($0.0, $0.1) }) {
            V(x, y, 3, s, c)
        }
    }

    /// Cedar logs floated down the coast.
    func cedarRaft() {
        let log: Faces = (E.roofDark, E.woodDark, red.1)
        rd(0, 0, 0, 72, 3, flat(E.goldShine))
        rd(0, 0, 3.1, 66, 1.4, flat(E.water))
        for (x, y, l) in [(-34, -34, 9), (20, -44, 8), (-48, 10, 7), (44, 26, 8), (8, 48, 10)] as [(G, G, G)] {
            box(x, y, 4.6, l, 1.2, 0.3, pearl)
        }
        for i in idx(5) {
            let y = -22 + i * 11
            box(0, y, 4.6, 40, 5, 9, log)
            box(40.4, y, 6, 0.5, 3.4, 6.4, flat(E.goldDome))
        }
        for x in [-24, 22] as [G] {
            box(x, 0, 13.6, 3, 28, 2.4, woodL)
        }
        for i in idx(4) {
            box(-1, -15 + i * 11, 13.6, 30, 4.6, 8, log)
        }
        for i in idx(4) {
            box(29.4, -15 + i * 11, 15, 0.5, 3, 5.4, flat(E.goldDome))
        }
        box(-14, 0, 21.6, 2.4, 1.4, 34, wood)
        box(-6, 0, 42, 7, 1, 12, linen)
    }

    /// Tools left lying while the work is stopped.
    func idleTools() {
        rd(0, 0, 0, 52, 3, sandy)
        box(-10, -16, 3, 20, 11, 12, rock)
        box(-14, -18, 15, 12, 8, 10, wall)
        box(24, -4, 3, 9, 9, 8, wall)
        for (x, y, h) in [(-34, 2, 16), (-24, 10, 11), (12, -32, 18), (36, 8, 10), (2, 26, 14), (-10, 30, 9)] as [(G, G, G)] {
            box(x, y, 3, 1.8, 1.8, h, leaf)
            box(x + 4, y - 2, 3, 1.8, 1.8, h * 0.6, leaf)
        }
        box(6, 8, 3, 18, 1.6, 2, wood)
        box(-12, 8, 3, 4, 5, 5, silver)
        box(24, 8, 3, 1.6, 12, 2, woodL)
        rd(-22, 26, 3, 9, 8, wood)
        rd(-22, 26, 11.2, 7, 0, flat(E.stoneShade))
        flowerAt(18, 28, 3, red)
    }

    /// The people wait in the rain, under shelters in the square.
    func rainShelter() {
        box(0, 0, 0, 56, 48, 2, rock)
        box(0, 0, 2, 53, 45, 0.3, flat(E.wallTop))
        for (x, y) in [(-28, 26), (20, 30), (34, -20)] as [(G, G)] {
            rd(x, y, 2.4, 9, 0.2, flat(E.water))
        }
        func T(_ x: G, _ y: G, _ c: Faces) {
            for (i, j) in [(-14, -11), (14, -11)] as [(G, G)] {
                box(x + i, y + j, 2, 1.4, 1.4, 38, wood)
            }
            box(x, y, 2, 13, 9, 6, woodL)
            box(x, y, 8, 13, 9, 2, c)
            for (i, j) in [(-14, 11), (14, 11)] as [(G, G)] {
                box(x + i, y + j, 2, 1.4, 1.4, 32, wood)
            }
            box(x, y, 34, 17, 14, 2.4, linen, 9)
            box(x, y + 14.2, 31, 17, 0.6, 4, c)
        }
        T(-28, -22, red)
        T(14, -24, gold)
        T(-8, 10, purple)
        let drops: [(G, G, G)] = [(-44, -40, 70), (-20, -44, 84), (6, -40, 76), (30, -36, 88), (44, -10, 72), (-46, -8, 80), (0, -10, 90), (26, 10, 74), (-22, 18, 68)]
        for (x, y, z) in drops {
            box(x, y, z, 0.8, 0.8, 8, blue)
        }
    }

    func drawEzra(_ sprite: CodeSprite) {
        switch sprite {
        case .secondTemple1: secondTemple(1)
        case .secondTemple2: secondTemple(2)
        case .secondTemple3: secondTemple(3)
        case .secondTemple4: secondTemple(4)
        case .secondTemple5: secondTemple(5)
        case .secondTemple6: secondTemple(6)
        case .secondTemple7: secondTemple(7)
        case .secondTemple8: secondTemple(8)
        case .secondTemple9: secondTemple(9)
        case .homeRoad1: homeRoad(0)
        case .homeRoad2: homeRoad(1)
        case .returnHomes1: returnHomes(1)
        case .returnHomes2: returnHomes(2)
        case .returnHomes3: returnHomes(3)
        case .cyrusRecord: cyrusRecord()
        case .vesselChest: vesselChest()
        case .cedarRaft: cedarRaft()
        case .idleTools: idleTools()
        case .rainShelter: rainShelter()
        default: break
        }
    }
}
