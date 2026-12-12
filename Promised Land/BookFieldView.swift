import SwiftUI

struct BookFieldView: View {
    let book: Book
    let counts: [Int: Int]
    let progress: GameProgress
    let theme: ReaderTheme
    var onRead: ((ReaderRoute) -> Void)? = nil
    private var target: Int { max(2, progress.minimumReads(book.id) + 1) }
    private var crownChapters: Int { book.chapterNumbers.filter { progress.readCount(book.id, chapter: $0) >= target }.count }
    private var journeys: [CharacterJourney] {
        CharacterJourneys.all.filter { $0.requiredChapters.contains { $0.book == book.id } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Your field").font(ReaderFonts.ui(16, weight: .black))
                    Spacer(minLength: 4)
                    Text("Tap a chapter to read it").font(ReaderFonts.ui(13)).foregroundStyle(theme.milestoneSecondary)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 10), spacing: 5) {
                    ForEach(book.chapterNumbers, id: \.self) { chapter in
                        BookChapterLink(reference: ChapterRef(bookID: book.id, chapter: chapter), onRead: onRead) {
                            GeometryReader { geometry in
                                SeedTile(chapter: chapter, count: counts[chapter] ?? 0, onBrown: true, size: max(12, geometry.size.width))
                            }.aspectRatio(1, contentMode: .fit)
                        }.buttonStyle(.plain).pointerHover(cornerRadius: 8)
                    }
                }
                HStack(spacing: 10) {
                    ForEach([1, 3, 4, 5], id: \.self) { count in
                        HStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 3).fill(Color(hex: SeedToHarvest(count: count).fillHex(onBrown: true))).frame(width: 10, height: 10)
                            Text(count == 4 ? "Golden" : SeedToHarvest(count: count).title).font(ReaderFonts.ui(12))
                        }
                    }
                }.foregroundStyle(theme.milestoneSecondary)
            }
            .padding(16).background(theme.finishChip, in: RoundedRectangle(cornerRadius: 24))
            HStack(spacing: 12) {
                Image(systemName: "crown.fill").foregroundStyle(Color(hex: ReaderTheme.crownHex))
                VStack(alignment: .leading, spacing: 6) {
                    Text(target == 2 ? "Crown: read every chapter twice" : "Next crown: read every chapter \(target) times")
                        .font(ReaderFonts.ui(14, weight: .semibold))
                    ProgressView(value: Double(crownChapters), total: Double(book.chapterCount)).tint(Color(hex: ReaderTheme.crownHex))
                }
                Text("\(crownChapters)/\(book.chapterCount)").font(ReaderFonts.ui(13)).foregroundStyle(theme.milestoneSecondary)
            }
            if !journeys.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        Text("Who belongs here").font(ReaderFonts.ui(14, weight: .semibold)).foregroundStyle(theme.milestoneSecondary)
                        ForEach(journeys) { journey in
                            NavigationLink { JourneyMapView(journey: journey).readingDestinations() } label: {
                                Text(journey.name).font(ReaderFonts.ui(13, weight: .semibold))
                                    .padding(.horizontal, 12).padding(.vertical, 8).background(theme.finishChip, in: Capsule())
                            }.buttonStyle(.plain).hoverEffect(.highlight)
                        }
                    }
                }.scrollIndicators(.hidden)
            }
        }
        .foregroundStyle(theme.finishInk)
    }
}

#Preview { BookFieldView(book: BibleCatalog.books[0], counts: [1: 2, 2: 5, 3: 4], progress: .empty, theme: .clay) }

/// Book pages opened from an existing reader swap that reader's route in place.
struct BookChapterLink<Label: View>: View {
    let reference: ChapterRef
    var onRead: ((ReaderRoute) -> Void)?
    @ViewBuilder let label: () -> Label
    var body: some View {
        if let onRead {
            Button { onRead(ReaderRoute(reference: reference)) } label: { label() }
        } else {
            NavigationLink(value: reference) { label() }
        }
    }
}
