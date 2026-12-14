import SwiftUI

/// The art created by the chapter represented on a growth card.
struct ChapterPieceArt: View {
    let growth: ChapterGrowthStep
    let size: CGFloat

    private var spec: PlaceSpec {
        PlaceData.spec(for: growth.bookID)
    }

    private var finalGrowth: PlaceGrowth {
        PlaceGrowth.after(growth.step, spec: spec, chapters: BibleCatalog.book(id: growth.bookID)?.chapterCount ?? growth.step)
    }

    private var richness: Int {
        PlaceGrowth.richness(totalReads: growth.step, chapters: BibleCatalog.book(id: growth.bookID)?.chapterCount ?? growth.step)
    }

    var body: some View {
        if !growth.changedPieceIndices.isEmpty {
            HStack(spacing: 2) {
                ForEach(growth.changedPieceIndices, id: \.self) { index in
                    pieceCanvas(index: index)
                }
            }
            .frame(width: size, height: size * 1.5)
        } else if growth.flourishCount > 0 {
            flourishCanvas
                .frame(width: size, height: size * 1.5)
        } else {
            Color.clear
                .frame(width: size, height: size * 1.5)
        }
    }

    private func pieceCanvas(index: Int) -> some View {
        let count = max(1, growth.changedPieceIndices.count)
        let pieceSize = size / CGFloat(count)
        return Canvas { context, canvasSize in
            guard spec.pieces.indices.contains(index), let pieceGrowth = finalGrowth.pieces[index] else { return }
            let piece = spec.pieces[index]
            let item = pieceItem(index: index, piece: piece, growthLevel: pieceGrowth)
            let ground = CGPoint(x: canvasSize.width / 2, y: canvasSize.height * 0.78)
            if let art = ArtAssets.place(growth.bookID, piece: String(index), level: richness) {
                ArtAssets.draw(art, in: &context, at: ground, tileWidth: canvasSize.width * 0.9)
            } else {
                var fallback = context
                fallback.translateBy(x: ground.x, y: ground.y)
                IslandPainter.drawAtOrigin(&fallback, item, u: max(0.8, canvasSize.width / 44))
            }
        }
        .frame(width: pieceSize, height: size * 1.5)
    }

    private var flourishCanvas: some View {
        Canvas { context, canvasSize in
            let item = Island.Item(
                kind: .flourish,
                gx: 0,
                gy: 0,
                seed: Island.hash("\(growth.bookID)-flourish"),
                source: .flourish(book: growth.bookID),
                progress: growth.step,
                total: growth.step,
                level: richness,
                growth: CGFloat(growth.flourishCount),
                span: CGFloat(spec.size)
            )
            var fallback = context
            fallback.translateBy(x: canvasSize.width / 2, y: canvasSize.height * 0.78)
            IslandPainter.drawAtOrigin(&fallback, item, u: max(0.8, canvasSize.width / 44))
        }
    }

    private func pieceItem(index: Int, piece: GrowthPiece, growthLevel: Int) -> Island.Item {
        var item = Island.Item(
            kind: .piece(piece.kind),
            gx: 0,
            gy: 0,
            seed: Island.hash("\(growth.bookID)-\(index)"),
            source: .place(book: growth.bookID, piece: index),
            progress: growth.step,
            total: BibleCatalog.book(id: growth.bookID)?.chapterCount ?? growth.step,
            level: richness,
            growth: CGFloat(growthLevel),
            cap: piece.cap,
            span: CGFloat(spec.size)
        )
        item.facing = 1
        return item
    }
}

#Preview {
    ChapterPieceArt(
        growth: ChapterGrowthStep.next(book: BibleCatalog.books[0], checkedChapters: [], chapter: 1),
        size: 96
    )
}
