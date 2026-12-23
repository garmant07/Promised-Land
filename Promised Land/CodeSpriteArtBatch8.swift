import SwiftUI

struct BatchEightArt {
    typealias Faces = BatchSevenArt.Faces
    typealias E = Earthy
    let drawBox: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces, CGFloat) -> Void
    var seven: BatchSevenArt { BatchSevenArt(drawBox: drawBox) }
    var four: BatchFourArt { BatchFourArt { box($0, $1, $2, $3, $4, $5, $6) } }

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

    func byDepth<T>(_ pieces: [T], coordinates: (T) -> (CGFloat, CGFloat)) -> [T] {
        pieces.enumerated().sorted { lhs, rhs in
            let a = coordinates(lhs.element)
            let b = coordinates(rhs.element)
            let left = a.0 + a.1
            let right = b.0 + b.1
            return left == right ? lhs.offset < rhs.offset : left < right
        }.map(\.element)
    }

    func draw(_ sprite: CodeSprite) {
        switch sprite {
        case .riverBend: riverBend()
        case .lydiaHouse1: lydiaHouse1()
        case .lydiaHouse2: lydiaHouse2()
        case .lydiaHouse3: lydiaHouse3()
        case .prison1: prison1()
        case .prison2: prison2()
        case .prayerSpot: prayerSpot()
        case .dyeVats: dyeVats()
        case .purpleCloth: purpleCloth()
        case .footBridge: footBridge()
        case .willowTree: willowTree()
        case .hilltown1: hilltown1()
        case .hilltown2: hilltown2()
        case .hilltown3: hilltown3()
        case .rootedTree1: rootedTree1()
        case .rootedTree2: rootedTree2()
        case .robeLine: robeLine()
        case .woolBaskets: woolBaskets()
        case .saltTable: saltTable()
        case .terraceGarden: terraceGarden()
        case .lampStreet: lampStreet()
        case .streetHomes1: streetHomes1()
        case .streetHomes2: streetHomes2()
        case .streetHomes3: streetHomes3()
        case .streetLamp1: streetLamp1()
        case .streetLamp2: streetLamp2()
        case .trumpetStand: trumpetStand()
        case .cradle: cradle()
        case .travelPack: travelPack()
        case .fountain: fountain()
        case .workshop1: workshop1()
        case .workshop2: workshop2()
        case .workshop3: workshop3()
        case .carpenterBench: carpenterBench()
        case .toolRack: toolRack()
        case .sawHorse: sawHorse()
        case .grindstone: grindstone()
        case .forge: forge()
        case .loom: loom()
        case .lumberRack: lumberRack()
        case .handCart: handCart()
        case .teacherHouse1: teacherHouse1()
        case .teacherHouse2: teacherHouse2()
        case .teacherHouse3: teacherHouse3()
        case .scrollTable: scrollTable()
        case .scrollShelf: scrollShelf()
        case .readingBench: readingBench()
        case .prayerMats: prayerMats()
        case .truthPillar: truthPillar()
        case .threshingOx: threshingOx()
        case .scrollChest: scrollChest()
        default: break
        }
    }

    private func lydia(_ n: CGFloat) {
        let w = ((n > 2) ? lit : hole)
        box(0, 0, 0, 66, 60, 5, rock)
        seven.roman(-20, -30, 5, 40, 24, 62, 20, w, 0)
        seven.win(-20, -6, 9, 9, 34)
        for x in [-46, 8] as [CGFloat] {
            seven.win(x, -6, 44, 5, 13, w)
        }
        if n > 2 {
            box(-20, -30, 67, 28, 18, 40, wall)
            for x in [-38, -20, -2] as [CGFloat] {
                seven.win(x, -12, 82, 5, 16, lit)
            }
            seven.winR(8, -30, 82, 5, 16, lit)
            seven.tiled(-20, -30, 107, 33, 22, 18)
        }
        if n > 1 {
            four.flatHouse(44, -32, 5, 18, 22, 72)
            if n > 2 {
                for (x, y) in [
                    (30, -50),
                    (58, -50),
                    (30, -14),
                ] as [(CGFloat, CGFloat)] {
                    box(x, y, 84, 2, 2, 28, wood)
                }
                box(44, -26, 84, 10, 8, 9, wood)
                box(44, -26, 93, 11, 9, 3, grape)
                box(58, -14, 84, 2, 2, 28, wood)
                for i in stride(from: CGFloat(0), to: 4, by: 1) {
                    box(
                        (29 + (i * 10)), -32, 112, 5, 23, 4, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : grape)
                    )
                }
            }
        }
        if n > 1 {
            box(-22, 10, 5, 30, 8, 20, wood)
            box(-22, 10, 25, 32, 10, 3, woodL)
            for (x, c) in [
                (-44, grape),
                (-29, linen),
                (-14, grape),
                (1, red),
            ] as [(CGFloat, Faces)] {
                box(x, 10, 28, 6, 7, 6, c)
                box(x, 10, 34, 5, 6, 5, ((c == grape) ? linen : grape))
            }
            for x in [-58, 16] as [CGFloat] {
                box(x, 32, 5, 2.5, 2.5, 44, wood)
            }
            for i in stride(from: CGFloat(0), to: 7, by: 1) {
                box((-57 + (i * 12)), 13, 49, 6, 20, 4, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : grape))
            }
            for i in stride(from: CGFloat(0), to: 7, by: 1) {
                box((-57 + (i * 12)), 33.5, 41, 6, 1.2, 9, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : grape))
            }
        }
        box(46, 30, 5, 9, 9, 17, clay)
        box(46, 30, 22, 5, 5, 5, clay)
        box(46, 30, 27, 7, 7, 3, clay)
        if n > 2 {
            box(30, 44, 5, 8, 8, 10, clay)
            box(30, 44, 15, 9, 9, 12, leaf)
            box(30, 44, 27, 5, 5, 5, ripe)
        }
    }

    private func prison(_ n: CGFloat) {
        box(0, 0, 0, 64, 54, 7, rock)
        seven.bricks(-4, -8, 7, 52, 38, 66, 6, 4)
        for x in [-38, 32] as [CGFloat] {
            seven.win(x, 30, 42, 9, 18)
            for i in [-5, 0, 5] as [CGFloat] {
                box((x + i), 31, 42, 1, 0.6, 18, stoneF)
            }
        }
        for y in [-26, 8] as [CGFloat] {
            seven.winR(48, y, 42, 8, 18)
            for i in [-4, 0, 4] as [CGFloat] {
                box(49, (y + i), 42, 0.6, 1, 18, stoneF)
            }
        }
        box(-4, 31, 7, 17, 1, 42, rock)
        seven.win(-4, 32, 7, 13, 38, ((n > 1) ? lit : hole))
        if n < 2 {
            box(-4, 33, 7, 12.5, 1, 37, wood)
            for z in [13, 24, 35] as [CGFloat] {
                box(-4, 34.2, z, 12.5, 0.6, 3, hole)
            }
            box(5, 35, 22, 2.4, 1, 6, gold)
        }
        box(-4, -8, 73, 56, 42, 7, rock)
        box(-4, -8, 80, 48, 34, 0.5, wall)
        for x in [-50, -20, 10, 42] as [CGFloat] {
            box(x, -44, 80, 8, 5, 11, wall)
        }
        for y in [-12, 20] as [CGFloat] {
            box(-54, y, 80, 5, 8, 11, wall)
        }
        for y in [-14, 14] as [CGFloat] {
            box(46, y, 80, 5, 8, 11, wall)
        }
        for x in [-44, -14, 16, 44] as [CGFloat] {
            box(x, 28, 80, 8, 5, 11, wall)
        }
        if n > 1 {
            box(10, 45, 7, 1.6, 12, 36, wood)
            for z in [13, 24, 34] as [CGFloat] {
                box(12, 45, z, 0.5, 12, 3, hole)
            }
            for (x, y) in [
                (-26, 42),
                (-21, 45),
                (-16, 43),
                (-31, 45),
                (-12, 47),
            ] as [(CGFloat, CGFloat)] {
                box(x, y, 7, 3, 1.4, 2, stoneF)
            }
            box(-36, 44, 7, 5, 4, 5, dark)
            box(-8, 45, 7, 5, 4, 5, dark)
            box(-4, 43, 7, 9, 7, 0.4, seven.flat(E.goldShine))
        }
    }

    func riverBend() {
        let o: [CGFloat] = [4, 2, 0, -3, -4, -2, 1, 4, 5]
        let bank = (E.leafShade, E.leafShade, E.stone)
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(((i * 20) - 80), o[Int(i)], 0, 10.3, 32, 2, bank)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(((i * 20) - 80), o[Int(i)], 2, 10.3, 25, 0.4, seven.flat(E.water))
        }
        for (x, y, l) in [
            (-74, -10, 11),
            (-50, 10, 14),
            (-26, -12, 12),
            (-4, 6, 15),
            (18, -14, 11),
            (36, 12, 13),
            (58, -8, 12),
            (76, 14, 9),
            (-72, 20, 9),
            (6, 20, 10),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 2.4, (l * 0.6), 1, 0.4, seven.flat(E.waterShine))
            box((x + (l * 0.5)), (y + 3.4), 2.4, (l * 0.4), 1, 0.4, seven.flat(E.waterShine))
        }
        for (x, y, a) in [
            (-84, -24, 5),
            (-58, -26, 7),
            (-12, -32, 6),
            (24, -31, 8),
            (68, -24, 6),
            (-66, 32, 7),
            (-30, 28, 5),
            (12, 25, 8),
            (50, 31, 6),
            (82, 34, 5),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 2, a, (a * 0.8), 3, rock)
        }
    }

    func lydiaHouse1() {
        lydia(1)
    }

    func lydiaHouse2() {
        lydia(2)
    }

    func lydiaHouse3() {
        lydia(3)
    }

    func prison1() {
        prison(1)
    }

    func prison2() {
        prison(2)
    }

    func prayerSpot() {
        seven.rd(0, 0, 0, 62, 3, rock)
        seven.rd(0, 0, 3, 44, 0.6, wall)
        let seat =
            [
                (-46, -14, 8, 14, grape),
                (-34, -36, 12, 10, linen),
                (-10, -48, 15, 8, clay),
                (20, -46, 14, 8, gold),
                (-46, 18, 8, 13, gold),
            ] as [(CGFloat, CGFloat, CGFloat, CGFloat, Faces)]
        for (x, y, a, b, c) in (byDepth(seat) { ($0.0, $0.1) }) {
            box(x, y, 3, a, b, 16, rock)
            box(x, y, 19, (a + 1), (b + 1), 3, wall)
            box(x, y, 22, (a - 2), (b - 2), 4, c)
        }
        seven.rd(0, 0, 3.6, 17, 8, rock)
        seven.rd(0, 0, 11.6, 13, 5, wall)
        box(0, 0, 16.6, 13, 8, 1.2, linen)
        for x in [-13, 13] as [CGFloat] {
            box(x, 0, 16.6, 2.4, 9, 5, linen)
        }
        for i in stride(from: CGFloat(0), to: 3, by: 1) {
            box(0, (-4 + (i * 4)), 17.8, 9, 0.7, 0.4, seven.flat(E.woodDark))
        }
        for (x, y, c)
            in (byDepth(
                [
                    (42, 8, clay),
                    (28, 34, grape),
                    (-8, 42, linen),
                ] as [(CGFloat, CGFloat, Faces)]
            ) { ($0.0, $0.1) })
        {
            box(x, y, 3.6, 11, 10, 2, c)
            box(x, y, 5.6, 8, 7, 1, ((c == linen) ? gold : linen))
        }
    }

    func dyeVats() {
        for (x, y, r, h, c) in [
            (-34, -26, 24, 34, ripe),
            (26, -32, 22, 28, red),
            (14, 24, 27, 30, grape),
        ] as [(CGFloat, CGFloat, CGFloat, CGFloat, Faces)] {
            seven.rd(x, y, 0, (r + 3), 5, rock)
            seven.rd(x, y, 5, r, h, wood)
            seven.rd(x, y, (5 + (h * 0.3)), (r + 1.4), 4, gold)
            seven.rd(x, y, (5 + (h * 0.8)), (r + 1.4), 4, gold)
            seven.rd(x, y, ((5 + h) + 0.2), (r - 5), 0, c)
            if r > 25 {
                box((x - 6), (y - 4), (5 + h), 2, 2, 46, woodL)
                box((x + 8), (y + 4), ((5 + h) - 1), 8, 6, 8, ripe)
                box((x + 8), (y + 4), (12 + h), 6, 4, 5, ripe)
            }
        }
        box(-40, 34, 0, 15, 13, 9, wood)
        for (x, y, z) in [
            (-46, 30, 9),
            (-36, 30, 9),
            (-42, 40, 9),
            (-32, 39, 9),
            (-40, 34, 15),
        ] as [(CGFloat, CGFloat, CGFloat)] {
            seven.rd(x, y, z, 5.4, 6, ((x + y).truncatingRemainder(dividingBy: 3) != 0 ? linen : red))
        }
    }

    func purpleCloth() {
        for x in [-60, 60] as [CGFloat] {
            box(x, -14, 0, 4, 4, 108, wood)
        }
        box(0, -14, 104, 66, 3.5, 6, wood)
        for (x, c, s) in [
            (-42, grape, linen),
            (-14, linen, ripe),
            (14, grape, gold),
            (42, ripe, linen),
        ] as [(CGFloat, Faces, Faces)] {
            box(x, -12, 34, 12.5, 2, 74, c)
            for z in [40, 92] as [CGFloat] {
                box(x, -9.8, z, 12.5, 0.4, 4, s)
            }
        }
        box(-14, 26, 0, 30, 14, 5, wood)
        for (x, z, c) in [
            (-30, 5, grape),
            (-4, 5, linen),
            (-30, 14, linen),
            (-4, 14, ripe),
            (-17, 23, grape),
        ] as [(CGFloat, CGFloat, Faces)] {
            box(x, 26, z, 12, 12, 9, c)
        }
        seven.rd(38, 28, 0, 14, 14, wood)
        seven.rd(38, 28, 14.2, 10.5, 0, grape)
    }

    func footBridge() {
        func z(_ i: CGFloat) -> CGFloat { 20 * sin(i / 8 * .pi) }
        for y in [-68, 68] as [CGFloat] {
            if y < 0 {
                box(0, y, 0, 28, 10, 9, rock)
            }
        }
        for i in stride(from: CGFloat(0), to: 9, by: 2) {
            box(-20, (-64 + (i * 16)), (z(i) + 6), 3, 3, 28, wood)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(-20, (-64 + (i * 16)), (z(i) + 30), 2.4, 8.2, 4, woodL)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(
                0, (-64 + (i * 16)), z(i), 22, 8.1, 7,
                (i.truncatingRemainder(dividingBy: 2) != 0 ? wood : (E.wood, E.woodDark, E.goldDome)))
        }
        box(0, 70, 0, 28, 10, 8, rock)
        for i in stride(from: CGFloat(0), to: 9, by: 2) {
            box(20, (-64 + (i * 16)), (z(i) + 6), 3, 3, 28, wood)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(20, (-64 + (i * 16)), (z(i) + 30), 2.4, 8.2, 4, woodL)
        }
    }

    func willowTree() {
        var ring: [(CGFloat, CGFloat, Int)] = []
        for i in 0..<22 {
            let t = CGFloat(i) / 22 * .pi * 2
            let r: CGFloat = i % 2 == 1 ? 56 : 47
            ring.append((cos(t) * r, sin(t) * r, i))
        }
        ring = byDepth(ring) { ($0.0, $0.1) }
        func strand(_ point: (CGFloat, CGFloat, Int)) {
            let (x, y, i) = point
            let l: CGFloat = [74, 58, 88, 66][i % 4]
            box(x, y, 128 - l, 7, 7, l, i % 2 == 1 ? leaf : young)
            box(x, y, 120 - l, 4.5, 4.5, 9, i % 2 == 1 ? leaf : young)
        }
        ring.filter { $0.0 + $0.1 < 0 }.forEach(strand)
        box(0, 0, 0, 20, 18, 12, wood)
        box(-3, 2, 12, 14, 13, 46, wood)
        box(4, 0, 58, 12, 11, 62, wood)
        seven.rd(0, 0, 120, 58, 18, leaf)
        seven.rd(0, 0, 138, 48, 16, leaf)
        seven.rd(0, 0, 154, 32, 12, leaf)
        ring.filter { $0.0 + $0.1 >= 0 && $0.2 % 6 != 4 }.forEach(strand)
    }
}
