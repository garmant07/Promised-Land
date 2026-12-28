import SwiftUI

/// The Psalm 1 starter tile's three authored sprites, drawn in the same order as the mockup.
enum StarterTileArt {
    static let poolAndTreeWidth = 2.4
    static let flowersWidth = 0.3
    static let flowersOffset = (-1.185, -0.0225)
    private static let sprites: [(name: String, width: CGFloat, dx: CGFloat, dy: CGFloat)] = [
        ("code_bonsai_pool", 0.8, 0, 0),
        ("code_flowers", 0.1, CGFloat(flowersOffset.0), CGFloat(flowersOffset.1)),
        ("code_bonsai", 0.8, 0, 0)
    ]

    static func draw(_ context: inout GraphicsContext, at ground: CGPoint, tileWidth: CGFloat) {
        for sprite in sprites {
            let name = sprite.name
            guard let art = ArtAssets.image(name) else { continue }
            let scale = sprite.width * 3 * tileWidth / art.size.width
            let size = CGSize(width: art.size.width * scale, height: art.size.height * scale)
            let point = CGPoint(x: ground.x + sprite.dx * tileWidth, y: ground.y + sprite.dy * tileWidth)
            let anchor = CGPoint(x: size.width / 2, y: size.height * 300 / 384)
            context.draw(Image(decorative: art.image, scale: 1), in: CGRect(
                x: point.x - anchor.x, y: point.y - anchor.y, width: size.width, height: size.height))
        }
    }

    static func pictureFrame(tileWidth: CGFloat) -> CGRect {
        CGRect(x: -1.35 * tileWidth, y: -2.8125 * tileWidth,
               width: 2.55 * tileWidth, height: 3.6 * tileWidth)
    }

    static func treeFrame(tileWidth: CGFloat) -> CGRect {
        CGRect(x: -1.2 * tileWidth, y: -2.8125 * tileWidth,
               width: 2.4 * tileWidth, height: 3.6 * tileWidth)
    }

    static func treeHitFrame(tileWidth: CGFloat) -> CGRect {
        treeFrame(tileWidth: tileWidth)
    }

    static func hitRegion(base: CGPoint, tileWidth: CGFloat) -> HitRegion {
        let frame = treeFrame(tileWidth: tileWidth).offsetBy(dx: base.x, dy: base.y)
        let tree = ArtAssets.image("code_bonsai")
        let alpha = tree.map { OpaqueBounds.alphaMask(of: $0.image) }
        return HitRegion(parts: [HitRegion.Part(bounds: frame, alpha: alpha)])
    }
}
