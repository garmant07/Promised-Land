import SwiftUI
import Testing
@testable import Promised_Land

extension ImageRenderingTests {
    /// The speech bubble sits by its bottom: the tip of its tail is 4 points above the line 80 blocks
    /// over the character's ground point, however tall the line and the text size make it.
    @Suite(.serialized)
    @MainActor
    struct SpeechBubblePlacementTests {
        private let canvas = CGSize(width: 300, height: 1600)
        private let ground = CGPoint(x: 150, y: 1500)
        private let blockSize: CGFloat = 2
        private let scale: CGFloat = 3

        /// The shortest and the longest line a character can say (the quote, or the plain line for an
        /// unchecked journey in Release).
        private var extremes: [(CharacterJourney, String)] {
            let lines = CharacterJourneys.all.flatMap { j in
                [(j, "\u{201C}\(j.unlockLine)\u{201D} (\(j.unlockReference))"), (j, "Finished \(j.name)'s journey.")]
            }
            let sorted = lines.sorted { $0.1.count < $1.1.count }
            return [sorted.first, sorted.last].compactMap { $0 }
        }

        @Test(arguments: [DynamicTypeSize.large, .accessibility5])
        func tailTipSitsFourPointsAboveTheHeadLine(_ size: DynamicTypeSize) throws {
            let extremes = extremes
            try #require(extremes.count == 2)
            for (journey, line) in extremes {
                let placement = SpeechBubblePlacement(ground: ground, blockSize: blockSize) {
                    SpeechBubble(name: journey.name, line: line, content: journey) {}
                }
                let tip = try #require(try lowestInkRow(placement, size: size), "\(size) \(line.count) characters")
                let gap = placement.headLine - tip
                #expect(abs(gap - 4) <= 1, "\(size), \(line.count) characters: tail tip is \(gap) pt above the line")
            }
        }

        /// The bottom of the solid drawing in the bubble's centre column, in points. The faint shadow
        /// stays below half opacity, so it isn't counted.
        private func lowestInkRow(_ placement: some View, size: DynamicTypeSize) throws -> CGFloat? {
            let renderer = ImageRenderer(content: placement
                .environment(\.dynamicTypeSize, size)
                .frame(width: canvas.width, height: canvas.height))
            renderer.scale = scale
            let image = try #require(renderer.cgImage)
            let width = image.width, height = image.height
            var pixels = [UInt8](repeating: 0, count: width * height * 4)
            let context = try #require(CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8,
                                                 bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            let column = Int(ground.x * scale)
            // Bitmap rows run from the top of the memory buffer, which is the top of the image.
            for row in stride(from: height - 1, through: 0, by: -1) where pixels[(row * width + column) * 4 + 3] > 128 {
                return CGFloat(row + 1) / scale
            }
            return nil
        }
    }
}
