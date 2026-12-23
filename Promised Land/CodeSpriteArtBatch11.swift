import SwiftUI

struct BatchElevenArt {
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
    var lawn: Faces { (E.leafShade, E.leafShade, E.bush) }
    var shine: Faces { seven.flat(E.goldShine) }
    var pearl: Faces { seven.flat(E.foam) }
    var night: Faces { (E.dome, E.domeShade, E.dome) }

    func draw(_ sprite: CodeSprite) {
        switch sprite {
        case .eden1: eden1()
        case .eden2: eden2()
        case .eden3: eden3()
        case .eden4: eden4()
        case .eden5: eden5()
        case .eden6: eden6()
        case .edenLawn: edenLawn()
        case .edenStream: edenStream()
        case .fourRivers: fourRivers()
        case .youngTree: youngTree()
        case .knowledgeTree: knowledgeTree()
        case .bedBuds: bedBuds()
        case .bedRose: bedRose()
        case .bedGold: bedGold()
        case .bedPurple: bedPurple()
        case .edenDoves: edenDoves()
        case .edenDucks: edenDucks()
        case .edenDeer: edenDeer()
        case .gentleLion: gentleLion()
        case .edenButterflies: edenButterflies()
        case .edenElephant: edenElephant()
        case .edenGiraffe: edenGiraffe()
        case .keepersTower: keepersTower()
        case .wildWaves: wildWaves()
        case .wanderStars: wanderStars()
        case .dryCloud: dryCloud()
        case .bareTrees: bareTrees()
        case .fireRescue: fireRescue()
        case .gloryDoor: gloryDoor()
        case .faithShields: faithShields()
        case .watchBell: watchBell()
        case .holyCity1: holyCity1()
        case .holyCity2: holyCity2()
        case .holyCity3: holyCity3()
        case .holyCity4: holyCity4()
        case .holyCity5: holyCity5()
        case .holyCity6: holyCity6()
        case .holyCity7: holyCity7()
        case .holyCity8: holyCity8()
        case .holyCity9: holyCity9()
        case .holyCity10: holyCity10()
        case .patmosSea: patmosSea()
        case .patmos: patmos()
        case .sevenLamps1: sevenLamps1()
        case .sevenLamps2: sevenLamps2()
        case .lifeTree: lifeTree()
        case .goldStreet: goldStreet()
        case .riverOfLife: riverOfLife()
        default: break
        }
    }
}

extension BatchElevenArt {

    func cloud(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ c: Faces? = nil) {
        let c = c ?? white
        seven.rd(x, y, z, 26 * s, 9 * s, c)
        seven.rd(x - 12 * s, y + 4 * s, z + 7 * s, 15 * s, 9 * s, c)
        seven.rd(x + 8 * s, y - 2 * s, z + 8 * s, 18 * s, 12 * s, c)
    }

    func star(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ c: Faces? = nil) {
        let c = c ?? gold
        for (i, w) in ([1, 2.2, 3.8, 6, 3.8, 2.2, 1] as [CGFloat]).enumerated() {
            box(x, y, z + CGFloat(i) * 2.4 * s, w * s, 1.8 * s, 2.5 * s, c)
        }
        box(x, y + 2 * s, z + 5 * s, 2.4 * s, 0.4, 7 * s, pearl)
    }

    func lifeTreeTop(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ s: CGFloat, _ F: [Faces]) {
        box(x, y, z, 9 * s, 9 * s, 5, wood)
        box(x, y, z + 4, 6 * s, 6 * s, 40 * s, wood)
        seven.rd(x, y, z + 36 * s, 44 * s, 17 * s, leaf)
        seven.rd(x, y, z + 53 * s, 38 * s, 15 * s, leaf)
        seven.rd(x, y, z + 68 * s, 28 * s, 12 * s, leaf)
        seven.rd(x, y, z + 80 * s, 16 * s, 8 * s, leaf)
        for (n, (i, k)) in ([(-14, 40), (0, 45), (13, 39)] as [(CGFloat, CGFloat)]).enumerated() {
            box(x + i * s, y + 44 * s, z + k * s, 3.8 * s, 1, 7 * s, F[n % F.count])
            box(x + 44 * s, y - i * s, z + (k + 2) * s, 1, 3.8 * s, 7 * s, F[(n + 1) % F.count])
        }
        for (n, (i, k)) in ([(-24, 41), (24, 42)] as [(CGFloat, CGFloat)]).enumerated() {
            box(x + i * s, y + 34 * s, z + k * s, 3.6 * s, 1, 6.6 * s, F[(n + 2) % F.count])
            box(x + 34 * s, y - i * s, z + k * s, 1, 3.6 * s, 6.6 * s, F[(n + 3) % F.count])
        }
        for (n, (i, k)) in ([(-9, 56), (9, 58)] as [(CGFloat, CGFloat)]).enumerated() {
            box(x + i * s, y + 38 * s, z + k * s, 3.4 * s, 1, 6.6 * s, F[(n + 1) % F.count])
            box(x + 38 * s, y - i * s, z + k * s, 1, 3.4 * s, 6.6 * s, F[(n + 2) % F.count])
        }
    }
}
