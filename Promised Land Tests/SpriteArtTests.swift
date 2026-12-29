import CoreGraphics
import SwiftUI
import Testing
@testable import Promised_Land

@MainActor @Suite(.serialized)
struct SpriteArtTests {
    @Test("Every scene sprite is code art")
    func everySceneSpriteIsCodeArt() throws {
        #expect(BibleCatalog.books.count == 66)
        for book in BibleCatalog.books {
            let scene = try #require(SceneLayoutLoader.load(bookID: book.id))
            for event in scene.events {
                #expect(CodeSprite(rawValue: event.sprite) != nil, "\(book.id): \(event.sprite)")
            }
        }
    }

    @Test("Object sprites load at their authored canvas size and have measurable opaque widths")
    func objectSpritesLoadAndMeasureOpaqueWidth() throws {
        let house = try #require(ArtAssets.image("obj_house"))
        let tree = try #require(ArtAssets.image("obj_tree"))

        #expect(house.size == CGSize(width: 128, height: 192))
        #expect(tree.size == CGSize(width: 128, height: 192))
        #expect(ArtAssets.spriteMultipliers["obj_house"] == 0.5)
        #expect(ArtAssets.spriteMultipliers["obj_tree"] == 0.5)

        let houseOpaque = OpaqueBounds.unitRect(of: house.image)
        let treeOpaque = OpaqueBounds.unitRect(of: tree.image)
        #expect(abs(houseOpaque.width - 0.9375) < 0.0001)
        #expect(abs(treeOpaque.width - 0.78125) < 0.0001)
        #expect(houseOpaque.width > 0)
        #expect(treeOpaque.width > 0)
    }

    @Test("Opaque sprite masks reject transparent corners and reuse the cached mask")
    func opaqueMaskIsSampled() throws {
        let tree = try #require(ArtAssets.image("obj_tree"))
        let first = LandmarkMiniCache.alphaMask(tree.name, tree.image)
        let second = LandmarkMiniCache.alphaMask(tree.name, tree.image)
        #expect(first == second)
        let region = HitRegion(bounds: CGRect(x: 0, y: 0, width: 128, height: 192), alpha: first)
        #expect(!region.contains(CGPoint(x: 0, y: 0)))
        #expect(region.contains(CGPoint(x: 64, y: 96)))
    }
}

extension ImageRenderingTests {
@MainActor @Suite
struct SpriteTrimTests {
    private let canvasSize = CGSize(width: 512, height: 512)

    private func pixels(_ draw: @escaping (inout GraphicsContext) -> Void) throws -> [UInt8] {
        let renderer = ImageRenderer(content: Canvas { context, _ in
            context.translateBy(x: 256, y: 350)
            draw(&context)
        }.frame(width: canvasSize.width, height: canvasSize.height))
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        var bytes = [UInt8](repeating: 0, count: 512 * 512 * 4)
        let context = try #require(CGContext(data: &bytes, width: 512, height: 512, bitsPerComponent: 8,
                                             bytesPerRow: 512 * 4, space: CGColorSpaceCreateDeviceRGB(),
                                             bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(origin: .zero, size: canvasSize))
        return bytes
    }

    private func average(_ a: [UInt8], _ b: [UInt8]) -> Double {
        var total = 0, count = 0
        a.withUnsafeBufferPointer { ap in
            b.withUnsafeBufferPointer { bp in
                guard let a = ap.baseAddress, let b = bp.baseAddress else { return }
                for i in stride(from: 0, to: ap.count, by: 4) where a[i + 3] > 0 || b[i + 3] > 0 {
                    for channel in 0..<4 { total += abs(Int(a[i + channel]) - Int(b[i + channel])) }
                    count += 4
                }
            }
        }
        return count == 0 ? 0 : Double(total) / Double(count)
    }

    private func checkPixels(_ actual: [UInt8], _ expected: [UInt8], right: [UInt8], down: [UInt8], label: String) {
        let real = average(actual, expected), x = average(expected, right), y = average(expected, down)
        print("SPRITE_IN_PLACE \(label) real=\(real) right=\(x) down=\(y)")
        #expect(x > 0 && y > 0, "Blank reference: \(label)")
        #expect(real < min(x, y) / 2, "\(label): real \(real), right \(x), down \(y)")
    }

    @Test("Every code sprite matches its full canvas at native size")
    func exactDrawing() throws {
        var largest = 0
        for sprite in CodeSprite.allCases {
            print("SPRITE_EXACT_START \(sprite.rawValue)")
            let full = try #require(sprite.image().cgImage)
            let art = try #require(ArtAssets.image(sprite.rawValue))
            var expected = [UInt8](repeating: 0, count: 256 * 384 * 4)
            var actual = expected
            try expected.withUnsafeMutableBytes { bytes in
                let context = try #require(CGContext(data: bytes.baseAddress, width: 256, height: 384, bitsPerComponent: 8, bytesPerRow: 256 * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
                context.draw(full, in: CGRect(x: 0, y: 0, width: 256, height: 384))
            }
            try actual.withUnsafeMutableBytes { bytes in
                let context = try #require(CGContext(data: bytes.baseAddress, width: 256, height: 384, bitsPerComponent: 8, bytesPerRow: 256 * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
                context.draw(art.image, in: CGRect(x: art.trim.minX * 256, y: (1 - art.trim.maxY) * 384, width: art.trim.width * 256, height: art.trim.height * 384))
            }
            var difference = 0
            expected.withUnsafeBytes { e in
                actual.withUnsafeBytes { a in
                    guard let ep = e.baseAddress, let ap = a.baseAddress, memcmp(ep, ap, e.count) != 0 else { return }
                    let eb = ep.assumingMemoryBound(to: UInt8.self), ab = ap.assumingMemoryBound(to: UInt8.self)
                    for i in 0..<e.count { difference = max(difference, abs(Int(eb[i]) - Int(ab[i]))) }
                }
            }
            largest = max(largest, difference)
            #expect(difference <= 2, "\(sprite.rawValue): \(difference)")
        }
        print("SPRITE_EXACT largest=\(largest)")
    }

    private func shifted(_ pixels: [UInt8], dx: Int, dy: Int) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: pixels.count)
        pixels.withUnsafeBufferPointer { source in
            result.withUnsafeMutableBufferPointer { target in
                guard let src = source.baseAddress, let dst = target.baseAddress else { return }
                for y in 0..<(512 - dy) {
                    for x in 0..<(512 - dx) {
                        let s = (y * 512 + x) * 4, t = ((y + dy) * 512 + x + dx) * 4
                        for channel in 0..<4 { dst[t + channel] = src[s + channel] }
                    }
                }
            }
        }
        return result
    }

    private func reference(_ context: inout GraphicsContext, item: Island.Item, stage: Int, u: CGFloat) {
        let events = SceneSystem.drawOrder(for: SceneSystem.activeEvents(for: item, at: stage), bookID: item.source.bookID)
        for event in events {
            guard let image = CodeSprite(rawValue: event.sprite)?.image().cgImage else { continue }
            let halfWidth = item.span * 22 * u
            let halfHeight = item.span * 11 * u
            let ground = CGPoint(x: (event.u - event.v) * halfWidth, y: (event.u + event.v - 1) * halfHeight)
            let width = halfWidth * 2 * event.width
            let height = width * CGFloat(image.height) / CGFloat(image.width)
            var sprite = context
            if event.mirror {
                sprite.translateBy(x: ground.x * 2, y: 0)
                sprite.scaleBy(x: -1, y: 1)
            }
            sprite.draw(Image(decorative: image, scale: 1), in: CGRect(x: ground.x - width / 2,
                y: ground.y - height * 300 / 384, width: width, height: height))
        }
    }

    @Test("Scene and starter drawings match full canvases")
    func drawing() throws {
        for book in BibleCatalog.books {
            let scene = try #require(SceneSystem.layout(for: book.id))
            let stages = ["genesis", "exodus", "job", "luke"].contains(book.id)
                ? Array(Set([1, max(1, scene.chapters / 2), scene.chapters])).sorted() : [scene.chapters]
            for stage in stages {
                print("SPRITE_DRAWING_START \(book.id) \(stage)")
                let island = Island.single(bookID: book.id, distinct: stage, totalReads: stage)
                let item = try #require(island.items.first)
                let expected = try pixels { reference(&$0, item: item, stage: stage, u: 1) }
                let actual = try pixels { SceneSystem.draw(&$0, item: item, u: 1) }
                let right = shifted(expected, dx: 1, dy: 0)
                let down = shifted(expected, dx: 0, dy: 1)
                checkPixels(actual, expected, right: right, down: down, label: "\(book.id) \(stage)")
            }
        }
        print("SPRITE_DRAWING_START starter")
        let expected = try pixels { context in
            for (sprite, width, dx, dy) in [(CodeSprite.bonsaiPool, 0.8, 0.0, 0.0), (.flowers, 0.1, -1.185, -0.0225), (.bonsai, 0.8, 0.0, 0.0)] {
                guard let image = sprite.image().cgImage else { continue }
                let w = width * 3 * 64
                let h = w * Double(image.height) / Double(image.width)
                context.draw(Image(decorative: image, scale: 1), in: CGRect(x: dx * 64 - w / 2,
                    y: dy * 64 - h * 300 / 384, width: w, height: h))
            }
        }
        let actual = try pixels { StarterTileArt.draw(&$0, at: .zero, tileWidth: 64) }
        let right = shifted(expected, dx: 1, dy: 0)
        let down = shifted(expected, dx: 0, dy: 1)
        checkPixels(actual, expected, right: right, down: down, label: "starter")
    }

    @Test("Bounds and masks use full canvases")
    func boundsAndTaps() throws {
        for book in BibleCatalog.books {
            let scene = try #require(SceneSystem.layout(for: book.id))
            for stage in [1, max(1, scene.chapters / 2), scene.chapters] {
                let island = Island.single(bookID: book.id, distinct: stage, totalReads: stage)
                let item = try #require(island.items.first)
                let events = SceneSystem.activeEvents(for: item, at: stage)
                let regions = SceneSystem.artRegions(item: item, u: 1, stage: stage)
                #expect(events.count == regions.count)
                var union = CGRect.null
                for (event, region) in zip(events, regions) {
                    let image = try #require(CodeSprite(rawValue: event.sprite)?.image().cgImage)
                    let halfWidth = item.span * 22
                    let halfHeight = item.span * 11
                    let ground = CGPoint(x: (event.u - event.v) * halfWidth, y: (event.u + event.v - 1) * halfHeight)
                    let width = halfWidth * 2 * event.width
                    let height = width * CGFloat(image.height) / CGFloat(image.width)
                    let rect = CGRect(x: ground.x - width / 2, y: ground.y - height * 300 / 384, width: width, height: height)
                    union = union.union(rect)
                    #expect(abs(region.bounds.minX - rect.minX) < 0.01 && abs(region.bounds.minY - rect.minY) < 0.01 && abs(region.bounds.width - rect.width) < 0.01 && abs(region.bounds.height - rect.height) < 0.01)
                    let mask = OpaqueBounds.alphaMask(of: image)
                    let expected = event.mirror ? stride(from: 0, to: mask.count, by: 64).flatMap { mask[$0..<$0 + 64].reversed() } : mask
                    #expect(region.alpha == expected)
                }
                let bounds = SceneSystem.localBounds(item: item, u: 1, stage: stage)
                #expect(abs(bounds.minX - union.minX) < 0.01 && abs(bounds.minY - union.minY) < 0.01 && abs(bounds.width - union.width) < 0.01 && abs(bounds.height - union.height) < 0.01)
            }
        }
        let full = try #require(CodeSprite.bonsai.image().cgImage)
        let region = StarterTileArt.hitRegion(base: .zero, tileWidth: 64)
        #expect(region.parts.first?.bounds == StarterTileArt.treeFrame(tileWidth: 64))
        #expect(region.parts.first?.alpha == OpaqueBounds.alphaMask(of: full))
    }

    @Test("Kept sprites use compact storage")
    func storage() throws {
        ArtAssets.removeAll()
        var fullBytes = 0
        let names = Set(BibleCatalog.books.flatMap { SceneSystem.layout(for: $0.id)?.events.map(\.sprite) ?? [] })
        for name in names {
            let sprite = try #require(CodeSprite(rawValue: name))
            let full = try #require(sprite.image().cgImage)
            let kept = try #require(ArtAssets.image(name))
            #expect(kept.image.bytesPerRow <= kept.image.width * 4 + 64)
            fullBytes += full.bytesPerRow * full.height
        }
        print("SPRITE_STORAGE count=\(names.count) full=\(fullBytes) trimmed=\(ArtAssets.keptCodeSpriteBytes)")
        #expect(ArtAssets.keptCodeSpriteBytes <= fullBytes * 7 / 10)
    }

    @Test("Memory warning clears sprites and drawing still works")
    func memoryWarning() throws {
        let before = try pixels { StarterTileArt.draw(&$0, at: .zero, tileWidth: 64) }
        #expect(ArtAssets.keptCodeSpriteCount > 0)
        IslandRenderCache.shared.simulateMemoryWarning()
        #expect(ArtAssets.keptCodeSpriteCount == 0)
        #expect(ArtAssets.keptCodeSpriteBytes == 0)
        let after = try pixels { StarterTileArt.draw(&$0, at: .zero, tileWidth: 64) }
        #expect(after == before)
    }
}

}
