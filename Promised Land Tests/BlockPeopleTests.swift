import CryptoKit
import SwiftUI
import Testing
import UIKit
@testable import Promised_Land

extension ImageRenderingTests {
    @Suite(.serialized)
    @MainActor
    struct BlockPeopleTests {
        private final class Resources {}

        private func resource(_ name: String, _ ext: String) throws -> URL {
            try #require(Bundle(for: Resources.self).url(forResource: name, withExtension: ext))
        }

        private func samples() throws -> [[String: Any]] {
            let data = try Data(contentsOf: resource("block_people_checks", "json"))
            let root = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            return try #require(root["cases"] as? [[String: Any]])
        }

        private func drawing(_ sample: [String: Any]) throws -> String {
            let people = BlockPeople.shared
            if sample["name"] as? String == "stand" {
                return try #require(people.standJSON())
            }
            let facing = try #require(sample["facing"] as? Int)
            let step = try #require(sample["step"] as? Int)
            if let character = sample["character"] as? String {
                let walking = try #require(sample["walking"] as? Bool)
                return try #require(people.characterJSON(character, facing: facing, step: step, walking: walking))
            }
            let look = try #require(sample["look"])
            let data = try JSONSerialization.data(withJSONObject: look)
            return try #require(people.playerJSON(String(decoding: data, as: UTF8.self), facing: facing, step: step))
        }

        @Test func approvedDrawings() throws {
            let samples = try samples()
            #expect(samples.count == 277)
            for sample in samples {
                let name = try #require(sample["name"] as? String)
                let json = try drawing(sample)
                let digest = SHA256.hash(data: Data(json.utf8)).map { String(format: "%02x", $0) }.joined()
                let figure = try #require(BlockPeople.Figure(json: json), "\(name)")
                let bounds = [figure.bounds.minX, figure.bounds.minY, figure.bounds.maxX, figure.bounds.maxY]
                #expect(digest == (sample["sha256"] as? String), "\(name)")
                #expect(figure.polygonCount == (sample["polygons"] as? Int), "\(name)")
                let expected = try #require(sample["bounds"] as? [CGFloat])
                #expect(expected.count == 4)
                #expect(zip(bounds, expected).allSatisfy { abs($0 - $1) < 1e-9 }, "\(name)")
            }
        }

        @Test(arguments: ["start-male", "braid", "old-man", "queen", "david", "jonah", "jesus", "solomon"])
        func approvedPictures(name: String) throws {
            let facings = ["start-male": 0, "braid": 0, "old-man": 1, "queen": 2,
                           "david": 1, "jonah": 0, "jesus": 3, "solomon": 0]
            let facing = try #require(facings[name])
            let samples = try samples()
            let character = ["david", "jonah", "jesus", "solomon"].contains(name)
            let sample = try #require(samples.first {
                ($0[character ? "character" : "name"] as? String) == (character ? name : "\(name)|\(facing)|0") &&
                ($0["facing"] as? Int) == facing && ($0["step"] as? Int) == 0 &&
                ($0["walking"] as? Bool) != true
            })
            let figure = try #require(BlockPeople.Figure(json: drawing(sample)))
            let renderer = ImageRenderer(content: Canvas { context, _ in
                figure.paint(in: context, scale: 4, ground: CGPoint(x: 160, y: 340))
            }.frame(width: 320, height: 416))
            renderer.scale = 1
            let actual = try pixels(#require(renderer.cgImage))
            let url = try resource("block_people_\(name)", "png")
            let expected = try pixels(#require(UIImage(contentsOfFile: url.path)?.cgImage))

            #expect(matches(actual, expected), "\(name)")
            #expect(!matches(actual, expected, flipY: true), "\(name) flipped")
            #expect(!matches(actual, expected, flipX: true), "\(name) mirrored")
            let frame = try #require(BlockPeoplePictures.Worker.rasterize(figure, size: .four))
            let island = ImageRenderer(content: Canvas { context, _ in
                frame.draw(in: context, at: CGPoint(x: 160, y: 340), blockSize: 4)
            }.frame(width: 320, height: 416))
            let rendered = try pixels(#require(island.cgImage))
            #expect(matches(rendered, expected), "\(name) island")
            #expect(!matches(rendered, expected, flipY: true), "\(name) island flipped")
            #expect(!matches(rendered, expected, flipX: true), "\(name) island mirrored")
        }

        private func pixels(_ image: CGImage) throws -> [UInt8] {
            try #require(image.width == 320 && image.height == 416)
            var bytes = [UInt8](repeating: 0, count: 320 * 416 * 4)
            try bytes.withUnsafeMutableBytes { buffer in
                let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
                let context = try #require(CGContext(data: buffer.baseAddress, width: 320, height: 416,
                                                    bitsPerComponent: 8, bytesPerRow: 320 * 4, space: space,
                                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
                context.draw(image, in: CGRect(x: 0, y: 0, width: 320, height: 416))
            }
            return bytes
        }

        private func matches(_ actual: [UInt8], _ expected: [UInt8],
                             flipX: Bool = false, flipY: Bool = false) -> Bool {
            var sum = 0
            var largeDifferences = 0
            for y in 0..<416 {
                for x in 0..<320 {
                    let source = (y * 320 + x) * 4
                    let target = ((flipY ? 415 - y : y) * 320 + (flipX ? 319 - x : x)) * 4
                    var largest = 0
                    for channel in 0..<4 {
                        let difference = abs(Int(actual[source + channel]) - Int(expected[target + channel]))
                        sum += difference
                        largest = max(largest, difference)
                    }
                    if largest > 40 { largeDifferences += 1 }
                }
            }
            return Double(sum) / Double(actual.count) <= 2 &&
                Double(largeDifferences) / Double(320 * 416) <= 0.01
        }

        @Test func allOptionsAndLegacyLookDraw() {
            for sex in [AvatarSex.male, .female, nil] {
                var base = AvatarConfig()
                base.sex = sex
                func check<O: CaseIterable>(_ key: WritableKeyPath<AvatarConfig, O>) {
                    for option in O.allCases {
                        var look = base
                        look[keyPath: key] = option
                        #expect(BlockPeople.shared.player(look, facing: 0)?.polygonCount ?? 0 > 0,
                                "\(String(describing: sex)) \(key) \(option)")
                    }
                }
                check(\.skin)
                check(\.hair)
                check(\.hairColour)
                check(\.beard)
                check(\.head)
                check(\.headColour)
                check(\.robe)
                check(\.robeColour)
                check(\.sash)
                check(\.cloak)
                check(\.cloakColour)
                check(\.item)
                check(\.sandals)
            }
            let legacy = AvatarConfig.migrated(robe: "#E39A7E", skin: "#EBC3A0", hair: "long",
                                               hairColor: "#8A5A3C", sash: "#7A4A2A", sandals: "tan",
                                               beard: "none", covering: "legacy", coveringColor: "")
            #expect(BlockPeople.shared.player(legacy, facing: 0)?.polygonCount ?? 0 > 0)
        }

        @Test func journeysHaveFigures() {
            let ids = Set(BlockPeople.shared.characterIDs)
            #expect(ids.count == 13)
            for journey in CharacterJourneys.all {
                #expect(ids.contains(journey.characterId), "\(journey.characterId)")
            }
        }

        @Test func reusesSameDrawing() {
            let people = BlockPeople()
            for _ in 0..<100 {
                #expect(people.player(AvatarConfig(), facing: 0) != nil)
            }
            #expect(people.drawCalls == 1)
        }
    }
}
