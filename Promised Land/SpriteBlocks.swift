import SwiftUI

struct SpriteBlock {
    let u, v, z, a, b, h: CGFloat
    let colors: (Color, Color, Color)
    let pitch: CGFloat
}

extension CodeSprite {
    func blocks() -> [SpriteBlock] {
        var result: [SpriteBlock] = []
        drawBoxes { u, v, z, a, b, h, colors, pitch in
            result.append(SpriteBlock(u: u, v: v, z: z, a: a, b: b, h: h, colors: colors, pitch: pitch))
        }
        return result
    }
}
