import SwiftUI
import UIKit

enum CodeSprite: String, CaseIterable {
    case grass = "code_grass"
    case flowers = "code_flowers"
    case pebbles = "code_pebbles"
    case bush = "code_bush"
    case tree = "code_tree"
    case water = "code_water"
    case field = "code_field"
    case reeds = "code_reeds"
    case animal = "code_animal"
    case tent = "code_tent"
    case campfire = "code_campfire"
    case lamp = "code_lamp"
    case jars = "code_jars"
    case banner = "code_banner"
    case life = "code_genesis_life"
    case mountain = "code_exodus_mountain"
    case tabernacle = "code_leviticus_tabernacle"
    case serpent = "code_numbers_serpent"
    case stone = "code_deuteronomy_stone"
    case altar = "code_joshua_altar"
    case house = "code_judges_house"
    case sheaves = "code_ruth_sheaves"
    case shiloh = "code_1samuel_shiloh"
    case citadel = "code_2samuel_citadel"
    case temple = "code_1kings_temple"
    case gate = "code_nehemiah_gate"

    enum Tag: String { case soft, hard }

    var tag: Tag {
        switch self {
        case .grass, .flowers, .pebbles, .bush, .tree, .water, .field, .reeds,
             .animal, .tent, .campfire, .lamp, .jars, .banner: return .soft
        default: return .hard
        }
    }

    func image() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 384), format: format)
            .image { draw(in: $0.cgContext) }
    }

    private func draw(in context: CGContext) {
        typealias E = Earthy
        typealias Faces = (Color, Color, Color)
        let leaf: Faces = (E.leaf, E.leafShade, E.bush)
        let wood: Faces = (E.wood, E.woodDark, E.woodLight)
        let rock: Faces = (E.stone, E.stoneShade, E.wallTop)
        let gold: Faces = (E.goldDome, E.goldShade, E.goldShine)
        let clay: Faces = (E.roofLight, E.roofDark, E.goldDome)
        let linen: Faces = (E.cloth, E.clothShade, E.foam)
        let wall: Faces = (E.wallLeft, E.wallRight, E.wallTop)

        // Grid centre, elevation, half-extents and height, all in canvas pixels.
        func box(_ u: CGFloat, _ v: CGFloat, _ z: CGFloat, _ a: CGFloat, _ b: CGFloat,
                 _ h: CGFloat, _ colors: Faces, pitch: CGFloat = 0) {
            func point(_ x: CGFloat, _ y: CGFloat, _ elevation: CGFloat) -> CGPoint {
                CGPoint(x: 128 + u + x - v - y, y: 300 + (u + x + v + y) / 2 - z - elevation)
            }
            func face(_ color: Color, _ points: CGPoint...) {
                context.setFillColor(UIColor(color).cgColor)
                context.addLines(between: points)
                context.closePath()
                context.fillPath()
            }
            let back = point(-a, -b, h), left = point(-a, b, h)
            let front = point(a, b, h), right = point(a, -b, h)
            let near = point(a, b, 0)
            face(colors.0, left, front, near, point(-a, b, 0))
            face(colors.1, front, right, point(a, -b, 0), near)
            if pitch > 0 {
                let start = point(-a, 0, h + pitch), end = point(a, 0, h + pitch)
                face(colors.1, front, end, right)
                face(colors.2, left, start, end, front)
            } else {
                face(colors.2, back, right, front, left)
            }
        }

        switch self {
        case .grass, .flowers, .reeds:
            for (u, v, h) in [(-45, 5, 54), (8, -32, 82), (35, 22, 42)] {
                let x = CGFloat(u), y = CGFloat(v), height = CGFloat(h) + (self == .reeds ? 58 : 0)
                box(x, y, 0, 10, 10, height, leaf)
                if self == .flowers { box(x, y, height, 21, 21, 28, u == 8 ? gold : clay) }
                if self == .reeds { box(x, y, height, 12, 12, 46, wood) }
            }
        case .pebbles, .bush:
            let colors = self == .bush ? leaf : rock
            let h: CGFloat = self == .bush ? 90 : 36
            box(-20, -18, 0, 42, 40, h, colors)
            box(-16, 46, 0, 28, 28, h * 0.55, colors)
            box(46, -6, 0, 28, 32, h * 0.7, colors)
        case .tree, .life:
            box(0, 0, 0, 16, 16, 115, wood)
            box(0, 0, 98, 55, 55, 70, leaf)
            box(0, 0, 168, 35, 35, 47, leaf)
            if self == .life {
                box(0, 0, 215, 20, 20, 29, gold)
                box(-22, 55, 124, 10, 10, 21, clay)
                box(55, 19, 126, 10, 10, 21, gold)
            }
        case .water:
            box(0, 0, 0, 63, 49, 14, (E.water, E.sea, E.waterShine))
            box(-14, 8, 14, 29, 5, 4, (E.water, E.sea, E.foam))
        case .field:
            for y: CGFloat in [-42, 0, 42] { box(0, y, 0, 56, 14, 38, gold) }
        case .animal:
            for x: CGFloat in [-32, 32] {
                for y: CGFloat in [-20, 20] { box(x, y, 0, 8, 8, 40, wood) }
            }
            box(0, 0, 36, 51, 34, 62, linen)
            box(58, 0, 64, 22, 22, 42, wood)
            box(56, 23, 89, 9, 7, 14, linen)
        case .tent:
            box(0, 0, 0, 59, 51, 12, linen, pitch: 112)
            box(60, 0, 0, 2, 20, 4, (E.woodDark, E.woodDeep, E.wood), pitch: 60)
        case .campfire, .lamp:
            if self == .lamp {
                box(0, 0, 0, 32, 32, 20, gold)
                box(0, 0, 20, 12, 12, 86, wood)
                box(0, 0, 106, 37, 37, 28, gold)
            } else {
                for y: CGFloat in [-26, 26] { box(0, y, 0, 65, 13, 24, wood) }
                box(0, 0, 24, 14, 66, 22, wood)
            }
            let z: CGFloat = self == .lamp ? 134 : 46
            box(0, 0, z, 22, 22, 39, clay)
            box(0, 0, z + 39, 12, 12, 38, gold)
        case .jars:
            for x: CGFloat in [-37, 37] {
                let h: CGFloat = x < 0 ? 98 : 65
                box(x, 0, 0, 31, 31, h, clay)
                box(x, 0, h, 17, 17, 16, clay)
                box(x, 0, h + 16, 22, 22, 9, (E.roofLight, E.roofDark, E.woodDeep))
            }
        case .banner:
            box(-44, 0, 0, 7, 7, 196, wood)
            box(7, 0, 110, 46, 4, 76, clay)
            box(42, 0, 110, 8, 5, 76, gold)
        case .mountain:
            box(0, 0, 0, 59, 59, 65, rock)
            box(0, 0, 65, 43, 43, 70, rock)
            box(0, 0, 135, 25, 25, 60, linen)
        case .serpent:
            box(0, 0, 0, 40, 40, 30, rock)
            box(0, 0, 30, 10, 10, 205, wood)
            for i in 0..<3 {
                box(i == 1 ? -12 : 12, 0, CGFloat(91 + i * 36), 25, 19, 23, gold)
            }
            box(30, 0, 186, 25, 17, 30, gold)
        case .stone, .altar:
            box(0, 0, 0, 55, 50, 26, rock)
            if self == .stone {
                box(0, 0, 26, 38, 20, 145, rock)
                for z: CGFloat in [80, 105, 130] { box(0, 20, z, 25, 2, 7, wood) }
            } else {
                box(0, 0, 26, 42, 38, 59, rock)
                box(0, 0, 85, 54, 48, 20, wall)
                box(0, 0, 105, 26, 21, 22, wood)
            }
        case .gate:
            func tower(_ x: CGFloat) {
                box(x, 0, 0, 26, 24, 18, rock)
                box(x, 0, 18, 23, 21, 126, wall)
                box(x, 22, 96, 5, 1, 26, (E.window, E.woodDeep, E.wood))
                box(x, 0, 144, 27, 25, 13, clay)
                for y: CGFloat in [-13, 13] {
                    for offset: CGFloat in [-15, 15] {
                        box(x + offset, y, 157, 10, 9, 19, wall)
                    }
                }
            }
            tower(-67)
            box(0, 8, 0, 46, 6, 94, (E.woodDark, E.woodDeep, E.wood))
            for x: CGFloat in [-22, 22] {
                box(x, 16, 0, 21, 2, 90, wood)
                for z: CGFloat in [18, 65] { box(x, 20, z, 21, 2, 7, rock) }
            }
            box(0, 0, 94, 48, 19, 24, wall)
            box(0, 0, 118, 49, 22, 9, clay)
            tower(67)
        case .sheaves:
            for x: CGFloat in [-39, 0, 39] {
                let h: CGFloat = x == 0 ? 141 : 102
                box(x, 0, 0, 16, 21, h, gold)
                box(x, 0, h / 2, 19, 24, 18, wood)
                box(x, 0, h, 19, 26, 30, gold)
            }
        case .house, .tabernacle, .shiloh, .citadel, .temple:
            let h: CGFloat = self == .house ? 76 : 108
            box(0, 0, 0, 55, 43, h, self == .tabernacle ? linen : wall)
            box(0, 44, 0, 13, 2, 54, (E.woodDeep, E.woodDark, E.wood))
            box(56, 0, 38, 2, 11, 26, wood)
            switch self {
            case .citadel:
                box(0, 0, h, 60, 48, 19, rock)
                for x: CGFloat in [-39, 39] {
                    box(x, 0, h + 19, 19, 24, 64, wall)
                    box(x, 0, h + 83, 23, 28, 15, clay)
                }
            case .temple:
                for x: CGFloat in [-43, -21, 21, 43] { box(x, 53, 0, 7, 7, h, gold) }
                box(0, 8, h, 60, 56, 21, gold)
                box(0, 0, h + 21, 40, 32, 47, wall)
                box(0, 0, h + 68, 45, 37, 19, gold)
            case .shiloh:
                box(0, 0, h, 61, 49, 22, clay)
                box(0, 0, h + 22, 32, 30, 48, linen)
                box(0, 0, h + 70, 37, 35, 12, gold, pitch: 35)
            default:
                box(0, 0, h, 61, 49, 12, (E.roofDark, E.wallRight, E.roofLight), pitch: 56)
                if self == .tabernacle { box(0, 45, 0, 15, 3, 80, (E.dome, E.domeShine, E.gold)) }
            }
        }
    }
}
