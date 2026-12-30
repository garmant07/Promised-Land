import CoreGraphics
import SwiftUI
import Testing
import UIKit
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct VillagerPictureTests {
    @Test("A failed size falls back even when the alternate sheet has to load",
          arguments: VillagerPictures.Size.allCases, [false, true])
    func failedSizeFallsBack(size: VillagerPictures.Size, alternateLoaded: Bool) async throws {
        let kind = VillagerPictures.Kind.elder
        let catalog = try #require(VillagerPictures.Catalog.bundled)
        let alternate = try #require(catalog.kinds[kind.rawValue]?.sheets[size.other.rawValue])
        let name = try #require(alternate.frames.keys.sorted().first)
        let width = try #require(alternate.frames[name]?[2])
        let image = try #require(UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1))
            .image { _ in }.cgImage)
        let partial = [name: VillagerPictures.Frame(image: image, rect: .zero)]
        let pictures = VillagerPictures { _, requested in
            guard requested == size else { return nil }
            return size == .large ? [:] : partial
        }
        if alternateLoaded {
            let task = try #require(pictures.request(kind, size: size.other))
            await task.value
        }
        let failed = try #require(pictures.request(kind, size: size))
        await failed.value

        let generation = pictures.generation
        let first = pictures.frame(name, kind: kind, size: size)
        if alternateLoaded {
            #expect(first?.image.width == Int(width))
        } else {
            #expect(first == nil)
            let clock = ContinuousClock()
            let deadline = clock.now + .seconds(3)
            while pictures.generation == generation && clock.now < deadline {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(pictures.generation == generation + 1)
            #expect(pictures.frame(name, kind: kind, size: size)?.image.width == Int(width))
        }
    }

    @Test("Two failed sizes stay unloaded across 100 draws and retry after purge",
          arguments: VillagerPictures.Size.allCases)
    func failedSizesRetryAfterPurge(size: VillagerPictures.Size) async throws {
        let kind = VillagerPictures.Kind.elder
        let pictures = VillagerPictures { _, _ in [:] }
        let preferred = try #require(pictures.request(kind, size: size))
        await preferred.value
        #expect(pictures.frame("missing", kind: kind, size: size) == nil)
        let alternate = try #require(pictures.request(kind, size: size.other))
        await alternate.value

        for _ in 0..<100 {
            #expect(pictures.frame("missing", kind: kind, size: size) == nil)
        }
        #expect(pictures.request(kind, size: size) == nil)
        #expect(pictures.request(kind, size: size.other) == nil)
        #expect(pictures.generation == 2)

        // The preferred size survives this purge only if it was cached as loaded.
        #expect(pictures.frame("missing", kind: kind, size: size) == nil)
        pictures.purge(keepingPreferredSize: true)
        let retry = try #require(pictures.request(kind, size: size))
        await retry.value
        #expect(pictures.generation == 4)
    }

    @Test("Cancelling a load does not mark that size failed")
    func cancelledLoadCanRetry() async throws {
        let pictures = VillagerPictures { _, _ in [:] }
        let task = try #require(pictures.request(.elder, size: .small))
        task.cancel()
        await task.value
        #expect(pictures.generation == 0)
        let retry = try #require(pictures.request(.elder, size: .small))
        await retry.value
        #expect(pictures.generation == 1)
    }

    @Test("Every bundled frame loads at both resolutions and has painted pixels",
          arguments: VillagerPictures.Kind.allCases)
    func frames(kind: VillagerPictures.Kind) async throws {
        let pictures = VillagerPictures()
        let catalog = try #require(pictures.catalog)
        let info = try #require(catalog.kinds[kind.rawValue])
        for size in VillagerPictures.Size.allCases {
            let sheet = try #require(info.sheets[size.rawValue])
            let task = try #require(pictures.request(kind, size: size))
            await task.value
            for (key, values) in sheet.frames {
                let frame = try #require(pictures.frame(key, kind: kind, size: size))
                let image = frame.image
                #expect(image.width == Int(values[2]))
                #expect(image.height == Int(values[3]))
                let data = try #require(image.dataProvider?.data)
                let pixels = try #require(CFDataGetBytePtr(data))
                #expect((0..<image.height).contains { y in
                    (0..<image.width).contains { x in pixels[y * image.bytesPerRow + x * 4 + 3] > 0 }
                })
            }
        }
    }
}

extension VillagerPictureTests {
    @Test("A fisherman only gets boat-sized bounds while rowing")
    func fishermanBounds() throws {
        let villager = Villager(id: "test", routine: VillagerData.fisherman, origin: .zero, size: 1,
                               phase: 0.3, kind: .fisherman)
        let life = IslandLife(villagers: [villager])
        let times = stride(from: 0.0, to: villager.period, by: 0.1)
        let rowing = try #require(times.first { villager.pose(at: $0).pose == .boat })
        let returning = try #require(times.first {
            let pose = villager.pose(at: $0)
            return pose.pose != .boat && pose.carrying
        })
        let point = CGPoint(x: 100, y: 100)
        let boat = LifeDirector.Shown(id: "v0", time: rowing, point: point, opacity: 1)
        let land = LifeDirector.Shown(id: "v0", time: returning, point: point, opacity: 1)
        let catalog = try #require(VillagerPictures.Catalog.bundled)
        for reduceMotion in [false, true] {
            let boatRect = life.figureRect(boat, u: 3, reduceMotion: reduceMotion)
            let landRect = life.figureRect(land, u: 3, reduceMotion: reduceMotion)
            #expect(landRect.width < boatRect.width)
            #expect(landRect.width * landRect.height < boatRect.width * boatRect.height)
            for (shown, kind) in [(boat, VillagerPictures.Kind.boat), (land, .fisherman)] {
                let pose = villager.pose(at: shown.time)
                let frame = pose.pose.pictureFrame(at: shown.time + villager.phase, reduceMotion: reduceMotion)
                let name = "\(frame)|\(kind.skin(carrying: pose.carrying))|\(pose.facing.rawValue)"
                let expected = try expectedBounds(catalog, kind: kind, name: name, point: point, u: 3)
                #expect(life.figureRect(shown, u: 3, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test("Every catalog picture paints entirely within its redraw rectangle at both resolutions",
          arguments: VillagerPictures.Kind.allCases)
    func everyPaintedArea(kind: VillagerPictures.Kind) async throws {
        let pictures = VillagerPictures()
        let catalog = try #require(pictures.catalog)
        let info = try #require(catalog.kinds[kind.rawValue])
        let u: CGFloat = 3
        let point = CGPoint(x: 64, y: 80)
        for size in VillagerPictures.Size.allCases {
            let sheet = try #require(info.sheets[size.rawValue])
            let task = try #require(pictures.request(kind, size: size))
            await task.value
            // Exercise the shared drawing path for every frame, including work facings
            // that real routes turn toward the viewer before showing.
            for name in sheet.frames.keys.sorted() {
                let frame = IslandLife.FigurePicture(kind: kind, name: name)
                let canvas = Canvas { context, _ in
                    IslandLife.drawFigure(&context, frame, at: point, u: u, size: size, pictures: pictures)
                }
                let renderer = ImageRenderer(content: canvas.frame(width: 128, height: 128))
                let actual = try PaintedPixels(try #require(renderer.cgImage)).bounds
                let rect = IslandLife.figureRect(frame, at: point, u: u)
                let expected = try expectedBounds(catalog, kind: kind, name: name, point: point, u: u)
                try #require(!actual.isNull, "\(kind.rawValue) \(size.rawValue) \(name)")
                #expect(rect == expected, "\(kind.rawValue) \(name)")
                #expect(rect.contains(actual), "\(kind.rawValue) \(size.rawValue) \(name)")
            }
        }
    }

    private func expectedBounds(_ catalog: VillagerPictures.Catalog, kind: VillagerPictures.Kind,
                                name: String, point: CGPoint, u: CGFloat) throws -> CGRect {
        var bounds = CGRect.null
        for size in VillagerPictures.Size.allCases {
            let values = try #require(catalog.kinds[kind.rawValue]?.sheets[size.rawValue]?.frames[name])
            let scale = try #require(catalog.sizes[size.rawValue])
            bounds = bounds.union(CGRect(x: values[4], y: values[5], width: values[2] / scale, height: values[3] / scale))
        }
        let unit = u * 13.2 / 68
        return CGRect(x: point.x + bounds.minX * unit, y: point.y + bounds.minY * unit,
                      width: bounds.width * unit, height: bounds.height * unit).insetBy(dx: -1, dy: -1)
    }

    @Test("The real drawing path places each kind and facing inside its occlusion bounds",
          arguments: VillagerPictures.Kind.allCases)
    func paintedArea(kind: VillagerPictures.Kind) async throws {
        let pictures = VillagerPictures()
        let catalog = try #require(pictures.catalog)
        let sheet = try #require(catalog.kinds[kind.rawValue]?.sheets["large"])
        let task = try #require(pictures.request(kind, size: .large))
        await task.value
        let island = Island(tiles: [], items: [])
        let layout = IslandLayout(island: island, size: CGSize(width: 420, height: 420))
        let unit = layout.u * 13.2 / 68
        let directions = [Island.Tile(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 0, y: -1), .init(x: -1, y: 0)]
        for (facing, direction) in directions.enumerated() {
            let (life, shown) = figure(kind: kind, direction: direction)
            let image = try render(life, shown, layout: layout, pictures: pictures, size: .large)
            let pixels = try PaintedPixels(image)
            let frame = try #require(sheet.frames["stand|carry|\(facing)"])
            let expected = CGRect(x: shown.point.x + frame[4] * unit, y: shown.point.y + frame[5] * unit,
                                  width: frame[2] / 2 * unit, height: frame[3] / 2 * unit)
            let actual = pixels.bounds
            try #require(!actual.isNull)
            #expect(abs(actual.minX - expected.minX) <= 2)
            #expect(abs(actual.maxX - expected.maxX) <= 2)
            #expect(abs(actual.minY - expected.minY) <= 2)
            #expect(abs(actual.maxY - expected.maxY) <= 2)
            #expect(life.figureRect(shown, u: layout.u, reduceMotion: true).contains(actual))
            if kind == .farmer {
                let columns = Int(actual.minX)..<Int(actual.maxX)
                #expect(columns.contains { x in
                    let hat = pixels.color(x: x, y: Int(actual.minY) + 2)
                    return hat.alpha > 200 && hat.red > 220 && hat.green > 175 && hat.blue > 120
                })
                #expect(columns.contains { x in
                    let sandals = pixels.color(x: x, y: Int(actual.maxY) - 3)
                    return sandals.alpha > 200 && sandals.red > 90 && sandals.red < 200
                        && sandals.red > sandals.green && sandals.green > sandals.blue
                })
            }
        }
    }

    @Test("One hundred draws at each of ten zooms load no additional sheets")
    func repeatedDrawing() async throws {
        let pictures = VillagerPictures()
        for size in VillagerPictures.Size.allCases {
            let task = try #require(pictures.request(.elder, size: size))
            await task.value
        }
        let generation = pictures.generation
        let (life, shown) = figure(kind: .elder, direction: Island.Tile(x: 1, y: 0))
        let island = Island(tiles: [], items: [])
        for zoom in 1...10 {
            let layout = IslandLayout(island: island, size: CGSize(width: 420, height: 420), zoom: CGFloat(zoom) / 4)
            let size = VillagerPictures.Size(unit: IslandLife.pictureUnit(layout.u), displayScale: 1)
            _ = try render(life, shown, layout: layout, pictures: pictures, size: size, count: 100)
        }
        #expect(pictures.request(.elder, size: .small) == nil)
        #expect(pictures.request(.elder, size: .large) == nil)
        #expect(pictures.generation == generation)
    }

    private func figure(kind: VillagerPictures.Kind, direction: Island.Tile) -> (IslandLife, LifeDirector.Shown) {
        let point = CGPoint(x: 210, y: 250)
        if kind == .cart {
            let road = [Island.Tile(x: 0, y: 0), direction]
            let traveller = Traveller(road: road, cart: true, phase: 0, kind: kind)
            return (IslandLife(travellers: [traveller]), .init(id: "t0", time: 0, point: point, opacity: 1))
        }
        let routine = Routine(name: "Test", waypoints: [
            Waypoint(0, 0), Waypoint(Double(direction.x), Double(direction.y), kind == .boat ? .boat : .walk, carry: true)
        ])
        let villager = Villager(id: "test", routine: routine, origin: .zero, size: 1, phase: 0, kind: kind)
        return (IslandLife(villagers: [villager]), .init(id: "v0", time: 0, point: point, opacity: 1))
    }

    private func render(_ life: IslandLife, _ shown: LifeDirector.Shown, layout: IslandLayout,
                        pictures: VillagerPictures, size: VillagerPictures.Size, count: Int = 1) throws -> CGImage {
        let canvas = Canvas { context, _ in
            for _ in 0..<count {
                IslandLife.drawFigure(&context, shown, life: life, layout: layout, size: size,
                                      reduceMotion: true, pictures: pictures)
            }
        }
        let renderer = ImageRenderer(content: canvas.frame(width: 420, height: 420))
        return try #require(renderer.cgImage)
    }

    private struct PaintedPixels {
        let width: Int
        let height: Int
        let data: CFData
        let stride: Int

        init(_ image: CGImage) throws {
            let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
            let context = try #require(CGContext(data: nil, width: image.width, height: image.height,
                                                 bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            let normalized = try #require(context.makeImage())
            data = try #require(normalized.dataProvider?.data)
            width = normalized.width
            height = normalized.height
            stride = normalized.bytesPerRow
        }

        func color(x: Int, y: Int) -> (red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8) {
            guard x >= 0, x < width, y >= 0, y < height, let bytes = CFDataGetBytePtr(data) else {
                return (0, 0, 0, 0)
            }
            let i = y * stride + x * 4
            return (bytes[i], bytes[i + 1], bytes[i + 2], bytes[i + 3])
        }

        var bounds: CGRect {
            var left = width, right = -1, top = height, bottom = -1
            guard let bytes = CFDataGetBytePtr(data) else { return .null }
            for y in 0..<height {
                for x in 0..<width where bytes[y * stride + x * 4 + 3] > 0 {
                    left = min(left, x)
                    right = max(right, x)
                    top = min(top, y)
                    bottom = max(bottom, y)
                }
            }
            guard right >= left, bottom >= top else { return .null }
            return CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
        }
    }
}

extension VillagerPictureTests {
    @Test("The other size is used while loading, memory pressure keeps the current size, and background purges both")
    func cacheLifecycle() async throws {
        let pictures = VillagerPictures()
        let small = try #require(pictures.request(.boat, size: .small))
        await small.value
        let name = "stand|carry|0"
        let original = try #require(pictures.frame(name, kind: .boat, size: .small))
        let fallback = try #require(pictures.frame(name, kind: .boat, size: .large))
        #expect(fallback.image === original.image)

        let large = try #require(pictures.request(.boat, size: .large))
        await large.value
        let larger = try #require(pictures.frame(name, kind: .boat, size: .large))
        #expect(larger.image.width > original.image.width)
        pictures.purge(keepingPreferredSize: true)
        #expect(pictures.request(.boat, size: .large) == nil)
        let reload = try #require(pictures.request(.boat, size: .small))
        pictures.purge(keepingPreferredSize: false)
        await reload.value
        #expect(pictures.frame(name, kind: .boat, size: .small) == nil)
        let afterBackground = try #require(pictures.request(.boat, size: .small))
        await afterBackground.value
        #expect(pictures.frame(name, kind: .boat, size: .small) != nil)
    }
}
