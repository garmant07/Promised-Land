import SwiftUI

struct BookDoneView: View {
    let book: Book
    let theme: ReaderTheme
    let onIsland: () -> Void
    let onNextBook: (Book) -> Void
    private var nextBook: Book? {
        guard let index = BibleCatalog.books.firstIndex(of: book), index + 1 < BibleCatalog.books.count else { return nil }
        return BibleCatalog.books[index + 1]
    }
    private var place: String { PlaceData.spec(for: book.id).name }
    private var placeInSentence: String { place.lowercased().hasPrefix("the ") ? String(place.dropFirst(4)).lowercased() : place }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ZStack {
                    Color(hex: ReaderTheme.illustrationSkyHex)
                    Circle().fill(Color(hex: ReaderTheme.illustrationSunHex)).frame(width: 300, height: 300)
                    ChapterGrowthPicture(growth: ChapterGrowthStep(book: book, step: book.chapterCount), size: 200)
                }.frame(height: 300).clipped()
                    .overlay(alignment: .bottom) { BookDoneWave().fill(theme.finishPage).frame(height: 28) }
                VStack(spacing: 0) {
                    Text("ALL \(book.chapterCount) CHAPTERS · \(place.uppercased()) IS COMPLETE")
                        .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6).foregroundStyle(theme.milestoneSecondary)
                    Text("\(book.name) is complete").font(ReaderFonts.ui(44, weight: .black)).padding(.top, 8)
                    VStack(spacing: 10) {
                        BookDoneBenefit(icon: "basket.fill", title: "A basket each reading day.", detail: "Your \(placeInSentence) now gives produce to keep or share.", theme: theme)
                        BookDoneBenefit(icon: "books.vertical.fill", title: "Its shelf spine is full.", detail: "One book of 66 on your Library shelves.", theme: theme)
                        BookDoneBenefit(icon: "crown.fill", title: "Next: a crown.", detail: "Read every chapter again to earn one.", theme: theme)
                    }.padding(.top, 24)
                    HStack(spacing: 10) {
                        Button(book.id == "genesis" ? "See the garden" : "See it on my island", action: onIsland)
                            .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true))
                        if let nextBook {
                            Button("Start \(nextBook.name)") { onNextBook(nextBook) }
                                .buttonStyle(FinishActionStyle(theme: theme, onBrown: true))
                        }
                    }.padding(.top, 16)
                }.multilineTextAlignment(.center).padding(24)
            }
        }
        .scrollIndicators(.hidden).foregroundStyle(theme.finishInk).background(theme.finishPage.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled().presentationDragIndicator(.hidden).presentationBackground(theme.finishPage)
        .readerCelebration(theme: theme)
    }
}

private struct BookDoneBenefit: View {
    let icon: String
    let title: String
    let detail: String
    let theme: ReaderTheme
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 24)).foregroundStyle(Color(hex: ReaderTheme.crownHex)).frame(width: 36)
            Text("\(Text(title).fontWeight(.heavy)) \(detail)")
                .font(ReaderFonts.ui(15)).lineSpacing(4).frame(maxWidth: .infinity, alignment: .leading)
        }.multilineTextAlignment(.leading).padding(.horizontal, 16).padding(.vertical, 14)
            .background(theme.finishChip, in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview("Book finished · Clay") { BookDoneView(book: BibleCatalog.books[0], theme: .clay, onIsland: {}, onNextBook: { _ in }) }

private struct BookDoneWave: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: rect.height * 0.55))
            path.addCurve(to: CGPoint(x: rect.width, y: rect.height * 0.3),
                          control1: CGPoint(x: rect.width * 0.3, y: -rect.height),
                          control2: CGPoint(x: rect.width * 0.6, y: rect.height * 1.9))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: 0, y: rect.height))
            path.closeSubpath()
        }
    }
}
