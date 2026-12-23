import SwiftUI

struct BatchFiveArt {
    typealias Faces = (Color, Color, Color)
    typealias E = Earthy
    let box: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, Faces) -> Void

    private let leaf: Faces = (E.leaf, E.leafShade, E.bush)
    private let wood: Faces = (E.wood, E.woodDark, E.woodLight)
    private let rock: Faces = (E.stone, E.stoneShade, E.wallTop)
    private let gold: Faces = (E.goldDome, E.goldShade, E.goldShine)
    private let clay: Faces = (E.roofLight, E.roofDark, E.goldDome)
    private let linen: Faces = (E.cloth, E.clothShade, E.foam)
    private let wall: Faces = (E.wallLeft, E.wallRight, E.wallTop)
    private let dark: Faces = (E.woodDark, E.woodDeep, E.wood)
    private let hole: Faces = (E.woodDeep, E.woodDark, E.wood)
    private let grape: Faces = (E.dome, E.domeShade, E.domeShine)
    private var red: Faces {
        let walls = E.walls(.clay)
        return (walls.left, walls.right, walls.top)
    }

    func draw(_ sprite: CodeSprite) {
        switch sprite {
        case .watchtower1:
            box(0, 0, 0, 50, 50, 18, rock)
            bricks(0, 0, 18, 38, 38, 64, 3, 3)
            box(-28, -28, 82, 9.5, 9.5, 20, wall)
            box(0, -28, 82, 9.5, 9.5, 20, wall)
            box(28, -28, 82, 9.5, 9.5, 20, rock)
            box(-28, 0, 82, 9.5, 9.5, 20, wall)
            box(-12, 38, 18, 9, 1, 34, hole)
            box(-46, 46, 0, 3, 3, 128, wood)
            box(46, 46, 0, 3, 3, 128, wood)
            box(46, -46, 0, 3, 3, 128, wood)
            box(0, 46, 86, 50, 6, 4, wood)
            box(46, 0, 86, 6, 50, 4, wood)
            box(22, 60, 0, 11, 8, 14, rock)
            box(24, 46, 90, 9, 6, 12, rock)
        case .watchtower:
            box(0, 0, 0, 50, 50, 18, rock)
            bricks(0, 0, 18, 38, 38, 64, 3, 3)
            bricks(0, 0, 82, 33, 33, 88, 4, 3)
            box(-12, 38, 18, 9, 1, 34, hole)
            box(33, 0, 118, 1, 5, 22, hole)
            box(8, 43, 18, 2, 2, 152, wood)
            box(28, 43, 18, 2, 2, 152, wood)
            box(18, 43, 28, 10, 2, 3, wood)
            box(18, 43, 44, 10, 2, 3, wood)
            box(18, 43, 60, 10, 2, 3, wood)
            box(18, 43, 76, 10, 2, 3, wood)
            box(18, 43, 92, 10, 2, 3, wood)
            box(18, 43, 108, 10, 2, 3, wood)
            box(18, 43, 124, 10, 2, 3, wood)
            box(18, 43, 140, 10, 2, 3, wood)
            box(18, 43, 156, 10, 2, 3, wood)
            box(-24, 36, 158, 4, 6, 12, dark)
            box(36, -24, 158, 6, 4, 12, dark)
            box(0, 36, 158, 4, 6, 12, dark)
            box(36, 0, 158, 6, 4, 12, dark)
            box(24, 36, 158, 4, 6, 12, dark)
            box(36, 24, 158, 6, 4, 12, dark)
            box(0, 0, 170, 47, 47, 9, wood)
            box(0, -43, 179, 47, 4, 18, wall)
            box(-43, 0, 179, 4, 39, 18, wall)
            box(-38, -38, 179, 4, 4, 62, wood)
            box(38, -38, 179, 4, 4, 62, wood)
            box(-38, 38, 179, 4, 4, 62, wood)
            box(0, 0, 179, 9, 9, 14, gold)
            box(0, 0, 193, 7, 7, 12, clay)
            box(0, 0, 205, 4, 4, 10, gold)
            box(43, 0, 179, 4, 39, 18, wall)
            box(0, 43, 179, 47, 4, 18, wall)
            box(38, 38, 179, 4, 4, 62, wood)
            box(0, 0, 241, 50, 50, 7, clay)
            box(0, 0, 248, 36, 36, 8, clay)
            box(0, 0, 256, 20, 20, 8, clay)
        case .tabletStand:
            box(0, 0, 0, 66, 26, 10, wood)
            box(-58, -8, 10, 5, 5, 92, wood)
            box(0, -8, 10, 5, 5, 92, wood)
            box(58, -8, 10, 5, 5, 92, wood)
            box(0, -8, 84, 66, 4, 8, wood)
            box(-30, 6, 20, 25, 6, 82, rock)
            box(-30, 6, 102, 18, 6, 9, rock)
            box(-30, 6, 111, 10, 6, 5, rock)
            box(-30, 12.2, 34, 17, 0.6, 4, wood)
            box(-34, 12.2, 48, 13, 0.6, 4, wood)
            box(-30, 12.2, 62, 17, 0.6, 4, wood)
            box(-34, 12.2, 76, 13, 0.6, 4, wood)
            box(-30, 12.2, 90, 17, 0.6, 4, wood)
            box(30, 6, 20, 25, 6, 82, rock)
            box(30, 6, 102, 18, 6, 9, rock)
            box(30, 6, 111, 10, 6, 5, rock)
            box(30, 12.2, 34, 17, 0.6, 4, wood)
            box(26, 12.2, 48, 13, 0.6, 4, wood)
            box(30, 12.2, 62, 17, 0.6, 4, wood)
            box(26, 12.2, 76, 13, 0.6, 4, wood)
            box(30, 12.2, 90, 17, 0.6, 4, wood)
            box(0, 10, 10, 66, 8, 10, wood)
        case .deerHeights:
            box(0, 0, 0, 62, 58, 34, rock)
            box(-10, -8, 34, 48, 46, 32, rock)
            box(-12, -12, 66, 42, 32, 26, rock)
            box(36, 34, 34, 20, 18, 18, rock)
            box(-42, 48, 34, 14, 8, 12, rock)
            box(48, -34, 34, 11, 16, 22, rock)
            box(-44, 56, 46, 4, 4, 14, leaf)
            box(-34, 52, 34, 4, 4, 18, leaf)
            box(50, 40, 52, 4, 4, 18, leaf)
            box(44, 28, 52, 4, 4, 24, leaf)
            deer(-14, -12, 92)
        case .townSquare:
            box(0, 0, 0, 63, 63, 4, (E.stoneShade, E.stoneShade, E.stone))
            box(-50, -50, 4, 9.3, 9.3, 0.6, wall)
            box(-50, -30, 4, 9.3, 9.3, 0.6, rock)
            box(-50, -10, 4, 9.3, 9.3, 0.6, wall)
            box(-50, 10, 4, 9.3, 9.3, 0.6, rock)
            box(-50, 30, 4, 9.3, 9.3, 0.6, wall)
            box(-50, 50, 4, 9.3, 9.3, 0.6, rock)
            box(-30, -50, 4, 9.3, 9.3, 0.6, rock)
            box(-30, -30, 4, 9.3, 9.3, 0.6, wall)
            box(-30, -10, 4, 9.3, 9.3, 0.6, rock)
            box(-30, 10, 4, 9.3, 9.3, 0.6, wall)
            box(-30, 30, 4, 9.3, 9.3, 0.6, rock)
            box(-30, 50, 4, 9.3, 9.3, 0.6, wall)
            box(-10, -50, 4, 9.3, 9.3, 0.6, wall)
            box(-10, -30, 4, 9.3, 9.3, 0.6, rock)
            box(-10, -10, 4, 9.3, 9.3, 0.6, wall)
            box(-10, 10, 4, 9.3, 9.3, 0.6, rock)
            box(-10, 30, 4, 9.3, 9.3, 0.6, wall)
            box(-10, 50, 4, 9.3, 9.3, 0.6, rock)
            box(10, -50, 4, 9.3, 9.3, 0.6, rock)
            box(10, -30, 4, 9.3, 9.3, 0.6, wall)
            box(10, -10, 4, 9.3, 9.3, 0.6, rock)
            box(10, 10, 4, 9.3, 9.3, 0.6, wall)
            box(10, 30, 4, 9.3, 9.3, 0.6, rock)
            box(10, 50, 4, 9.3, 9.3, 0.6, wall)
            box(30, -50, 4, 9.3, 9.3, 0.6, wall)
            box(30, -30, 4, 9.3, 9.3, 0.6, rock)
            box(30, -10, 4, 9.3, 9.3, 0.6, wall)
            box(30, 10, 4, 9.3, 9.3, 0.6, rock)
            box(30, 30, 4, 9.3, 9.3, 0.6, wall)
            box(30, 50, 4, 9.3, 9.3, 0.6, rock)
            box(50, -50, 4, 9.3, 9.3, 0.6, rock)
            box(50, -30, 4, 9.3, 9.3, 0.6, wall)
            box(50, -10, 4, 9.3, 9.3, 0.6, rock)
            box(50, 10, 4, 9.3, 9.3, 0.6, wall)
            box(50, 30, 4, 9.3, 9.3, 0.6, rock)
            box(50, 50, 4, 9.3, 9.3, 0.6, wall)
            box(0, 0, 4.6, 24, 24, 0.5, gold)
            box(0, 0, 4.6, 20, 20, 0.5, rock)
            box(0, 0, 4.6, 11, 11, 0.5, clay)
            box(0, 0, 4.6, 8, 8, 0.5, rock)
        case .squareHouses:
            let houses = BatchFourArt(box: box)
            houses.flatHouse(-40, -40, 0, 24, 24, 96)
            houses.flatHouse(-44, -44, 103, 14, 14, 30, door: false)
            houses.flatHouse(8, -44, 0, 20, 19, 66)
            houses.flatHouse(-44, 8, 0, 19, 20, 58)
            houses.flatHouse(45, -43, 0, 16, 17, 80)
            houses.flatHouse(-43, 45, 0, 17, 16, 74)
            box(-2, -15, 0, 2, 2, 34, wood)
            box(18, -15, 0, 2, 2, 34, wood)
            box(8, -17, 34, 18, 10, 4, clay)
            box(-15, -2, 0, 2, 2, 30, wood)
            box(-15, 18, 0, 2, 2, 30, wood)
            box(-17, 8, 30, 10, 18, 4, gold)
            box(-29, -24, 74, 3.5, 1, 10, clay)
            box(-19, -24, 66, 3.5, 1, 10, gold)
            box(-9, -24, 60.143593539448986, 3.5, 1, 10, linen)
            box(1, -24, 58, 3.5, 1, 10, clay)
            box(11, -24, 60.14359353944898, 3.5, 1, 10, gold)
            box(21, -24, 66, 3.5, 1, 10, linen)
            box(31, -24, 74, 3.5, 1, 10, clay)
        case .singers1:
            person(-34, -14, 1.5, linen, clay, dark, 0)
            person(30, -24, 1.6, clay, gold, wood, 0)
            person(4, 34, 1.5, grape, linen, dark, 0)
        case .singers2:
            person(-46, -30, 1.45, grape, gold, dark, 1)
            person(24, -48, 1.5, linen, clay, wood, 1)
            person(-14, 22, 1.5, clay, linen, dark, 1)
            person(50, 10, 1.4, gold, wood, wood, 1)
        case .templeWall1:
            box(0, 0, 0, 68, 56, 14, rock)
            rising(0, -44, 14, 8, 11, 17, "u", [3, 3, 2, 2, 1])
            rising(-54, 8, 14, 8, 11, 17, "v", [2, 2, 1, 1])
            box(18, 8, 14, 12, 10, 12, rock)
            box(-14, 14, 14, 12, 10, 12, wall)
        case .templeWall2:
            box(0, 0, 0, 68, 56, 14, rock)
            rising(0, -44, 14, 8, 11, 17, "u", [9, 9, 8, 7, 6])
            rising(-54, 8, 14, 8, 11, 17, "v", [8, 8, 7, 6])
            box(-24, -34, 14, 7, 7, 132, gold)
            box(-24, -34, 146, 10, 10, 8, gold)
            box(16, -34, 14, 7, 7, 100, gold)
            box(16, -34, 114, 10, 10, 8, gold)
            box(-14, -22, 14, 2.5, 2.5, 112, wood)
            box(24, -22, 14, 2.5, 2.5, 112, wood)
            box(60, -22, 14, 2.5, 2.5, 112, wood)
            box(24, -26, 58, 42, 8, 4, wood)
            box(24, -26, 102, 42, 8, 4, wood)
            box(44, -26, 106, 9, 6, 12, rock)
            box(8, -26, 62, 8, 6, 11, rock)
            box(34, -14, 14, 2, 2, 92, wood)
            box(48, -14, 14, 2, 2, 92, wood)
            box(41, -14, 24, 7, 2, 3, wood)
            box(41, -14, 38, 7, 2, 3, wood)
            box(41, -14, 52, 7, 2, 3, wood)
            box(41, -14, 66, 7, 2, 3, wood)
            box(41, -14, 80, 7, 2, 3, wood)
            box(41, -14, 94, 7, 2, 3, wood)
            rising(50, 16, 14, 8, 11, 17, "v", [2, 2, 3])
            rising(-40, 48, 14, 8, 11, 17, "u", [4, 3])
            rising(38, 48, 14, 8, 11, 17, "u", [3, 2])
        case .cutStones:
            box(-42, -26, 0, 20, 24, 30, rock)
            box(0, -26, 0, 20, 24, 30, wall)
            box(42, -26, 0, 20, 24, 30, rock)
            box(-42, 26, 0, 20, 24, 30, rock)
            box(0, 26, 0, 20, 24, 30, wall)
            box(42, 26, 0, 20, 24, 30, rock)
            box(-22, -22, 30, 20, 21, 30, wall)
            box(20, -22, 30, 20, 21, 30, rock)
            box(-22, 22, 30, 20, 21, 30, wall)
            box(20, 22, 30, 20, 21, 30, rock)
            box(-4, -4, 60, 21, 22, 30, wall)
        case .timber:
            box(-56, 0, 0, 5, 40, 8, dark)
            box(56, 0, 0, 5, 40, 8, dark)
            box(0, -24, 8, 80, 10, 19, wood)
            box(80.5, -24, 12, 0.6, 6, 11, gold)
            box(0, 0, 8, 80, 10, 19, wood)
            box(80.5, 0, 12, 0.6, 6, 11, gold)
            box(0, 24, 8, 80, 10, 19, wood)
            box(80.5, 24, 12, 0.6, 6, 11, gold)
            box(0, -12, 28, 80, 10, 19, wood)
            box(80.5, -12, 32, 0.6, 6, 11, gold)
            box(0, 12, 28, 80, 10, 19, wood)
            box(80.5, 12, 32, 0.6, 6, 11, gold)
            box(0, 0, 48, 80, 10, 19, wood)
            box(80.5, 0, 52, 0.6, 6, 11, gold)
        case .hoist:
            box(0, 0, 0, 64, 46, 8, wood)
            box(-50, -34, 8, 6, 6, 150, wood)
            box(-50, 34, 8, 6, 6, 150, wood)
            box(-50, 0, 8, 6, 34, 8, wood)
            box(-50, 0, 150, 8, 44, 12, wood)
            box(-50, 0, 60, 9, 42, 10, dark)
            box(-50, 46, 54, 4, 4, 22, wood)
            box(-50, 46, 54, 14, 3, 5, wood)
            box(6, 0, 162, 72, 7, 12, wood)
            box(-36, 0, 70, 1.5, 1.5, 92, linen)
            box(60, 0, 88, 1.8, 1.8, 74, linen)
            box(60, 0, 46, 22, 19, 30, rock)
            box(60, 0, 76, 23.5, 3, 3, linen)
            box(60, 0, 46, 3, 19.6, 33, linen)
            box(60, 0, 79, 4, 4, 9, gold)
        case .lampstand:
            box(0, 0, 0, 48, 40, 12, gold)
            box(0, 0, 12, 34, 28, 10, gold)
            box(0, 0, 22, 20, 17, 10, gold)
            box(0, 0, 32, 7, 7, 150, gold)
            box(0, 0, 108, 33, 5, 9, gold)
            box(-28, 0, 108, 5, 5, 68, gold)
            box(28, 0, 108, 5, 5, 68, gold)
            box(0, 0, 82, 61, 5, 9, gold)
            box(-56, 0, 82, 5, 5, 94, gold)
            box(56, 0, 82, 5, 5, 94, gold)
            box(0, 0, 56, 89, 5, 9, gold)
            box(-84, 0, 56, 5, 5, 120, gold)
            box(84, 0, 56, 5, 5, 120, gold)
            box(0, 0, 58, 11, 10, 13, gold)
            box(0, 0, 84, 11, 10, 13, gold)
            box(0, 0, 110, 11, 10, 13, gold)
            box(-84, 0, 176, 12, 11, 9, gold)
            box(-84, 0, 185, 6, 6, 14, clay)
            box(-84, 0, 199, 3.5, 3.5, 10, gold)
            box(-56, 0, 176, 12, 11, 9, gold)
            box(-56, 0, 185, 6, 6, 14, clay)
            box(-56, 0, 199, 3.5, 3.5, 10, gold)
            box(-28, 0, 176, 12, 11, 9, gold)
            box(-28, 0, 185, 6, 6, 14, clay)
            box(-28, 0, 199, 3.5, 3.5, 10, gold)
            box(0, 0, 182, 12, 11, 9, gold)
            box(0, 0, 191, 6, 6, 14, clay)
            box(0, 0, 205, 3.5, 3.5, 10, gold)
            box(28, 0, 176, 12, 11, 9, gold)
            box(28, 0, 185, 6, 6, 14, clay)
            box(28, 0, 199, 3.5, 3.5, 10, gold)
            box(56, 0, 176, 12, 11, 9, gold)
            box(56, 0, 185, 6, 6, 14, clay)
            box(56, 0, 199, 3.5, 3.5, 10, gold)
            box(84, 0, 176, 12, 11, 9, gold)
            box(84, 0, 185, 6, 6, 14, clay)
            box(84, 0, 199, 3.5, 3.5, 10, gold)
        case .oliveTree:
            box(0, 0, 0, 22, 20, 12, wood)
            box(-7, 3, 12, 13, 12, 40, wood)
            box(9, -3, 12, 10, 10, 56, wood)
            box(-24, 8, 46, 14, 10, 26, wood)
            box(24, -6, 56, 13, 10, 20, wood)
            box(26, -26, 78, 36, 32, 40, leaf)
            box(-28, -20, 86, 36, 34, 48, leaf)
            box(0, -10, 124, 38, 34, 34, leaf)
            box(26, 24, 68, 34, 32, 38, leaf)
            box(-26, 30, 66, 34, 30, 44, leaf)
            box(0, 14, 108, 30, 28, 24, leaf)
            box(-48, 61, 82, 4.5, 2, 9, hole)
            box(-30, 61, 74, 4.5, 2, 9, hole)
            box(-12, 61, 90, 4.5, 2, 9, hole)
            box(8, 57, 78, 4.5, 2, 9, hole)
            box(26, 57, 90, 4.5, 2, 9, hole)
            box(46, 57, 76, 4.5, 2, 9, hole)
            box(61, 4, 82, 2, 4.5, 9, hole)
            box(61, 26, 92, 2, 4.5, 9, hole)
            box(61, 42, 76, 2, 4.5, 9, hole)
            box(-16, 43, 114, 4.5, 2, 9, hole)
            box(10, 43, 118, 4.5, 2, 9, hole)
        case .redHorse:
            horse(clay, hole)
        case .whiteHorse:
            horse(linen, gold)
        case .openCity1:
            openCity(1)
        case .openCity2:
            openCity(2)
        case .openCity3:
            openCity(3)
        case .storehouse1:
            store(1)
        case .storehouse2:
            store(2)
        case .storehouse3:
            store(3)
        case .grainSacks:
            sack(-26, -16, 0)
            sack(4, -20, 0)
            sack(32, -14, 0)
            sack(-12, -18, 31)
            sack(18, -16, 31)
            sack(-14, 16, 0)
            sack(18, 18, 0)
            box(-44, 30, 0, 17, 17, 16, wood)
            box(-44, 30, 16, 14, 14, 7, gold)
            box(-44, 30, 23, 7, 7, 5, gold)
        case .refinersFire:
            box(0, 0, 0, 56, 50, 14, rock)
            box(0, 0, 14, 46, 42, 54, clay)
            box(0, 0, 68, 50, 46, 9, rock)
            box(-4, 42, 18, 21, 1, 34, hole)
            box(-4, 43, 18, 17, 1, 20, (E.roofLight, E.roofLight, E.roofLight))
            box(-6, 44, 18, 10, 1, 15, (E.goldDome, E.goldDome, E.goldDome))
            box(-7, 45, 18, 4.5, 1, 9, (E.goldShine, E.goldShine, E.goldShine))
            box(-28, -24, 77, 10, 10, 20.4, clay)
            box(-28, -24, 97.4, 6, 6, 17, gold)
            box(4, -30, 77, 10, 10, 26.4, clay)
            box(4, -30, 103.4, 6, 6, 22, gold)
            box(30, -22, 77, 10, 10, 19.2, clay)
            box(30, -22, 96.2, 6, 6, 16, gold)
            box(-32, 6, 77, 10, 10, 15.6, clay)
            box(-32, 6, 92.6, 6, 6, 13, gold)
            box(0, 2, 77, 26, 24, 10, dark)
            box(0, 2, 87, 31, 29, 22, dark)
            box(0, 2, 109, 26, 24, 2, (E.foam, E.foam, E.foam))
            box(-6, 0, 111, 12, 7, 0.5, (E.waterShine, E.waterShine, E.waterShine))
            box(34, 30, 77, 8, 8, 15.6, clay)
            box(34, 30, 92.6, 5, 5, 13, gold)
            box(-24, 34, 77, 8, 8, 12, clay)
            box(-24, 34, 89, 5, 5, 10, gold)
        case .sunrise:
            let glow: Faces = (E.goldDome, E.goldDome, E.goldDome)
            let core: Faces = (E.goldShine, E.goldShine, E.goldShine)
            let ray: Faces = (E.roofLight, E.roofLight, E.roofLight)
            func put(_ i: CGFloat, _ z: CGFloat, _ c: Faces) {
                box(i * 6, -i * 6, z, 3.3, 3.3, 12, c)
            }
            for n in 0..<9 {
                let t = CGFloat.pi * (CGFloat(n) / 8)
                for j in 0..<9 {
                    let r = 6 + CGFloat(j) * 0.4
                    put(cos(t) * r, 34 + sin(t) * r * 12, n % 2 == 1 ? glow : ray)
                }
            }
            for k in 0..<8 {
                for i in -7...7 {
                    let d = hypot(CGFloat(i), CGFloat(k))
                    if d < 7.4 { put(CGFloat(i), CGFloat(34 + k * 12), d < 5 ? core : glow) }
                }
            }
            box(-22, 22, 0, 30, 34, 30, leaf)
            box(26, -26, 0, 34, 28, 38, leaf)
            box(4, 4, 0, 36, 36, 20, leaf)
        default:
            break
        }
    }

    private func bricks(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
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

    private func rising(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ t: CGFloat, _ s: CGFloat,
                        _ rh: CGFloat, _ along: String, _ heights: [Int]) {
        for (i, rows) in heights.enumerated() {
            let o = (CGFloat(i) - CGFloat(heights.count - 1) / 2) * 2 * s
            for r in 0..<rows {
                let c = (r * 2 + i) % 3 != 0 ? wall : rock
                if along == "u" {
                    box(x + o, y, z + CGFloat(r) * rh, s - 0.4, t, rh - 0.8, c)
                } else {
                    box(x, y + o, z + CGFloat(r) * rh, t, s - 0.4, rh - 0.8, c)
                }
            }
        }
    }

    private func deer(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        for i: CGFloat in [-20, 18] {
            for j: CGFloat in [-8, 8] { box(x + i, y + j, z, 3, 3, 36, dark) }
        }
        box(x - 29, y, z + 50, 4, 5, 14, linen)
        box(x, y, z + 34, 27, 13, 26, wood)
        box(x - 2, y + 13, z + 34, 20, 0.6, 8, linen)
        box(x + 23, y, z + 54, 7, 7, 32, wood)
        box(x + 31, y, z + 80, 14, 8, 15, wood)
        box(x + 43, y, z + 80, 3, 6, 8, dark)
        for j: CGFloat in [-9, 9] {
            box(x + 22, y + j * 1.2, z + 90, 3, 5, 5, wood)
            let v = y + j * 0.7
            box(x + 22, v, z + 95, 2, 2, 36, dark)
            box(x + 30, v, z + 108, 7, 2, 4, dark)
            box(x + 36, v, z + 112, 2, 2, 12, dark)
            box(x + 16, v, z + 119, 6, 2, 4, dark)
            box(x + 11, v, z + 123, 2, 2, 9, dark)
        }
    }

    private func horse(_ c: Faces, _ mane: Faces) {
        for i: CGFloat in [-36, 34] {
            for j: CGFloat in [-14, 14] {
                box(i, j, 0, 7, 7, 10, dark)
                box(i, j, 10, 6, 6, 44, c)
            }
        }
        box(-55, 0, 34, 6, 7, 52, mane)
        box(0, 0, 52, 50, 23, 44, c)
        box(40, 0, 84, 15, 13, 52, c)
        box(26, 0, 92, 5, 7, 56, mane)
        box(62, 0, 118, 25, 13, 26, c)
        box(83, 0, 116, 7, 12, 18, mane)
        for j: CGFloat in [-8, 8] { box(42, j, 142, 4, 4, 13, c) }
        box(64, 13.5, 130, 3, 0.6, 6, hole)
    }

    private func person(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat, _ robe: Faces,
                        _ sash: Faces, _ hair: Faces, _ up: Int) {
        func b(_ i: CGFloat, _ j: CGFloat, _ z: CGFloat, _ a: CGFloat, _ c: CGFloat, _ h: CGFloat, _ f: Faces) {
            box(x + i * s, y + j * s, z * s, a * s, c * s, h * s, f)
        }
        if up == 1 {
            b(-15, 0, 46, 3.5, 3.5, 26, robe)
            b(-15, 0, 72, 3.5, 3.5, 6, red)
        } else { b(-13, 0, 20, 3.5, 5, 28, robe) }
        b(0, 0, 0, 12, 10, 30, robe)
        b(0, 0, 30, 10, 8.5, 5, sash)
        b(0, 0, 35, 10, 8.5, 17, robe)
        b(0, 0, 52, 7.5, 7.5, 15, red)
        b(-1, -1, 67, 8.5, 8.5, 6, hair)
        b(-7, -2, 54, 2, 7, 14, hair)
        if up == 1 {
            b(3, 7.6, 55, 2.4, 0.4, 5, hole)
            b(15, 0, 46, 3.5, 3.5, 26, robe)
            b(15, 0, 72, 3.5, 3.5, 6, red)
        } else { b(13, 0, 20, 3.5, 5, 28, robe) }
    }

    private func sack(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) {
        box(x, y, z, 12, 11, 22, linen)
        box(x, y, z + 22, 6, 6, 4, wood)
        box(x, y, z + 26, 8, 8, 5, linen)
    }

    private func store(_ n: Int) {
        box(0, 0, 0, 63, 47, 8, rock)
        box(0, -40, 8, 60, 5, 86, (E.woodDark, E.woodDark, E.wood))
        bricks(-56, -4, 8, 5, 40, 86, 4, 3)
        if n > 1 {
            for x: CGFloat in [-36, -10] { sack(x, -14, 8) }
            box(26, -14, 8, 18, 14, 40, gold)
        }
        if n > 2 {
            for x: CGFloat in [-36, -10, 16] { sack(x, -14, 39) }
            sack(16, -14, 8)
        }
        if n > 1 {
            for x: CGFloat in [-38, -12] { sack(x, 16, 8) }
        }
        if n > 2 {
            sack(14, 16, 8)
            sack(-25, 14, 39)
            box(38, 16, 8, 11, 11, 34, clay)
            box(38, 16, 42, 7, 7, 6, clay)
        }
        bricks(57, 0, 8, 5, 45, 86, 4, 4)
        for x: CGFloat in [-56, 0] { box(x, 40, 8, 6, 5, 86, wall) }
        box(0, 40, 82, 62, 6, 12, wood)
        for i in 0..<6 { box(CGFloat(i * 22 - 55), 47, 86, 4, 4, 6, dark) }
        box(0, 0, 94, 68, 53, 9, clay)
        box(0, 0, 103, 63, 48, 3, rock)
        box(0, -48, 103, 68, 4, 10, wall)
        box(-64, 0, 103, 4, 45, 10, wall)
        if n > 2 {
            box(-14, -6, 106, 30, 22, 7, gold)
            box(-14, -6, 113, 18, 13, 7, gold)
        }
        box(64, 0, 103, 4, 45, 10, wall)
        box(0, 49, 103, 68, 4, 10, wall)
    }

    private func smallHouse(_ x: CGFloat, _ y: CGFloat, _ h: CGFloat, _ a: CGFloat = 15) {
        box(x, y, 0, a, a, h, wall)
        box(x - 4, y + a, 0, 4, 0.8, 17, hole)
        box(x + a, y, h * 0.5, 0.8, 4, 9, hole)
        if h > 40 { box(x + 5, y + a, h * 0.6, 3, 0.8, 8, hole) }
        box(x, y, h, a + 2, a + 2, 5, clay)
        box(x, y, h + 4, a - 1, a - 1, 2, rock)
    }

    private func openCity(_ n: Int) {
        let houses: [(CGFloat, CGFloat, CGFloat, Int)] = [
            (-42, -42, 58, 2), (0, -42, 44, 3), (42, -42, 34, 2),
            (-42, 0, 40, 1), (0, 0, 76, 1), (42, 0, 30, 2),
            (-42, 42, 30, 3), (0, 42, 26, 2), (42, 42, 22, 3)
        ]
        let visible = houses.filter { $0.3 <= n }.sorted { $0.0 + $0.1 < $1.0 + $1.1 }
        for (x, y, h, _) in visible {
            smallHouse(x, y, h, x != 0 || y != 0 ? 14 : 17)
            if x == 0 && y == 0 && n > 2 {
                box(0, 0, h + 6, 13, 13, 9, gold)
                box(0, 0, h + 15, 10, 10, 8, gold)
                box(0, 0, h + 23, 5, 5, 6, gold)
                box(0, 0, h + 29, 1.5, 1.5, 12, wood)
            }
        }
    }
}
