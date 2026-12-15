import SwiftUI

struct RereadEndView: View {
    let book: Book
    let result: ChapterReadResult
    let theme: ReaderTheme
    let onNext: () -> Void
    let onField: () -> Void
    private var today: Bool { result.screen == .rereadToday }
    private var level: SeedToHarvest { SeedToHarvest(count: result.currentCount) }
    private var chapterName: String { "\(book.name) \(result.chapter)" }
    private var nextGrowth: String {
        result.currentCount >= 5 ? "Your chapter is at Harvest. Each return still grows your crown progress." : "One more read and it turns to \(SeedToHarvest(count: result.currentCount + 1).title.lowercased())."
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    HStack(spacing: 22) {
                        if !today {
                            SeedTile(chapter: result.chapter, count: result.previousCount, size: 84).opacity(0.75)
                            Image(systemName: "arrow.right").font(.system(size: 26, weight: .bold))
                        }
                        SeedTile(chapter: result.chapter, count: result.currentCount, size: 112)
                            .overlay { if !today { RoundedRectangle(cornerRadius: 34).stroke(Color(hex: level.fillHex()).opacity(0.3), lineWidth: 10).padding(-5) } }
                    }
                    .padding(.top, 64)
                    Text(today ? "READ AGAIN TODAY" : SeedToHarvest.timeThrough(result.currentCount).uppercased())
                        .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6)
                        .foregroundStyle(theme.milestoneSecondary).padding(.top, 34)
                    Text(today ? "\(chapterName), read again" : "\(chapterName) is \(level.title.lowercased())")
                        .font(ReaderFonts.ui(38, weight: .black)).multilineTextAlignment(.center).padding(.top, 8)
                    Text(today ? "Rereads grow a chapter once a day. Come back tomorrow. \(nextGrowth)" : "\(SeedToHarvest(count: result.previousCount).title) became \(level.title). \(nextGrowth)")
                        .font(ReaderFonts.ui(16)).lineSpacing(6).foregroundStyle(theme.milestoneSecondary)
                        .multilineTextAlignment(.center).padding(.top, 14)
                    SeedLevelStrip(count: result.currentCount, theme: theme).padding(.top, 26)
                    if today {
                        Text("Already counted today, so your garden and crown stay the same. Time in the Word is never wasted.")
                            .font(ReaderFonts.ui(15)).lineSpacing(5).foregroundStyle(theme.milestoneSecondary)
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(theme.finishChip, in: RoundedRectangle(cornerRadius: 22)).padding(.top, 12)
                    } else {
                        HStack(spacing: 10) {
                            RereadStat(title: "Your garden", value: "Grows richer", theme: theme)
                            RereadStat(title: "♛ \(book.name) crown", value: "\(result.crownChapters) of \(book.chapterCount) reread", theme: theme)
                        }.padding(.top, 12)
                    }
                    Spacer(minLength: 40)
                    if result.chapter < book.chapterCount {
                        Button("Next: \(book.name) \(result.chapter + 1)", action: onNext)
                            .buttonStyle(FinishActionStyle(theme: theme, onBrown: true))
                    }
                    Button("See my \(book.name) field", action: onField)
                        .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true)).padding(.top, 10)
                }
                .padding(.horizontal, 24).padding(.bottom, 24).frame(minHeight: geometry.size.height)
            }.scrollIndicators(.hidden).background(theme.finishPage.ignoresSafeArea())
        }
        .foregroundStyle(theme.finishInk)
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled().presentationDragIndicator(.hidden).presentationBackground(theme.finishPage)
        .readerCelebration(theme: theme)
    }
}

private struct RereadStat: View {
    let title: String
    let value: String
    let theme: ReaderTheme
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(ReaderFonts.ui(13)).foregroundStyle(theme.milestoneSecondary)
            Text(value).font(ReaderFonts.ui(17, weight: .black))
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(theme.finishChip, in: RoundedRectangle(cornerRadius: 22))
    }
}

struct SeedLevelStrip: View {
    let count: Int
    let theme: ReaderTheme
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(1...5, id: \.self) { level in
                    Capsule().fill(Color(hex: SeedToHarvest(count: level).fillHex(onBrown: true)))
                        .opacity(level <= count ? 1 : 0.3).frame(height: 10)
                }
            }
            HStack { Text("Sown"); Spacer(); Text("Growing"); Spacer(); Text("Harvest") }
                .font(ReaderFonts.ui(12)).foregroundStyle(theme.milestoneSecondary)
        }.padding(18).background(theme.finishChip, in: RoundedRectangle(cornerRadius: 24))
    }
}

#Preview("Reread · Clay") {
    RereadEndView(book: BibleCatalog.books[0], result: ChapterReadResult(growth: ChapterGrowthStep(book: BibleCatalog.books[0], step: 1), chapter: 1, firstRead: false, detail: "", streak: 2, previousCount: 2, currentCount: 3), theme: .clay, onNext: {}, onField: {})
}
