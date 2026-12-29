import Testing
import SwiftUI
import UIKit
@testable import Promised_Land

@MainActor
struct SpriteBlocksTests {
    @Test("Recorded blocks paint every sprite exactly")
    func recordedPixels() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 256, height: 384), format: format)
        for sprite in CodeSprite.allCases {
            let blocks = sprite.blocks()
            #expect(!blocks.isEmpty, "\(sprite.rawValue)")
            let recorded = renderer.image { context in
                for block in blocks {
                    CodeSprite.paintBox(in: context.cgContext, block.u, block.v, block.z, block.a, block.b,
                                        block.h, block.colors, pitch: block.pitch)
                }
            }
            #expect(recorded.pngData() == sprite.image().pngData(), "\(sprite.rawValue)")
        }
    }
}
