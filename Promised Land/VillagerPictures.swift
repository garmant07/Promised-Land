import CoreGraphics
import Foundation
import ImageIO
import Observation
import UIKit

/// The approved sheets are unpacked once per kind and resolution, outside the drawing path.
@Observable
final class VillagerPictures {
    nonisolated enum Kind: String, CaseIterable, Sendable {
        case fisherman, shepherd, farmer, baker, gardener, trader, mother, father
        case boy, girl, elder, reader, cart, boat

        func skin(carrying: Bool) -> String {
            switch self {
            case .fisherman, .farmer, .baker: carrying ? "carry" : "empty"
            default: "carry"
            }
        }
    }

    nonisolated enum Size: String, CaseIterable, Sendable {
        case small, large

        var other: Self { self == .small ? .large : .small }

        init(unit: CGFloat, displayScale: CGFloat) {
            self = unit * displayScale <= 1 ? .small : .large
        }
    }

    nonisolated struct Catalog: Decodable, Sendable {
        struct KindInfo: Decodable, Sendable {
            let sheets: [String: Sheet]
        }

        struct Sheet: Decodable, Sendable {
            let file: String
            let frames: [String: [CGFloat]]

            static func rect(_ values: [CGFloat], pixelsPerBlock: CGFloat) -> CGRect {
                CGRect(x: values[4], y: values[5], width: values[2] / pixelsPerBlock, height: values[3] / pixelsPerBlock)
            }
        }

        let blockUnitPerU: CGFloat
        let kinds: [String: KindInfo]
        let sizes: [String: CGFloat]
        private let frameBounds: [Kind: [String: CGRect]]

        private enum CodingKeys: String, CodingKey {
            case blockUnitPerU, kinds, sizes
        }

        init(from decoder: Decoder) throws {
            let data = try decoder.container(keyedBy: CodingKeys.self)
            blockUnitPerU = try data.decode(CGFloat.self, forKey: .blockUnitPerU)
            kinds = try data.decode([String: KindInfo].self, forKey: .kinds)
            sizes = try data.decode([String: CGFloat].self, forKey: .sizes)

            // The other resolution can be drawn while the requested sheet loads.
            var bounds: [Kind: [String: CGRect]] = [:]
            for kind in Kind.allCases {
                for size in Size.allCases {
                    guard let sheet = kinds[kind.rawValue]?.sheets[size.rawValue],
                          let pixelsPerBlock = sizes[size.rawValue] else { continue }
                    for (name, values) in sheet.frames where values.count == 6 {
                        let rect = Sheet.rect(values, pixelsPerBlock: pixelsPerBlock)
                        let previous = bounds[kind]?[name] ?? .null
                        bounds[kind, default: [:]][name] = previous.union(rect)
                    }
                }
            }
            frameBounds = bounds
        }

        static let bundled: Self? = {
            guard let url = Bundle.main.url(forResource: "villager_sheets", withExtension: "json"),
                  let data = try? Data(contentsOf: url) else { return nil }
            return try? JSONDecoder().decode(Self.self, from: data)
        }()

        func bounds(for kind: Kind, frame name: String) -> CGRect {
            frameBounds[kind]?[name] ?? .null
        }
    }

    nonisolated struct Frame: Sendable {
        let image: CGImage
        /// Rectangle in block units relative to the figure's ground point.
        let rect: CGRect
    }

    private struct Key: Hashable {
        let kind: Kind
        let size: Size
    }

    private struct PendingLoad {
        let id: UUID
        let task: Task<Void, Never>
    }

    static let shared = VillagerPictures()
    let catalog = Catalog.bundled

    private(set) var generation = 0
    @ObservationIgnored private var loaded: [Key: [String: Frame]] = [:]
    @ObservationIgnored private var pending: [Key: PendingLoad] = [:]
    @ObservationIgnored private var failed: Set<Key> = []
    @ObservationIgnored private var preferredSize: Size = .small

    private let loadOverride: (@Sendable (Kind, Size) -> [String: Frame]?)?

    init(loadOverride: (@Sendable (Kind, Size) -> [String: Frame]?)? = nil) {
        self.loadOverride = loadOverride
    }

    func frame(_ name: String, kind: Kind, size: Size) -> Frame? {
        preferredSize = size
        let key = Key(kind: kind, size: size)
        if let frames = loaded[key] { return frames[name] }
        let alternate = Key(kind: kind, size: size.other)
        let requested = failed.contains(key) ? alternate : key
        if pending[requested] == nil, UIApplication.shared.applicationState != .background {
            load(requested)
        }
        return loaded[alternate]?[name]
    }

    @discardableResult
    func request(_ kind: Kind, size: Size) -> Task<Void, Never>? {
        preferredSize = size
        return load(Key(kind: kind, size: size))
    }

    @discardableResult
    private func load(_ key: Key) -> Task<Void, Never>? {
        if let pending = pending[key] { return pending.task }
        let kind = key.kind
        let size = key.size
        guard loaded[key] == nil, !failed.contains(key),
              let catalog,
              let sheet = catalog.kinds[kind.rawValue]?.sheets[size.rawValue],
              let pixelsPerBlock = catalog.sizes[size.rawValue] else { return nil }

        let id = UUID()
        let loadOverride = self.loadOverride
        let task = Task {
            let worker = Task.detached(priority: .utility) {
                if let frames = loadOverride?(kind, size) { return frames }
                guard let url = Bundle.main.url(forResource: sheet.file, withExtension: "png") else {
                    return [String: Frame]()
                }
                return Self.unpack(sheet, from: url, pixelsPerBlock: pixelsPerBlock)
            }
            let frames = await withTaskCancellationHandler {
                await worker.value
            } onCancel: {
                worker.cancel()
            }
            // A purge can remove this task and start another for the same key.
            guard pending[key]?.id == id else { return }
            pending[key] = nil
            guard !Task.isCancelled else { return }
            if frames.isEmpty || frames.count < sheet.frames.count {
                failed.insert(key)
            } else {
                loaded[key] = frames
            }
            generation += 1
        }
        pending[key] = PendingLoad(id: id, task: task)
        return task
    }

    func purge(keepingPreferredSize: Bool) {
        for key in Array(pending.keys) where !keepingPreferredSize || key.size != preferredSize {
            pending.removeValue(forKey: key)?.task.cancel()
        }
        failed.removeAll()
        loaded = keepingPreferredSize ? loaded.filter { $0.key.size == preferredSize } : [:]
        generation += 1
    }

    nonisolated private static func unpack(
        _ sheet: Catalog.Sheet, from url: URL, pixelsPerBlock: CGFloat
    ) -> [String: Frame] {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(
                source, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary
              ) else { return [:] }

        var frames: [String: Frame] = [:]
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        for (key, values) in sheet.frames {
            if Task.isCancelled { return [:] }
            guard values.count == 6 else { continue }
            let crop = CGRect(x: values[0], y: values[1], width: values[2], height: values[3])
            guard let region = image.cropping(to: crop),
                  let buffer = CGContext(
                    data: nil, width: region.width, height: region.height, bitsPerComponent: 8,
                    bytesPerRow: 0, space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                  ) else { continue }
            // The crop uses sheet rows from the top. Copy the whole crop with the bitmap
            // context's default transform so the resulting image keeps those same rows.
            buffer.setBlendMode(.copy)
            buffer.draw(region, in: CGRect(origin: .zero, size: crop.size))
            guard let standalone = buffer.makeImage() else { continue }
            let rect = Catalog.Sheet.rect(values, pixelsPerBlock: pixelsPerBlock)
            frames[key] = Frame(image: standalone, rect: rect)
        }
        return frames
    }
}
