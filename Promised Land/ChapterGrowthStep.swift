import SwiftUI

/// One source for the end card, chapter-read card and island reveal. The step is the
/// number of distinct checked chapters, not the chapter number being read.
struct ChapterGrowthStep: Equatable {
    let bookID: String
    let step: Int
    let caption: String
    let sprite: String?

    init(book: Book, step: Int) {
        bookID = book.id
        let step = max(1, min(step, book.chapterCount))
        self.step = step
        let spec = PlaceData.spec(for: book.id)
        let events = SceneSystem.layout(for: book.id)?.events.filter { $0.chapter == step } ?? []
        let selected = events.first(where: { $0.caption != nil }) ?? events.first
        sprite = selected.map { CodeSpriteLayouts.chapterSprite(for: book.id, event: $0) }
        let sceneCaption = events.compactMap(\.caption).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        if !sceneCaption.isEmpty {
            caption = sceneCaption.joined(separator: ", and ")
        } else if !ContentGate.isVisible(spec) {
            caption = "\(spec.name) grows"
        } else {
            let after = PlaceGrowth.after(self.step, spec: spec, chapters: book.chapterCount)
            let before = PlaceGrowth.after(self.step - 1, spec: spec, chapters: book.chapterCount)
            if after.lastPieces.isEmpty {
                caption = "flowers bloom across \(spec.name)"
            } else if after.lastPieces.allSatisfy({ before.pieces[$0] == nil }) {
                caption = after.lastPieces.map { spec.pieces[$0].caption }.joined(separator: ", and ")
            } else {
                caption = after.lastPieces.map { spec.pieces[$0].growCaption ?? spec.pieces[$0].caption }.joined(separator: ", and ")
            }
        }
    }

    static func next(book: Book, checkedChapters: Set<Int>, chapter: Int) -> Self {
        Self(book: book, step: checkedChapters.count + (checkedChapters.contains(chapter) ? 0 : 1))
    }

    var placeName: String {
        let name = PlaceData.spec(for: bookID).name
        return name.hasPrefix("The ") ? String(name.dropFirst(4)).lowercased() : name
    }
}

struct ChapterGrowthPicture: View {
    let growth: ChapterGrowthStep
    let size: CGFloat

    private var picture: CGImage? {
        guard let sprite = growth.sprite,
              let image = CodeSprite(rawValue: sprite)?.image().cgImage ?? ArtAssets.image(sprite)?.image else { return nil }
        let bounds = OpaqueBounds.unitRect(of: image)
        return image.cropping(to: CGRect(
            x: bounds.minX * CGFloat(image.width), y: bounds.minY * CGFloat(image.height),
            width: bounds.width * CGFloat(image.width), height: bounds.height * CGFloat(image.height))) ?? image
    }

    var body: some View {
        if let picture {
            Image(decorative: picture, scale: 1).resizable().scaledToFit().frame(width: size, height: size * 1.5)
        } else {
            InteriorHeaderArt(bookID: growth.bookID, distinct: growth.step, totalReads: growth.step)
                .frame(width: size, height: size * 1.5)
        }
    }
}
