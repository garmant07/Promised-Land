import SwiftUI
import Testing
@testable import Promised_Land

@MainActor
struct LibraryArtTests {
    private final class Resources {}

    private struct Box: Decodable {
        let coordinates: [CGFloat]
        let colors: [Color]

        init(from decoder: Decoder) throws {
            var values = try decoder.unkeyedContainer()
            coordinates = try (0..<7).map { _ in try values.decode(CGFloat.self) }
            colors = try (0..<3).map { _ in Color(hex: try values.decode(String.self)) }
        }
    }

    private struct Sample: Decodable {
        let stage: Int
        let set: String
        let touches: [String]
        let boxes: [Box]
    }

    private func samples() throws -> [Sample] {
        let url = try #require(Bundle(for: Resources.self).url(forResource: "library_boxes", withExtension: "json"))
        let data = try Data(contentsOf: url)
        struct Fixture: Decodable { let cases: [Sample] }
        let cases = try JSONDecoder().decode(Fixture.self, from: data).cases
        #expect(cases.count == 18)
        return cases
    }

    @Test func approvedBoxes() throws {
        for sample in try samples() {
            let stage = try #require(LibraryStage(rawValue: sample.stage))
            let touches = try Set(sample.touches.map { try #require(LibraryTouch(rawValue: $0)) })
            let label = "\(stage) \(sample.set)"
            var count = 0
            var mismatch: String?
            let art = LibraryStageArt { x, y, z, a, b, h, colors, pitch in
                defer { count += 1 }
                guard mismatch == nil, count < sample.boxes.count else { return }
                let expected = sample.boxes[count]
                let actual = [x, y, z, a, b, h, pitch]
                if !zip(actual, expected.coordinates).allSatisfy({ abs($0 - $1) <= 0.001 }) {
                    mismatch = "\(label) box \(count) \(actual) vs \(expected.coordinates)"
                } else if [colors.0, colors.1, colors.2] != expected.colors {
                    mismatch = "\(label) box \(count) \(colors) vs \(expected.colors)"
                }
            }
            art.drawLibrary(stage, touches)
            #expect(count == sample.boxes.count, "\(label)")
            #expect(mismatch == nil)
        }
    }

    @Test func paintedBounds() throws {
        for sample in try samples() {
            let stage = try #require(LibraryStage(rawValue: sample.stage))
            let bounds = LibraryArt.painted(stage)
            var extent = CGRect.null
            for box in sample.boxes {
                let v = box.coordinates
                let x = v[0], y = v[1], z = v[2], a = v[3], b = v[4], h = v[5], pitch = v[6]
                for i in [-a, a] {
                    for (j, elevation) in [(-b, h), (b, h), (-b, 0), (b, 0), (0, h+pitch)] {
                        let px = (x+i-y-j) * LibraryArt.unit
                        let py = ((x+i+y+j)/2-z-elevation) * LibraryArt.unit
                        extent = extent.union(CGRect(x: px, y: py, width: 0, height: 0))
                    }
                }
            }
            #expect(bounds.contains(extent), "\(stage) \(sample.set) \(extent)")
        }
    }

    @Test func yardLayering() {
        let island = Island.build(chapters: [], quizzes: [], verses: [], features: [.library])
        let layout = IslandLayout(island: island, size: CGSize(width: 402, height: 780), zoom: 6)
        for stage in LibraryStage.allCases {
            let size = CGFloat(stage.size)
            for span in stage == .hut ? [size, 8] : [size] {
                var item = Island.Item(kind: .library, gx: 3, gy: 4, seed: 1)
                item.growth = CGFloat(stage.rawValue + 1)
                item.span = span
                item.footprint = CGRect(x: 3 - span / 2, y: 4 - span / 2, width: span, height: span)
                let shift = (span - size) / 2
                let pathX: CGFloat = [-9, 0, 0, 0, 16, 0][stage.rawValue]
                let front: CGFloat = [9, 7, 9, 15, 18, 20][stage.rawValue]
                let wall = item.gy + shift + front / 25.6
                let bounds = IslandWorld.pictureRect(item, layout: layout)
                func covered(_ y: CGFloat) -> Bool {
                    let feet = layout.point(item.gx + shift + pathX / 25.6, y)
                    let rect = CGRect(x: feet.x - 4 * layout.u, y: feet.y - 15 * layout.u,
                                      width: 8 * layout.u, height: 15 * layout.u)
                    #expect(bounds.intersects(rect))
                    let figure = IslandWorld.Figure(id: "yard", feet: feet, rect: rect)
                    return !IslandWorld.itemsOver(figure, items: [(item, bounds)], layout: layout).isEmpty
                }
                #expect(!covered((wall + item.footprint.maxY) / 2))
                #expect(covered(wall - 0.01))
            }
        }
    }

    @Test func buildingAndPictureFrames() throws {
        let island = Island.build(chapters: [], quizzes: [], verses: [], features: [.library])
        let layout = IslandLayout(island: island, size: CGSize(width: 402, height: 780), zoom: 1.7)
        let base = layout.point(3, 4)
        let bucket = IslandRenderCache.sizeBucket(layout.u)
        let k = layout.u / bucket
        var previous = CGSize.zero
        for stage in LibraryStage.allCases {
            let size = LibraryArt.size(stage)
            // Tower and grand are both 212u wide. Grand grows vertically.
            #expect(size.width >= previous.width && size.height > previous.height)
            #expect(size.width * size.height > previous.width * previous.height)
            previous = size
            var item = Island.Item(kind: .library, gx: 3, gy: 4, seed: 1)
            item.growth = CGFloat(stage.rawValue+1)
            item.span = CGFloat(stage.size)
            let building = IslandHitTester.shape(of: item, base: .zero, u: 1)
            #expect(building.size == size)
            #expect(building.width < LibraryArt.painted(stage).width)
            for shift in [0, 8-stage.size] {
                item.span = CGFloat(stage.size+shift)
                let dy = CGFloat(shift)*11
                #expect(IslandHitTester.shape(of: item, base: base, u: 1) == building.offsetBy(dx: base.x, dy: base.y+dy))
                let expected = LibraryArt.painted(stage).insetBy(dx: -4, dy: -4).offsetBy(dx: 0, dy: dy)
                    .applying(CGAffineTransform(scaleX: bucket, y: bucket)).integral
                #expect(LibraryArt.pictureFrame(item, u: bucket) == expected)
                let displayed = expected.applying(CGAffineTransform(scaleX: k, y: k)).offsetBy(dx: base.x, dy: base.y)
                #expect(IslandWorld.pictureRect(item, layout: layout) == displayed)
            }
        }
    }

    @Test func contactSheet() throws {
        let cases = try samples()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4560, height: 2100), format: format)
        let sheet = renderer.image { _ in
            for sample in cases {
                guard let stage = LibraryStage(rawValue: sample.stage),
                      let row = ["none", "unlock", "all"].firstIndex(of: sample.set) else {
                    Issue.record("Unknown Library fixture")
                    continue
                }
                let touches = Set(sample.touches.compactMap(LibraryTouch.init(rawValue:)))
                let picture = LibraryArt.picture(stage, touches: touches)
                let bounds = LibraryArt.pixelBounds(stage)
                let x = CGFloat(760*sample.stage+420)+bounds.minX
                let y = CGFloat(700*row+484)+bounds.minY
                picture.draw(at: CGPoint(x: x, y: y))
            }
        }
        let png = try #require(sheet.pngData())
        #expect(png.count > 10_000)
        Attachment.record(png, named: "contact-sheet.png")
    }
}
