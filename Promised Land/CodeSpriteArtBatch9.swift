import SwiftUI

struct BatchNineArt {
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
    var tile: Faces { seven.tile }
    var soil: Faces { seven.soil }
    var ripe: Faces { seven.grape }
    var stoneF: Faces { seven.flat(E.stoneShade) }


    var peach: Faces { seven.peach }
    let white: Faces = (E.cloth, E.clothShade, E.foam)
    let silver: Faces = (E.water, E.sea, E.waterShine)
    let iron: Faces = (E.window, E.woodDeep, E.woodDark)
    let flatTop: Faces = (E.stoneShade, E.woodLight, E.stoneShade)

    func sack(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        box(x, y, z, 12, 11, 22, linen)
        box(x, y, z + 22, 6, 6, 4, wood)
        box(x, y, z + 26, 8, 8, 5, linen)
    }

    func draw(_ sprite: CodeSprite) {
        switch sprite {
            case .scrollRoom1: scrollRoom1()
            case .scrollRoom2: scrollRoom2()
            case .scrollRoom3: scrollRoom3()
            case .tileFloor: tileFloor()
            case .cloakPeg: cloakPeg()
            case .uprightScroll: uprightScroll()
            case .vesselShelf: vesselShelf()
            case .scrollJars: scrollJars()
            case .bookTable: bookTable()
            case .brazier: brazier()
            case .creteVillage1: creteVillage1()
            case .creteVillage2: creteVillage2()
            case .creteVillage3: creteVillage3()
            case .creteBay: creteBay()
            case .stonePier: stonePier()
            case .elderChairs: elderChairs()
            case .olivePress: olivePress()
            case .creteJars: creteJars()
            case .goat: goat()
            case .washPool: washPool()
            case .welcomeHouse: welcomeHouse()
            case .welcomePath: welcomePath()
            case .guestBed: guestBed()
            case .footWash: footWash()
            case .welcomeTable: welcomeTable()
            case .sealedLetter: sealedLetter()
            case .brotherBench: brotherBench()
            case .faithHall1: faithHall1()
            case .faithHall2: faithHall2()
            case .faithHall3: faithHall3()
            case .faithHall4: faithHall4()
            case .mosaicCourt: mosaicCourt()
            case .anchorStand: anchorStand()
            case .arkBanner: arkBanner()
            case .starBanner: starBanner()
            case .seaBanner: seaBanner()
            case .wallBanner: wallBanner()
            case .crownStand: crownStand()
            case .restSeat: restSeat()
            case .milkTable: milkTable()
            case .titheBaskets: titheBaskets()
            case .incenseAltar: incenseAltar()
            case .openCurtain: openCurtain()
            case .finishLine: finishLine()
            case .wellHouse1: wellHouse1()
            case .wellHouse2: wellHouse2()
            case .wellHouse3: wellHouse3()
            case .gardenChannels: gardenChannels()
            case .herbBeds1: herbBeds1()
            case .herbBeds2: herbBeds2()
            case .careBaskets: careBaskets()
            case .shipRudder: shipRudder()
            case .rainCistern: rainCistern()
            case .gardenArbor: gardenArbor()
            default: break
        }
    }

    func book(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ c: Faces) {
        box(x, y, z, a, b, 1.8, c)
        box(x, y, (z + 1.8), (a - 1.4), (b - 1.2), 5, linen)
        box(x, y, (z + 6.8), a, b, 1.8, c)
    }

    func roll(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ c: Faces) {
        box(x, y, z, a, 4, 7, linen)
        box((x + (a * 0.2)), y, z, 2, 4.4, 7.4, c)
    }

    func room(_ n: CGFloat) {
        let H: CGFloat = ((n > 1) ? 104 : 72)
        let R: CGFloat = ((n > 1) ? 4 : 3)
        box(0, 0, 0, 66, 60, 6, rock)
        box(-60, -9, 6, 5, 50, H, wall)
        box(4, -54, 6, 60, 5, H, wall)
        seven.winR(-55, 20, 34, 10, 26, ((n > 1) ? lit : hole))
        box(-54, 20, 31, 2, 12, 3, wood)
        box(8, -45, 6, 50, 4, ((R * 21) + 5), wood)
        for r in stride(from: CGFloat(0), to: R, by: 1) {
            for i in stride(from: CGFloat(0), to: 6, by: 1) {
                let x: CGFloat = (-32 + (i * 16))
                let z: CGFloat = (10 + (r * 21))
                seven.win(x, -41, z, 6.6, 17)
                if ((n > 1) || (CGFloat(Int(((i * 2) + r)) % 3) == 0)) {
                    box((x - 3.4), -40, z, 2.6, 0.8, 6, linen)
                    box((x + 2.6), -40, z, 2.6, 0.8, 6, (CGFloat(Int((i + r)) % 3) != 0 ? gold : clay))
                    if (n > 1) {
                        box((x - 0.4), -40, (z + 6), 2.6, 0.8, 6, (CGFloat(Int((i + r)) % 2) != 0 ? linen : grape))
                    }
                }
            }
        }
        if (n < 2) {
            box(-30, -8, 6, 12, 10, 16, wood)
            box(-30, -8, 22, 13.5, 11.5, 3, gold)
            box(14, 10, 6, 20, 9, 5, woodL)
            box(18, 12, 11, 18, 9, 5, wood)
            return
        }
        for x in [22, 36] as [CGFloat] {
            box(x, -34, 6, 1.6, 1.6, 80, woodL)
        }
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            box(29, -34, (15 + (i * 10.5)), 7, 1.4, 2, woodL)
        }
        box(-8, 8, 6, 40, 26, 1.4, grape)
        box(-8, 8, 7.4, 35, 21, 0.5, linen)
        box(-8, 8, 7.9, 31, 17, 0.4, grape)
        for x in [-32, 12] as [CGFloat] {
            box(x, 2, 8, 3, 10, 20, wood)
        }
        box(-10, 2, 28, 30, 14, 4, woodL)
        box(-12, 2, 32, 14, 8, 1.4, linen)
        for x in [-27, 3] as [CGFloat] {
            box(x, 2, 32, 2.6, 9, 5, linen)
        }
        book(12, 0, 32, 6, 7, clay)
        box(-10, 30, 8, 9, 7, 13, wood)
        box(-10, 30, 21, 10, 8, 3, clay)
        if (n > 2) {
            box(60, -7, 6, 3, 3, H, wood)
            box(0, -32, (H + 6), 66, 29, 6, rock)
            box(-1, -32, (H + 12), 66, 31, 5, clay)
            box(0, -32, (H + 17), 63, 26, 1, wall)
            seven.roman(-26, -34, (H + 18), 28, 18, 38, 18, lit)
            for (x, y) in [(20, -50), (56, -50), (20, -12)] as [(CGFloat, CGFloat)] {
                box(x, y, (H + 18), 2, 2, 32, wood)
            }
            box(38, -34, (H + 18), 11, 8, 8, wood)
            box(38, -34, (H + 26), 12, 9, 3, grape)
            box(56, -12, (H + 18), 2, 2, 32, wood)
            for i in stride(from: CGFloat(0), to: 5, by: 1) {
                box((20 + (i * 9.2)), -31, (H + 50), 4.6, 22, 4, (CGFloat(Int(i) % 2) != 0 ? linen : grape))
            }
            box(6, -8, 72, 1, 1, (H - 66), wood)
            box(6, -8, 60, 6, 6, 12, lit)
            box(6, -8, 72, 7, 7, 3, clay)
            box(52, 40, 6, 8, 8, 12, clay)
            box(52, 40, 18, 10, 10, 14, leaf)
            box(52, 40, 32, 6, 6, 7, ripe)
        }
    }

    func jarTall(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: Faces, _ band: Faces) {
        for (r, h, d, k) in [(9, 8, 0, c), (14, 10, 8, c), (18, 8, 18, band), (20, 16, 26, c), (19, 6, 42, band), (17, 12, 48, c), (12, 6, 60, c), (15, 5, 66, band)] as [(CGFloat, CGFloat, CGFloat, Faces)] {
            seven.rd(x, y, (d * s), (r * s), (h * s), k)
        }
        seven.rd(x, y, (71.1 * s), (10 * s), 0, hole)
    }

    func basket(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ c: Color) {
        seven.rd(x, y, 0, (20 * s), (9 * s), wood)
        seven.rd(x, y, (9 * s), (24 * s), (10 * s), gold)
        seven.rd(x, y, (19 * s), (26 * s), (4 * s), wood)
        seven.rd(x, y, (23.1 * s), (22 * s), 0, seven.flat(c))
    }

    func scrollRoom1() {
        room(1)
    }

    func scrollRoom2() {
        room(2)
    }

    func scrollRoom3() {
        room(3)
    }

    func tileFloor() {
        box(0, 0, 0, 63, 63, 2, (E.stoneShade, E.stoneShade, E.wallTop))
        for i in stride(from: CGFloat(0), to: 7, by: 1) {
            for j in stride(from: CGFloat(0), to: 7, by: 1) {
                let e = ((CGFloat(Int(i) % 6) == 0) || (CGFloat(Int(j) % 6) == 0))
                box((-51 + (i * 17)), (-51 + (j * 17)), 2, 8, 8, 0.5, (e ? seven.flat((CGFloat(Int((i + j)) % 2) != 0 ? red.2 : E.stone)) : (CGFloat(Int((i + j)) % 2) != 0 ? rock : seven.flat(E.goldShine))))
            }
        }
        box(0, 0, 2.6, 14, 14, 0.4, seven.flat(red.0))
        box(0, 0, 3, 9, 9, 0.4, rock)
    }

    func cloakPeg() {
        for x in [-58, 58] as [CGFloat] {
            box(x, -14, 0, 6, 14, 6, wood)
            box(x, -14, 6, 4.4, 4.4, 122, wood)
        }
        box(0, -14, 112, 64, 4, 12, wood)
        box(0, -14, 124, 68, 7, 5, woodL)
        for x in [-40, 0, 42] as [CGFloat] {
            box(x, -7, 117, 2.4, 6, 4, gold)
        }
        box(0, -6, 26, 30, 8, 46, tile)
        box(0, -6, 72, 27, 7.4, 18, tile)
        box(0, -6, 90, 22, 7, 9, tile)
        box(0, -6, 99, 11, 6.4, 16, tile)
        box(0, 2.4, 26, 5, 0.5, 64, linen)
        for x in [-22, -13, 13, 22] as [CGFloat] {
            box(x, 2.4, 32, 1.3, 0.4, (40 - (abs(x) * 0.4)), seven.flat(E.roofDark))
        }
        box(0, 2.6, 26, 30.4, 0.6, 5, gold)
        box(0, 1.8, 88, 7, 1.6, 6, gold)
        box(0, 0.8, 101, 7, 0.5, 9, hole)
        box(-41, -6, 78, 9, 4, 24, wood)
        box(-41, -1.8, 86, 9.6, 1, 16, dark)
        box(-41, -6, 102, 1.2, 1.2, 16, wood)
        box(-41, -0.8, 90, 2, 0.6, 4, gold)
        box(43, -6, 66, 6, 2.4, 52, grape)
        for z in [72, 80] as [CGFloat] {
            box(43, -3.4, z, 6, 0.4, 4, linen)
        }
        box(0, 36, 0, 46, 13, 4, wood)
        for x in [-36, 36] as [CGFloat] {
            box(x, 36, 4, 4, 11, 5, wood)
        }
        box(0, 36, 9, 48, 14, 4, woodL)
        book(-32, 36, 13, 11, 10, clay)
        book(-31, 35, 21.6, 10, 9, ripe)
        for y in [29, 40] as [CGFloat] {
            roll(3, y, 13, 15, clay)
        }
        roll(3, 35, 20, 15, clay)
        book(34, 36, 13, 10, 10, dark)
    }

    func uprightScroll() {
        seven.rd(0, 0, 0, 58, 6, rock)
        box(0, 0, 6, 48, 16, 8, wood)
        for x in [-42, 42] as [CGFloat] {
            box(x, 0, 14, 3, 3, 128, wood)
        }
        seven.rd(-42, 0, 22, 8, 104, linen)
        box(0, 1, 26, 36, 1.4, 96, linen)
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            for x in [-16, 16] as [CGFloat] {
                box(x, 2.6, (34 + (i * 9)), (12 - CGFloat(Int(((i * 3) + x)) % 4)), 0.4, 2.6, seven.flat(((i == 8) ? E.roofDark : E.wood)))
            }
        }
        box(0, 2.6, 30, 0.7, 0.4, 86, seven.flat(E.clothShade))
        seven.rd(42, 0, 22, 8, 104, linen)
        for x in [-42, 42] as [CGFloat] {
            seven.rd(x, 0, 15, 10, 7, gold)
            seven.rd(x, 0, 126, 10, 6, gold)
            box(x, 0, 132, 4.6, 4.6, 14, wood)
            box(x, 0, 146, 5.6, 5.6, 4, gold)
        }
    }

    func vesselShelf() {
        box(0, -28, 0, 58, 14, 56, wood)
        box(0, -28, 56, 60, 15, 4, woodL)
        box(0, 0, 0, 58, 14, 32, wood)
        box(0, 0, 32, 60, 15, 4, woodL)
        box(0, 28, 0, 58, 14, 10, wood)
        box(0, 28, 10, 60, 15, 4, woodL)
        for (x, c) in [(-36, bronze), (0, silver), (36, bronze)] as [(CGFloat, Faces)] {
            seven.pot(x, -28, 60, 1, c)
        }
        seven.rd(-38, 0, 36, 12, 6, woodL)
        seven.rd(-38, 0, 42, 14, 5, wood)
        seven.pot(-6, 0, 36, 0.85, tile)
        seven.rd(18, 0, 36, 8, 4, silver)
        box(18, 0, 40, 2.4, 2.4, 10, silver)
        seven.rd(18, 0, 50, 10, 9, silver)
        seven.rd(42, 0, 36, 11, 14, wood)
        seven.pot(-38, 28, 14, 0.7, peach)
        seven.rd(-10, 28, 14, 12, 8, tile)
        seven.rd(-10, 28, 22.2, 8.5, 0, hole)
        seven.pot(18, 28, 14, 0.75, tile)
        seven.rd(42, 28, 14, 10, 5, woodL)
        seven.rd(42, 28, 19, 12, 4, wood)
    }

    func scrollJars() {
        for (x, y, s, c, o) in [(-28, -24, 1.2, tile, 1), (32, -24, 0.95, peach, 0), (10, 28, 1, tile, 1)] as [(CGFloat, CGFloat, CGFloat, Faces, CGFloat)] {
            for (r, h, d, k) in [(12, 5, 0, c), (16, 9, 5, c), (18, 7, 14, c), (18.4, 4, 21, linen), (18.6, 20, 25, c), (18.4, 4, 45, linen), (17, 6, 49, c), (13, 5, 55, c), (10, 5, 60, c), (14, 5, 65, c)] as [(CGFloat, CGFloat, CGFloat, Faces)] {
                seven.rd(x, y, (d * s), (r * s), (h * s), k)
            }
            if o != 0 {
                seven.rd(x, y, (70.2 * s), (10 * s), 0, hole)
                for (i, j, h) in [(-4, -4, 24), (4, -2, 30), (0, 5, 20)] as [(CGFloat, CGFloat, CGFloat)] {
                    box((x + i), (y + j), (70 * s), 3.4, 3.4, h, linen)
                    box((x + i), (y + j), ((70 * s) + (h * 0.5)), 3.8, 3.8, 3, ((j > 0) ? clay : ripe))
                }
            } else {
                seven.rd(x, y, (70 * s), (15 * s), 4, tile)
                seven.rd(x, y, ((70 * s) + 4), (5 * s), 6, tile)
            }
        }
        box(-34, 40, 0, 12, 9, 6, clay)
        box(-34, 40, 6, 5, 4, 5, clay)
        roll(44, 38, 0, 15, clay)
    }

    func bookTable() {
        for x in [-46, 46] as [CGFloat] {
            for y in [-22, 22] as [CGFloat] {
                box(x, y, 0, 4.4, 4.4, 34, wood)
            }
        }
        box(0, 0, 10, 46, 20, 3, wood)
        roll(-20, -4, 13, 16, clay)
        roll(-18, 8, 13, 16, gold)
        book(24, 2, 13, 12, 10, ripe)
        box(0, 0, 34, 56, 30, 6, woodL)
        book(-36, -10, 40, 13, 12, clay)
        book(-36, -9, 48.6, 12, 11, ripe)
        book(-35, -10, 57.2, 11, 10, gold)
        box(4, 2, 40, 25, 15, 2, dark)
        box(-8, 2, 42, 11.6, 13, 3.4, linen)
        box(16, 2, 42, 11.6, 13, 3.4, linen)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            for x in [-8, 16] as [CGFloat] {
                box(x, (-7 + (i * 4.4)), 45.4, 8, 0.8, 0.3, seven.flat(E.woodDark))
            }
        }
        box(4, 2, 42, 0.8, 13.4, 3.8, clay)
        for y in [-14, -4] as [CGFloat] {
            roll(44, y, 40, 8, clay)
        }
        roll(44, -9, 47, 8, grape)
        box(38, 20, 40, 4.6, 4.6, 7, dark)
        box(38, 20, 47, 1, 1, 17, linen)
    }

    func brazier() {
        seven.rd(0, 0, 0, 40, 5, rock)
        for (x, y) in [(-18, -18), (20, -16), (-16, 20), (18, 18)] as [(CGFloat, CGFloat)] {
            box(x, y, 5, 3.4, 3.4, 34, iron)
        }
        seven.rd(0, 0, 16, 20, 3, iron)
        seven.rd(0, 0, 36, 24, 8, iron)
        seven.rd(0, 0, 44, 31, 9, iron)
        seven.rd(0, 0, 53, 34, 4, bronze)
        seven.rd(0, 0, 57.2, 28, 0, hole)
        for (x, y) in [(-14, -10), (14, -8), (-10, 14), (13, 14)] as [(CGFloat, CGFloat)] {
            box(x, y, 57, 8, 6, 6, dark)
        }
        for (x, y, h, c) in [(-10, -10, 26, clay), (10, -8, 32, gold), (-8, 9, 28, gold), (10, 10, 22, clay), (0, 0, 42, seven.flat(E.goldShine))] as [(CGFloat, CGFloat, CGFloat, Faces)] {
            box(x, y, 61, 6, 6, h, c)
        }
        box(-36, 34, 0, 16, 7, 7, wood)
        box(-34, 36, 7, 15, 6, 6, woodL)
    }
}
