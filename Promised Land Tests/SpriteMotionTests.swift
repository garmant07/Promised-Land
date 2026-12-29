import SwiftUI
import Testing
@testable import Promised_Land

@MainActor
@Suite(.serialized)
struct SpriteMotionTests {
    private final class Resources {}

    private enum FixtureError: Error {
        case unknownSprite(String)
        case invalidFrames(String)
        case invalidShape(Int)
    }

    private func fixture() throws -> [String: Any] {
        let url = try #require(Bundle(for: Resources.self).url(forResource: "sprite_animations", withExtension: "json"))
        return try #require(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
    }

    private struct Sample {
        let sprite: CodeSprite
        let old: CodeSprite?
        let values: [Any]

        init(_ row: [Any]) throws {
            let name = try #require(row.first as? String)
            guard let spriteValue = CodeSprite(rawValue: name) else {
                throw FixtureError.unknownSprite(name)
            }
            sprite = spriteValue
            if let name = row.dropFirst().first as? String {
                guard let oldValue = CodeSprite(rawValue: name) else {
                    throw FixtureError.unknownSprite(name)
                }
                old = oldValue
            } else {
                old = nil
            }
            values = Array(row.dropFirst(2))
        }

        func label(_ t: CGFloat) -> String {
            "\(sprite.rawValue) replacing \(old?.rawValue ?? "nil") at \(t)"
        }
    }

    private struct Shape {
        let color: String
        let opacity: CGFloat
        let points: [CGFloat]
        let brightness: CGFloat

        init(_ shape: SpriteMotion.Shape) {
            switch shape {
            case let .face(points, color, opacity):
                var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
                UIColor(color).getRed(&r, green: &g, blue: &b, alpha: nil)
                let rgb = [r, g, b].map { Int(($0 * 255).rounded()) }
                self.color = String(format: "#%02x%02x%02x", rgb[0], rgb[1], rgb[2])
                self.opacity = opacity
                self.points = points.flatMap { [$0.x, $0.y] }
                brightness = CGFloat(rgb.reduce(0, +)) / (255 * 3)
            case let .glow(center, edge, opacity):
                color = "glow"
                self.opacity = opacity
                points = [center.x, center.y, edge.x, edge.y]
                brightness = 0
            }
        }
    }

    private func checks() throws -> [Sample] {
        let rows = try #require(try fixture()["checks"] as? [[Any]])
        try #require(rows.count == 951)
        return try rows.map(Sample.init)
    }

    @Test func frames() throws {
        let rows = try #require(try fixture()["frames"] as? [[String: Any]])
        try #require(rows.count == 39)
        let times: [CGFloat] = [0.1, 0.3, 0.5, 0.7, 0.9]
        var matched = 0
        var failures = 0
        for kind in SpriteMove.allCases {
            var moveMatched = 0
            var moveTotal = 0
            for row in rows where row["move"] as? String == kind.rawValue {
                let name = try #require(row["sprite"] as? String)
                let previous = try #require(row["old"])
                let sample = try Sample([name, previous])
                guard let frames = row["at"] as? [[String: Any]], frames.count == times.count else {
                    throw FixtureError.invalidFrames(name)
                }
                for (t, frame) in zip(times, frames) {
                    moveTotal += 1
                    guard let time = frame["t"] as? NSNumber,
                          abs(time.doubleValue - Double(t)) < 0.000001,
                          let expected = frame["shapes"] as? [[Any]] else {
                        throw FixtureError.invalidFrames(name)
                    }
                    let actual = SpriteMotion.shapes(sample.sprite, replacing: sample.old, t: t, kind: kind).map(Shape.init)
                    if let problem = try compareFrame(actual, expected) {
                        if failures < 5 { Issue.record("\(kind.rawValue) \(sample.label(t)) \(problem)") }
                        failures += 1
                    } else {
                        matched += 1
                        moveMatched += 1
                    }
                }
            }
            print("Frames \(kind.rawValue): \(moveMatched)/\(moveTotal)")
        }
        print("Frames matched: \(matched)/195")
        #expect(matched + failures == 195)
    }

    private func compareFrame(_ actual: [Shape], _ expected: [[Any]]) throws -> String? {
        if actual.count != expected.count {
            return "shape count: expected \(expected.count), actual \(actual.count)"
        }
        for (i, pair) in zip(actual, expected).enumerated() {
            let (shape, row) = pair
            let color = try #require(row.first as? String)
            if color.lowercased() != shape.color {
                return "shape \(i) colour: expected \(color), actual \(shape.color)"
            }
            guard let values = Array(row.dropFirst()) as? [NSNumber], let alpha = values.first else {
                throw FixtureError.invalidShape(i)
            }
            let opacity = alpha.doubleValue
            if abs(opacity - shape.opacity) > 0.002 {
                return "shape \(i) opacity: expected \(opacity), actual \(shape.opacity)"
            }
            if values.count - 1 != shape.points.count {
                return "shape \(i) coordinate count: expected \(values.count - 1), actual \(shape.points.count)"
            }
            for (j, coordinate) in shape.points.enumerated() {
                let expected = values[j + 1].doubleValue
                if abs(coordinate - expected) > 0.02 {
                    return "shape \(i) coordinate \(j): expected \(expected), actual \(coordinate)"
                }
            }
        }
        return nil
    }

    @Test func checksums() throws {
        let times: [CGFloat] = [0.15, 0.5, 0.85]
        var matched = 0
        var failures = 0
        for sample in try checks() {
            try #require(sample.values.count == times.count)
            for (t, value) in zip(times, sample.values) {
                guard let numbers = value as? [Any], numbers.count == 6 else {
                    throw FixtureError.invalidFrames(sample.sprite.rawValue)
                }
                let shapes = SpriteMotion.shapes(sample.sprite, replacing: sample.old, t: t).map(Shape.init)
                var actual: [CGFloat] = [CGFloat(shapes.count), 0, 0, 0, 0, 0]
                var pointCount = 0
                for (i, shape) in shapes.enumerated() {
                    let xs = stride(from: 0, to: shape.points.count, by: 2)
                    let x = xs.reduce(CGFloat.zero) { $0 + shape.points[$1] }
                    let y = xs.reduce(CGFloat.zero) { $0 + shape.points[$1 + 1] }
                    let weight = CGFloat(i + 1) / CGFloat(shapes.count)
                    pointCount += shape.points.count / 2
                    actual[1] += x
                    actual[2] += y
                    actual[3] += shape.opacity
                    actual[4] += weight * shape.opacity * (x + y)
                    actual[5] += weight * shape.brightness
                }
                let mismatch = actual.indices.first {
                    guard let expected = numbers[$0] as? NSNumber else { return true }
                    return abs(actual[$0] - expected.doubleValue) > ($0 == 0 ? 0 : 0.01 * CGFloat(pointCount))
                }
                if let mismatch {
                    if failures < 5 {
                        Issue.record("\(sample.label(t)) checksum \(mismatch): expected \(numbers[mismatch]), actual \(actual[mismatch])")
                    }
                    failures += 1
                } else {
                    matched += 1
                }
            }
        }
        print("Checks matched: \(matched)/2853")
    }

    @Test func finite() throws {
        var failures = 0
        for sample in try checks() {
            for t: CGFloat in [0, 0.01, 0.5, 1] {
                let shapes = SpriteMotion.shapes(sample.sprite, replacing: sample.old, t: t).map(Shape.init)
                if let index = shapes.firstIndex(where: {
                    !$0.opacity.isFinite || !(0...1).contains($0.opacity) || !$0.points.allSatisfy(\.isFinite)
                }) {
                    if failures < 5 {
                        Issue.record("\(sample.label(t)) shape \(index): expected finite points and opacity in 0...1, actual opacity \(shapes[index].opacity)")
                    }
                    failures += 1
                }
            }
        }
    }

    @Test func end() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 256, height: 384), format: format)
        var matched = 0
        var failures = 0
        var staticImage: (sprite: CodeSprite, pixels: [UInt8])?
        for sample in try checks() {
            try autoreleasepool {
                let expected: [UInt8]
                if let staticImage, staticImage.sprite == sample.sprite {
                    expected = staticImage.pixels
                } else {
                    expected = try pixels(sample.sprite.image())
                    staticImage = (sample.sprite, expected)
                }
                let shapes = SpriteMotion.shapes(sample.sprite, replacing: sample.old, t: 1)
                let actual = try pixels(renderer.image { rendererContext in
                    let context = rendererContext.cgContext
                    context.translateBy(x: 128, y: 300)
                    for shape in shapes {
                        switch shape {
                        case let .face(points, color, opacity):
                            context.setAlpha(opacity)
                            context.setFillColor(UIColor(color).cgColor)
                            context.addLines(between: points)
                            context.closePath()
                            context.fillPath()
                        case let .glow(center, edge, opacity):
                            let colors = [
                                UIColor(red: 1, green: 226 / 255, blue: 140 / 255, alpha: 0.85).cgColor,
                                UIColor(red: 1, green: 205 / 255, blue: 110 / 255, alpha: 0.35).cgColor,
                                UIColor(red: 1, green: 205 / 255, blue: 110 / 255, alpha: 0).cgColor
                            ]
                            if let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                                                         colors: colors as CFArray, locations: [0, 0.4, 1]) {
                                context.setAlpha(opacity)
                                context.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                                                           endCenter: center, endRadius: edge.x - center.x, options: [])
                            }
                        }
                    }
                })
                if actual != expected,
                   let i = actual.indices.first(where: { abs(Int(actual[$0]) - Int(expected[$0])) > 2 }) {
                    if failures < 5 {
                        Issue.record("\(sample.label(1)) pixel \(i / 4), channel \(i % 4): expected \(expected[i]), actual \(actual[i])")
                    }
                    failures += 1
                } else {
                    matched += 1
                }
            }
        }
        print("End matched: \(matched)/951")
    }

    private func pixels(_ image: UIImage) throws -> [UInt8] {
        let cgImage = try #require(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: cgImage.width * cgImage.height * 4)
        try bytes.withUnsafeMutableBytes { storage in
            let context = try #require(CGContext(data: storage.baseAddress, width: cgImage.width, height: cgImage.height,
                                                 bitsPerComponent: 8, bytesPerRow: cgImage.width * 4,
                                                 space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
        }
        return bytes
    }
}
