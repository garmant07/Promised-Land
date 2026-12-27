import SwiftUI

/// The Library on the island, drawn in code for each stage (see LibraryData.swift): sandstone
/// walls, lavender roofs and domes, book spines in the windows. It gets wider and taller with
/// every stage; small touches (benches, lamps, notes…) appear around it in between. Hand-made art
/// can replace any stage: `bld_library_<stage>`, see ART_ASSETS.md.
enum LibraryArt {
    /// The stage an item shows (its growth is stage + 1).
    static func stage(of item: Island.Item) -> LibraryStage {
        LibraryStage(rawValue: max(0, min(LibraryStage.grand.rawValue, Int(item.growth.rounded()) - 1))) ?? .hut
    }

    static func touches(of item: Island.Item) -> Set<LibraryTouch> {
        Set(LibraryTouch.allCases.enumerated().filter { item.libraryTouches & (1 << $0.offset) != 0 }.map(\.element))
    }

    private static func rect(_ left: CGFloat, _ top: CGFloat, _ right: CGFloat, _ bottom: CGFloat) -> CGRect {
        CGRect(x: left, y: top, width: right-left, height: bottom-top)
    }

    private static func building(_ stage: LibraryStage) -> CGRect {
        switch stage {
        case .hut: rect(-36, -67, 53, 14)
        case .room: rect(-46, -95, 80, 22)
        case .wings: rect(-55, -104, 101, 26)
        case .upperFloor: rect(-64, -135, 119, 31)
        case .tower: rect(-73, -189, 139, 34)
        case .grand: rect(-76, -202, 136, 37)
        }
    }

    static func size(_ stage: LibraryStage) -> CGSize {
        building(stage).size
    }

    static func painted(_ stage: LibraryStage) -> CGRect {
        switch stage {
        case .hut: rect(-67, -67, 53, 30)
        case .room: rect(-84, -95, 80, 39)
        case .wings: rect(-99, -104, 101, 49)
        case .upperFloor: rect(-128, -135, 119, 64)
        case .tower: rect(-150, -189, 139, 76)
        case .grand: rect(-172, -202, 136, 86)
        }
    }

    static func front(_ stage: LibraryStage) -> CGFloat {
        [9, 7, 9, 15, 18, 20][stage.rawValue]
    }

    static func shift(of item: Island.Item) -> CGFloat {
        max(0, (item.span - CGFloat(stage(of: item).size)) / 2)
    }

    // The old stage stands at the hut's corner during a reveal. Equal grid
    // offsets project straight down, by 22u per cell.
    private static func positioned(_ bounds: CGRect, item: Island.Item, u: CGFloat) -> CGRect {
        return bounds.offsetBy(dx: 0, dy: shift(of: item) * 22).applying(CGAffineTransform(scaleX: u, y: u))
    }

    static func shape(_ item: Island.Item, u: CGFloat) -> CGRect {
        positioned(building(stage(of: item)), item: item, u: u)
    }

    // Both the cached picture and walker occlusion use this integral bucket frame.
    static func pictureFrame(_ item: Island.Item, u: CGFloat) -> CGRect {
        let bounds = painted(stage(of: item)).insetBy(dx: -4, dy: -4)
        return positioned(bounds, item: item, u: u).integral
    }

    /// The art-swap image for a stage, if there is one.
    @MainActor
    static func custom(_ stage: LibraryStage) -> ArtAssets.Art? {
        ArtAssets.image("bld_library_\(stage.rawValue)")
    }

    static let unit: CGFloat = 22 / 25.6

    private static let pictures: NSCache<NSNumber, UIImage> = {
        let cache = NSCache<NSNumber, UIImage>()
        cache.countLimit = 6
        return cache
    }()

    // Round out in pixels to keep the ground point on a whole pixel.
    static func pixelBounds(_ stage: LibraryStage) -> CGRect {
        painted(stage).applying(CGAffineTransform(scaleX: 2 / unit, y: 2 / unit)).integral
    }

    static func picture(_ stage: LibraryStage, touches: Set<LibraryTouch>) -> UIImage {
        let mask = LibraryTouch.allCases.enumerated().reduce(0) { bits, entry in
            touches.contains(entry.element) ? bits | (1 << entry.offset) : bits
        }
        let key = NSNumber(value: (stage.rawValue << LibraryTouch.allCases.count) | mask)
        if let image = pictures.object(forKey: key) { return image }
        let bounds = pixelBounds(stage)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: bounds.size, format: format).image { renderer in
            let context = renderer.cgContext
            context.translateBy(x: -bounds.minX, y: -bounds.minY)
            context.scaleBy(x: 2, y: 2)
            context.translateBy(x: -128, y: -300)
            LibraryStageArt.render(in: context, stage: stage, touches: touches)
        }
        pictures.setObject(image, forKey: key)
        return image
    }

    static func draw(_ pen: IsoPen, item: Island.Item) {
        let stage = stage(of: item)
        let image = picture(stage, touches: touches(of: item))
        let bounds = pixelBounds(stage).applying(CGAffineTransform(scaleX: unit / 2, y: unit / 2))
        let frame = positioned(bounds, item: item, u: pen.u)
        let context = pen.c
        context.draw(Image(uiImage: image).interpolation(.high), in: frame)
    }
}
