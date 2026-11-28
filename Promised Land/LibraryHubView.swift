import SwiftUI
import SwiftData

/// Inside the Library: the reading hub. Every book of the Bible stands on its shelves (take
/// one down to read it), with the reading desk (where you left off) and a shelf for the rest
/// of reading: "What can I build?" and your journals.
struct LibraryHubView: View {
    var onClose: () -> Void
    var onFocusPlace: (String) -> Void = { _ in }

    @ProgressQuery private var progress: GameProgress
    @Query private var journal: [JournalEntry]
    @Query private var reads: [ChapterRead]
    @State private var readSummary = LibrarySummaryCache<ChapterRead, LibraryReadSummary>()
    @State private var journalSummary = LibrarySummaryCache<JournalEntry, LibraryJournalSummary>()
    @State private var path = NavigationPath()
    @State private var showingJournals = false
    @State private var showingGoTo = false
    @State private var filter = LibraryBookFilter.all
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    @Environment(\.bibleService) private var bible
    private var translation = TranslationChoice()
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    header
                    LibraryStageCard(growth: growth)
                    readingDesk
                    readingRoom
                    volumesShelf
                    filterChips
                    ForEach(BookSection.all) { section in
                        bookShelf(section)
                    }
                    whatCanIBuildCard
                    if let selected = translation.current, selected.isBuiltIn {
                        Text("\(selected.abbreviation) is built in and works offline.")
                            .font(.caption)
                            .foregroundStyle(theme.secondary)
                    }
                }
                .padding(16)
                .frame(maxWidth: 820)
                .frame(maxWidth: .infinity)
            }
            .background(theme.page.ignoresSafeArea())
            .debugOpenTiming("Library")
            .debugOpenBook($path)
            .toolbar(.hidden, for: .navigationBar)
            .readingDestinations(onCatalogRead: { book in path.append(book) },
                                  onCatalogFocus: onFocusPlace)
            .sheet(isPresented: $showingJournals) { LibraryShelfView() }
            .sheet(isPresented: $showingGoTo) {
                GoToView(currentBook: BibleCatalog.books[0], currentChapter: 1, theme: theme) { route in
                    showingGoTo = false
                    path.append(route)
                }
            }
        }
        .environment(\.closeReading, CloseReadingAction(action: onClose))
        .environment(\.readerExit, CloseReadingAction(action: onClose))
    }

    // MARK: Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(theme.chip, in: Circle())
                }
                .accessibilityLabel("Back to the island")
                Spacer()
                LibraryStreakPill(days: progress.streak, theme: theme)
                Button { showingGoTo = true } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(theme.chip, in: Circle())
                }
                .accessibilityLabel("Search the Bible")
            }
            .foregroundStyle(theme.text)
            Text("The Library")
                .font(ReaderFonts.ui(42, weight: .black))
                .foregroundStyle(theme.text)
                .padding(.top, 8)
            Text("Every book of the Bible is on these shelves. Take one down to read; each builds its own place on your island.")
                .font(ReaderFonts.ui(15))
                .lineSpacing(4)
                .foregroundStyle(theme.secondary)
        }
    }

    @ViewBuilder
    private var readingDesk: some View {
        if let suggestion = ReadingSuggestion.make(from: progress), suggestion.kind == .continuing {
            VStack(alignment: .leading, spacing: 8) {
                ThemedLibraryLabel(title: "On the reading desk", theme: theme)
                NavigationLink(value: suggestion.ref) { LibraryContinueCard(suggestion: suggestion, theme: theme) }
                    .buttonStyle(.plain)
            }
        }
    }

    private var readingRoom: some View {
        VStack(alignment: .leading, spacing: 8) {
            ThemedLibraryLabel(title: "The reading room", theme: theme)
            VStack(spacing: 0) {
                Button { showingJournals = true } label: {
                    RoomObject(title: "Your journals", detail: journal.isEmpty ? "None yet" : "\(journal.count) \(journal.count == 1 ? "entry" : "entries")",
                               symbol: "books.vertical.fill", color: Color.lavender)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 10)
                LibraryPlank()
            }
        }
    }

    private var whatCanIBuildCard: some View {
        NavigationLink(value: CatalogLink()) {
            HStack(spacing: 16) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(Color.terracotta)
                    .frame(width: 52, height: 52)
                    .background(theme.chip, in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 3) {
                    Text("What can I build?")
                        .font(ReaderFonts.ui(18, weight: .bold))
                        .foregroundStyle(theme.text)
                    Text("See the place every book grows on your island")
                        .font(ReaderFonts.ui(14))
                        .foregroundStyle(theme.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(theme.secondary)
            }
            .padding(16)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }

    private func bookShelf(_ section: BookSection) -> some View {
        let books = section.books.filter { book in
            filter.includes(book: book, readChapters: Set(book.chapterNumbers.filter { progress.isRead(book.id, chapter: $0) }))
        }
        let read = books.reduce(0) { $0 + progress.chaptersRead($1.id) }
        let total = books.reduce(0) { $0 + $1.chapterCount }
        let notesByBook = journalSummary.value(for: journal, build: { LibraryJournalSummary(entries: $0) }).byBook
        return VStack(alignment: .leading, spacing: 8) {
            if !books.isEmpty {
            HStack(alignment: .firstTextBaseline) {
                ThemedLibraryLabel(title: section.name, theme: theme, large: true)
                Spacer()
                Text("\(read) of \(total) chapters")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(theme.secondary)
            }
            VStack(spacing: 0) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6, alignment: .bottom), count: 7),
                          alignment: .leading, spacing: 0) {
                        ForEach(books) { book in
                            NavigationLink(value: book) {
                                BookSpine(book: book, read: progress.chaptersRead(book.id), color: section.color,
                                          notes: notesByBook[book.id]?.count ?? 0)
                            }
                            .buttonStyle(.plain)
                        }
                }
                .padding(.horizontal, 4)
                .padding(.top, 4)
                LibraryPlank()
            }
            }
        }
    }

    private var filterChips: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(LibraryBookFilter.allCases) { option in
                        Button(option.rawValue) { filter = option }
                            .font(ReaderFonts.ui(14, weight: .semibold))
                            .foregroundStyle(filter == option ? theme.onText : theme.text)
                            .padding(.horizontal, 14)
                            .frame(height: 36)
                            .background(filter == option ? theme.text : theme.chip, in: Capsule())
                    }
                }
            }
            if filter != .all && !BibleCatalog.books.contains(where: { book in
                filter.includes(book: book, readChapters: Set(book.chapterNumbers.filter { progress.isRead(book.id, chapter: $0) }))
            }) {
                Text(filter == .inProgress ? "No books are in progress yet." : "No books are ready to read again yet.")
                    .font(ReaderFonts.ui(15))
                    .foregroundStyle(theme.secondary)
            }
        }
    }

    /// How grown the Library is: the same count the island uses (distinct checked chapters, and
    /// every journal entry).
    private var growth: LibraryGrowth {
        let summary = readSummary.value(for: reads, build: { LibraryReadSummary(reads: $0) })
        return LibraryGrowth(volumes: summary.volumes, notes: journal.count)
    }

    /// The Library's own shelves: a thin spine for every chapter read, in its part's colour.
    private var volumesShelf: some View {
        let counts = BookSection.all.map { section in
            (section.color, section.books.reduce(0) { $0 + progress.chaptersRead($1.id) })
        }
        let total = counts.reduce(0) { $0 + $1.1 }
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                ThemedLibraryLabel(title: "Volumes", theme: theme)
                Spacer()
                Text("\(total) of \(BibleCatalog.totalChapters)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(theme.secondary)
            }
            VStack(spacing: 0) {
                VolumeSpines(counts: counts)
                    .frame(height: VolumeSpines.height(for: total))
                    .padding(.horizontal, 10)
                    .padding(.top, 4)
                LibraryPlank()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(total) volumes on the Library's shelves, one for every chapter read")
        }
    }

}

#Preview("Library hub") {
    LibraryHubView(onClose: {})
        .modelContainer(PreviewData.container)
}

/// The parts of the Bible, each with its own shelf and spine colour.
struct BookSection: Identifiable {
    let id: String
    let name: String
    let range: Range<Int>
    let color: Color

    var books: [Book] { Array(BibleCatalog.books[range]) }

    static let all: [BookSection] = [
        BookSection(id: "law", name: "The Law", range: 0..<5, color: Color.terracotta),
        BookSection(id: "history", name: "History", range: 5..<17, color: Color(hex: "#C98F6E")),
        BookSection(id: "wisdom", name: "Poetry & Wisdom", range: 17..<22, color: Color.lavender),
        BookSection(id: "prophets", name: "The Prophets", range: 22..<39, color: Color.olive),
        BookSection(id: "gospels", name: "The Gospels", range: 39..<43, color: Color(hex: "#E1B067")),
        BookSection(id: "letters", name: "Acts & the Letters", range: 43..<65, color: Color(hex: "#93AECF")),
        BookSection(id: "revelation", name: "Revelation", range: 65..<66, color: Color(hex: "#A792C4")),
    ]
}

/// A book on the shelf: taller for longer books, filling up from the bottom as you read,
/// with a gold band once it's finished.
struct BookSpine: View {
    let book: Book
    let read: Int
    let color: Color
    /// Journal entries about this book: shown as handwritten notes tucked into its top.
    var notes = 0
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    private var fraction: CGFloat { CGFloat(min(read, book.chapterCount)) / CGFloat(max(1, book.chapterCount)) }
    private var height: CGFloat { 118 + CGFloat(min(book.chapterCount, 50)) * 0.9 }

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(color.opacity(0.38))
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(color)
                .frame(height: height * fraction)
            VStack(spacing: 0) {
                if read >= book.chapterCount {
                    Rectangle().fill(Earthy.gold).frame(height: 6).padding(.top, 10)
                } else {
                    Rectangle().fill(Color.primaryBrown.opacity(0.18)).frame(height: 2).padding(.top, 12)
                }
                Spacer(minLength: 0)
                Text(book.name)
                    .font(.system(.caption, design: .serif).weight(.semibold))
                    .foregroundStyle(Color(hex: "3B2417"))
                    .lineLimit(1)
                    .rotationEffect(.degrees(-90))
                    .fixedSize()
                    .frame(width: 20, height: height - 54)
                Spacer(minLength: 0)
                Text(read >= book.chapterCount ? "✓" : "\(book.chapterCount)")
                    .font(.system(size: 9, weight: .bold).monospacedDigit())
                    .foregroundStyle(Color(hex: "3B2417").opacity(0.8))
                    .padding(.bottom, 8)
            }
        }
        .frame(width: 40, height: height)
        .overlay(alignment: .top) {
            if notes > 0 { TuckedNotes(count: notes).offset(y: -12) }
        }
        .padding(.top, notes > 0 ? 12 : 0)
        .shadow(color: theme.text.opacity(0.12), radius: 1.5, x: 1, y: 0)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(book.name), \(read) of \(book.chapterCount) chapters read"
            + (notes > 0 ? ", \(notes) \(notes == 1 ? "note" : "notes") tucked in" : ""))
        .accessibilityHint("Opens the book")
    }
}

/// Something standing on the reading-room shelf.
private struct RoomObject: View {
    let title: String
    let detail: String
    let symbol: String
    let color: Color
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(theme.page, in: RoundedRectangle(cornerRadius: 14))
            Text(title).font(ReaderFonts.ui(16, weight: .black)).foregroundStyle(theme.text)
            Text(detail).font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .bottomLeading)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

/// Handwritten notes tucked into the top of a book: one slip per journal entry (up to three).
private struct TuckedNotes: View {
    let count: Int

    var body: some View {
        ZStack(alignment: .top) {
            ForEach(0..<min(3, count), id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Color(hex: i % 2 == 0 ? "#FFFBF1" : "#FBF3DF"))
                    .overlay(alignment: .top) {
                        VStack(spacing: 2) {
                            ForEach(0..<3, id: \.self) { _ in
                                Capsule().fill(Color.primaryBrown.opacity(0.35)).frame(width: 9, height: 1)
                            }
                        }
                        .padding(.top, 3)
                    }
                    .frame(width: 14, height: 20)
                    .rotationEffect(.degrees(Double(i - 1) * 9))
                    .offset(x: CGFloat(i - 1) * 6)
                    .shadow(color: Color.primaryBrown.opacity(0.15), radius: 0.8, y: 0.5)
            }
            if count > 3 {
                Text("+\(count - 3)")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(Color.primaryBrown)
                    .offset(x: 14, y: -6)
            }
        }
    }
}

/// The Library's stage, what it's made of, and how far to the next.
struct LibraryStageCard: View {
    let growth: LibraryGrowth
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                LibraryStageThumbnail(stage: growth.stage)
                    .frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 2) {
                    Text("YOUR LIBRARY").font(ReaderFonts.ui(12, weight: .black)).tracking(1.2).foregroundStyle(theme.secondary)
                    Text(growth.stage.name).font(ReaderFonts.ui(19, weight: .black)).foregroundStyle(theme.text)
                    Text("\(growth.volumes) \(growth.volumes == 1 ? "volume" : "volumes") · \(growth.notes) \(growth.notes == 1 ? "note" : "notes")")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(theme.secondary)
                }
            }
            if let next = growth.stage.next, let left = growth.pointsToNext {
                ProgressView(value: growth.progressToNext).tint(Color(hex: "A9BE7E"))
                Text("\(next.name) in \(left) more. Each chapter read adds a volume; each journal entry adds two.")
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
            } else {
                Text("The grand central library: the heart of your island.")
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// One thin spine per chapter read, rows of them, in each part's colour (drawn in one Canvas).
private struct VolumeSpines: View {
    let counts: [(Color, Int)]
    static let perRow = 60

    static func height(for total: Int) -> CGFloat {
        let rows = max(1, Int(ceil(Double(total) / Double(perRow))))
        return CGFloat(min(rows, 20)) * 26
    }

    var body: some View {
        Canvas { c, size in
            let w = size.width / CGFloat(Self.perRow)
            var n = 0
            for (colour, count) in counts {
                for k in 0..<count {
                    let row = n / Self.perRow, col = n % Self.perRow
                    guard row < 20 else { return }
                    let h: CGFloat = 18 + CGFloat((n * 7 + k) % 5)
                    let rect = CGRect(x: CGFloat(col) * w + 0.5, y: CGFloat(row) * 26 + (24 - h), width: max(1, w - 1), height: h)
                    c.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(colour.opacity(0.75 + Double((n % 3)) * 0.08)))
                    n += 1
                }
            }
        }
    }
}

private struct LibraryStageThumbnail: View {
    let stage: LibraryStage

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18).fill(Color(hex: "F3D9A8"))
            Capsule().fill(Color(hex: "8FA866")).frame(width: 52, height: 7).offset(y: 22)
            RoundedRectangle(cornerRadius: 3).fill(Color(hex: "E7B9A3"))
                .frame(width: 30 + CGFloat(stage.rawValue) * 2, height: 23)
                .offset(y: 8)
            Path { path in
                path.move(to: CGPoint(x: 12, y: 31))
                path.addLine(to: CGPoint(x: 32, y: 15))
                path.addLine(to: CGPoint(x: 52, y: 31))
                path.closeSubpath()
            }
            .fill(Color(hex: "A84A28"))
            RoundedRectangle(cornerRadius: 2).fill(Color(hex: "5A3524"))
                .frame(width: 9, height: 15).offset(y: 13)
            HStack(spacing: 18) {
                RoundedRectangle(cornerRadius: 1).fill(Color(hex: "FFF6E4")).frame(width: 6, height: 6)
                RoundedRectangle(cornerRadius: 1).fill(Color(hex: "FFF6E4")).frame(width: 6, height: 6)
            }
            .offset(y: 5)
        }
        .accessibilityHidden(true)
    }
}

private struct ThemedLibraryLabel: View {
    let title: String
    let theme: ReaderTheme
    var large = false

    var body: some View {
        Text(title)
            .font(ReaderFonts.ui(large ? 21 : 13, weight: .black))
            .tracking(large ? 0 : 1.4)
            .textCase(large ? nil : .uppercase)
            .foregroundStyle(large ? theme.text : theme.secondary)
    }
}

private struct LibraryStreakPill: View {
    let days: Int
    let theme: ReaderTheme

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill").foregroundStyle(Color(hex: "C9643F"))
            Text("\(days) days").font(ReaderFonts.ui(15, weight: .black))
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .foregroundStyle(theme.text)
        .background(theme.chip, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Reading streak: \(days) \(days == 1 ? "day" : "days")")
    }
}

private struct LibraryContinueCard: View {
    let suggestion: ReadingSuggestion
    let theme: ReaderTheme

    var body: some View {
        HStack(spacing: 0) {
            BookHeaderIllustration(bookID: suggestion.book.id, ground: Color(hex: "5A3524"))
                .frame(width: 140)
            VStack(alignment: .leading, spacing: 6) {
                Text("CONTINUE READING")
                    .font(ReaderFonts.ui(13, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(Color(hex: "F1DCC6"))
                Text("\(suggestion.book.name) \(suggestion.chapter)")
                    .font(ReaderFonts.ui(28, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 4)
                HStack(spacing: 10) {
                    ProgressView(value: Double(suggestion.read), total: Double(suggestion.book.chapterCount))
                        .tint(Color(hex: "F2AE4E"))
                    Text("\(suggestion.read)/\(suggestion.book.chapterCount)")
                        .font(ReaderFonts.ui(13))
                }
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, minHeight: 148, maxHeight: 148)
        .foregroundStyle(Color(hex: "FBEFE2"))
        .background(Color(hex: theme == .night ? "2E2118" : "5A3524"), in: RoundedRectangle(cornerRadius: 28))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .contentShape(RoundedRectangle(cornerRadius: 28))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Returns to the saved place")
    }
}
