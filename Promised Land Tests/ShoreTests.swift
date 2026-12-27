import Testing
import CoreGraphics
import SwiftUI
@testable import Promised_Land

extension ImageRenderingTests {
/// Stage 35: the brown sides meet the plain sea, with no pale band or cream foam round the land.
@MainActor @Suite
struct ShoreTests {
    @Test("Just outside the brown sides and the left corner, a drawn island shows plain sea")
    func plainSeaOutsideTheLand() throws {
        let size = CGSize(width: 300, height: 400)
        let island = Island(tiles: [Island.Tile(x: 0, y: 0, colour: .grass)], items: [])
        let layout = IslandLayout(island: island, size: size, insets: EdgeInsets(top: 40, leading: 40, bottom: 140, trailing: 40))
        let r = ImageRenderer(content: Canvas { c, _ in
            c.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Earthy.sea))
            IslandPainter.drawTiles(&c, island: island, layout: layout)
        }.frame(width: size.width, height: size.height))
        r.scale = 1
        let cg = try #require(r.cgImage)
        let W = cg.width, H = cg.height
        var buf = [UInt8](repeating: 0, count: W * H * 4)
        let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
        func pixel(_ p: CGPoint) -> [Int] {
            let x = min(W - 1, max(0, Int(p.x))), y = min(H - 1, max(0, Int(p.y)))
            let i = (y * W + x) * 4
            return [Int(buf[i]), Int(buf[i + 1]), Int(buf[i + 2])]
        }
        let sea = pixel(CGPoint(x: 5, y: 5))
        let u = layout.u, wall = IslandWallRules.depth(forUnit: u)
        let front = layout.point(1, 1), left = layout.point(0, 1)
        let outside = [
            ("below the front corner's brown side", CGPoint(x: front.x, y: front.y + wall + 4 * u)),
            ("beside the left corner", CGPoint(x: left.x - 3 * u, y: left.y + layout.depth)),
        ]
        for (name, p) in outside {
            #expect(CGRect(x: 0, y: 0, width: W, height: H).contains(p), "\(name) is off the picture: \(p)")
            let seen = pixel(p)
            #expect(zip(seen, sea).allSatisfy { abs($0 - $1) <= 3 }, "\(name): \(seen), sea is \(sea)")
        }
    }
}
}
