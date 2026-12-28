import Testing
import CoreGraphics
import SwiftUI
@testable import Promised_Land

extension ImageRenderingTests {
/// Stage 36: thin light grey roads (the tile builder's), and no cream patches on the ground.
@MainActor @Suite
struct RoadDrawingTests {
    @Test("Road cells show the road grey in the middle, and open ground has no cream patches")
    func roadsAndNoPatches() throws {
        let island = Island.build(chapters: [("psalms", 1, Date(timeIntervalSince1970: 1_780_000_000))], quizzes: [], verses: [],
                                  features: [.library], placements: ["psalms": IslandPlacement(x: -5, y: -12, moved: true)])
        let size = CGSize(width: 600, height: 800)
        let layout = IslandLayout(island: island, size: size, insets: EdgeInsets(top: 40, leading: 40, bottom: 40, trailing: 40))
        let r = ImageRenderer(content: Canvas { c, _ in
            c.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Earthy.sea))
            IslandPainter.drawTiles(&c, island: island, layout: layout)
        }.frame(width: size.width, height: size.height))
        r.scale = 1
        let cg = try #require(r.cgImage)
        let W = cg.width, H = cg.height
        var buf = [UInt8](repeating: 0, count: W * H * 4)
        let ctx = try #require(CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4,
                                         space: CGColorSpaceCreateDeviceRGB(),
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
        func pixel(_ t: Island.Tile) -> [Int] {
            let p = layout.point(CGFloat(t.x) + 0.5, CGFloat(t.y) + 0.5)
            let x = min(W - 1, max(0, Int(p.x))), y = min(H - 1, max(0, Int(p.y)))
            let i = (y * W + x) * 4
            return [Int(buf[i]), Int(buf[i + 1]), Int(buf[i + 2])]
        }
        func near(_ seen: [Int], _ hex: [Int]) -> Bool { zip(seen, hex).allSatisfy { abs($0 - $1) <= 4 } }
        let roadGrey = [0xDC, 0xD8, 0xCC]
        // Earthy.groundLight, the old patches' colour.
        let cream = [0xF7, 0xE7, 0xC6]

        let roadCells = Set(island.roads.flatMap { $0 })
        #expect(roadCells.count == 8)
        for cell in roadCells {
            #expect(near(pixel(cell), roadGrey), "road cell \(cell.x),\(cell.y) shows \(pixel(cell))")
        }
        let cores = island.roadFreeCores
        let open = island.tiles.filter { !roadCells.contains($0) && !cores.contains($0) }
        #expect(open.count > 100)
        for cell in open {
            #expect(!near(pixel(cell), cream), "open ground \(cell.x),\(cell.y) shows the cream patch colour")
            #expect(!near(pixel(cell), roadGrey), "open ground \(cell.x),\(cell.y) shows road grey")
        }
    }
}
}
