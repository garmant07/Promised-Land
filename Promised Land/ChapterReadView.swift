import SwiftUI

struct ChapterReadView: View {
    let book: Book
    let result: ChapterReadResult
    let theme: ReaderTheme
    let onNext: () -> Void
    let onIsland: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    ChapterReadHeading(bookName: book.name, chapter: result.chapter, detail: result.detail, theme: theme)
                    ChapterBuiltCard(book: book, growth: result.growth, theme: theme).padding(.top, 22)
                    ChapterReadChips(firstRead: result.firstRead, streak: result.streak, theme: theme).padding(.top, 16)
                    Spacer(minLength: 40)
                    if ChapterReadResult.nextChapter(chapter: result.chapter, total: book.chapterCount) != nil {
                        Button(action: onNext) {
                            HStack(spacing: 10) {
                                Text("Next: \(book.name) \(result.chapter + 1)")
                                Image(systemName: "arrow.right")
                            }
                        }
                        .buttonStyle(FinishActionStyle(theme: theme, onBrown: true))
                    }
                    Button("See it built on my island", action: onIsland)
                        .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true))
                        .padding(.top, 10)
                    Text("Keep reading? It plays when you're back on your island.")
                        .font(ReaderFonts.ui(13)).foregroundStyle(theme.finishInk)
                        .multilineTextAlignment(.center).padding(.top, 10)
                }
                .padding(.horizontal, 24).padding(.top, 36).padding(.bottom, 24)
                .frame(minHeight: geometry.size.height)
            }
            .scrollIndicators(.hidden)
            .background(theme.finishPage.ignoresSafeArea())
        }
        .interactiveDismissDisabled()
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.finishPage)
        .readerCelebration(theme: theme)
    }
}

private struct ChapterReadHeading: View {
    let bookName: String
    let chapter: Int
    let detail: String
    let theme: ReaderTheme

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "checkmark").font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white).frame(width: 72, height: 72)
                .background(Color(hex: "8FA866"), in: Circle())
                .overlay { Circle().stroke(Color(hex: "8FA866").opacity(0.25), lineWidth: 10).padding(-5) }
                .accessibilityHidden(true)
            Text(detail.uppercased()).font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6).padding(.top, 24)
            Text("\(bookName) \(chapter) is read").font(ReaderFonts.ui(38, weight: .black))
                .multilineTextAlignment(.center).padding(.top, 6)
        }
        .foregroundStyle(theme.finishInk)
    }
}

struct ChapterBuiltCard: View {
    let book: Book
    let growth: ChapterGrowthStep
    let theme: ReaderTheme

    var body: some View {
        HStack(spacing: 14) {
            ChapterGrowthPicture(growth: growth, size: 96)
            VStack(alignment: .leading, spacing: 6) {
                Text("BUILT IN YOUR \(growth.placeName.uppercased())")
                    .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.4).foregroundStyle(theme.secondary)
                Text(growth.caption).font(ReaderFonts.ui(22, weight: .black)).fixedSize(horizontal: false, vertical: true)
                Text("\(book.name) · \(growth.step) of \(book.chapterCount)")
                    .font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(theme.text)
        .padding(.horizontal, 18).padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 28))
    }
}

private struct ChapterReadChips: View {
    let firstRead: Bool
    let streak: Int
    let theme: ReaderTheme

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                if firstRead { FinishChip(text: "+1 volume", theme: theme) }
                FinishChip(text: "Chapter sown", theme: theme, sown: true)
            }
            FinishChip(text: "\(streak)-day streak", theme: theme)
        }
    }
}

private struct FinishChip: View {
    let text: String
    let theme: ReaderTheme
    var sown = false

    var body: some View {
        HStack(spacing: 6) {
            if sown {
                RoundedRectangle(cornerRadius: 4).fill(Color(hex: "DCE4BF")).frame(width: 12, height: 12)
            }
            Text(text).font(ReaderFonts.ui(14, weight: .semibold))
        }
        .foregroundStyle(theme.finishInk)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(theme.finishChip, in: Capsule())
    }
}

#Preview("Chapter read · Clay") {
    ChapterReadView(book: BibleCatalog.books[0],
                    result: ChapterReadResult(growth: ChapterGrowthStep(book: BibleCatalog.books[0], step: 1),
                                              chapter: 1, firstRead: true, detail: "3 questions answered", streak: 4),
                    theme: .clay, onNext: {}, onIsland: {})
}
