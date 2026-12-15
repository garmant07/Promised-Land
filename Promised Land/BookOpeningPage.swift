import SwiftUI
import SwiftData

struct BookOpeningPage: View {
    let book: Book
    var onRead: ((ReaderRoute) -> Void)? = nil

    @ProgressQuery private var progress: GameProgress
    @Environment(\.bibleService) private var bible
    @Environment(\.dismiss) private var dismiss
    @Environment(\.windowSize) private var windowSize
    private var isWide: Bool { WindowLayout.isWide(width: windowSize.width) }
    private var isLandscape: Bool { isWide && WindowLayout.isLandscape(windowSize) }
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var translation = TranslationChoice()
    @Query(filter: #Predicate<ChapterRead> { $0.checked }) private var checkedReads: [ChapterRead]
    @State private var chapterSheet: ChapterRef?
    @State private var readerRoute: ReaderRoute?
    @State private var selectedRoute: ReaderRoute?
    @State private var quote: KeyVerseQuote?

    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }
    private var overview: BookOverview? { BookOverviewStore.overview(for: book.id) }
    private var readChapters: Set<Int> {
        Set(book.chapterNumbers.filter { progress.isRead(book.id, chapter: $0) })
    }
    private var chapterCounts: [Int: Int] {
        DailyReadRule.counted(checkedReads.filter { $0.bookID == book.id }).reduce(into: [:]) { $0[$1.chapterNumber, default: 0] += 1 }
    }
    private var showsField: Bool { SeedToHarvest.showsField(counts: Array(chapterCounts.values)) }
    private var continueChapter: Int {
        BookContinueRule.chapter(chapterCount: book.chapterCount, readChapters: readChapters)
    }
    private var page: Color {
        switch theme {
        case .cream: Color(hex: "5A3524")
        case .clay: Color(hex: "6E3F31")
        case .night: Color(hex: "2A1D15")
        }
    }
    private var card: Color {
        switch theme {
        case .cream: Color(hex: "43271A")
        case .clay: Color(hex: "5E3628")
        case .night: Color(hex: "3A2A1F")
        }
    }
    private var secondary: Color {
        Color(hex: theme == .night ? "D6C3AA" : "F1DCC6")
    }
    private var line: Color {
        switch theme {
        case .cream: Color(hex: "7A4F3B")
        case .clay: Color(hex: "A87563")
        case .night: Color(hex: "4A3628")
        }
    }
    private var showsFullOverview: Bool {
        guard let overview else { return false }
        #if DEBUG
        return true
        #else
        return overview.reviewed
        #endif
    }

    var body: some View {
        ZStack {
            page.ignoresSafeArea()
            if isLandscape {
                GeometryReader { geometry in
                    HStack(spacing: 0) {
                        BookHeaderIllustration(bookID: book.id, ground: page, fillsTallColumn: true)
                            .frame(width: geometry.size.width * 0.4, height: geometry.size.height)
                            .clipped()
                        ScrollView {
                            content.padding(.horizontal, 32).padding(.top, 76).padding(.bottom, 32)
                        }.scrollIndicators(.hidden)
                    }
                }
            } else {
            ScrollView {
                VStack(spacing: 0) {
                    BookHeaderIllustration(bookID: book.id, ground: page)
                        .frame(height: isWide ? 330 : 300)
                    content
                        .padding(.horizontal, isWide ? 40 : 20)
                        .padding(.bottom, isWide ? 32 : showsField ? 210 : 140)
                        .offset(y: -44)
                }
            }
            .scrollIndicators(.hidden)
            }
            controls
            if !isWide { pinnedButton }
        }
        .foregroundStyle(theme == .night ? Color(hex: "F1E3CC") : Color(hex: "FBEFE2"))
        .toolbar(.hidden, for: .navigationBar)
        .task(id: translation.current?.rawValue) { await loadKeyVerse() }
        .debugOpenTiming("Book")
        .sheet(item: $chapterSheet, onDismiss: {
            if let route = selectedRoute {
                selectedRoute = nil
                if let onRead { onRead(route) } else { readerRoute = route }
            }
        }) { ref in
            let counts = chapterCounts
            ReaderNavigatorSheet(book: book, chapter: ref.chapter,
                                 isRead: { counts[$0, default: 0] > 0 }, readCount: { counts[$0, default: 0] }) { route in
                selectedRoute = route
                chapterSheet = nil
            }
        }
        .navigationDestination(item: $readerRoute) { route in
            if let destination = BibleCatalog.book(id: route.reference.bookID) {
                ChapterReaderView(book: destination, chapter: route.reference.chapter, initialVerse: route.verse, initialNote: route.note).closeReadingButton()
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                Text(book.name)
                    .font(ReaderFonts.ui(52, weight: .black))
                    .minimumScaleFactor(0.72)
                    .lineLimit(1)
                if let overview, !overview.reviewed {
                    DraftBadge(item: overview)
                }
            }
            Text(showsField ? "\(readChapters.count) of \(book.chapterCount) read · \(chapterCounts.values.filter { $0 >= 2 }.count) chapters grown past once" : metaLine)
                .font(ReaderFonts.ui(15))
                .foregroundStyle(secondary)
                .padding(.top, 8)

            if showsField {
                BookFieldView(book: book, counts: chapterCounts, progress: progress, theme: theme, onRead: onRead).padding(.top, 18)
            } else if !readChapters.isEmpty {
                HStack(spacing: 12) {
                    ProgressView(value: Double(readChapters.count), total: Double(book.chapterCount))
                        .tint(Color(hex: "CFDCA4"))
                    Text("\(readChapters.count) of \(book.chapterCount) read")
                        .font(ReaderFonts.ui(14, weight: .black))
                        .foregroundStyle(secondary)
                }
                .padding(.top, 14)
            }

            if isWide {
                BookReadingActions(book: book, chapter: continueChapter, title: buttonTitle, theme: theme,
                                   showsField: showsField, onRead: onRead,
                                   chooseChapter: { chapterSheet = ChapterRef(bookID: book.id, chapter: continueChapter) })
                    .padding(.top, 22)
            }
            if showsFullOverview, let overview {
                Text(overview.about)
                    .font(ReaderFonts.ui(19))
                    .lineSpacing(7)
                    .padding(.top, 22)
                overviewCards(overview)
                parts(overview)
            }

            Text("Grows \(PlaceData.spec(for: book.id).name) on your island.")
                .font(ReaderFonts.ui(14, weight: .semibold))
                .foregroundStyle(Color(hex: "CFDCA4"))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 14)
                .overlay(alignment: .top) {
                    Rectangle().fill(line).frame(height: 1)
                }
                .padding(.top, 22)
        }
    }

    private var metaLine: String {
        let index = (BibleCatalog.books.firstIndex(of: book) ?? 0) + 1
        let section = overview?.section ?? BookSection.all.first(where: { $0.range.contains(index - 1) })?.name ?? ""
        let unit = book.id == "psalms" ? "psalms" : "chapters"
        return "Book \(index) of 66 · \(section) · \(book.chapterCount) \(unit)"
    }

    private func overviewCards(_ overview: BookOverview) -> some View {
        VStack(spacing: 12) {
            if isWide {
                HStack(alignment: .top, spacing: 12) {
                    OverviewCard(icon: "pencil", title: "WRITTEN BY", text: overview.writtenBy, card: card, secondary: secondary)
                    OverviewCard(icon: "envelope", title: "WRITTEN TO", text: overview.writtenTo, card: card, secondary: secondary)
                }
            } else {
            OverviewCard(icon: "pencil", title: "WRITTEN BY", text: overview.writtenBy, card: card, secondary: secondary)
            OverviewCard(icon: "envelope", title: "WRITTEN TO", text: overview.writtenTo, card: card, secondary: secondary)
            }
            OverviewCard(icon: "map", title: "COVERS", text: overview.covers, card: card, secondary: secondary)
            OverviewCard(icon: "eye", title: "LOOK FOR", text: overview.lookFor, card: card, secondary: secondary) {
                if let quote {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(quote.text)
                            .font(ReaderFonts.bible(17, choice: .serif))
                            .lineSpacing(7)
                        HStack {
                            Text(referenceLabel(overview))
                            Spacer()
                            if quote.translation == "ESV" {
                                Link("ESV", destination: URL(string: "https://www.esv.org")!)
                            } else { Text(quote.translation) }
                        }
                        .font(ReaderFonts.ui(13, weight: .black))
                    }
                    .foregroundStyle(Color(hex: "2B1A10"))
                    .padding(16)
                    .background(Color(hex: theme == .night ? "F1E3CC" : "FBEFE2"),
                                in: RoundedRectangle(cornerRadius: 18))
                } else {
                    ProgressView().tint(secondary).frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 22)
    }

    @ViewBuilder
    private func parts(_ overview: BookOverview) -> some View {
        let columns = overview.parts.count >= 5
            ? [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            : [GridItem(.flexible())]
        Text(partsLabel(overview))
            .font(ReaderFonts.ui(13, weight: .semibold))
            .tracking(1.4)
            .foregroundStyle(secondary)
            .padding(.top, 24)
        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(Array(overview.parts.enumerated()), id: \.offset) { _, part in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(part.title).font(ReaderFonts.ui(16, weight: .black))
                        Spacer(minLength: 6)
                        Text(part.chapters).font(ReaderFonts.ui(13, weight: .black)).foregroundStyle(secondary)
                    }
                    Text(part.detail).font(ReaderFonts.ui(14)).foregroundStyle(secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 86, alignment: .topLeading)
                .background(card, in: RoundedRectangle(cornerRadius: 18))
            }
        }
        .padding(.top, 10)
    }

    private var controls: some View {
        VStack {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(Color(hex: "FFF9EE").opacity(0.88), in: Circle())
                }
                .accessibilityLabel("Back to Library")
                Spacer()
                Button {} label: {
                    Image(systemName: "bookmark")
                        .font(.system(size: 17, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(Color(hex: "FFF9EE").opacity(0.88), in: Circle())
                }
                .accessibilityLabel("Save \(book.name)")
            }
            .foregroundStyle(Color(hex: "3B2417"))
            .padding(.horizontal, 20)
            .padding(.top, 4)
            Spacer()
        }
    }

    private var pinnedButton: some View {
        VStack {
            Spacer()
            LinearGradient(colors: [page.opacity(0), page], startPoint: .top, endPoint: .center)
                .frame(height: showsField ? 190 : 120)
                .overlay(alignment: .bottom) {
                    VStack(spacing: 10) {
                    BookChapterLink(reference: ChapterRef(bookID: book.id, chapter: continueChapter), onRead: onRead) {
                        HStack(spacing: 10) {
                            Text(buttonTitle).font(ReaderFonts.ui(17, weight: .black))
                            Image(systemName: "arrow.right").font(.system(size: 17, weight: .bold))
                        }
                        .foregroundStyle(Color(hex: theme == .night ? "2B1A10" : "3B2417"))
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(theme == .night ? Color(hex: "F1E3CC") : Color(hex: "FBEFE2"), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .hoverEffect(.highlight)
                    if showsField {
                        Button("Read a chapter again") { chapterSheet = ChapterRef(bookID: book.id, chapter: continueChapter) }
                            .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true))
                    }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var buttonTitle: String {
        let action = readChapters.isEmpty ? "Start reading" : "Continue"
        let unit = book.id == "psalms" ? "Psalm" : "Chapter"
        return "\(action) · \(unit) \(continueChapter)"
    }

    private func loadKeyVerse() async {
        guard let overview, let location = overview.verse.chapterAndVerse else { return }
        let reference = "\(book.name) \(location.chapter):\(location.verse)"
        if let saved = SavedVerseQuote.resolve(reference: reference, service: bible, translation: translation.current) {
            quote = KeyVerseQuote(text: saved.text, translation: saved.translation)
        } else { quote = nil }
    }

    private func referenceLabel(_ overview: BookOverview) -> String {
        "\(book.id == "psalms" ? "Psalm" : book.name) \(overview.verse.ref)"
    }

    private func partsLabel(_ overview: BookOverview) -> String {
        if book.id == "psalms" { return "FIVE BOOKS" }
        let words = [2: "TWO", 3: "THREE", 4: "FOUR", 5: "FIVE"]
        return "\(words[overview.parts.count] ?? String(overview.parts.count)) PARTS"
    }
}

private struct BookReadingActions: View {
    let book: Book
    let chapter: Int
    let title: String
    let theme: ReaderTheme
    let showsField: Bool
    let onRead: ((ReaderRoute) -> Void)?
    let chooseChapter: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            BookChapterLink(reference: ChapterRef(bookID: book.id, chapter: chapter), onRead: onRead) {
                HStack {
                    Text(title)
                    Image(systemName: "arrow.right")
                }
            }
            .buttonStyle(FinishActionStyle(theme: theme, onBrown: true))
            if showsField {
                Button("Read again", action: chooseChapter)
                    .buttonStyle(FinishActionStyle(theme: theme, outlined: true, onBrown: true))
            }
        }
    }
}

private struct KeyVerseQuote {
    let text: String
    let translation: String
}

private struct OverviewCard<Extra: View>: View {
    let icon: String
    let title: String
    let text: String
    let card: Color
    let secondary: Color
    @ViewBuilder let extra: () -> Extra

    init(icon: String, title: String, text: String, card: Color, secondary: Color,
         @ViewBuilder extra: @escaping () -> Extra = { EmptyView() }) {
        self.icon = icon
        self.title = title
        self.text = text
        self.card = card
        self.secondary = secondary
        self.extra = extra
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                Text(title)
                    .font(ReaderFonts.ui(13, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(secondary)
            }
            Text(text).font(ReaderFonts.ui(19, weight: .semibold)).lineSpacing(5)
            extra()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(card, in: RoundedRectangle(cornerRadius: 24))
    }
}

struct BookHeaderIllustration: View {
    let bookID: String
    let ground: Color
    var fillsTallColumn = false

    var body: some View {
        if let image = UIImage(named: "book_\(bookID)") {
            Image(uiImage: image).resizable().scaledToFill().clipped()
        } else if bookID != "genesis", let image = UIImage(named: "book_shared") {
            Image(uiImage: image).resizable().scaledToFill().clipped()
        } else {
            BookLandscapeArt(bookID: bookID, ground: ground, keepsTreeTogether: fillsTallColumn)
        }
    }
}

struct BookLandscapeArt: View {
    let bookID: String
    let ground: Color
    var keepsTreeTogether = false

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                Color(hex: "F3D9A8")
                Circle().fill(Color(hex: "F5CE86")).frame(width: 116, height: 116).position(x: size.width * 0.28, y: 72)
                Circle().fill(Color(hex: "F2AE4E")).frame(width: 72, height: 72).position(x: size.width * 0.28, y: 72)
                cloud.position(x: size.width * 0.74, y: 55)
                HillShape(depth: 0.36).fill(Color(hex: "C9C99A"))
                HillShape(depth: 0.56).fill(Color(hex: "9DB27A"))
                if bookID == "genesis" {
                    GenesisTrees(keepsTreeTogether: keepsTreeTogether)
                } else {
                    Path { path in
                        path.move(to: CGPoint(x: size.width * 0.43, y: size.height))
                        path.addCurve(to: CGPoint(x: size.width * 0.64, y: size.height * 0.56),
                                      control1: CGPoint(x: size.width * 0.48, y: size.height * 0.82),
                                      control2: CGPoint(x: size.width * 0.56, y: size.height * 0.62))
                        path.addLine(to: CGPoint(x: size.width * 0.67, y: size.height * 0.57))
                        path.addCurve(to: CGPoint(x: size.width * 0.58, y: size.height),
                                      control1: CGPoint(x: size.width * 0.62, y: size.height * 0.68),
                                      control2: CGPoint(x: size.width * 0.57, y: size.height * 0.84))
                        path.closeSubpath()
                    }
                    .fill(Color(hex: "E8D3A6"))
                }
                HillShape(depth: 0.78).fill(ground)
            }
            .clipped()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(bookID == "genesis"
            ? "Genesis illustration: fruit trees beside green hills and a river"
            : "Shared illustration: morning sun over quiet hills and a winding path")
    }

    private var cloud: some View {
        Capsule().fill(Color(hex: "FFF6E4")).frame(width: 82, height: 28)
            .overlay(alignment: .topLeading) {
                Circle().fill(Color(hex: "FFF6E4")).frame(width: 42, height: 42).offset(x: 17, y: -15)
            }
    }
}

private struct HillShape: Shape {
    let depth: CGFloat
    func path(in rect: CGRect) -> Path {
        Path { path in
            let y = rect.height * depth
            path.move(to: CGPoint(x: 0, y: y))
            path.addCurve(to: CGPoint(x: rect.maxX, y: y + 10),
                          control1: CGPoint(x: rect.width * 0.25, y: y - 45),
                          control2: CGPoint(x: rect.width * 0.70, y: y + 45))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: 0, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private struct GenesisTrees: View {
    var keepsTreeTogether = false

    var body: some View {
        GeometryReader { proxy in
            // The original short header keeps its exact positions. A tall book column uses
            // the trunk as a common anchor so foliage cannot drift away as height increases.
            let trunkY = proxy.size.height * 0.59
            ZStack {
                Rectangle().fill(Color(hex: "7A4E32")).frame(width: 11, height: 76)
                    .position(x: proxy.size.width * 0.20, y: trunkY)
                Circle().fill(Color(hex: "6E9450")).frame(width: 70, height: 70)
                    .position(x: proxy.size.width * 0.20, y: keepsTreeTogether ? trunkY - 48 : proxy.size.height * 0.43)
                Circle().fill(Color(hex: "6E9450")).frame(width: 54, height: 54)
                    .position(x: proxy.size.width * 0.26, y: keepsTreeTogether ? trunkY - 60 : proxy.size.height * 0.39)
                Path { path in
                    path.move(to: CGPoint(x: proxy.size.width * 0.62, y: proxy.size.height))
                    path.addCurve(to: CGPoint(x: proxy.size.width * 0.66, y: proxy.size.height * 0.53),
                                  control1: CGPoint(x: proxy.size.width * 0.64, y: proxy.size.height * 0.78),
                                  control2: CGPoint(x: proxy.size.width * 0.60, y: proxy.size.height * 0.63))
                    path.addLine(to: CGPoint(x: proxy.size.width * 0.70, y: proxy.size.height * 0.52))
                    path.addCurve(to: CGPoint(x: proxy.size.width * 0.68, y: proxy.size.height),
                                  control1: CGPoint(x: proxy.size.width * 0.66, y: proxy.size.height * 0.66),
                                  control2: CGPoint(x: proxy.size.width * 0.72, y: proxy.size.height * 0.78))
                    path.closeSubpath()
                }
                .fill(Color(hex: "7EC6D1"))
            }
        }
    }
}

#Preview("Book opening") {
    NavigationStack {
        BookOpeningPage(book: BibleCatalog.books[0])
    }
    .modelContainer(PreviewData.container)
}
