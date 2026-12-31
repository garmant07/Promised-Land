import CoreGraphics
import Foundation
import Observation
import SwiftUI

/// Island portraits are prepared ahead of the Canvas, with a script context owned by the worker.
@Observable
final class BlockPeoplePictures {
    private static let active = NSHashTable<BlockPeoplePictures>.weakObjects()

    nonisolated enum Size: Int, CaseIterable, Sendable {
        case one = 1, two = 2, four = 4

        init(blockSize: CGFloat, displayScale: CGFloat) {
            self = Self.allCases.first { CGFloat($0.rawValue) >= blockSize * displayScale } ?? .four
        }
    }

    nonisolated enum Person: Hashable, Sendable {
        case player(AvatarConfig)
        case character(String)
    }

    nonisolated struct Pose: Hashable, Sendable {
        let facing: VillagerFacing
        var step = 0
        var walking = false

        var standing: Self { Self(facing: facing) }
    }

    nonisolated struct Frame: Sendable {
        let image: CGImage
        /// Image crop in blocks, relative to the ground point.
        let rect: CGRect

        func draw(in context: GraphicsContext, at point: CGPoint, blockSize: CGFloat) {
            context.draw(Image(decorative: image, scale: 1).interpolation(.medium),
                         in: pictureRect(at: point, blockSize: blockSize))
        }

        func figureRect(at point: CGPoint, blockSize: CGFloat) -> CGRect {
            pictureRect(at: point, blockSize: blockSize).insetBy(dx: -1, dy: -1)
        }

        private func pictureRect(at point: CGPoint, blockSize: CGFloat) -> CGRect {
            CGRect(x: point.x + rect.minX * blockSize, y: point.y + rect.minY * blockSize,
                   width: rect.width * blockSize, height: rect.height * blockSize)
        }
    }

    struct Request: Hashable {
        let player: AvatarConfig
        let characters: [String]
        let size: Size
        var reload = 0
    }

    private struct Key: Hashable {
        let person: Person
        let pose: Pose
        let size: Size
    }

    private(set) var generation = 0
    private(set) var reload = 0
    @ObservationIgnored private var loaded: [Key: Frame] = [:]
    @ObservationIgnored private var preferredSize: Size = .one
    @ObservationIgnored private var preparation = 0
    let worker = Worker()

    static func blockSize(_ u: CGFloat) -> CGFloat { u * 16.28 / 68 }

    /// A lookup never queues work. Alternate crops always belong to the same person and look.
    func frame(for person: Person, pose: Pose, size: Size) -> Frame? {
        var pose = pose
        if case .player = person { pose.walking = false }
        if let exact = ready(person, pose, size) { return exact }
        if pose != pose.standing { return ready(person, pose.standing, size) }
        return nil
    }

    private func ready(_ person: Person, _ pose: Pose, _ size: Size) -> Frame? {
        if let exact = loaded[Key(person: person, pose: pose, size: size)] { return exact }
        for alternate in Size.allCases where alternate != size {
            if let picture = loaded[Key(person: person, pose: pose, size: alternate)] { return picture }
        }
        return nil
    }

    /// Prepare the player's poses first. For each person, their current standing facing is first.
    func prepare(_ request: Request, playerFacing: VillagerFacing, characterFacings: [String: VillagerFacing]) async {
        guard !Task.isCancelled else { return }
        Self.active.add(self)
        preparation += 1
        let token = preparation
        preferredSize = request.size
        let player = Person.player(request.player)
        let characters = request.characters.map(Person.character)
        let people = Set([player] + characters)
        loaded = loaded.filter { people.contains($0.key.person) }

        for person in [player] + characters {
            let facing: VillagerFacing
            switch person {
            case .player: facing = playerFacing
            case .character(let id): facing = characterFacings[id] ?? .downLeft
            }
            var poses = [Pose(facing: facing)]
            for value in 0..<4 {
                guard let direction = VillagerFacing(rawValue: value) else { continue }
                if direction != facing { poses.append(Pose(facing: direction)) }
                for step in [0, 1, -1] {
                    // A Journey character can have different props in the walking zero step.
                    let walking = person != player
                    if walking || step != 0 {
                        poses.append(Pose(facing: direction, step: step, walking: walking))
                    }
                }
            }

            for pose in poses {
                guard preparation == token, !Task.isCancelled else { return }
                let key = Key(person: person, pose: pose, size: request.size)
                guard loaded[key] == nil else { continue }
                let picture = await worker.make(person, pose: pose, size: request.size)
                guard preparation == token, !Task.isCancelled else { return }
                if let picture {
                    loaded[key] = picture
                    generation += 1
                }
            }
        }
    }

    func purge(keepingPreferredSize: Bool) {
        if keepingPreferredSize {
            loaded = loaded.filter { $0.key.size == preferredSize }
        } else {
            preparation += 1
            loaded.removeAll()
            reload += 1
        }
        generation += 1
    }

    static func purgeAll(keepingPreferredSize: Bool) {
        for pictures in active.allObjects {
            pictures.purge(keepingPreferredSize: keepingPreferredSize)
        }
    }

    actor Worker {
        private let script = BlockPeople.Script()
        private(set) var draws = 0

        func make(_ person: Person, pose: Pose, size: Size) -> Frame? {
            guard !Task.isCancelled else { return nil }
            let json: String?
            switch person {
            case .player(let look):
                guard let data = try? JSONEncoder().encode(look) else { return nil }
                json = script.call("drawPlayer", [String(decoding: data, as: UTF8.self), pose.facing.rawValue, pose.step])
            case .character(let id):
                json = script.call("drawCharacter", [id, pose.facing.rawValue, pose.step, pose.walking])
            }
            draws += 1
            guard let json, let figure = BlockPeople.Figure(json: json) else { return nil }
            return Self.rasterize(figure, size: size)
        }

        static func rasterize(_ figure: BlockPeople.Figure, size: Size) -> Frame? {
            let scale = CGFloat(size.rawValue)
            let ink = figure.bounds.insetBy(dx: -figure.stroke / 2, dy: -figure.stroke / 2)
            let left = floor(ink.minX * scale), top = floor(ink.minY * scale)
            let width = Int(ceil(ink.maxX * scale) - left), height = Int(ceil(ink.maxY * scale) - top)
            guard let colourSpace = CGColorSpace(name: CGColorSpace.sRGB),
                  let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: 0, space: colourSpace,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            // The script measures down from the top, while the bitmap context measures up.
            context.translateBy(x: -left, y: CGFloat(height) + top)
            context.scaleBy(x: scale, y: -scale)
            figure.paint(in: context)
            guard let image = context.makeImage() else { return nil }
            return Frame(image: image, rect: CGRect(x: left / scale, y: top / scale,
                                                   width: CGFloat(width) / scale, height: CGFloat(height) / scale))
        }
    }
}
