import SwiftUI
import SwiftData
import UIKit

/// Inside the Library: the reading hub. Every book of the Bible stands on its shelves (take
/// one down to read it), with the reading desk (where you left off) and a shelf for the rest
/// of reading: "What can I build?" and your journals.
struct LibraryHubView: View {
    var onClose: () -> Void
    var onFocusPlace: (String) -> Void = { _ in }
    /// Opens straight into this chapter, with the Library underneath it, so the reader's back reveals the Library.
    var startAt: ChapterRef? = nil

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
    @Environment(\.windowSize) private var windowSize
    private var isWide: Bool { WindowLayout.isWide(width: windowSize.width) }
    private var isLandscape: Bool { isWide && WindowLayout.isLandscape(windowSize) }
    private var translation = TranslationChoice()
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    init(onClose: @escaping () -> Void, onFocusPlace: @escaping (String) -> Void = { _ in }, startAt: ChapterRef? = nil) {
        self.onClose = onClose
        self.onFocusPlace = onFocusPlace
        self.startAt = startAt
        // Pushed in the first state, so the reader is the first thing drawn and the Library is its root.
        _path = State(initialValue: Self.initialPath(startAt: startAt))
    }

    /// The Library is always the stack's root; a chapter, if given, is the only thing pushed on it.
    static func initialPath(startAt: ChapterRef?) -> NavigationPath {
        startAt.map { NavigationPath([$0]) } ?? NavigationPath()
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    header
                    if isLandscape {
                        HStack(spacing: 14) {
                            readingDesk
                                .frame(width: max(0, windowSize.width - 94) * (1.25 / 2.25))
                            Button { onFocusPlace("library") } label: {
                                LibrarySlimGrowthCard(growth: growth, theme: theme)
                            }.buttonStyle(.plain).pointerHover(cornerRadius: 22)
                        }
                    } else {
                        readingDesk
                        volumesShelf
                    }
                    filterChips
                    ForEach(BookSection.all) { section in
                        bookShelf(section)
                    }
                    if let selected = translation.current, selected.isBuiltIn {
                        Text("\(selected.abbreviation) is built in and works offline.")
                            .font(.caption)
                            .foregroundStyle(theme.secondary)
                    }
                }
                .padding(.horizontal, isWide ? 40 : 16)
                .padding(.top, isWide ? 10 : 16)
                .padding(.bottom, isWide ? 40 : 16)
                .frame(maxWidth: isWide ? .infinity : 820)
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
        .environment(\.focusReadPlace, FocusReadPlaceAction(action: onFocusPlace))
        .environment(\.closeReading, CloseReadingAction(action: onClose))
        // The reader's back always returns here: pop everything above the Library in one tap.
        .environment(\.readerExit, CloseReadingAction(action: { path = NavigationPath() }))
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
                Button { path.append(CatalogLink()) } label: {
                    LibraryHeaderIcon(systemName: "building.columns.fill", color: Color.terracotta, theme: theme)
                }
                .accessibilityLabel(LibraryHeaderDestination.catalog.accessibilityLabel)
                Button { showingJournals = true } label: {
                    LibraryHeaderIcon(systemName: "books.vertical.fill", color: Color.lavender, theme: theme)
                }
                .accessibilityLabel(LibraryHeaderDestination.journals.accessibilityLabel)
                Button {
                    themeRaw = theme.next.rawValue
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    LibraryHeaderIcon(systemName: "circle.lefthalf.filled", color: theme.text, theme: theme)
                }
                .accessibilityLabel(theme.themeButtonLabel)
            }
            .foregroundStyle(theme.text)
            Text("The Library")
                .font(ReaderFonts.ui(isLandscape ? 36 : 42, weight: .black))
                .foregroundStyle(theme.text)
                .padding(.top, 8)
        }
    }

    private var readingDesk: some View {
        let suggestion = ReadingSuggestion.make(from: progress)
            ?? ReadingSuggestion(kind: .suggested, book: BibleCatalog.books[0], chapter: 1, read: 0)
        return NavigationLink(value: suggestion.ref) {
            LibraryContinueCard(suggestion: suggestion, theme: theme)
        }
        .buttonStyle(.plain)
        .pointerHover(cornerRadius: 22)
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
            LibrarySectionHeading(name: section.name, read: read, total: total, theme: theme)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: isWide ? 11 : 9) {
                        ForEach(books) { book in
                            NavigationLink(value: book) {
                                BookSpine(book: book, read: progress.chaptersRead(book.id), color: section.color,
                                          notes: notesByBook[book.id]?.count ?? 0)
                            }
                            .buttonStyle(.plain)
                            .pointerHover(cornerRadius: 10)
                        }
                }
                .padding(.horizontal, isWide ? 0 : 20)
                .padding(.top, 4)
            }
            .padding(.horizontal, isWide ? 0 : -16)
            LibraryPlank()
            }
        }
    }

    private var filterChips: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(LibraryBookFilter.allCases) { option in
                            Button(option.rawValue) { filter = option }
                                .font(ReaderFonts.ui(isWide ? 16 : 14, weight: .semibold))
                                .foregroundStyle(filter == option ? theme.onText : theme.text)
                                .padding(.horizontal, isWide ? 16 : 14)
                                .frame(height: isWide ? 40 : 36)
                                .background(filter == option ? theme.text : theme.chip, in: Capsule())
                        }
                    }
                }
                Button { showingGoTo = true } label: {
                    LibraryHeaderIcon(systemName: "book.fill", color: theme.text, theme: theme)
                }
                .accessibilityLabel(LibraryHeaderDestination.goTo.accessibilityLabel)
                .fixedSize()
            }
            .frame(maxWidth: isWide ? 420 : .infinity, alignment: .leading)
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
        return VStack(alignment: .leading, spacing: 12) {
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
            LibraryGrowthRow(growth: growth, theme: theme)
        }
        .padding(14)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 24))
        .onTapGesture { if isWide { onFocusPlace("library") } }
    }

}

enum LibraryHeaderDestination: String, CaseIterable {
    case goTo
    case catalog
    case journals

    static let displayedOrder: [Self] = [.catalog, .journals]

    var accessibilityLabel: String {
        switch self {
        case .goTo: "Go to a book or chapter"
        case .catalog: "What can I build?"
        case .journals: "Your journals"
        }
    }
}

#Preview("Library hub") {
    LibraryHubView(onClose: {})
        .modelContainer(PreviewData.container)
}

private struct LibrarySectionHeading: View {
    let name: String
    let read: Int
    let total: Int
    let theme: ReaderTheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        layout {
            ThemedLibraryLabel(title: name, theme: theme, large: true)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            if !stacked { Spacer() }
            Text("\(read) of \(total) chapters")
                .font(.caption.monospacedDigit())
                .foregroundStyle(theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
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
    @Environment(\.isWideWindow) private var isWide
    @ScaledMetric(relativeTo: .caption) private var scaledNameSize: CGFloat = 14
    @ScaledMetric(relativeTo: .caption2) private var scaledCountSize: CGFloat = 11
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    static let nameInk = Color(hex: "3B2417")

    static func unreadColor(for color: Color) -> Color {
        color.mix(with: .white, by: 0.5)
    }

    private var fraction: CGFloat { CGFloat(min(read, book.chapterCount)) / CGFloat(max(1, book.chapterCount)) }
    private var nameFont: UIFont {
        let base = UIFont.systemFont(ofSize: isWide ? 19 : min(scaledNameSize, 18.2), weight: .semibold)
        return UIFont(descriptor: base.fontDescriptor.withDesign(.serif) ?? base.fontDescriptor,
                      size: base.pointSize)
    }

    private var height: CGFloat {
        let chapterHeight = isWide ? 180 + CGFloat(min(book.chapterCount, 50)) * 0.9 : 118 + CGFloat(min(book.chapterCount, 50)) * 0.9
        // Rotation does not change SwiftUI's layout bounds. Reserve the full name width
        // explicitly, with 54 points for the band, count and breathing room.
        let nameWidth = (book.name as NSString).size(withAttributes: [.font: nameFont]).width
        let minimumHeight = max(chapterHeight, ceil(nameWidth) + 54)
        // Beyond the chosen 1.3× type cap, give the spine more vertical room instead.
        return minimumHeight * max(1, scaledNameSize / 18.2)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Self.unreadColor(for: color))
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
                    .font(Font(nameFont))
                    .foregroundStyle(Self.nameInk)
                    .lineLimit(1)
                    .fixedSize()
                    .rotationEffect(.degrees(-90))
                    .frame(width: 32, height: height - 54)
                Spacer(minLength: 0)
                Text(read >= book.chapterCount ? "✓" : "\(book.chapterCount)")
                    .font(.system(size: isWide ? 13 : min(scaledCountSize, 14.3), weight: .bold).monospacedDigit())
                    .foregroundStyle(Color(hex: "3B2417").opacity(0.8))
                    .padding(.bottom, 8)
            }
        }
        .frame(width: isWide ? 60 : 48, height: height)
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

extension ReaderTheme {
    /// VoiceOver label for the Library's theme button.
    var themeButtonLabel: String { "Theme: \(title). Switch to \(next.title)" }
}

private struct LibraryHeaderIcon: View {
    let systemName: String
    let color: Color
    let theme: ReaderTheme

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(color)
            .frame(width: 44, height: 44)
            .background(theme.chip, in: Circle())
    }
}

/// The Library's stage and progress, folded beneath its volume shelf.
private struct LibrarySlimGrowthCard: View {
    let growth: LibraryGrowth
    let theme: ReaderTheme

    var body: some View {
        HStack(spacing: 12) {
            LibraryStageThumbnail(stage: growth.stage)
                .frame(width: 64, height: 64).scaleEffect(52 / 64)
                .frame(width: 52, height: 52).clipShape(Circle())
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text("\(growth.stage.name) · \(growth.volumes) volumes · \(growth.notes) notes")
                        .font(ReaderFonts.ui(14, weight: .black))
                        .lineLimit(1).minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Text("\(growth.volumes) of \(BibleCatalog.totalChapters.formatted())")
                        .font(ReaderFonts.ui(12, weight: .bold)).fixedSize()
                }
                ProgressView(value: growth.progressToNext).tint(Color(hex: "8FA866"))
                Text(growth.stage.next.map { "\($0.name) in \(growth.pointsToNext ?? 0) more" }
                     ?? "The grand central library: the heart of your island.")
                    .font(ReaderFonts.ui(12)).foregroundStyle(theme.secondary)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity).frame(height: 84)
        .foregroundStyle(theme.text)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 22))
        .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(theme.line, lineWidth: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the Library on your island")
    }
}

private struct LibraryGrowthRow: View {
    let growth: LibraryGrowth
    let theme: ReaderTheme

    var body: some View {
        HStack(spacing: 12) {
            LibraryStageThumbnail(stage: growth.stage)
                .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 5) {
                Text("\(growth.stage.name) · \(growth.volumes) \(growth.volumes == 1 ? "volume" : "volumes") · \(growth.notes) \(growth.notes == 1 ? "note" : "notes")")
                    .font(ReaderFonts.ui(15, weight: .black))
                    .foregroundStyle(theme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                if let next = growth.stage.next, let left = growth.pointsToNext {
                    ProgressView(value: growth.progressToNext)
                        .tint(Color(hex: "A9BE7E"))
                    Text("\(next.name) in \(left) more")
                        .font(.footnote)
                        .foregroundStyle(theme.secondary)
                } else {
                    Text("The grand central library: the heart of your island.")
                        .font(.footnote)
                        .foregroundStyle(theme.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
            // A fixed size, like the 44 pt pill and its text: the icon alone must not outgrow the pill.
            Image(systemName: "flame.fill").font(.system(size: 15)).foregroundStyle(Color(hex: "C9643F"))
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
    @Environment(\.windowSize) private var windowSize
    private var isWide: Bool { WindowLayout.isWide(width: windowSize.width) }
    private var isLandscape: Bool { isWide && WindowLayout.isLandscape(windowSize) }

    var body: some View {
        HStack(spacing: 0) {
            BookHeaderIllustration(bookID: suggestion.book.id, ground: Color(hex: "5A3524"))
                .frame(width: isLandscape ? 84 : isWide ? (windowSize.width - 80) * 0.4 : 140)
            if isLandscape {
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.kind == .continuing ? "CONTINUE READING" : "START HERE")
                        .font(ReaderFonts.ui(12, weight: .bold)).tracking(1.4)
                        .foregroundStyle(Color(hex: "F1DCC6"))
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(suggestion.book.name) \(suggestion.chapter)")
                            .font(ReaderFonts.ui(26, weight: .black)).lineLimit(1).minimumScaleFactor(0.75)
                        Text("\(suggestion.read)/\(suggestion.book.chapterCount)")
                            .font(ReaderFonts.ui(14)).foregroundStyle(Color(hex: "F1DCC6"))
                    }
                    ProgressView(value: Double(suggestion.read), total: Double(suggestion.book.chapterCount))
                        .tint(Color(hex: "F2AE4E"))
                }.padding(.horizontal, 18).padding(.vertical, 10)
            } else {
            VStack(alignment: .leading, spacing: 6) {
                Text(suggestion.kind == .continuing ? "CONTINUE READING" : "START HERE")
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
            .padding(isLandscape ? 12 : 16)
            }
        }
        .frame(maxWidth: .infinity, minHeight: isLandscape ? 84 : isWide ? 170 : 148, maxHeight: isLandscape ? 84 : isWide ? 170 : 148)
        .foregroundStyle(Color(hex: "FBEFE2"))
        .background(Color(hex: theme == .night ? "2E2118" : "5A3524"), in: RoundedRectangle(cornerRadius: 28))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .contentShape(RoundedRectangle(cornerRadius: 28))
        .accessibilityElement(children: .combine)
        .accessibilityHint(suggestion.kind == .continuing ? "Returns to the saved place" : "Starts reading Genesis")
    }
}
