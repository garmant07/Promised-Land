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
        let island = Island.build(chapters: [("psalms", 2, Date(timeIntervalSince1970: 1_780_000_000))], quizzes: [], verses: [],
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
        // The old code drew a patch wherever this noise was above 0.9: some such cells are checked.
        #expect(open.contains { Noise.hash($0.x, $0.y, seed: 41) > 0.9 })
        for cell in open {
            #expect(!near(pixel(cell), cream), "open ground \(cell.x),\(cell.y) shows the cream patch colour")
            #expect(!near(pixel(cell), roadGrey), "open ground \(cell.x),\(cell.y) shows road grey")
        }
    }

    @Test("Each road end runs straight into its tile's core colour, with no lighter strip between")
    func roadEndsTouchTheTile() throws {
        let island = Island.build(chapters: [("psalms", 1, Date(timeIntervalSince1970: 1_780_000_000))], quizzes: [], verses: [],
                                  features: [.library], placements: ["psalms": IslandPlacement(x: -5, y: -12, moved: true)])
        let size = CGSize(width: 600, height: 800)
        let layout = IslandLayout(island: island, size: size, insets: EdgeInsets(top: 40, leading: 40, bottom: 40, trailing: 40))
        let r = ImageRenderer(content: Canvas { c, _ in
            c.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Earthy.sea))
            IslandPainter.drawTiles(&c, island: island, layout: layout)
        }.frame(width: size.width, height: size.height))
        // Rendered at 3× so the 1.5u strip is several pixels wide.
        let zoom: CGFloat = 3
        r.scale = zoom
        let cg = try #require(r.cgImage)
        let W = cg.width, H = cg.height
        var buf = [UInt8](repeating: 0, count: W * H * 4)
        let ctx = try #require(CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4,
                                         space: CGColorSpaceCreateDeviceRGB(),
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
        func rgb(_ x: Int, _ y: Int) -> [Double] {
            let i = (y * W + x) * 4
            return [Double(buf[i]), Double(buf[i + 1]), Double(buf[i + 2])]
        }
        /// True when `seen` is `a`, `b`, or a mix of only those two (within 4 per channel).
        func onLine(_ seen: [Double], _ a: [Double], _ b: [Double]) -> Bool {
            let d = zip(b, a).map { $0 - $1 }, s = zip(seen, a).map { $0 - $1 }
            let len = d.reduce(0) { $0 + $1 * $1 }
            let t = min(1, max(0, zip(s, d).reduce(0) { $0 + $1.0 * $1.1 } / len))
            return zip(seen, zip(a, d)).allSatisfy { abs($0 - ($1.0 + t * $1.1)) <= 4 }
        }
        let roadGrey: [Double] = [0xDC, 0xD8, 0xCC]
        let coreColour: [LandColour: [Double]] = [.grassCore: [0xDC, 0xD5, 0xA1], .sandCore: [0xEC, 0xD8, 0xB0]]
        let colours = Dictionary(island.tiles.map { (Island.Tile(x: $0.x, y: $0.y), $0.colour) }, uniquingKeysWith: { a, _ in a })
        let directions = [(1, 0), (-1, 0), (0, 1), (0, -1)]

        var checked = 0
        for road in island.roads {
            for end in Set([road.first, road.last].compactMap { $0 }) {
                for (dx, dy) in directions {
                    let tile = Island.Tile(x: end.x + dx, y: end.y + dy)
                    guard let colour = colours[tile], let core = coreColour[colour] else { continue }
                    // Only the side the road's grey actually reaches.
                    let edge = CGPoint(x: CGFloat(end.x) + 0.5 + 0.45 * CGFloat(dx), y: CGFloat(end.y) + 0.5 + 0.45 * CGFloat(dy))
                    guard island.roadPieces.contains(where: { $0.contains(edge) }) else { continue }
                    checked += 1
                    // From the end cell's middle to 0.3 of a cell inside the tile, pixel by pixel.
                    let from = layout.point(CGFloat(end.x) + 0.5, CGFloat(end.y) + 0.5)
                    let to = layout.point(CGFloat(end.x) + 0.5 + 0.8 * CGFloat(dx), CGFloat(end.y) + 0.5 + 0.8 * CGFloat(dy))
                    let steps = Int((hypot(to.x - from.x, to.y - from.y) * zoom).rounded(.up))
                    var bad: [String] = []
                    for k in 0...steps {
                        let f = CGFloat(k) / CGFloat(steps)
                        let x = Int((from.x + (to.x - from.x) * f) * zoom), y = Int((from.y + (to.y - from.y) * f) * zoom)
                        guard x >= 0, y >= 0, x < W, y < H else { continue }
                        let seen = rgb(x, y)
                        if !onLine(seen, roadGrey, core) { bad.append("\(k)/\(steps) \(seen.map(Int.init))") }
                    }
                    #expect(bad.isEmpty, "road end \(end.x),\(end.y) into \(colour) tile \(tile.x),\(tile.y): \(bad.prefix(4))")
                }
            }
        }
        #expect(checked >= 2)
    }
}
}
