import SwiftUI

extension BatchThirteenArt {
    func waterTree() {
        for (x, y, a, b) in [(22, 4, 14, 6), (4, 22, 6, 14), (-19, 6, 12, 6), (6, -19, 6, 12)]
            as [(G, G, G, G)]
        { box(x, y, 0, a, b, 6, wood) }
        box(0, 0, 0, 14, 14, 8, wood)
        box(0, 0, 8, 10, 10, 78, wood)
        box(12, 2, 56, 12, 4.4, 8, wood)
        box(2, 12, 62, 4.4, 12, 8, wood)
        func top(_ z: G) -> G { z + 18 }
        seven.rd(0, 0, top(64), 58, 20, leaf)
        seven.rd(0, 0, top(84), 50, 19, leaf)
        seven.rd(0, 0, top(103), 38, 16, leaf)
        seven.rd(0, 0, top(119), 23, 11, leaf)
        let colors = [clay, gold, ripe]
        for (n, (i, k)) in ([(-18, 69), (-2, 75), (15, 68)] as [(G, G)]).enumerated() {
            box(i, 58, top(k), 5, 1, 9, colors[n % 3])
            box(58, -i, top(k + 2), 1, 5, 9, colors[(n + 1) % 3])
        }
        for (n, (i, k)) in ([(-35, 70), (35, 71)] as [(G, G)]).enumerated() {
            box(i, 44, top(k), 4.6, 1, 8.6, colors[(n + 2) % 3])
            box(44, -i, top(k), 1, 4.6, 8.6, colors[n % 3])
        }
        for (n, (i, k)) in ([(-12, 89), (10, 92)] as [(G, G)]).enumerated() {
            box(i, 50, top(k), 4.4, 1, 8, colors[(n + 1) % 3])
            box(50, -i, top(k), 1, 4.4, 8, colors[(n + 2) % 3])
        }
        for i in [-7, 8] as [G] {
            box(i, 38, top(107), 4, 1, 7.4, colors[i > 0 ? 0 : 1])
            box(38, -i, top(107), 1, 4, 7.4, colors[i > 0 ? 2 : 0])
        }
    }

    func drawPsalmOne(_ sprite: CodeSprite) {
        switch sprite {
        case .waterTree: waterTree()
        case .psalmSpring:
            box(0, 0, 0, 63, 63, 1.4, lawn)
            seven.rd(20, 30, 1.4, 27, 3, rock)
            seven.rd(20, 30, 4.5, 22, 0.3, seven.flat(E.water))
            box(6, 18, 4.5, 9, 8, 9, rock)
            box(4, 16, 13.5, 6, 5, 5, rock)
            box(12, 26.2, 4.8, 3, 1, 8, water)
            for (x, y, l) in [(26, 32, 5), (16, 40, 4), (32, 24, 3)] as [(G, G, G)] {
                box(x, y, 5, l, 0.9, 0.2, pearl)
            }
        default: break
        }
    }
}
