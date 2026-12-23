import SwiftUI

struct BatchSixArt {
    typealias Faces = (Color, Color, Color)
    typealias E = Earthy
    let drawBox: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces, CGFloat) -> Void

    let leaf: Faces = (E.leaf, E.leafShade, E.bush)
    let wood: Faces = (E.wood, E.woodDark, E.woodLight)
    let rock: Faces = (E.stone, E.stoneShade, E.wallTop)
    let gold: Faces = (E.goldDome, E.goldShade, E.goldShine)
    let clay: Faces = (E.roofLight, E.roofDark, E.goldDome)
    let linen: Faces = (E.cloth, E.clothShade, E.foam)
    let wall: Faces = (E.wallLeft, E.wallRight, E.wallTop)
    let dark: Faces = (E.woodDark, E.woodDeep, E.wood)
    let hole: Faces = (E.woodDeep, E.woodDark, E.wood)
    let water: Faces = (E.water, E.sea, E.waterShine)
    let grape: Faces = (E.dome, E.domeShade, E.domeShine)
    var red: Faces {
        let walls = E.walls(.clay)
        return (walls.left, walls.right, walls.top)
    }

    let lit: Faces = (E.goldDome, E.goldShade, E.goldShine)
    let woodL: Faces = (E.woodLight, E.wood, E.goldDome)
    let flatTop: Faces = (E.stoneShade, E.woodLight, E.stoneShade)

    var four: BatchFourArt {
        BatchFourArt(box: { box($0, $1, $2, $3, $4, $5, $6) })
    }

    func box(_ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
                     _ h: CGFloat, _ colors: Faces, _ pitch: CGFloat = 0) {
        drawBox(u, v, z, a, b, h, colors, pitch)
    }

    func flat(_ color: Color) -> Faces { (color, color, color) }

    func draw(_ sprite: CodeSprite) {
        switch sprite {
        case .lake:
            lakeBody("u")
        case .fishingHut:
            box(0, 0, 0, 50, 42, 8, rock)
            box(-4, -6, 8, 36, 28, 46, wood)
            for z in [18, 30, 42] as [CGFloat] {
                box(-4, 22.5, z, 36, 0.5, 1.4, dark)
                box(32.5, -6, z, 0.5, 28, 1.4, dark)
            }
            win(-18, 23, 8, 8, 32, (E.woodDeep, E.woodDeep, E.woodDeep))
            win(12, 23, 28, 7, 12, lit)
            thatch(-4, -6, 54, 43, 35, 34)
            box(44, 34, 8, 2, 2, 44, wood)
            box(4, 34, 8, 2, 2, 44, wood)
            box(24, 34, 50, 24, 1.5, 2.5, wood)
            for i in stride(from: 0, to: 4, by: CGFloat(1)) {
                box((10 + (i * 9.5)), 34, 34, 3, 1, 14, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : water))
                box((10 + (i * 9.5)), 34, 30, 4, 1, 4, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : water))
            }
            box(-36, 34, 8, 8, 8, 16, clay)
            box(-36, 34, 24, 5, 5, 5, clay)
        case .fishingBoat:
            boat(0)
        case .netRack:
            for x in [-58, 58] as [CGFloat] {
                box(x, -16, 0, 4, 4, 96, wood)
            }
            box(0, -16, 92, 64, 3, 6, wood)
            net(-52, 52, -16, 22, 92)
            for i in stride(from: 0, to: 7, by: CGFloat(1)) {
                box((-52 + (i * 17.3)), -14, 86, 4, 3, 7, clay)
            }
            for x in [-46, -6] as [CGFloat] {
                box(x, 24, 0, 3, 3, 48, wood)
            }
            box(-26, 24, 46, 24, 3, 5, wood)
            net(-42, -10, 24, 12, 46)
            box(36, 22, 0, 18, 15, 12, wood)
            box(36, 22, 12, 20, 17, 5, gold)
            for (x, y) in [(28, 16), (42, 18), (34, 28)] as [(CGFloat, CGFloat)] {
                box(x, y, 17, 8, 4, 6, ((x == 42) ? linen : water))
            }
        case .hillside:
            box(0, 0, 0, 64, 60, 22, leaf)
            box(-6, -6, 22, 52, 48, 22, leaf)
            box(-12, -12, 44, 40, 36, 22, leaf)
            box(-18, -18, 66, 26, 24, 18, leaf)
            for i in stride(from: 0, to: 7, by: CGFloat(1)) {
                box((20 - (i * 3.4)), (64 - (i * 9.4)), max(0, ((i * 11.2) - 5)), 9, 4.7, 11, rock)
            }
            box(-20, -18, 84, 11, 10, 12, rock)
            box(-20, -18, 96, 8, 7, 3, wall)
            for (x, y, z) in [(-30, 32, 44), (-46, 46, 22), (42, 20, 22), (50, -20, 22), (24, -10, 44), (54, 48, 22)] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, y, z, 2, 2, 8, leaf)
                box(x, y, (z + 8), 4, 4, 6, ((x > 0) ? clay : gold))
            }
            for (x, y, z) in [(36, -6, (22 + 22)), (-2, 46, 22), (40, 44, 22)] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, y, ((z > 40) ? 44 : 22), 8, 6, 6, rock)
            }
        case .shoreHomes1:
            homes(1)
        case .shoreHomes2:
            homes(2)
        case .shoreHomes3:
            homes(3)
        case .marketStall:
            for (x, y) in [(-54, -28), (54, -28)] as [(CGFloat, CGFloat)] {
                box(x, y, 0, 3.5, 3.5, 92, wood)
            }
            box(0, -22, 0, 50, 8, 26, wood)
            for (x, c) in [(-34, grape), (-12, clay), (12, gold), (34, linen)] as [(CGFloat, Faces)] {
                box(x, -22, 26, 9, 8, 26, c)
            }
            box(-54, 28, 0, 3.5, 3.5, 82, wood)
            box(0, 16, 0, 50, 14, 28, wood)
            box(0, 16, 28, 53, 17, 5, gold)
            for (x, c) in [(-36, clay), (-12, leaf), (12, gold), (36, grape)] as [(CGFloat, Faces)] {
                box(x, 16, 33, 10.5, 13, 4, wood)
                for (i, j) in [(-5, -6), (5, -6), (-5, 5), (5, 5)] as [(CGFloat, CGFloat)] {
                    box((x + i), (16 + j), 37, 4.4, 4.8, 7, c)
                }
            }
            box(54, 28, 0, 3.5, 3.5, 82, wood)
            for i in stride(from: 0, to: 7, by: CGFloat(1)) {
                box((-54 + (i * 18)), 0, 90, 9, 36, 5, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : clay))
            }
            for i in stride(from: 0, to: 7, by: CGFloat(1)) {
                box((-54 + (i * 18)), 36, 80, 9, 1.5, 12, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : clay))
            }
        case .loavesFish:
            box(0, 0, 0, 44, 44, 12, wood)
            box(0, 0, 12, 50, 50, 12, gold)
            box(0, 0, 24, 55, 55, 12, wood)
            box(0, 0, 36, 59, 59, 9, gold)
            box(0, 0, 45, 52, 52, 1, linen)
            for (x, y) in [(-30, -30), (6, -32), (-32, 6), (36, -14), (0, 2)] as [(CGFloat, CGFloat)] {
                box(x, y, 46, 18, 15, 14, (E.goldShade, E.woodLight, E.goldDome))
                box(x, y, 60, 12, 9, 5, gold)
            }
            for (x, y) in [(-8, 34), (34, 22)] as [(CGFloat, CGFloat)] {
                box(x, y, 46, 23, 8, 11, water)
                box((x - 28), y, 48, 5, 9, 8, (E.sea, E.water, E.waterShine))
                box((x + 15), (y + 8.3), 52, 2, 0.4, 3, hole)
            }
        case .mustardTree:
            box(0, 0, 0, 18, 17, 10, wood)
            box(0, 0, 10, 12, 11, 74, wood)
            box(-24, 10, 54, 9, 8, 26, wood)
            box(26, 0, 60, 8, 8, 24, wood)
            box(-30, -28, 82, 34, 32, 42, leaf)
            box(30, -30, 78, 34, 30, 36, leaf)
            box(0, -6, 118, 42, 38, 36, leaf)
            box(-4, -10, 154, 26, 24, 20, leaf)
            box(-30, 30, 74, 34, 30, 40, leaf)
            box(32, 26, 80, 34, 32, 36, leaf)
            for (x, z) in [(-54, 92), (-38, 84), (-20, 98), (-8, 80)] as [(CGFloat, CGFloat)] {
                box(x, 61, z, 5, 2, 8, gold)
            }
            for (x, z) in [(8, 90), (26, 102), (44, 88)] as [(CGFloat, CGFloat)] {
                box(x, 59, z, 5, 2, 8, gold)
            }
            for (y, z) in [(2, 92), (22, 104), (42, 90)] as [(CGFloat, CGFloat)] {
                box(67, y, z, 2, 5, 8, gold)
            }
            for (x, y, z) in [(-40, 24, 114), (-14, 38, 114), (40, 30, 116), (20, 12, (116 + 0))] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, y, z, 6, 6, 6, gold)
            }
            for (x, y, z) in [(-8, -6, 174), (46, 8, 116)] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, y, z, 9, 6, 9, linen)
                box((x + 8), y, (z + 6), 5, 5, 8, linen)
                box((x + 14), y, (z + 8), 2.5, 2, 3, gold)
            }
        case .palm:
            box(0, 0, 0, 16, 16, 8, wood)
            for i in stride(from: 0, to: 9, by: CGFloat(1)) {
                box((i * 1.6), (-i * 1.2), (8 + (i * 17)), (10 - (i * 0.35)), (10 - (i * 0.35)), 16, (i.truncatingRemainder(dividingBy: 2) != 0 ? wood : woodL))
            }
            let x: CGFloat = 14
            let y: CGFloat = -10
            let z: CGFloat = 160
            for (i, j) in [(-1, 0), (0, -1)] as [(CGFloat, CGFloat)] {
                box((x + (i * 30)), (y + (j * 30)), (z + 6), (i != 0 ? 26 : 9), (j != 0 ? 26 : 9), 9, leaf)
                box((x + (i * 58)), (y + (j * 58)), (z - 10), (i != 0 ? 10 : 8), (j != 0 ? 10 : 8), 18, leaf)
            }
            for (i, j) in [(-1, 1), (1, -1)] as [(CGFloat, CGFloat)] {
                box((x + (i * 22)), (y + (j * 22)), (z + 2), 13, 13, 9, leaf)
            }
            for (i, j) in [(8, 16), (18, 4), (-6, 18)] as [(CGFloat, CGFloat)] {
                box((x + i), (y + j), (z - 14), 5, 5, 16, clay)
            }
            for (i, j) in [(1, 0), (0, 1)] as [(CGFloat, CGFloat)] {
                box((x + (i * 30)), (y + (j * 30)), (z + 6), (i != 0 ? 26 : 9), (j != 0 ? 26 : 9), 9, leaf)
                box((x + (i * 58)), (y + (j * 58)), (z - 14), (i != 0 ? 10 : 8), (j != 0 ? 10 : 8), 22, leaf)
            }
            box((x + 20), (y + 20), z, 12, 12, 9, leaf)
            box(x, y, (z + 14), 15, 15, 12, leaf)
        case .lakeSide:
            lakeBody("v")
        case .lakeHut1:
            hut(1)
        case .lakeHut2:
            hut(2)
        case .sailBoat:
            boat(1)
        case .openRoofHouse:
            box(0, -6, 0, 48, 40, 70, wall)
            win(-22, 34.6, 0, 9, 36)
            win(18, 34.6, 38, 6, 14)
            winR(48.6, -6, 36, 7, 15)
            box(0, -6, 70, 52, 44, 7, clay)
            box(0, -6, 76, 48, 40, 2, rock)
            box(6, -8, 78, 25, 21, 0.6, flat(E.woodDeep))
            for x in [-12, 24] as [CGFloat] {
                box(x, -8, 78, 2.2, 21, 3, wood)
            }
            for (x, y) in [(-36, 20), (-30, 8), (-38, -4), (40, 16)] as [(CGFloat, CGFloat)] {
                box(x, y, 78, 6, 5, 6, clay)
            }
            let m: [(CGFloat, CGFloat)] = [(-12, -22), (24, -22), (-12, 6), (24, 6)]
            for (x, y) in m.prefix(2) {
                box(x, y, 80, 1.2, 1.2, 46, linen)
            }
            box(6, -8, 88, 17, 13, 4, gold)
            box(6, -8, 92, 17, 13, 3, linen)
            box(-7, -8, 95, 4, 10, 4, clay)
            for (x, y) in m.dropFirst(2) {
                box(x, y, 80, 1.2, 1.2, 46, linen)
            }
            for y in [-22, 6] as [CGFloat] {
                box(6, y, 124, 24, 2.2, 4, wood)
            }
            for i in stride(from: 0, to: 8, by: CGFloat(1)) {
                box((48 - (i * 11)), 44, 0, 5.5, 8, (9 + (i * 9)), rock)
            }
        case .meadow:
            let g: Faces = (E.leafShade, E.leafShade, E.bush)
            box(0, 0, 0, 58, 56, 3, g)
            box(-24, 0, 0, 38, 63, 3, g)
            box(8, -8, 0, 60, 40, 3, g)
            for (x, y, a, b) in [(-34, -30, 14, 12), (22, -34, 18, 9), (-12, 36, 18, 12), (38, 10, 12, 14)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                box(x, y, 3, a, b, 0.5, flat(E.leaf))
            }
            for (x, y, c) in [(-38, 10, clay), (0, -14, gold), (30, -14, linen), (-8, 20, linen), (26, 30, clay), (-40, 44, gold)] as [(CGFloat, CGFloat, Faces)] {
                box(x, y, 3, 10, 8, 1.5, c)
                box(x, y, 4.5, 6, 4.5, 0.4, ((c == linen) ? clay : linen))
            }
            for (x, y) in [(-52, -14), (-20, -44), (12, -40), (50, -30), (50, 20), (14, 8), (-22, 2), (4, 46), (42, 44), (-24, 54)] as [(CGFloat, CGFloat)] {
                box(x, y, 3, 1.6, 1.6, 11, leaf)
                box((x + 5), (y + 2), 3, 1.6, 1.6, 7, leaf)
                box(x, y, 14, 3.2, 3.2, 5, ((x + y).truncatingRemainder(dividingBy: 4) != 0 ? gold : clay))
            }
        default: drawLukeJohnActs(sprite)
        }
    }

    private func lakeBody(_ along: String) {
        func b(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ c: CGFloat, _ h: CGFloat, _ f: Faces) {
            ((along == "u") ? box(x, y, z, a, c, h, f) : box(y, x, z, c, a, h, f))
        }
        b(0, -31, 0, 80, 5, 3, rock)
        b(0, 2, 0, 80, 30, 4, water)
        for (x, l) in [(-58, 18), (-8, 14), (46, 22)] as [(CGFloat, CGFloat)] {
            b(x, -26, 3, l, 3, 2, rock)
        }
        for (x, y, l) in [(-62, -10, 11), (-28, 6, 14), (6, -12, 10), (34, 10, 15), (62, -6, 10), (-60, 22, 9), (4, 24, 11), (58, 25, 8)] as [(CGFloat, CGFloat, CGFloat)] {
            b(x, y, 4, l, 1.4, 0.7, flat(E.foam))
        }
    }

    private func hull() {
        box(0, 0, 0, 48, 15, 7, dark)
        box(0, 0, 7, 58, 20, 11, wood)
        box(0, 0, 18, 64, 24, 6, gold)
        box(0, 0, 24, 57, 17, 0.5, dark)
        box(-60, 0, 24, 6, 16, 12, wood)
    }

    private func bow() {
        box(60, 0, 24, 7, 13, 12, wood)
        box(66, 0, 34, 4, 5, 18, gold)
    }

    private func boat(_ sail: CGFloat) {
        hull()
        for x in [-34, 4] as [CGFloat] {
            box(x, 0, 24.5, 6, 17, 5, wood)
        }
        if sail != 0 {
            box(-14, 0, 24, 3.5, 3.5, 136, wood)
            box(-14, 3, 60, 34, 2, 78, linen)
            box(-14, 5.3, 84, 34, 0.4, 16, gold)
            box(-14, 3, 138, 38, 4, 6, wood)
        } else {
            for (x, y, c) in [(-20, -6, water), (-14, 6, linen), (-22, 8, water), (-10, -7, linen)] as [(CGFloat, CGFloat, Faces)] {
                box(x, y, 24.5, 6, 4, 6, c)
            }
        }
        for (x, y, c) in [(24, -7, water), (30, 5, linen), (38, -4, water), (22, 7, water)] as [(CGFloat, CGFloat, Faces)] {
            box(x, y, 24.5, 7, 4, 5, c)
        }
        box(10, 25, 14, 40, 1.6, 3, woodL)
        box(54, 25, 11, 9, 1.6, 9, woodL)
        bow()
    }

    func thatch(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ p: CGFloat) {
        box(x, y, z, a, b, 5, gold, p)
        for i in stride(from: 1, to: 4, by: CGFloat(1)) {
            let t: CGFloat = (i / 4)
            box(x, ((y + (b * (1 - t))) + 0.5), (((z + 5) + (p * t)) - 1), a, 0.8, 1.6, flat(E.goldShade))
        }
    }

    private func net(_ x0: CGFloat, _ x1: CGFloat, _ y: CGFloat, _ z0: CGFloat, _ z1: CGFloat) {
        for x in stride(from: x0, through: (x1 + 0.1), by: ((x1 - x0) / 8)) {
            box(x, y, z0, 0.9, 0.6, (z1 - z0), flat(E.foam))
        }
        for z in stride(from: z0, through: z1, by: ((z1 - z0) / 5)) {
            box(((x0 + x1) / 2), y, z, ((x1 - x0) / 2), 0.6, 1.6, flat(E.cloth))
        }
    }

    private func steps(_ x: CGFloat, _ y: CGFloat, _ n: CGFloat, _ w: CGFloat, _ dx: CGFloat, _ rise: CGFloat) {
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            box((x + (i * dx)), y, 0, (abs(dx) / 2), w, ((i + 1) * rise), rock)
        }
    }

    func win(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ h: CGFloat, _ c: Faces = (E.woodDeep, E.woodDark, E.wood)) {
        box(x, y, z, a, 0.8, h, c)
    }

    func winR(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ b: CGFloat, _ h: CGFloat, _ c: Faces = (E.woodDeep, E.woodDark, E.wood)) {
        box(x, y, z, 0.8, b, h, c)
    }

    private func homes(_ n: CGFloat) {
        box(-26, -26, 0, 33, 31, 14, rock)
        four.flatHouse(-26, -26, 14, 26, 24, 56)
        if (n > 2) {
            four.flatHouse(-32, -32, 81, 15, 14, 30, door: false)
        }
        if (n > 1) {
            four.flatHouse(36, -32, 0, 20, 20, 58)
            box(6, -6, 0, 8, 8, 14, rock)
            box(8, 4, 0, 8, 6, 7, rock)
        }
        if (n > 2) {
            four.flatHouse(-40, 34, 0, 20, 19, 50)
            box(-4, 30, 0, 9, 9, 16, clay)
            box(-4, 30, 16, 5, 5, 6, clay)
            four.flatHouse(38, 30, 0, 20, 19, 44)
            for x in [24, 54] as [CGFloat] {
                box(x, 64, 0, 2, 2, 30, wood)
            }
            box(39, 57, 30, 19, 9, 3, clay)
            box(39, 57, 33, 15, 6, 1, linen)
        }
    }

    private func hut(_ n: CGFloat) {
        box(-4, -8, 0, 54, 44, 8, rock)
        if (n > 1) {
            box(-40, -26, 8, 18, 22, 84, wall)
            winR(-21, -26, 66, 5, 12, lit)
            box(-40, -26, 92, 21, 25, 6, clay)
            box(-40, -26, 97, 17, 21, 2, rock)
        }
        box(4, -12, 8, 38, 30, 50, wall)
        win(-10, 18.6, 8, 8, 32)
        win(20, 18.6, 28, 6, 12, ((n > 1) ? lit : hole))
        winR(42.6, -12, 30, 7, 13, ((n > 1) ? lit : hole))
        thatch(4, -12, 58, 44, 36, 30)
        if (n > 1) {
            box(-46, 14, 8, 9, 9, 16, clay)
            box(-46, 14, 24, 5, 5, 5, clay)
            for x in [-26, 40] as [CGFloat] {
                box(x, 46, 8, 3, 3, 40, wood)
            }
            box(7, 34, 48, 38, 15, 4, wood)
            box(7, 34, 52, 36, 13, 3, gold)
            box(54, 14, 8, 2, 2, 40, wood)
            box(54, 14, 48, 6, 6, 10, lit)
        }
    }
}
