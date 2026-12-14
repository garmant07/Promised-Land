import SwiftUI

/// One source for the end card, chapter-read card and island reveal. The step is the
/// number of distinct checked chapters, not the chapter number being read.
struct ChapterGrowthStep: Equatable {
    let bookID: String
    let step: Int
    let caption: String
    let cardCaption: String
    let sprite: String?
    let changedPieceIndices: [Int]
    let flourishCount: Int

    init(book: Book, step: Int) {
        bookID = book.id
        let step = max(1, min(step, book.chapterCount))
        self.step = step
        let spec = PlaceData.spec(for: book.id)
        let events = SceneSystem.layout(for: book.id)?.events.filter { $0.chapter == step } ?? []
        // Keep scene data for the reveal. The card has its own Place-growth caption and art.
        sprite = events.first(where: { $0.caption != nil })?.sprite ?? events.first?.sprite
        let sceneCaptions = events.compactMap(\.caption).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        let after = PlaceGrowth.after(self.step, spec: spec, chapters: book.chapterCount)
        let before = PlaceGrowth.after(self.step - 1, spec: spec, chapters: book.chapterCount)
        changedPieceIndices = after.lastPieces
        flourishCount = after.flourish

        if !sceneCaptions.isEmpty {
            caption = sceneCaptions.joined(separator: ", and ")
        } else if !ContentGate.isVisible(spec) {
            caption = "\(spec.name) grows"
        } else if after.lastPieces.isEmpty {
            caption = "flowers bloom across \(spec.name)"
        } else if after.lastPieces.allSatisfy({ before.pieces[$0] == nil }) {
            caption = after.lastPieces.map { spec.pieces[$0].caption }.joined(separator: ", and ")
        } else {
            caption = after.lastPieces.map { spec.pieces[$0].growCaption ?? spec.pieces[$0].caption }.joined(separator: ", and ")
        }

        if !ContentGate.isVisible(spec) {
            cardCaption = "\(spec.name) grows"
        } else if after.lastPieces.isEmpty {
            cardCaption = "flowers bloom across \(spec.name)"
        } else if after.lastPieces.allSatisfy({ before.pieces[$0] == nil }) {
            cardCaption = after.lastPieces.map { spec.pieces[$0].caption }.joined(separator: ", and ")
        } else {
            cardCaption = after.lastPieces.map { spec.pieces[$0].growCaption ?? spec.pieces[$0].caption }.joined(separator: ", and ")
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
        guard let sprite = growth.sprite, let art = ArtAssets.image(sprite) else { return nil }
        let bounds = OpaqueBounds.unitRect(of: art.image)
        return art.image.cropping(to: CGRect(
            x: bounds.minX * CGFloat(art.image.width), y: bounds.minY * CGFloat(art.image.height),
            width: bounds.width * CGFloat(art.image.width), height: bounds.height * CGFloat(art.image.height))) ?? art.image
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
