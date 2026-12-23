import SwiftUI

struct BatchSevenArt {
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
    func box(_ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
                     _ h: CGFloat, _ colors: Faces, _ pitch: CGFloat = 0) {
        drawBox(u, v, z, a, b, h, colors, pitch)
    }

    func flat(_ color: Color) -> Faces { (color, color, color) }

    func win(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ h: CGFloat, _ c: Faces = (E.woodDeep, E.woodDark, E.wood)) {
        box(x, y, z, a, 0.8, h, c)
    }

    func winR(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ b: CGFloat, _ h: CGFloat, _ c: Faces = (E.woodDeep, E.woodDark, E.wood)) {
        box(x, y, z, 0.8, b, h, c)
    }

    func bricks(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
                        _ h: CGFloat, _ rows: Int, _ n: Int) {
        box(x, y, z, a, b, h, wall)
        let rh = h / CGFloat(rows), su = a / CGFloat(n), sv = b / CGFloat(n)
        for r in 0..<rows {
            for i in 0..<n where (r * 2 + i) % 3 == 0 {
                let level = z + CGFloat(r) * rh
                box(x - a + su + CGFloat(i * 2) * su, y + b, level, su - 1, 0.6, rh - 1.5, rock)
                box(x + a, y - b + sv + CGFloat(i * 2) * sv, level, 0.6, sv - 1, rh - 1.5, rock)
            }
        }
    }

    func lowWall(_ x: CGFloat, _ y: CGFloat, _ len: CGFloat, _ along: String, _ h: CGFloat = 20) {
        let n: CGFloat = round((len / 11))
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            let o: CGFloat = ((((i - ((n - 1) / 2)) * 2) * len) / n)
            ((along == "u") ? box((x + o), y, 0, ((len / n) - 0.4), 5, h, (i.truncatingRemainder(dividingBy: 3) != 0 ? wall : rock)) : box(x, (y + o), 0, 5, ((len / n) - 0.4), h, (i.truncatingRemainder(dividingBy: 3) != 0 ? wall : rock)))
        }
    }

    func garland(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ n: CGFloat) {
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            let t: CGFloat = (i / (n - 1))
            box(((x - w) + ((2 * w) * t)), y, (z - (sin((t * CGFloat.pi)) * 9)), 3.4, 1.4, 7, [clay, gold, linen, grape][Int(i.truncatingRemainder(dividingBy: 4))])
        }
    }

    func disc(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ r: CGFloat, _ t: CGFloat, _ c: Faces) {
        let k: CGFloat = 9
        for i in stride(from: 0, to: k, by: CGFloat(1)) {
            let m: CGFloat = ((((i + 0.5) / k) * 2) - 1)
            let w: CGFloat = (sqrt((1 - (m * m))) * r)
            box(x, y, (z + (((i * 2) * r) / k)), w, t, (((2 * r) / k) + 0.3), c)
        }
    }

    let tile: Faces = (E.roofLight, E.roofDark, E.roofLight)
    let young: Faces = (E.bush, E.leaf, E.bush)
    var peach: Faces { (red.0, red.1, red.0) }
    let soil: Faces = (E.goldShade, E.woodLight, E.goldShade)
    let bronze: Faces = (E.goldDome, E.goldShade, E.goldShine)

    func draw(_ sprite: CodeSprite) {
        switch sprite {
        case .roadSide: roadSide()
        case .romeTown1: romeTown1()
        case .romeTown2: romeTown2()
        case .romeTown3: romeTown3()
        case .romeTown4: romeTown4()
        case .letterPost: letterPost()
        case .graftedOlive: graftedOlive()
        case .romanArch: romanArch()
        case .cypress: cypress()
        case .pottersWheel: pottersWheel()
        case .tentShop: tentShop()
        case .clothRack: clothRack()
        case .gatheringHouse1: gatheringHouse1()
        case .gatheringHouse2: gatheringHouse2()
        case .gatheringHouse3: gatheringHouse3()
        case .breadOven: breadOven()
        case .wreathStand: wreathStand()
        case .stoa: stoa()
        case .breadCup: breadCup()
        case .gong: gong()
        case .lighthouse1: lighthouse1()
        case .lighthouse2: lighthouse2()
        case .lighthouse3: lighthouse3()
        case .treasureJars1: treasureJars1()
        case .treasureJars2: treasureJars2()
        case .bronzeMirror: bronzeMirror()
        case .giftChest: giftChest()
        case .harbourCrane: harbourCrane()
        case .amphoraRack: amphoraRack()
        case .wallBasket: wallBasket()
        case .thornBush: thornBush()
        case .gardenBeds: gardenBeds()
        case .gardenHouse1: gardenHouse1()
        case .gardenHouse2: gardenHouse2()
        case .gardenHouse3: gardenHouse3()
        case .sapling: sapling()
        case .pomegranateTree: pomegranateTree()
        case .citronTree: citronTree()
        case .apricotTree: apricotTree()
        case .almondTree: almondTree()
        case .melonPatch: melonPatch()
        case .gardenGate: gardenGate()
        case .armouryHome1: armouryHome1()
        case .armouryHome2: armouryHome2()
        case .armouryHome3: armouryHome3()
        case .armourStand: armourStand()
        case .armourBelt: armourBelt()
        case .armourBreastplate: armourBreastplate()
        case .armourShoes: armourShoes()
        case .armourShield: armourShield()
        case .armourHelmet: armourHelmet()
        case .armourSword: armourSword()
        case .cornerstone: cornerstone()
        case .armourBench: armourBench()
        default: break
        }
    }

    func tiled(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ p: CGFloat) {
        box(x, y, z, a, b, 4, (E.roofLight, E.roofDark, E.roofDark))
        box(x, y, z, a, b, 4, tile, p)
        for i in stride(from: CGFloat(1), to: 4, by: 1) {
            let t: CGFloat = (i / 4)
            box(x, ((y + (b * (1 - t))) + 0.5), (((z + 4) + (p * t)) - 1), a, 0.8, 1.4, flat(E.roofDark))
        }
        box(x, y, ((z + 3) + p), a, 1.6, 2.4, gold)
    }

    func roman(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat, _ p: CGFloat = 16, _ w: Faces = (E.woodDeep, E.woodDark, E.wood), _ door: CGFloat = 1) {
        box(x, y, z, (a + 2), (b + 2), 4, rock)
        box(x, y, (z + 4), a, b, (h - 4), wall)
        if door != 0 {
            win((x - (a * 0.3)), (y + b), (z + 4), 6, min(30, (h * 0.6)))
        }
        win((x + (a * 0.4)), (y + b), (z + (h * 0.52)), 4.5, 12, w)
        winR((x + a), y, (z + (h * 0.52)), 5, 12, w)
        tiled(x, y, (z + h), (a + 4), (b + 4), p)
    }

    func col(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ h: CGFloat, _ r: CGFloat = 3) {
        box(x, y, z, (r + 1.6), (r + 1.6), 3, rock)
        box(x, y, (z + 3), r, r, (h - 6), wall)
        box(x, y, ((z + h) - 3), (r + 1.6), (r + 1.6), 3, rock)
    }

    func rd(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ r: CGFloat, _ h: CGFloat, _ c: Faces) {
        let q: [(CGFloat, CGFloat)] = [(r, (r * 0.42)), ((r * 0.76), (r * 0.76)), ((r * 0.42), r)]
        for (a, b) in q {
            box(x, y, z, a, b, h, c)
        }
        for (a, b) in q {
            box(x, y, (z + h), a, b, 0, c)
        }
    }

    func pot(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ c: Faces) {
        for (r, h, d) in [(7, 3, 0), (9.5, 4, 3), (11.5, 11, 7), (10, 4, 18), (8, 3, 22), (5.5, 5, 25), (7.5, 3, 30)] as [(CGFloat, CGFloat, CGFloat)] {
            rd(x, y, (z + (d * s)), (r * s), (h * s), c)
        }
    }

    func amphora(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ h: CGFloat, _ c: Faces) {
        box(x, y, z, 3, 3, (h * 0.2), c)
        box(x, y, (z + (h * 0.2)), 6.5, 6.5, (h * 0.45), c)
        box(x, y, (z + (h * 0.65)), 4, 4, (h * 0.12), c)
        box(x, y, (z + (h * 0.77)), 2.5, 2.5, (h * 0.16), c)
        box(x, y, (z + (h * 0.93)), 4, 4, (h * 0.07), c)
    }

    func ringXZ(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ r: CGFloat, _ n: CGFloat, _ s: CGFloat, _ cs: [Faces]) {
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            let t: CGFloat = (((i / n) * CGFloat.pi) * 2)
            box((x + (cos(t) * r)), y, ((z + (sin(t) * r)) - s), s, 2.4, (s * 2), cs[Int(i.truncatingRemainder(dividingBy: CGFloat(cs.count)))])
        }
    }

    func roundTop(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ c: Faces) {
        rd(x, y, z, s, (s * 0.7), c)
        rd(x, y, (z + (s * 0.7)), (s * 0.85), (s * 0.45), c)
        rd(x, y, (z + (s * 1.15)), (s * 0.5), (s * 0.3), c)
    }

    func fx(_ points: [(CGFloat, CGFloat)], _ y: CGFloat, _ s: CGFloat, _ c: Faces) {
        for (x, z) in points {
            box(x, y, z, s, 2, (s * 2), c)
        }
    }
    func fy(_ points: [(CGFloat, CGFloat)], _ x: CGFloat, _ s: CGFloat, _ c: Faces) {
        for (y, z) in points {
            box(x, y, z, 2, s, (s * 2), c)
        }
    }

    func town(_ n: CGFloat) {
        let w: Faces = ((n > 3) ? lit : hole)
        box(-12, -18, 0, 46, 38, 5, rock)
        roman(-14, -26, 5, 34, 24, 52, 18, w)
        if (n > 2) {
            box(-14, -26, 57, 24, 18, 40, wall)
            for x in [-28, -14, 0] as [CGFloat] {
                win(x, -8, 74, 4.5, 15, w)
            }
            winR(10, -26, 74, 5, 15, w)
            tiled(-14, -26, 97, 29, 22, 16)
        }
        for x in [-42, -24, -4, 14] as [CGFloat] {
            col(x, 14, 5, 38)
        }
        box(-14, 8, 43, 35, 11, 4, clay)
        if (n > 3) {
            garland(-14, 20.5, 38, 32, 11)
        }
        if (n > 1) {
            roman(43, -34, 0, 16, 19, 50, 14, w)
        }
        if (n > 2) {
            roman(-46, 42, 0, 16, 16, 40, 13, w)
        }
        if (n > 3) {
            box(-8, 44, 0, 8, 8, 14, rock)
            box(-8, 44, 14, 6, 6, 0.6, water)
            roman(40, 38, 0, 18, 15, 42, 13, w)
        }
    }

    func roadSide() {
        let s: Faces = (E.stoneShade, E.stoneShade, E.wallTop)
        let o: [CGFloat] = [0, 1.5, 3, 2, 0, -2, -3, -1.5, 0]
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            box(o[Int(i)], ((i * 18) - 72), 0, 13, 9.2, 2, s)
        }
        for i in stride(from: CGFloat(0), to: 9, by: 1) {
            for j in [-6, 6] as [CGFloat] {
                box((o[Int(i)] + j), (((i * 18) - 72) + ((j > 0) ? 3 : -1)), 2, 4.6, ((j > 0) ? 5 : 7), 0.7, ((i + j).truncatingRemainder(dividingBy: 4) != 0 ? rock : flat(E.stone)))
            }
        }
    }

    func romeTown1() {
        town(1)
    }

    func romeTown2() {
        town(2)
    }

    func romeTown3() {
        town(3)
    }

    func romeTown4() {
        town(4)
    }

    func letterPost() {
        box(0, 0, 0, 54, 44, 7, rock)
        box(0, -14, 7, 42, 14, 84, wood)
        for r in stride(from: CGFloat(0), to: 3, by: 1) {
            for i in stride(from: CGFloat(0), to: 4, by: 1) {
                let x: CGFloat = (-30 + (i * 20))
                let z: CGFloat = (17 + (r * 24))
                win(x, 0, z, 8, 18)
                if (((r * 3) + i).truncatingRemainder(dividingBy: 5) != 1) {
                    box((x - 3), 1, (z + 1), 3, 1, 6, linen)
                    box((x + 3), 1, (z + 1), 3, 1, 6, (E.goldDome, E.goldShade, E.goldShine))
                    if (r + i).truncatingRemainder(dividingBy: 2) != 0 {
                        box(x, 1.2, (z + 7), 3, 1, 6, linen)
                    }
                }
            }
        }
        for z in [24, 52] as [CGFloat] {
            winR(42, -14, z, 9, 18, (E.woodDeep, E.woodDeep, E.woodDeep))
        }
        tiled(0, -14, 91, 50, 22, 22)
        box(-6, 28, 7, 30, 11, 26, woodL)
        box(-6, 28, 33, 33, 13, 4, wood)
        box(-6, 28, 37, 18, 9, 1.2, linen)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box(-6, (22 + (i * 3.4)), 38.2, (12 - (i.truncatingRemainder(dividingBy: 2) * 3)), 0.7, 0.4, flat(E.woodDark))
        }
        for x in [-26, 14] as [CGFloat] {
            box(x, 28, 37, 2.6, 10.5, 5, linen)
        }
        box(4, 35, 38.3, 3.2, 2.2, 2, clay)
        box(40, 26, 7, 9, 8, 20, clay)
        box(40, 26, 27, 10, 9, 5, dark)
        box(40, 34.5, 17, 3, 0.8, 6, gold)
    }

    func graftedOlive() {
        box(0, 0, 0, 24, 22, 12, wood)
        box(-7, 3, 12, 14, 13, 40, wood)
        box(9, -3, 12, 11, 11, 56, wood)
        box(-26, 8, 46, 15, 10, 24, wood)
        box(28, -6, 56, 14, 10, 18, wood)
        box(-7, 3, 26, 15.5, 14.5, 7, linen)
        box(26, -28, 78, 36, 32, 42, leaf)
        box(-30, -22, 86, 36, 34, 48, leaf)
        box(34, 24, 58, 6, 6, 24, woodL)
        box(34, 24, 60, 8, 8, 8, linen)
        box(-20, 34, 54, 6, 6, 20, woodL)
        box(-20, 34, 56, 8, 8, 8, linen)
        box(32, 26, 82, 34, 30, 34, young)
        box(-26, 32, 76, 32, 28, 34, young)
        box(0, -10, 126, 38, 34, 34, leaf)
        box(0, 14, 112, 30, 28, 24, leaf)
        box(4, 16, 136, 18, 16, 16, young)
        for (x, y, z) in [(-40, 44, 110), (-20, 38, 110), (-34, 20, 110), (20, 40, 116), (44, 34, 116), (30, 14, 116), (0, 20, 152), (12, 10, 152)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, z, 4.5, 4.5, 4.5, (x.truncatingRemainder(dividingBy: 4) != 0 ? linen : red))
        }
        for (x, z) in [(-50, 86), (-34, 80), (-14, 92)] as [(CGFloat, CGFloat)] {
            box(x, 61, z, 4.5, 2, 9, hole)
        }
        for (x, z) in [(10, 88), (28, 98), (50, 90)] as [(CGFloat, CGFloat)] {
            box(x, 57, z, 4.5, 2, 9, hole)
        }
        for (y, z) in [(6, 90), (28, 98), (44, 88)] as [(CGFloat, CGFloat)] {
            box(67, y, z, 2, 4.5, 9, hole)
        }
        for (x, z) in [(-16, 118), (12, 122)] as [(CGFloat, CGFloat)] {
            box(x, 43, z, 4.5, 2, 9, hole)
        }
    }

    func romanArch() {
        for x in [-44, 44] as [CGFloat] {
            box(x, 0, 0, 20, 18, 8, rock)
            bricks(x, 0, 8, 16, 14, 84, 5, 2)
            box(x, 0, 92, 19, 17, 5, rock)
            if (x < 0) {
                box(-24, 0, 72, 4, 13, 25, wall)
                box(-15, 0, 83, 5, 13, 14, wall)
                box(15, 0, 83, 5, 13, 14, wall)
                box(24, 0, 72, 4, 13, 25, wall)
            }
        }
        box(0, 0, 97, 62, 15, 20, wall)
        box(0, 15, 97, 8, 2, 20, rock)
        box(0, 0, 117, 66, 19, 6, rock)
        box(0, 0, 123, 54, 13, 16, wall)
        for i in stride(from: CGFloat(0), to: 4, by: 1) {
            box((-24 + (i * 16)), 13.4, 128, 5, 0.5, 6, flat(E.stoneShade))
        }
        box(0, 0, 139, 58, 17, 5, clay)
        ringXZ(-44, 15.5, 56, 8, 10, 2.6, [leaf])
        ringXZ(44, 15.5, 56, 8, 10, 2.6, [leaf])
    }

    func cypress() {
        box(0, 0, 0, 9, 9, 16, wood)
        var z: CGFloat = 12
        for (r, h) in [(17, 26), (22, 34), (21, 34), (18, 32), (14, 28), (10, 24), (6, 18), (3, 12)] as [(CGFloat, CGFloat)] {
            rd(0, 0, z, r, h, leaf)
            z += (h - 2)
        }
    }

    func pottersWheel() {
        box(0, 0, 0, 58, 46, 5, wood)
        for y in [-30, -4] as [CGFloat] {
            box(-42, y, 5, 12, 11, 3, rock)
        }
        pot(-42, -30, 8, 1.5, tile)
        pot(-42, -2, 8, 1.2, peach)
        rd(8, -2, 5, 34, 8, rock)
        box(8, -2, 13, 5, 5, 34, wood)
        rd(8, -2, 47, 24, 6, woodL)
        rd(8, -2, 53, 12, 4, tile)
        rd(8, -2, 57, 16, 14, tile)
        rd(8, -2, 71, 13, 8, tile)
        rd(8, -2, 79, 16, 4, tile)
        rd(8, -2, 83.2, 12, 0, hole)
        box(-28, 36, 5, 14, 8, 14, wood)
        box(-28, 36, 19, 15, 9, 3, woodL)
        box(-32, 36, 22, 7, 6, 8, red)
        rd(34, 36, 5, 11, 12, wood)
        rd(34, 36, 17.2, 8, 0, water)
    }
}
