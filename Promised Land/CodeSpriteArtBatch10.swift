import SwiftUI

struct BatchTenArt {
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
    var nine: BatchNineArt { BatchNineArt(drawBox: drawBox) }
    var peach: Faces { seven.peach }
    var white: Faces { nine.white }
    var iron: Faces { nine.iron }
    var flatTop: Faces { nine.flatTop }
    var ripe: Faces { nine.ripe }
    var stoneF: Faces { nine.stoneF }

    func draw(_ sprite: CodeSprite) {
        switch sprite {
        case .livingHouse1: livingHouse1()
        case .livingHouse2: livingHouse2()
        case .livingHouse3: livingHouse3()
        case .livingHouse4: livingHouse4()
        case .stoneYard: stoneYard()
        case .goldFire: goldFire()
        case .stoneLift: stoneLift()
        case .arkModel: arkModel()
        case .flock: flock()
        case .lionRock: lionRock()
        case .lampHill1: lampHill1()
        case .lampHill2: lampHill2()
        case .lampHill3: lampHill3()
        case .nightPath: nightPath()
        case .pathLamp: pathLamp()
        case .virtueSteps: virtueSteps()
        case .brightMountain: brightMountain()
        case .morningStar: morningStar()
        case .drySpring: drySpring()
        case .signpost: signpost()
        case .sundial: sundial()
        case .newEarth: newEarth()
        case .brightHouse1: brightHouse1()
        case .brightHouse2: brightHouse2()
        case .brightHouse3: brightHouse3()
        case .brightHouse4: brightHouse4()
        case .brightHouse5: brightHouse5()
        case .glowGround: glowGround()
        case .lanternArch: lanternArch()
        case .oilStand: oilStand()
        case .childSwing: childSwing()
        case .heartGarden: heartGarden()
        case .threeWitnesses: threeWitnesses()
        case .ladyCottage: ladyCottage()
        case .flowerLawn: flowerLawn()
        case .roseArch: roseArch()
        case .toyYard: toyYard()
        case .inkTable: inkTable()
        case .faceChairs: faceChairs()
        case .doveCote: doveCote()
        case .watchGate: watchGate()
        case .flowerBarrow: flowerBarrow()
        case .guestHouse: guestHouse()
        case .guestRoad: guestRoad()
        case .packCamel: packCamel()
        case .stewPot: stewPot()
        case .bunkBeds: bunkBeds()
        case .sendTable: sendTable()
        case .milestone: milestone()
        case .staffRack: staffRack()
        case .hitchTrough: hitchTrough()
        default: break
        }
    }

    func stones(
        _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ h: CGFloat, _ n: CGFloat,
        _ m: CGFloat
    ) {
        let C = [wall, rock, peach, linen, gold, wall, ripe, rock, linen, peach, wall] as [Faces]
        let rows: CGFloat = round(h / 9)
        let rh: CGFloat = (h / rows)
        box(x, y, z, a, b, h, (E.goldShade, E.woodLight, E.wallTop))
        for r in stride(from: CGFloat(0), to: rows, by: 1) {
            for s in stride(from: CGFloat(0), to: 2, by: 1) {
                let k: CGFloat = (s != 0 ? m : n)
                let w: CGFloat = (((s != 0 ? b : a) * 2) / k)
                let o: CGFloat = CGFloat(Int(r) % 2)
                for i in stride(from: CGFloat(0), to: (k + o), by: 1) {
                    let p: CGFloat = (o != 0 ? max(0, (i - 0.5)) : i)
                    let q: CGFloat = (o != 0 ? min(k, (i + 0.5)) : (i + 1))
                    let c = C[Int(CGFloat(Int((((r * 4) + (i * 3)) + (s * 5))) % 11))]
                    let mid: CGFloat = (((p + q) / 2) * w)
                    let half: CGFloat = ((((q - p) / 2) * w) - 0.7)
                    if s != 0 {
                        box((x + a), ((y - b) + mid), ((z + (r * rh)) + 0.6), 0.7, half, (rh - 1.3), c)
                    } else {
                        box(((x - a) + mid), (y + b), ((z + (r * rh)) + 0.6), half, 0.7, (rh - 1.3), c)
                    }
                }
            }
        }
    }

    func roofC(
        _ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat, _ p: CGFloat, _ c: Faces, _ d: Color
    ) {
        box(x, y, z, a, b, 4, (c.0, c.1, c.1))
        box(x, y, z, a, b, 4, (c.0, c.1, c.0), p)
        for i in stride(from: CGFloat(1), to: 4, by: 1) {
            let t: CGFloat = (i / 4)
            box(x, ((y + (b * (1 - t))) + 0.5), (((z + 4) + (p * t)) - 1), a, 0.8, 1.4, seven.flat(d))
        }
        box(x, y, ((z + 3) + p), a, 1.6, 2.4, gold)
    }

    func doorway(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ h: CGFloat, _ c: Faces) {
        box(x, y, z, (a + 3), 1, (h + 4), rock)
        seven.win(x, (y + 1), z, a, (h - 4), c)
        seven.win(x, (y + 1), ((z + h) - 4), (a - 2.4), 4, c)
    }

    func flame(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat) {
        box(x, y, z, (5 * s), (5 * s), (7 * s), clay)
        box(x, y, (z + (7 * s)), (3.6 * s), (3.6 * s), (7 * s), gold)
        box(x, y, (z + (14 * s)), (1.8 * s), (1.8 * s), (6 * s), seven.flat(E.goldShine))
    }

    func lamb(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
        func b(_ i: CGFloat, _ j: CGFloat, _ z: CGFloat, _ a: CGFloat, _ c: CGFloat, _ h: CGFloat, _ f: Faces) {
            box((x + (i * s)), (y + (j * s)), (z * s), (a * s), (c * s), (h * s), f)
        }
        for i in [-9, 9] as [CGFloat] {
            for j in [-5, 5] as [CGFloat] {
                b(i, j, 0, 2.2, 2.2, 9, wood)
            }
        }
        b(0, 0, 8, 15, 10, 15, white)
        b(0, 0, 23, 11, 7, 3, white)
        b(17, 0, 15, 5, 5.4, 11, wood)
        b(15, 0, 24, 5, 6, 4, white)
        b(18, 5.6, 20, 1.2, 0.4, 2.4, hole)
    }

    func plant(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ c: Faces) {
        box(x, y, z, 6, 6, 9, clay)
        box(x, y, (z + 9), 7.4, 7.4, 10, leaf)
        box(x, y, (z + 19), 4.6, 4.6, 5, c)
    }

    func living(_ n: CGFloat) {
        box(0, 0, 0, 66, 62, 6, rock)
        if n < 4 {
            let H: CGFloat = ((n < 2) ? 18 : ((n < 3) ? 54 : 81))
            stones(-8, -44, 6, 46, 5, H, 6, 1)
            stones(-49, -8, 6, 5, 31, H, 1, 4)
            if n < 2 {
                box(-30, -20, 6, 12, 9, 9, peach)
                box(-6, -14, 6, 9, 8, 9, ripe)
            }
            if n > 2 {
                for i in stride(from: CGFloat(0), to: 5, by: 1) {
                    box((-44 + (i * 18)), -11, 87, 2.6, 39, 4, wood)
                }
            }
            stones(33, -8, 6, 5, 31, H, 1, 4)
            if n < 2 {
                stones(-34, 23, 6, 20, 5, 18, 3, 1)
                stones(22, 23, 6, 16, 5, 18, 2, 1)
            } else {
                stones(-8, 23, 6, 46, 5, H, 6, 1)
                doorway(-14, 28, 6, 9, 36, hole)
                if n > 2 {
                    for x in [-38, 16] as [CGFloat] {
                        seven.win(x, 28.6, 46, 5, 16)
                    }
                }
            }
            if n == 2 {
                for (x, c) in [(-46, linen), (-30, gold), (18, peach), (32, ripe)] as [(CGFloat, Faces)] {
                    box(x, 23, 60, 6, 5, 8, c)
                }
            }
            if n == 3 {
                for x in [-48, 28] as [CGFloat] {
                    box(x, 46, 6, 2, 2, 84, woodL)
                }
                box(-10, 46, 52, 42, 8, 3, wood)
                for (x, c) in [(-26, peach), (-10, linen), (4, ripe)] as [(CGFloat, Faces)] {
                    box(x, 46, 55, 6, 5, 7, c)
                }
                box(-10, -11, 91, 3, 40, 4, woodL)
            }
            for (x, y, c) in eight.byDepth(
                [
                    (54, -34, peach), (54, -14, linen), (54, 8, gold), (-46, 50, ripe), (52, 44, peach),
                    (30, 52, linen),
                ] as [(CGFloat, CGFloat, Faces)], coordinates: { ($0.0, $0.1) })
            {
                if (n < 3) || (x > 40) {
                    box(x, y, 6, 8, 6, 8, c)
                }
            }
            return
        }
        stones(-12, -14, 6, 42, 34, 72, 6, 5)
        box(-22, 20, 6, 14, 1.2, 45, rock)
        seven.win(-22, 21.4, 6, 9, 33, dark)
        seven.win(-22, 21.4, 39, 6, 5, dark)
        box(-15, 22.4, 22, 1.2, 0.6, 3, gold)
        for x in [4, 22] as [CGFloat] {
            box(x, 20.8, 32, 7, 0.8, 22, wood)
            seven.win(x, 21.8, 34, 5, 18, seven.flat(E.goldShine))
        }
        for y in [-34, 4] as [CGFloat] {
            box(30.8, y, 46, 0.8, 7, 20, dark)
            seven.winR(31.8, y, 48, 5, 16, lit)
        }
        roofC(-12, -14, 78, 48, 40, 26, ripe, E.domeShade)
        stones(-12, -18, 92, 24, 18, 40, 4, 3)
        for x in [-22, -3] as [CGFloat] {
            box(x, 0.8, 106, 7, 0.8, 21, wood)
            seven.win(x, 1.8, 108, 5, 17, seven.flat(E.goldShine))
        }
        box(12.8, -18, 106, 0.8, 7, 21, dark)
        seven.winR(13.8, -18, 108, 5, 17, lit)
        roofC(-12, -18, 132, 29, 23, 18, ripe, E.domeShade)
        box(-12, -18, 154, 5, 5, 8, gold)
        box(-12, -18, 162, 2, 2, 12, gold)
        stones(46, -24, 6, 15, 24, 45, 2, 3)
        box(46, 0.8, 22, 7, 0.8, 19, wood)
        seven.win(46, 1.8, 24, 5, 15, seven.flat(E.goldShine))
        box(61.8, -24, 24, 0.8, 8, 19, dark)
        seven.winR(62.8, -24, 26, 6, 15, lit)
        roofC(46, -24, 51, 19, 28, 16, ripe, E.domeShade)
        for i in stride(from: CGFloat(0), to: 2, by: 1) {
            box(-22, (26 + (i * 7)), 6, 15, 4, (6 - (i * 3)), wall)
        }
        for (x, y, c) in [(-46, 32, red), (4, 34, gold), (46, 20, red), (-46, 50, gold)]
            as [(CGFloat, CGFloat, Faces)]
        {
            plant(x, y, 6, c)
        }
        box(34, 44, 6, 20, 7, 9, wood)
        box(34, 44, 15, 21, 8, 3, woodL)
    }

    func livingHouse1() {
        living(1)
    }

    func livingHouse2() {
        living(2)
    }

    func livingHouse3() {
        living(3)
    }

    func livingHouse4() {
        living(4)
    }

    func stoneYard() {
        let C = [wall, rock, peach, linen, rock, gold, wall, ripe, linen, rock, peach] as [Faces]
        box(0, 0, 0, 63, 63, 2, (E.goldShade, E.goldShade, E.wallTop))
        for r in stride(from: CGFloat(0), to: 7, by: 1) {
            let o: CGFloat = CGFloat(Int(r) % 2)
            for i in stride(from: CGFloat(0), to: (4 + o), by: 1) {
                let p: CGFloat = (o != 0 ? max(0, (i - 0.5)) : i)
                let q: CGFloat = (o != 0 ? min(4, (i + 0.5)) : (i + 1))
                box(
                    (-60 + (((p + q) / 2) * 30)), (-51 + (r * 17)), 2, (((q - p) * 15) - 1), 7.4, 0.6,
                    seven.flat(C[Int(CGFloat(Int(((r * 4) + (i * 3))) % 11))].2))
            }
        }
    }

    func goldFire() {
        seven.rd(0, 0, 0, 50, 6, rock)
        box(-6, -10, 6, 30, 24, 30, wall)
        seven.win(-6, 14, 8, 14, 20)
        for (x, h) in [(-13, 12), (-5, 16), (2, 11)] as [(CGFloat, CGFloat)] {
            box(x, 15, 9, 3.4, 0.6, h, ((x < -8) ? clay : lit))
        }
        box(-6, -10, 36, 34, 28, 5, rock)
        for (x, y) in [(-22, -22), (10, -22), (-22, 2), (10, 2)] as [(CGFloat, CGFloat)] {
            box(x, y, 41, 7, 6, 6, dark)
        }
        for (x, y) in [(-20, -10), (8, -20), (8, 0)] as [(CGFloat, CGFloat)] {
            flame(x, y, 44, 0.9)
        }
        seven.rd(-6, -10, 44, 13, 5, iron)
        seven.rd(-6, -10, 49, 17, 13, iron)
        seven.rd(-6, -10, 62, 19, 4, iron)
        seven.rd(-6, -10, 66.2, 15, 0, seven.flat(E.goldShine))
        seven.rd(-8, -11, 66.4, 7, 0, seven.flat(E.foam))
        for (x, y, z) in [(34, -6, 6), (34, 12, 6), (34, 3, 13)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, z, 10, 7, 6, bronze)
        }
        box(-18, 38, 6, 16, 5, 4, wood)
        box(-18, 38, 10, 2.6, 14, 3, iron)
    }

    func stoneLift() {
        box(0, 0, 0, 58, 30, 5, wood)
        for x in [-46, 46] as [CGFloat] {
            box(x, 0, 5, 5, 5, 122, wood)
            box(x, 0, 5, 9, 9, 6, dark)
        }
        box(0, 0, 122, 56, 6, 9, woodL)
        seven.disc(0, 0, 104, 9, 6, flatTop)
        box(0, 0, 113, 2, 2, 10, iron)
        for x in [-9, 9] as [CGFloat] {
            box(x, 2, 62, 1, 1, 44, linen)
        }
        box(0, 0, 40, 20, 15, 20, peach)
        box(0, 15.2, 43, 16, 0.5, 14, seven.flat(red.2))
        for x in [-11, 11] as [CGFloat] {
            box(x, 0, 39.6, 1.4, 15.8, 21.2, linen)
        }
        box(-26, 20, 5, 11, 8, 10, ripe)
        box(26, 20, 5, 12, 8, 10, linen)
        box(24, 20, 15, 9, 7, 8, gold)
    }

    func arkModel() {
        seven.rd(0, 0, 0, 76, 5, rock)
        seven.rd(0, 0, 5, 71, 3, seven.flat(E.water))
        for (x, y, l) in [(-46, 30, 10), (20, 48, 12), (54, 8, 8), (-10, 58, 9)] as [(CGFloat, CGFloat, CGFloat)] {
            box(x, y, 8, l, 1.4, 0.4, seven.flat(E.foam))
        }
        for (index, (a, b)) in ([(40, 14), (46, 18), (51, 21), (55, 23)] as [(CGFloat, CGFloat)]).enumerated() {
            let i = CGFloat(index)
            box(0, 0, (7 + (i * 8)), a, b, 8.2, (CGFloat(Int(i) % 2) != 0 ? woodL : wood))
        }

        for s in [-1, 1] as [CGFloat] {
            box((s * 57), 0, 31, 5, 16, 14, wood)
            box((s * 60), 0, 43, 4, 11, 9, woodL)
        }
        box(0, 0, 39, 56, 24, 4, woodL)
        box(0, -2, 43, 40, 16, 25, wood)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            seven.win((-30 + (i * 15)), 14, 50, 4, 10, ((i == 2) ? lit : hole))
        }
        seven.winR(40, -2, 48, 6, 14, lit)
        roofC(0, -2, 68, 46, 22, 18, (E.goldDome, E.goldShade, E.goldShine), E.goldShade)
        box(4, 24, 14, 9, 1, 24, dark)
        for i in stride(from: CGFloat(0), to: 5, by: 1) {
            box(4, (27 + (i * 5)), (19 - (i * 4)), 8, 2.8, 2.4, woodL)
        }
        lamb(-34, 38, 0.62)
        lamb(-28, 54, 0.62)
        dove(20, -2, 92, 1)
        box(31, -2, 100, 3, 1, 4, leaf)
    }

    func flock() {
        seven.rd(0, 0, 0, 76, 4, (E.leafShade, E.leafShade, E.bush))
        seven.lowWall(6, -50, 50, "u", 20)
        seven.lowWall(-50, 6, 50, "v", 20)
        box(-50, -50, 0, 7, 7, 24, rock)
        lamb(-24, -24, 1.15)
        lamb(22, -30, 1)
        lamb(-26, 22, 1)
        box(16, 8, 4, 2.6, 2.6, 112, wood)
        box(20, 8, 114, 6, 2.6, 5, wood)
        box(26, 8, 106, 2.6, 2.6, 12, wood)
        box(22, 8, 102, 3, 2.6, 4, wood)
        lamb(34, 24, 1.2)
        box(-4, 48, 4, 16, 8, 7, wood)
        box(-4, 48, 11, 13, 5, 0.4, water)
    }

    func lionRock() {
        seven.rd(0, 0, 0, 70, 12, rock)
        seven.rd(-4, -4, 12, 58, 10, wall)
        let c = (E.goldDome, E.goldShade, E.goldShine)
        box(-48, 0, 56, 4, 2.6, 5, c)
        box(-53, 0, 56, 2.6, 2.6, 24, c)
        box(-53, 0, 80, 4, 4.6, 8, dark)
        for x in [-36, 14] as [CGFloat] {
            for y in [-9, 9] as [CGFloat] {
                box(x, y, 22, 5.4, 5, 26, c)
                box((x + 3), y, 22, 7, 5.4, 5, c)
            }
        }
        box(-14, 0, 46, 32, 14, 22, c)
        box(19, 0, 42, 8, 20, 40, wood)
        box(27, 0, 38, 5, 17, 46, dark)
        box(21, 0, 82, 7, 13, 6, wood)
        for y in [-13, 13] as [CGFloat] {
            box(30, y, 76, 3, 4, 8, c)
        }
        box(36, 0, 48, 7, 12, 28, c)
        box(46, 0, 48, 6, 8, 11, linen)
        box(52.2, 0, 54, 0.6, 4, 4, hole)
        box(52.2, 0, 49, 0.6, 5, 3, red)
        for y in [-7, 7] as [CGFloat] {
            box(43.2, y, 64, 0.6, 2.4, 5, hole)
        }
    }
}
