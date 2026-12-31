import SwiftUI
import Testing
@testable import Promised_Land

extension ImageRenderingTests.BlockPeoplePictureTests {
    @Test func allIslandPosesStayOnTheirGroundPoint() throws {
        let people = BlockPeople.shared
        let ground = CGPoint(x: 160, y: 204)
        let unit: CGFloat = 2
        let viewport = CGSize(width: 320, height: 288)
        for id in [nil] + people.characterIDs.map(Optional.some) {
            for facing in 0..<4 {
                for (step, walking) in [(0, false), (0, true), (1, true), (-1, true)] where id != nil || !walking || step != 0 {
                    let label = "\(id ?? "player") facing \(facing) step \(step) walking \(walking)"
                    let figure = try #require(id.flatMap {
                        people.character($0, facing: facing, step: step, walking: walking)
                    } ?? (id == nil ? people.player(AvatarConfig(), facing: facing, step: step) : nil), "\(label)")
                    let frame = try #require(BlockPeoplePictures.Worker.rasterize(figure, size: .two), "\(label)")
                    let layeringRect = frame.figureRect(at: ground, blockSize: unit)
                    try #require(CGRect(origin: .zero, size: viewport).contains(layeringRect), "\(label): \(layeringRect)")
                    let drawn = try alpha(viewport: viewport) { context in
                        frame.draw(in: context, at: ground, blockSize: unit)
                    }
                    let expected = try alpha(viewport: viewport) { context in
                        figure.paint(in: context, scale: unit, ground: ground)
                    }

                    let actualBounds = try #require(drawn.bounds, "\(label)")
                    let blockBounds = figure.bounds
                    let ends = [actualBounds.minX - (ground.x + blockBounds.minX * unit),
                                actualBounds.minY - (ground.y + blockBounds.minY * unit),
                                actualBounds.maxX - (ground.x + blockBounds.maxX * unit),
                                actualBounds.maxY - (ground.y + blockBounds.maxY * unit)]
                    #expect(ends.allSatisfy { abs($0) <= 2 }, "\(label): \(ends)")
                    #expect(layeringRect.contains(actualBounds), "\(label)")
                    // Comparing pixels in place also catches mirroring for poses with almost symmetric bounds.
                    let alphaError = zip(drawn.pixels, expected.pixels).reduce(0) {
                        $0 + abs(Int($1.0) - Int($1.1))
                    }
                    let referenceInk = expected.pixels.reduce(0) { $0 + Int($1) }
                    #expect(Double(alphaError) <= Double(referenceInk) * 0.035, "\(label)")
                }
            }
        }
    }

    private func alpha(viewport: CGSize, draw: @escaping (GraphicsContext) -> Void) throws
        -> (bounds: CGRect?, pixels: [UInt8]) {
        let renderer = ImageRenderer(content: Canvas { context, _ in
            draw(context)
        }.frame(width: viewport.width, height: viewport.height))
        let image = try #require(renderer.cgImage)
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        try bytes.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(data: buffer.baseAddress, width: width, height: height,
                                                bitsPerComponent: 8, bytesPerRow: width * 4,
                                                space: CGColorSpaceCreateDeviceRGB(),
                                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(image, in: CGRect(origin: .zero, size: viewport))
        }
        let pixels = stride(from: 3, to: bytes.count, by: 4).map { bytes[$0] }
        var minX = width, maxX = -1, minY = height, maxY = -1
        for (index, alpha) in pixels.enumerated() where alpha != 0 {
            let x = index % width, y = index / width
            minX = min(minX, x)
            minY = min(minY, y)
            maxX = max(maxX, x)
            maxY = max(maxY, y)
        }
        guard maxX >= minX, maxY >= minY else { return (nil, pixels) }
        return (CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1), pixels)
    }
}
