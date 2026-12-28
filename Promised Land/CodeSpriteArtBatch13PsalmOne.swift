import SwiftUI

extension BatchThirteenArt {
    func bonsaiPool() {
        seven.rd(0, 0, 0, 66, 7, rock)
        seven.rd(0, 0, 7.1, 56, 0.3, seven.flat(E.water))
        for (x, y, l) in [(-34, 14, 6), (34, 18, 7), (14, 38, 5), (22, -34, 5)] as [(G, G, G)] {
            box(x, y, 7.6, l, 1, 0.2, pearl)
        }
    }

    func bonsai() {
        func pad(_ x: G, _ y: G, _ z: G, _ r: G) {
            seven.rd(x, y, z, r, 12, leaf)
            seven.rd(x, y, z + 12, r * 0.62, 7, leaf)
        }
        seven.rd(0, 0, 7, 25, 6, rock)
        seven.rd(0, 0, 13, 20, 2, lawn)
        box(0, 0, 15, 8, 8, 85, wood)
        box(0, 26, 58, 3.4, 18, 6, wood)
        pad(0, 48, 62, 21)
        pad(0, 0, 98, 38)
    }

    func drawPsalmOne(_ sprite: CodeSprite) {
        switch sprite {
        case .bonsaiPool: bonsaiPool()
        case .bonsai: bonsai()
        default: break
        }
    }
}
