import SwiftUI
import SwiftData
import UIKit

struct ReaderLoadingView: View {
    let title: String
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }
    var body: some View {
        VStack(spacing: 24) {
            ProgressView().controlSize(.large).tint(theme.accent)
            Text(title).font(ReaderFonts.ui(20, weight: .semibold))
            Text("The page is getting ready.").font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(theme.text)
        .background(theme.page.ignoresSafeArea())
    }
}

@MainActor
final class ReaderEndTracker {
    private(set) var fired = false
    func lastBlockBecameVisible(_ action: () -> Void) {
        guard !fired else { return }
        fired = true
        action()
    }
}

struct ReaderScrollLayout {
    static let topInset: CGFloat = 64
    static let bottomInset: CGFloat = 82

    static func contentInsets(controlsVisible: Bool) -> EdgeInsets {
        EdgeInsets(top: topInset, leading: 0, bottom: bottomInset, trailing: 0)
    }
}

private struct ReaderScrollSample: Equatable {
    let offsetBucket: Int
}

@MainActor
private final class ReaderScrollTracker {
    var previousOffsetBucket = 0
    var directionalTravel: CGFloat = 0
    var lastControlToggle = Date.distantPast
}

struct ReaderVerseCounter {
    static func verse(visibleRows: [Int], rows: [PassageRow], lastVerse: Int, endAreaVisible: Bool) -> Int {
        guard !endAreaVisible else { return lastVerse }
        let visibleVerses = visibleRows.sorted().flatMap { index in
            rows.indices.contains(index) ? rows[index].block.runs.compactMap(\.verse) : []
        }
        guard !visibleVerses.isEmpty else { return 1 }
        return visibleVerses[min(visibleVerses.count - 1, visibleVerses.count / 3)]
    }
}

extension EnvironmentValues {
    /// Where the reader's back button goes when it isn't simply "pop": set when the reader was
    /// opened straight from the island, so back returns there in one tap.
    @Entry var readerExit: CloseReadingAction? = nil
}

struct ContinuousReaderView<Footer: View>: View {
    let book: Book
    let text: ChapterText
    let session: ReadingSession
    let isRead: (Int) -> Bool
    var readCount: (Int) -> Int = { _ in 0 }
    @Binding var isCovered: Bool
    let isOfflineFallback: Bool
    let retry: () -> Void
    let stayOnFallback: () -> Void
    let navigate: (ReaderRoute) -> Void
    let initialVerse: Int?
    var reviewJump: ReaderVerseJump? = nil
    let onDeepDive: (Verse) -> Void
    let onReachedEnd: () -> Void
    @ViewBuilder let footer: () -> Footer

    @Environment(\.dismiss) private var dismiss
    @Environment(\.readerExit) private var readerExit
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    @AppStorage(ReaderSettings.size) private var textSize = 19.0
    @AppStorage(ReaderSettings.font) private var fontRaw = ReaderFontChoice.serif.rawValue
    @AppStorage(ReaderSettings.layout) private var layoutRaw = ReaderTextLayout.paragraphs.rawValue
    @AppStorage(ReaderSettings.verseNumbers) private var showVerseNumbers = true
    @AppStorage(ReaderSettings.headings) private var showHeadings = true
    @AppStorage(ReaderSettings.italics) private var showItalics = true
    @State private var controlsVisible = true
    @State private var scrollTracker = ReaderScrollTracker()
    @State private var visibleVerse = 1
    @State private var scrollPhase = ScrollPhase.idle
    @State private var endAreaVisible = false
    @State private var showsQuick = false
    @State private var showsMore = false
    @State private var showsChapters = false
    @State private var endTracker = ReaderEndTracker()
    @State private var highlightedVerse: Int?
    @State private var jumping = false
    @State private var welcomeVerse: Int?

    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }
    private var fontChoice: ReaderFontChoice { ReaderFontChoice(rawValue: fontRaw) ?? .serif }
    private var textLayout: ReaderTextLayout { ReaderTextLayout(rawValue: layoutRaw) ?? .paragraphs }
    private var chapterName: String { book.id == "psalms" ? "Psalm \(text.chapter)" : "\(book.name) \(text.chapter)" }
    private var title: String { book.id == "psalms" ? "Psalm \(text.chapter)" : "Chapter \(text.chapter)" }

    var body: some View {
        let blocks = PassageLayout.blocks(for: text, layout: textLayout, showHeadings: showHeadings)
        let rows = PassageLayout.rows(for: blocks)
        let dropCapIndex = PassageLayout.dropCapIndex(in: blocks)
        let style = PassageStyle(theme: theme, size: textSize, fontChoice: fontChoice,
                                 showNumbers: showVerseNumbers, showItalics: showItalics,
                                 welcomeHighlight: welcomeVerse)
        ZStack {
            theme.page.ignoresSafeArea()
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if isOfflineFallback { offlineBanner }
                        readerHeading.id("reader-top")
                        ForEach(rows) { row in
                            PassageBlockView(block: row.block, style: style, dropCap: row.id == dropCapIndex,
                                             highlightedVerse: highlightedVerse)
                                .equatable()
                                .padding(.top, PassageLayout.topPadding(blocks, index: row.id))
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    guard let number = row.block.firstVerse,
                                          let verse = text.verses.first(where: { $0.number == number }) else { return }
                                    onDeepDive(verse)
                                }
                                .onScrollVisibilityChange(threshold: 0.1) { isVisible in
                                    if isVisible && row.id == rows.count - 1 {
                                        endTracker.lastBlockBecameVisible(onReachedEnd)
                                    }
                                }
                                .id(row.id)
                        }
                        footer()
                            .padding(.top, 24)
                            .onScrollVisibilityChange(threshold: 0.01) { isVisible in
                                setEndAreaVisible(isVisible, rows: rows)
                            }
                    }
                    .scrollTargetLayout()
                    .padding(.horizontal, 28)
                    .padding(.top, 20)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .safeAreaPadding(ReaderScrollLayout.contentInsets(controlsVisible: controlsVisible))
                .onScrollGeometryChange(for: ReaderScrollSample.self) { geometry in
                    ReaderScrollSample(offsetBucket: Int((geometry.contentOffset.y + geometry.contentInsets.top) / 2))
                } action: { _, sample in
                    updateControls(for: sample)
                }
                .onScrollPhaseChange { _, newPhase, context in
                    scrollPhase = newPhase
                    if newPhase == .interacting {
                        dismissWelcome()
                        scrollTracker.previousOffsetBucket = Int((context.geometry.contentOffset.y + context.geometry.contentInsets.top) / 2)
                        scrollTracker.directionalTravel = 0
                    }
                }
                .onScrollTargetVisibilityChange(idType: Int.self, threshold: 0.01) { visibleRows in
                    updateVisibleVerse(visibleRows: visibleRows, rows: rows)
                }
                .simultaneousGesture(TapGesture().onEnded { setControlsVisible(true, respectingInterval: false) })
                .onAppear {
                    if let request = reviewJump {
                        if let verse = request.verse { jump(to: verse, in: blocks, proxy: proxy) }
                        else { proxy.scrollTo("reader-top", anchor: .top) }
                    } else {
                        open(in: blocks, proxy: proxy)
                    }
                }
                .onChange(of: reviewJump) { _, request in
                    if let request {
                        if let verse = request.verse { jump(to: verse, in: blocks, proxy: proxy) }
                        else {
                            highlightedVerse = nil
                            proxy.scrollTo("reader-top", anchor: .top)
                        }
                    }
                }
                .overlay(alignment: .top) {
                    if let welcomeVerse {
                        WelcomeBackPill(verse: welcomeVerse, theme: theme) {
                            dismissWelcome()
                            jumping = true
                            proxy.scrollTo("reader-top", anchor: .top)
                            Task {
                                try? await Task.sleep(for: .milliseconds(300))
                                jumping = false
                            }
                        }
                        .padding(.top, 64)
                        .transition(.opacity)
                    }
                }
            }
            StatusBarFade(color: theme.page, extra: controlsVisible ? 52 : 0)
            if controlsVisible { controls.transition(.opacity) }
        }
        .foregroundStyle(theme.text)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showsChapters) {
            ReaderNavigatorSheet(book: book, chapter: text.chapter, isRead: isRead, readCount: readCount) { route in
                showsChapters = false
                navigate(route)
            }
        }
        .sheet(isPresented: $showsMore) { ReaderFormattingView() }
        .onChange(of: showsQuick, initial: true) { _, _ in updateCovered() }
        .onChange(of: showsMore, initial: true) { _, _ in updateCovered() }
        .onChange(of: showsChapters, initial: true) { _, _ in updateCovered() }
        .onDisappear { isCovered = false }
    }

    private func open(in blocks: [PassageBlock], proxy: ScrollViewProxy) {
        if initialVerse != nil {
            jump(to: initialVerse, in: blocks, proxy: proxy)
            return
        }
        let saved = ReaderResumeStore.verse(bookID: book.id, chapter: text.chapter)
        guard let verse = ReaderResumeRule.welcomeVerse(
            savedVerse: saved,
            lastVerse: text.verses.last?.number ?? text.verses.count,
            openedAtVerse: initialVerse
        ) else { return }
        welcomeVerse = verse
        jump(to: verse, in: blocks, proxy: proxy, clearsHighlight: false)
        Task {
            try? await Task.sleep(for: .seconds(4))
            dismissWelcome()
        }
    }

    /// Opened at a verse ("jn 3:16"): bring its paragraph to the top (so a verse late in a long
    /// paragraph is still on screen), keep the controls showing, and highlight the verse briefly.
    private func jump(to verse: Int?, in blocks: [PassageBlock], proxy: ScrollViewProxy,
                      clearsHighlight: Bool = true) {
        guard let verse, let index = PassageLayout.blockIndex(containing: verse, in: blocks) else { return }
        highlightedVerse = verse
        jumping = true
        Task {
            defer { jumping = false }
            try? await Task.sleep(for: .milliseconds(120))
            // Rows are identified by their offset in the ForEach; the lazy stack can only reach
            // rows it hasn't drawn yet by that identity.
            let id = index
            let anchor = UnitPoint.top
            proxy.scrollTo(id, anchor: anchor)
            // The lazy stack only estimates rows it hasn't drawn; once they are laid out, settle again.
            try? await Task.sleep(for: .milliseconds(250))
            proxy.scrollTo(ReaderVerseAnchorID(verse: verse), anchor: .top)
            try? await Task.sleep(for: .milliseconds(80))
            visibleVerse = blocks[index].firstVerse ?? verse
            try? await Task.sleep(for: .milliseconds(300))
            jumping = false
            if clearsHighlight {
                try? await Task.sleep(for: .seconds(3))
                withAnimation(.easeOut(duration: 0.8)) { highlightedVerse = nil }
            }
        }
    }

    private func dismissWelcome() {
        guard welcomeVerse != nil else { return }
        withAnimation(.easeOut(duration: 0.35)) {
            welcomeVerse = nil
            highlightedVerse = nil
        }
    }

    private func updateCovered() { isCovered = showsQuick || showsMore || showsChapters }

    /// Focus mode waits for a deliberate change of direction. Rubber-band movement at either
    /// edge is ignored, so a bounce never flashes the controls.
    private func updateControls(for sample: ReaderScrollSample) {
        let delta = CGFloat(sample.offsetBucket - scrollTracker.previousOffsetBucket) * 2
        scrollTracker.previousOffsetBucket = sample.offsetBucket
        guard scrollPhase == .interacting, !showsQuick, !jumping, !endAreaVisible else {
            scrollTracker.directionalTravel = 0
            return
        }
        guard delta != 0 else { return }
        if scrollTracker.directionalTravel == 0 || scrollTracker.directionalTravel.sign == delta.sign {
            scrollTracker.directionalTravel += delta
        } else {
            scrollTracker.directionalTravel = delta
        }
        if controlsVisible, scrollTracker.directionalTravel > 20 {
            scrollTracker.directionalTravel = 0
            setControlsVisible(false, respectingInterval: true)
        } else if !controlsVisible, scrollTracker.directionalTravel < -11 {
            scrollTracker.directionalTravel = 0
            setControlsVisible(true, respectingInterval: true)
        }
    }

    private func setControlsVisible(_ visible: Bool, respectingInterval: Bool = true) {
        guard visible != controlsVisible else { return }
        let now = Date()
        guard !respectingInterval || now.timeIntervalSince(scrollTracker.lastControlToggle) >= 0.3 else { return }
        scrollTracker.lastControlToggle = now
        withAnimation(reduceMotion ? .linear(duration: 0.15) : .easeOut(duration: 0.22)) {
            controlsVisible = visible
        }
    }

    private func setEndAreaVisible(_ isVisible: Bool, rows: [PassageRow]) {
        guard isVisible != endAreaVisible else { return }
        endAreaVisible = isVisible
        if isVisible {
            scrollTracker.directionalTravel = 0
            visibleVerse = text.verses.last?.number ?? text.verses.count
            setControlsVisible(true, respectingInterval: false)
        }
    }

    private func updateVisibleVerse(visibleRows: [Int], rows: [PassageRow]) {
        let next = ReaderVerseCounter.verse(
            visibleRows: visibleRows,
            rows: rows,
            lastVerse: text.verses.last?.number ?? text.verses.count,
            endAreaVisible: endAreaVisible
        )
        guard next != visibleVerse else { return }
        visibleVerse = next
        if next > 1 && !jumping {
            ReaderResumeStore.save(verse: next, bookID: book.id, chapter: text.chapter)
        }
    }

    private func goBack() {
        if let readerExit { readerExit() } else { dismiss() }
    }

    private var readerHeading: some View {
        VStack(spacing: 14) {
            TranslationMenu(readerTheme: theme)
            if readCount(text.chapter) > 0 { RereadReaderNote(count: readCount(text.chapter), theme: theme) }
            Text(title).font(ReaderFonts.ui(42, weight: .black)).frame(maxWidth: .infinity)
            if readCount(text.chapter) > 0 {
                Text("**Fresh eyes.** Look for one thing you missed last time.")
                    .font(ReaderFonts.ui(16)).foregroundStyle(Color(hex: theme.freshInkHex))
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(hex: theme.freshFillHex), in: RoundedRectangle(cornerRadius: 20))
            }
            if let title = text.title, !title.isEmpty {
                Text(title).font(ReaderFonts.bible(textSize - 2, choice: fontChoice, italic: true)).foregroundStyle(theme.secondary).multilineTextAlignment(.center)
            }
        }
        .padding(.bottom, 20)
    }

    private var offlineBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("You're offline", systemImage: "wifi.slash").font(ReaderFonts.ui(18, weight: .black)).foregroundStyle(theme.accent)
            Text("The selected translation needs the internet, so this is the built-in ASV. Your reading still counts.").font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
            HStack {
                Button("Try again", action: retry).buttonStyle(ReaderPillButtonStyle(theme: theme, filled: true))
                Button("Stay on ASV", action: stayOnFallback).buttonStyle(ReaderPillButtonStyle(theme: theme, filled: false))
            }
        }
        .padding(18).background(theme.card, in: RoundedRectangle(cornerRadius: 22)).padding(.bottom, 8)
    }

    private var controls: some View {
        ZStack(alignment: .topTrailing) {
            if showsQuick {
                // Tapping anywhere outside the panel closes it.
                Color.clear.contentShape(Rectangle()).ignoresSafeArea()
                    .onTapGesture { withAnimation(.easeOut(duration: 0.18)) { showsQuick = false } }
            }
            VStack(spacing: 0) {
                HStack {
                    Button(action: goBack) {
                        Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold))
                            .frame(width: 44, height: 44).background(theme.chip, in: Circle())
                    }
                    .accessibilityLabel("Back")
                    Spacer()
                    Button { showsQuick = false; showsChapters = true } label: {
                        HStack(spacing: 8) {
                            Text(chapterName).font(ReaderFonts.ui(16, weight: .semibold))
                            Image(systemName: "chevron.down").font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(theme.onText).frame(width: 30, height: 30).background(theme.text, in: Circle())
                        }
                        .padding(.leading, 18).padding(.trailing, 7).frame(height: 44).background(theme.chip, in: Capsule())
                    }
                    .accessibilityLabel("\(chapterName). Switch chapter")
                    Spacer()
                    Button { withAnimation(.easeOut(duration: 0.18)) { showsQuick.toggle() } } label: {
                        Text("Aa").font(ReaderFonts.ui(16, weight: .black))
                            .frame(width: 44, height: 44)
                            .background(showsQuick ? theme.card : theme.chip, in: Circle())
                            .overlay { if showsQuick { Circle().stroke(theme.text, lineWidth: 2) } }
                    }
                    .accessibilityLabel(showsQuick ? "Close text and colours" : "Text and colours")
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16).padding(.top, 4)
                if showsQuick {
                    ReaderQuickPanel(themeRaw: $themeRaw, textSize: $textSize, fontRaw: $fontRaw) {
                        showsQuick = false
                        showsMore = true
                    }
                    .padding(.top, 12).padding(.trailing, 12)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topTrailing)))
                }
                Spacer()
                ReaderProgressPill(theme: theme, verse: visibleVerse, total: text.verses.count,
                                   readCount: readCount(text.chapter), wordsLeft: text.verses.filter { $0.number >= visibleVerse }.reduce(0) { $0 + ReadingGate.words([$1]) })
                    .padding(.horizontal, 16).padding(.bottom, 8)
            }
        }
        .foregroundStyle(theme.text)
        .transition(.opacity)
    }
}

/// A short page-colour band behind the status bar so text never runs under the clock; while the
/// top controls show it also sits behind them (`extra`).
private struct StatusBarFade: View {
    let color: Color
    var extra: CGFloat = 0
    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                color.frame(height: proxy.safeAreaInsets.top + extra)
                LinearGradient(colors: [color, color.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 18)
                Spacer(minLength: 0)
            }
            .ignoresSafeArea(edges: .top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct WelcomeBackPill: View {
    let verse: Int
    let theme: ReaderTheme
    let fromStart: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("Welcome back · verse \(verse)")
                .font(ReaderFonts.ui(14, weight: .semibold))
            Button("From the start", action: fromStart)
                .font(ReaderFonts.ui(13, weight: .semibold))
                .padding(.horizontal, 12)
                .frame(height: 34)
                .background(theme == .cream ? Color(hex: "5A3E2E") : Color(hex: "4A3628"), in: Capsule())
                .foregroundStyle(Color(hex: theme == .night ? "F1E3CC" : "FBEFE2"))
        }
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .frame(height: 44)
        .foregroundStyle(Color(hex: theme == .cream ? "F7EEDD" : "2B1A10"))
        .background(theme == .cream ? Color(hex: "3B2417") : Color(hex: theme == .clay ? "FBEFE2" : "F1E3CC"), in: Capsule())
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Passage layout

/// Which blocks to show, how far apart, and where the drop capital goes.
enum PassageLayout {
    static let proseKinds: Set<String> = ["p", "m", "pi", "nb", "verse"]
    static let poetryKinds: Set<String> = ["q1", "q2", "q3"]

    static func blocks(for text: ChapterText, layout: ReaderTextLayout, showHeadings: Bool) -> [PassageBlock] {
        guard layout == .paragraphs, let source = text.layout else {
            // Verse by verse (and API chapters without structure): one block per verse.
            return text.verses.map { PassageBlock(kind: "verse", runs: [PassageRun(verse: $0.number, text: nil, italic: nil, wordsOfJesus: nil),
                                                                        PassageRun(verse: nil, text: $0.text, italic: nil, wordsOfJesus: nil)]) }
        }
        return source.filter { showHeadings || $0.kind != "s" }
    }

    static func rows(for blocks: [PassageBlock]) -> [PassageRow] {
        blocks.enumerated().map { PassageRow(id: $0.offset, block: $0.element) }
    }

    /// The first block of running text, only when it starts the chapter (verse 1).
    static func dropCapIndex(in blocks: [PassageBlock]) -> Int? {
        guard let index = blocks.firstIndex(where: { proseKinds.contains($0.kind) || poetryKinds.contains($0.kind) }),
              proseKinds.contains(blocks[index].kind), blocks[index].firstVerse == 1 else { return nil }
        return index
    }

    static func topPadding(_ blocks: [PassageBlock], index: Int) -> CGFloat {
        guard index > 0 else { return 0 }
        let block = blocks[index], previous = blocks[index - 1]
        if block.kind == "b" { return 0 }
        if previous.kind == "b" { return 0 }
        if poetryKinds.contains(block.kind) {
            // Poetry lines sit close; a new verse gets a small gap (FmtPsalm), stanzas come from `b`.
            guard poetryKinds.contains(previous.kind) else { return 14 }
            return block.firstVerse != nil ? 10 : 0
        }
        if block.kind == "verse" { return 10 }
        return 14
    }


    static func blockIndex(containing verse: Int, in blocks: [PassageBlock]) -> Int? {
        // Blocks are in verse order: the last block that starts at or before the verse holds it.
        blocks.lastIndex { ($0.firstVerse ?? .max) <= verse }
    }
}

struct PassageRow: Identifiable, Equatable {
    let id: Int
    let block: PassageBlock
}

extension PassageBlock {
    var firstVerse: Int? { runs.lazy.compactMap(\.verse).first }
}

struct PassageStyle: Equatable {
    let theme: ReaderTheme
    let size: Double
    let fontChoice: ReaderFontChoice
    let showNumbers: Bool
    let showItalics: Bool
    var welcomeHighlight: Int? = nil

    var bodyFont: UIFont { ReaderFonts.bibleUIFont(size, choice: fontChoice) }
    /// Line height is 1.7 × the font size, baseline to baseline. Literata's own line height is
    /// already tall, so only the difference is added.
    var lineSpacing: CGFloat { max(0, size * 1.7 - bodyFont.lineHeight) }
    var numberSize: CGFloat { max(10, size * 0.58) }
    var numberRaise: CGFloat { size * 0.32 }
    var highlight: Color { welcomeHighlight == nil ? theme.accent.opacity(0.28) : Color(hex: "F7D96B") }
    var highlightInk: Color? { welcomeHighlight == nil ? nil : Color(hex: "2B1A10") }
}

/// One piece of a passage: running text or a verse number, in the order it is shown.
struct PassagePiece: Equatable {
    enum Kind: Equatable { case text(italic: Bool), number, space }
    var kind: Kind
    var string: String
    var verse: Int?

    /// Joins runs with single spaces: a space before each verse number, none after it, and none
    /// before punctuation. `hiding` drops one verse number (the drop capital's).
    static func pieces(for runs: [PassageRun], showNumbers: Bool, showItalics: Bool, hiding hiddenVerse: Int? = nil) -> [PassagePiece] {
        var pieces: [PassagePiece] = []
        var verse: Int?
        var afterNumber = false
        for run in runs {
            if let number = run.verse {
                verse = number
                guard showNumbers, number != hiddenVerse else { continue }
                if let last = pieces.last, !last.string.hasSuffix(" ") {
                    pieces.append(PassagePiece(kind: .space, string: " ", verse: nil))
                }
                pieces.append(PassagePiece(kind: .number, string: "\(number)", verse: number))
                afterNumber = true
                continue
            }
            guard let raw = run.displayedText else { continue }
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
            guard !value.isEmpty else { continue }
            let needsSpace = !pieces.isEmpty && !afterNumber && !(pieces.last?.string.hasSuffix(" ") ?? true)
                && !(value.first.map { ",.;:!?)]’”'".contains($0) } ?? false)
                && !(pieces.last?.string.last.map { "([‘“".contains($0) } ?? false)
            let italic = showItalics && run.italic != nil
            pieces.append(PassagePiece(kind: .text(italic: italic), string: (needsSpace ? " " : "") + value, verse: verse))
            afterNumber = false
        }
        return pieces
    }

    /// Removes the first letter (with any opening quote) for the drop capital.
    static func removingDropLetter(from pieces: [PassagePiece]) -> (letter: String, rest: [PassagePiece])? {
        guard let index = pieces.firstIndex(where: { if case .text = $0.kind { true } else { false } }) else { return nil }
        let string = pieces[index].string
        guard let letterIndex = string.firstIndex(where: \.isLetter) else { return nil }
        let end = string.index(after: letterIndex)
        var rest = pieces
        rest[index].string = String(string[end...])
        // Nothing before the first text piece but numbers: drop leading spaces.
        rest.removeFirst(index)
        return (String(string[..<end]).trimmingCharacters(in: .whitespaces), rest)
    }
}

private struct PassageBlockView: View, Equatable {
    let block: PassageBlock
    let style: PassageStyle
    let dropCap: Bool
    let highlightedVerse: Int?

    private var theme: ReaderTheme { style.theme }
    private var size: Double { style.size }

    var body: some View {
        Group {
            switch block.kind {
            case "b": Color.clear.frame(height: 16)
            case "qs":
                Text(joinedText).font(ReaderFonts.bible(size - 2, choice: style.fontChoice, italic: true))
                    .foregroundStyle(theme.secondary).frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 2)
            case "qc": acrosticHeading
            case "ms":
                HStack(spacing: 12) { line; Text(joinedText).font(ReaderFonts.bible(size - 4, choice: style.fontChoice)).tracking(3).fixedSize(); line }
                    .foregroundStyle(theme.secondary).padding(.vertical, 10)
            case "s":
                Text(joinedText).font(ReaderFonts.ui(size - 1, weight: .semibold)).foregroundStyle(theme.secondary).padding(.top, 8)
            case "colophon":
                Text(joinedText).font(ReaderFonts.bible(size - 3, choice: style.fontChoice, italic: true)).foregroundStyle(theme.faded)
                    .frame(maxWidth: .infinity, alignment: .center).padding(.top, 14)
            case "q1", "q2", "q3", "verse": gutterLine
            default: prose
            }
        }
        .overlay(alignment: .topLeading) {
            if let verse = highlightedVerse, block.runs.contains(where: { $0.verse == verse }) {
                ReaderVerseAnchor(block: block, style: style, dropCap: dropCap, verse: verse)
            }
        }
    }

    @ViewBuilder private var prose: some View {
        let pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers, showItalics: style.showItalics,
                                         hiding: dropCap ? block.firstVerse : nil)
        if dropCap, let drop = PassagePiece.removingDropLetter(from: pieces) {
            DropCapitalParagraph(letter: drop.letter, pieces: drop.rest, style: style, highlightedVerse: highlightedVerse)
                .accessibilityElement()
                .accessibilityLabel(drop.letter + drop.rest.map(\.string).joined())
        } else {
            PassageText.text(pieces, style: style, highlightedVerse: highlightedVerse)
                .lineSpacing(style.lineSpacing).fixedSize(horizontal: false, vertical: true)
                .padding(.leading, block.kind == "pi" ? 16 : 0)
        }
    }

    /// Poetry lines and verse-by-verse: the verse number sits in a narrow column at the left.
    private var gutterLine: some View {
        let verse = block.firstVerse
        let pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers, showItalics: style.showItalics, hiding: verse)
        // TextKit views have no SwiftUI baseline, so the number is placed from the font metrics:
        // its baseline a little above the line's first baseline.
        let numberFont = ReaderFonts.uiUIFont(style.numberSize, weight: .black)
        let numberTop = style.bodyFont.ascender - numberFont.ascender - style.numberRaise * 0.5
        return HStack(alignment: .top, spacing: 0) {
            if style.showNumbers {
                Text(verse.map(String.init) ?? " ")
                    .font(ReaderFonts.ui(style.numberSize, weight: .black)).foregroundStyle(theme.accent)
                    .padding(.top, max(0, numberTop))
                    .frame(width: 26, alignment: .leading)
                    .accessibilityHidden(verse == nil)
            }
            // Wrapped parts of a poetry line hang further in, so they don't read as new lines.
            HangingLine(pieces: pieces, style: style, highlightedVerse: highlightedVerse, verse: verse,
                        hangingIndent: block.kind == "verse" ? 0 : 22)
                .accessibilityElement()
                .accessibilityLabel(pieces.map(\.string).joined())
                .padding(.leading, indent)
        }
    }

    private var indent: CGFloat {
        switch block.kind {
        case "q2": 22
        case "q3": 44
        case "q1": block.firstVerse == nil ? 22 : 0
        default: 0
        }
    }

    private var line: some View { Rectangle().fill(theme.secondary.opacity(0.45)).frame(height: 1) }
    private var acrosticHeading: some View {
        let parts = joinedText.split(separator: " ", maxSplits: 1).map(String.init)
        return HStack(spacing: 10) {
            if let first = parts.first { Text(first).font(ReaderFonts.bible(size, choice: style.fontChoice)).foregroundStyle(theme.accent) }
            if parts.count > 1 { Text(parts[1]).tracking(2) }
        }
        .font(ReaderFonts.bible(size - 5, choice: style.fontChoice))
        .environment(\.layoutDirection, .leftToRight)
        .foregroundStyle(theme.secondary).frame(maxWidth: .infinity, alignment: .center).padding(.top, 22).padding(.bottom, 6)
    }
    private var joinedText: String { block.runs.compactMap(\.displayedText).joined(separator: " ") }
}

/// Builds the styled string for a passage, for SwiftUI `Text` and for TextKit (the drop capital paragraph).
enum PassageText {
    static func text(_ pieces: [PassagePiece], style: PassageStyle, highlightedVerse: Int?, verseForAll: Int? = nil) -> Text {
        var result = AttributedString()
        for piece in pieces {
            var part = AttributedString(piece.string)
            switch piece.kind {
            case .number:
                part.font = ReaderFonts.ui(style.numberSize, weight: .black)
                part.foregroundColor = style.theme.accent
                part.baselineOffset = style.numberRaise
            case .text(let italic):
                part.font = ReaderFonts.bible(style.size, choice: style.fontChoice, italic: italic)
                part.foregroundColor = style.theme.text
            case .space:
                part.font = ReaderFonts.bible(style.size, choice: style.fontChoice)
            }
            if let highlightedVerse, (piece.verse ?? verseForAll) == highlightedVerse, piece.kind != .space {
                part.backgroundColor = style.highlight
                if let ink = style.highlightInk { part.foregroundColor = ink }
            }
            result.append(part)
        }
        return Text(result)
    }

    static func attributed(_ pieces: [PassagePiece], style: PassageStyle, highlightedVerse: Int?,
                           verseForAll: Int? = nil, hangingIndent: CGFloat = 0) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = style.lineSpacing
        paragraph.headIndent = hangingIndent
        let result = NSMutableAttributedString()
        for piece in pieces {
            var attributes: [NSAttributedString.Key: Any] = [.paragraphStyle: paragraph]
            switch piece.kind {
            case .number:
                attributes[.font] = ReaderFonts.uiUIFont(style.numberSize, weight: .black)
                attributes[.foregroundColor] = UIColor(style.theme.accent)
                attributes[.baselineOffset] = style.numberRaise
            case .text(let italic):
                attributes[.font] = ReaderFonts.bibleUIFont(style.size, choice: style.fontChoice, italic: italic)
                attributes[.foregroundColor] = UIColor(style.theme.text)
            case .space:
                attributes[.font] = style.bodyFont
            }
            if let highlightedVerse, (piece.verse ?? verseForAll) == highlightedVerse, piece.kind != .space {
                attributes[.backgroundColor] = UIColor(style.highlight)
                if let ink = style.highlightInk { attributes[.foregroundColor] = UIColor(ink) }
            }
            result.append(NSAttributedString(string: piece.string, attributes: attributes))
        }
        return result
    }
}

/// The chapter's first paragraph: a large accent letter at the top left. Only the lines beside it
/// wrap around it (a TextKit exclusion path); the rest of the paragraph uses the full width. The
/// letter's baseline sits on the second line's baseline.
private struct DropCapitalParagraph: UIViewRepresentable {
    let letter: String
    let pieces: [PassagePiece]
    let style: PassageStyle
    let highlightedVerse: Int?

    func makeUIView(context: Context) -> DropCapTextView { DropCapTextView() }

    func updateUIView(_ view: DropCapTextView, context: Context) {
        view.configure(letter: letter, text: PassageText.attributed(pieces, style: style, highlightedVerse: highlightedVerse),
                       letterColor: UIColor(style.theme.dropCap), bodyFont: style.bodyFont)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: DropCapTextView, context: Context) -> CGSize? {
        let width = proposal.width ?? 340
        return CGSize(width: width, height: uiView.height(forWidth: width))
    }
}

/// A poetry line (or a verse, verse by verse) laid out by TextKit, so wrapped parts can hang.
private struct HangingLine: UIViewRepresentable {
    let pieces: [PassagePiece]
    let style: PassageStyle
    let highlightedVerse: Int?
    let verse: Int?
    let hangingIndent: CGFloat

    func makeUIView(context: Context) -> DropCapTextView { DropCapTextView() }

    func updateUIView(_ view: DropCapTextView, context: Context) {
        view.configure(letter: nil, text: PassageText.attributed(pieces, style: style, highlightedVerse: highlightedVerse,
                                                                  verseForAll: verse, hangingIndent: hangingIndent),
                       letterColor: .clear, bodyFont: style.bodyFont)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: DropCapTextView, context: Context) -> CGSize? {
        let width = proposal.width ?? 340
        return CGSize(width: width, height: uiView.height(forWidth: width))
    }
}

/// TextKit text for the reader: the drop capital paragraph (with `letter`) and hanging poetry lines.
final class DropCapTextView: UIView {
    private let storage = NSTextStorage()
    private let layoutManager = NSLayoutManager()
    private let container = NSTextContainer(size: .zero)
    private let letterLabel = UILabel()
    private var bodyFont = UIFont.systemFont(ofSize: 19)
    private var laidOutWidth: CGFloat = -1
    private var letterFrame = CGRect.zero
    private var cachedHeights: [CGFloat: CGFloat] = [:]
    private var configuredLetter: String?
    private var configuredText = NSAttributedString()
    private var configuredLetterColor = UIColor.clear

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
        contentMode = .redraw
        container.lineFragmentPadding = 0
        layoutManager.addTextContainer(container)
        storage.addLayoutManager(layoutManager)
        letterLabel.isAccessibilityElement = false
        addSubview(letterLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(letter: String?, text: NSAttributedString, letterColor: UIColor, bodyFont: UIFont) {
        guard letter != configuredLetter
                || !configuredText.isEqual(to: text)
                || letterColor != configuredLetterColor
                || self.bodyFont != bodyFont else { return }
        configuredLetter = letter
        configuredText = text.copy() as? NSAttributedString ?? text
        configuredLetterColor = letterColor
        self.bodyFont = bodyFont
        storage.setAttributedString(text)
        letterLabel.text = letter
        letterLabel.textColor = letterColor
        laidOutWidth = -1
        cachedHeights.removeAll(keepingCapacity: true)
        setNeedsLayout()
        setNeedsDisplay()
    }

    func height(forWidth width: CGFloat) -> CGFloat {
        if let height = cachedHeights[width] { return height }
        layout(forWidth: width)
        let used = layoutManager.usedRect(for: container)
        let height = ceil(max(used.maxY, letterFrame.maxY))
        cachedHeights[width] = height
        return height
    }

    /// Lays out once without the letter to find the first two baselines, sizes the letter so its
    /// cap height spans from the first line's cap height to the second baseline, then lays out
    /// again with the letter's column excluded for those two lines only.
    private func layout(forWidth width: CGFloat) {
        guard width != laidOutWidth else { return }
        laidOutWidth = width
        container.size = CGSize(width: width, height: .greatestFiniteMagnitude)
        container.exclusionPaths = []
        layoutManager.ensureLayout(for: container)
        guard letterLabel.text?.isEmpty == false else { letterFrame = .zero; return }

        let lineHeight = bodyFont.lineHeight + ((storage.length > 0 ? storage.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle : nil)?.lineSpacing ?? 0)
        var baselines: [CGFloat] = []
        var fragments: [CGRect] = []
        layoutManager.enumerateLineFragments(forGlyphRange: layoutManager.glyphRange(for: container)) { rect, _, _, range, stop in
            let location = self.layoutManager.location(forGlyphAt: range.location)
            baselines.append(rect.minY + location.y)
            fragments.append(rect)
            if baselines.count == 2 { stop.pointee = true }
        }
        let first = baselines.first ?? bodyFont.ascender
        let second = baselines.count > 1 ? baselines[1] : first + lineHeight
        let secondBottom = fragments.count > 1 ? fragments[1].maxY : first - bodyFont.ascender + 2 * lineHeight

        let capTop = first - bodyFont.capHeight
        let probe = ReaderFonts.uiUIFont(100, weight: .black)
        let letterFont = probe.withSize(100 * (second - capTop) / probe.capHeight)
        letterLabel.font = letterFont
        let letterWidth = ceil(((letterLabel.text ?? "") as NSString).size(withAttributes: [.font: letterFont]).width)
        letterFrame = CGRect(x: 0, y: second - letterFont.ascender, width: letterWidth, height: letterFont.lineHeight)
        container.exclusionPaths = [UIBezierPath(rect: CGRect(x: 0, y: 0, width: letterWidth + 10, height: secondBottom - 1))]
        layoutManager.ensureLayout(for: container)
    }

    func lineOffset(character: Int, width: CGFloat) -> CGFloat {
        guard width.isFinite, width > 0, storage.length > 0 else { return 0 }
        layout(forWidth: width)
        let index = max(0, min(character, storage.length - 1))
        let glyph = layoutManager.glyphIndexForCharacter(at: index)
        let offset = layoutManager.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil).minY
        return offset.isFinite ? max(0, offset) : 0
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layout(forWidth: bounds.width)
        letterLabel.frame = letterFrame
    }

    override func draw(_ rect: CGRect) {
        layout(forWidth: bounds.width)
        let range = layoutManager.glyphRange(for: container)
        layoutManager.drawBackground(forGlyphRange: range, at: .zero)
        layoutManager.drawGlyphs(forGlyphRange: range, at: .zero)
    }
}

// MARK: - Bottom pill

private struct ReaderProgressPill: View {
    let theme: ReaderTheme; let verse: Int; let total: Int; let readCount: Int; let wordsLeft: Int
    var body: some View {
        HStack(spacing: 12) {
            ZStack { Circle().stroke(theme.secondary.opacity(0.35), lineWidth: 5); Circle().trim(from: 0, to: min(1, Double(verse) / Double(max(1, total)))).stroke(Color(hex: "E9A23B"), style: StrokeStyle(lineWidth: 5, lineCap: .round)).rotationEffect(.degrees(-90)) }.frame(width: 38, height: 38)
            VStack(alignment: .leading, spacing: 0) {
                Text("Verse \(verse) of \(total)").font(ReaderFonts.ui(16, weight: .semibold))
                Text("about \(max(1, Int(ceil(Double(wordsLeft) / ReadingGate.wordsPerMinute)))) min left").font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary)
            }
            Spacer()
            if readCount > 0 {
                HStack(spacing: 6) {
                    SeedTile(chapter: 0, count: readCount, size: 24, showsNumber: false)
                    Image(systemName: "arrow.right").font(.system(size: 12))
                    SeedTile(chapter: 0, count: readCount + 1, size: 28, showsNumber: false)
                }.accessibilityElement(children: .ignore)
                    .accessibilityLabel("Next level: \(SeedToHarvest(count: readCount + 1).title)")
            }
        }.padding(.horizontal, 20).frame(height: 66).background(theme.card, in: Capsule())
    }
}

// MARK: - Aa quick panel (PolishQuick)

private struct ReaderQuickPanel: View {
    @Binding var themeRaw: String; @Binding var textSize: Double; @Binding var fontRaw: String; let more: () -> Void
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                sizeButton("A−", size: 15, label: "Smaller text") { textSize = max(15, textSize - 1) }
                Text("\(Int(textSize))").font(ReaderFonts.ui(22, weight: .black)).frame(maxWidth: .infinity)
                    .accessibilityLabel("Text size \(Int(textSize))")
                sizeButton("A+", size: 20, label: "Larger text") { textSize = min(30, textSize + 1) }
            }
            HStack(spacing: 8) {
                ForEach(ReaderTheme.allCases) { item in
                    Button { themeRaw = item.rawValue } label: {
                        // Each button wears its own theme, so the choice is visible before tapping.
                        Text(item.title).font(ReaderFonts.ui(14, weight: .bold)).foregroundStyle(item.text)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(item.page, in: RoundedRectangle(cornerRadius: 16))
                            .overlay { if item == .cream { RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "DCCBAE"), lineWidth: 1) } }
                            .overlay {
                                if item == theme {
                                    RoundedRectangle(cornerRadius: 19).stroke(Color(hex: "FFF9EE"), lineWidth: 3).padding(-1.5)
                                    RoundedRectangle(cornerRadius: 21).stroke(Color(hex: "3B2417"), lineWidth: 2).padding(-4)
                                }
                            }
                    }
                    .accessibilityLabel("\(item.title) theme")
                    .accessibilityAddTraits(item == theme ? .isSelected : [])
                }
            }
            .padding(.horizontal, 4)
            ReaderSegmentedControl(selection: $fontRaw, theme: theme, options: [
                (ReaderFontChoice.serif.rawValue, "Serif", ReaderFonts.bible(15, choice: .serif)),
                (ReaderFontChoice.sans.rawValue, "Sans", ReaderFonts.ui(15, weight: .semibold))
            ])
            Button(action: more) {
                HStack {
                    Text("More: spacing, verse numbers, translation").multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold))
                }
                .padding(.horizontal, 6).frame(minHeight: 40)
            }
            .font(ReaderFonts.ui(15, weight: .semibold))
        }
        .buttonStyle(.plain)
        .padding(14)
        .frame(width: 300)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 26))
        .shadow(color: Color(red: 40 / 255, green: 20 / 255, blue: 10 / 255).opacity(0.22), radius: 16, y: 12)
        .foregroundStyle(theme.text)
    }

    private func sizeButton(_ title: String, size: CGFloat, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(ReaderFonts.ui(size, weight: .black)).frame(width: 52, height: 48)
                .background(theme.chip, in: RoundedRectangle(cornerRadius: 16))
        }
        .accessibilityLabel(label)
    }
}

/// A two-way choice drawn from theme tokens (never the system segmented control).
struct ReaderSegmentedControl: View {
    @Binding var selection: String
    let theme: ReaderTheme
    let options: [(value: String, title: String, font: Font)]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let selected = selection == option.value
                Button { selection = option.value } label: {
                    Text(option.title).font(option.font)
                        .foregroundStyle(selected ? theme.card : theme.text)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(selected ? theme.text : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4).background(theme.chip, in: Capsule())
    }
}

/// Text-coloured (filled) or chip-coloured pill buttons used in the reader's sheets.
struct ReaderPillButtonStyle: ButtonStyle {
    let theme: ReaderTheme
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ReaderFonts.ui(15, weight: .semibold))
            .foregroundStyle(filled ? theme.onText : theme.text)
            .padding(.horizontal, 16).frame(minHeight: 44)
            .background(filled ? theme.text : theme.chip, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// The theme's switch: green when on, sand when off, white knob (FmtSettings).
struct ReaderSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack(spacing: 12) {
                configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                Capsule().fill(Color(hex: configuration.isOn ? ReaderTheme.switchOnHex : ReaderTheme.switchOffHex))
                    .frame(width: 50, height: 30)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(.white).frame(width: 24, height: 24).padding(3)
                            .shadow(color: .black.opacity(0.15), radius: 1, y: 1)
                    }
                    .animation(.easeOut(duration: 0.15), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}

// MARK: - Text layout sheet (FmtSettings)

private struct ReaderFormattingView: View {
    private var translation = TranslationChoice()
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    @AppStorage(ReaderSettings.font) private var fontRaw = ReaderFontChoice.serif.rawValue
    @AppStorage(ReaderSettings.layout) private var layout = ReaderTextLayout.paragraphs.rawValue
    @AppStorage(ReaderSettings.verseNumbers) private var numbers = true
    @AppStorage(ReaderSettings.headings) private var headings = true
    @AppStorage(ReaderSettings.italics) private var italics = true
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Text layout").font(ReaderFonts.ui(28, weight: .black))
                    Spacer()
                    Button("Done") { dismiss() }.buttonStyle(ReaderPillButtonStyle(theme: theme))
                }
                preview.padding(.top, 4)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Layout").font(ReaderFonts.ui(14, weight: .semibold))
                    ReaderSegmentedControl(selection: $layout, theme: theme, options: [
                        (ReaderTextLayout.paragraphs.rawValue, "Paragraphs", ReaderFonts.ui(15, weight: .semibold)),
                        (ReaderTextLayout.verses.rawValue, "Verse by verse", ReaderFonts.ui(15, weight: .semibold))
                    ])
                }
                .padding(.top, 4)
                settingRow("Verse numbers", isOn: $numbers)
                settingRow("Supplied words in italics", detail: "Words the translators added for sense", isOn: $italics)
                settingRow("Section headings", detail: "Where the translation has them, like the BSB", isOn: $headings)
                Menu {
                    ForEach(translation.available) { item in
                        Button { translation.select(item) } label: {
                            if item == translation.current { Label(item.name, systemImage: "checkmark") } else { Text(item.name) }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text("Translation").foregroundStyle(theme.text)
                        Spacer()
                        Text(translation.current?.abbreviation ?? "ASV").foregroundStyle(theme.secondary)
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).foregroundStyle(theme.secondary)
                    }
                    .font(ReaderFonts.ui(16, weight: .semibold))
                    .padding(.horizontal, 16).frame(minHeight: 52)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 18))
                }
                .accessibilityLabel("Translation, \(translation.current?.name ?? "ASV")")
            }
            .padding(.horizontal, 20).padding(.top, 24).padding(.bottom, 20)
        }
        .foregroundStyle(theme.text)
        .tint(theme.text)
        .presentationBackground(theme.page)
        .modifier(ReaderAppearanceScheme())
        .presentationDragIndicator(.visible)
    }

    /// Genesis 1:29–30 drawn by the reader's own passage view, so every choice shows live.
    private var preview: some View {
        let style = PassageStyle(theme: theme, size: 17, fontChoice: ReaderFontChoice(rawValue: fontRaw) ?? .serif,
                                 showNumbers: numbers, showItalics: italics, welcomeHighlight: nil)
        let blocks = ReaderLayoutPreview.blocks(layout: ReaderTextLayout(rawValue: layout) ?? .paragraphs)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                PassageBlockView(block: block, style: style, dropCap: false, highlightedVerse: nil)
                    .padding(.top, PassageLayout.topPadding(blocks, index: index))
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: 236, maxHeight: 236, alignment: .topLeading)
        .clipped()
        .background(theme.card, in: RoundedRectangle(cornerRadius: 24))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Preview")
    }

    private func settingRow(_ title: String, detail: String? = nil, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(ReaderFonts.ui(16, weight: .semibold))
                if let detail { Text(detail).font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary) }
            }
        }
        .toggleStyle(ReaderSwitchStyle())
        .padding(.horizontal, 16).frame(minHeight: detail == nil ? 52 : 64)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 18))
    }
}

enum ReaderLayoutPreview {
    private static let runs: [PassageRun] = [
        PassageRun(verse: 29, text: nil, italic: nil, wordsOfJesus: nil),
        PassageRun(verse: nil, text: "And God said, Behold, I have given you every herb yielding seed, which is upon the face of all the earth, and every tree, in which is the fruit of a tree yielding seed; to you it shall be for food:", italic: nil, wordsOfJesus: nil),
        PassageRun(verse: 30, text: nil, italic: nil, wordsOfJesus: nil),
        PassageRun(verse: nil, text: "and to every beast of the earth, and to every bird of the heavens, and to everything that creepeth upon the earth, wherein there is life,", italic: nil, wordsOfJesus: nil),
        PassageRun(verse: nil, text: nil, italic: "I have given", wordsOfJesus: nil),
        PassageRun(verse: nil, text: "every green herb for food: and it was so.", italic: nil, wordsOfJesus: nil)
    ]

    static func blocks(layout: ReaderTextLayout) -> [PassageBlock] {
        guard layout == .verses else { return [PassageBlock(kind: "p", runs: runs)] }
        return [PassageBlock(kind: "verse", runs: Array(runs[0...1])), PassageBlock(kind: "verse", runs: Array(runs[2...]))]
    }
}

// MARK: - Chapter sheet (PolishChapters) and Go to (Jump)

/// One sheet for getting around: the chapter grid first, Go to (every book) behind All books.
/// Choosing anything hands the route back to the reader, which swaps its text in place.
struct ReaderNavigatorSheet: View {
    let book: Book
    let chapter: Int
    let isRead: (Int) -> Bool
    var readCount: (Int) -> Int = { _ in 0 }
    let navigate: (ReaderRoute) -> Void
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    @State private var showsAllBooks = false
    @State private var detent = PresentationDetent.fraction(0.78)
    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        Group {
            if showsAllBooks {
                GoToView(currentBook: book, currentChapter: chapter, theme: theme, navigate: navigate)
            } else {
                ChapterGridView(book: book, chapter: chapter, theme: theme, isRead: isRead, readCount: readCount, navigate: navigate) {
                    withAnimation(.easeInOut(duration: 0.25)) { showsAllBooks = true; detent = .large }
                }
            }
        }
        .foregroundStyle(theme.text)
        .tint(theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background((showsAllBooks ? theme.page : theme.card).ignoresSafeArea())
        .presentationDetents([.fraction(0.78), .large], selection: $detent)
        .presentationDragIndicator(.visible)
        .presentationBackground(showsAllBooks ? theme.page : theme.card)
        .modifier(ReaderAppearanceScheme())
        .presentationCornerRadius(32)
    }
}

private struct ChapterGridView: View {
    let book: Book; let chapter: Int; let theme: ReaderTheme; let isRead: (Int) -> Bool; let readCount: (Int) -> Int
    let navigate: (ReaderRoute) -> Void
    let allBooks: () -> Void
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ReferenceSearch(theme: theme, placeholder: "Go to John 3:16, or search", background: theme.field, border: theme.line, navigate: navigate)
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(book.name).font(ReaderFonts.ui(24, weight: .black))
                        Text("\(book.chapterNumbers.filter(isRead).count) of \(book.chapterCount) read · reading chapter \(chapter)")
                            .font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
                    }
                    Spacer()
                    Button("All books", action: allBooks).buttonStyle(ReaderPillButtonStyle(theme: theme))
                }
                .padding(.top, 16)
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(book.chapterNumbers, id: \.self) { number in
                        ChapterTile(number: number, count: readCount(number), current: number == chapter, ring: 3) {
                            navigate(ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: number)))
                        }
                    }
                }
                .padding(.top, 14)
            }
            .padding(.horizontal, 18).padding(.top, 24).padding(.bottom, 24)
        }
    }
}

/// A chapter tile: unread or read colour (stage 30 adds the Seed to Harvest levels), ringed when current.
private struct ChapterTile: View {
    let number: Int; let count: Int; let current: Bool; let ring: CGFloat; let action: () -> Void
    var body: some View {
        Button(action: action) {
            SeedTile(chapter: number, count: count)
                .frame(maxWidth: .infinity)
                .overlay {
                    if current {
                        RoundedRectangle(cornerRadius: 14).strokeBorder(Color(hex: ReaderTheme.tileInkHex), lineWidth: ring)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityValue(current ? "Reading now" : "")
    }
}

/// "Go to John 3:16": a typed reference goes straight there; anything else waits for word search.
private struct ReferenceSearch: View {
    let theme: ReaderTheme
    let placeholder: String
    let background: Color
    let border: Color?
    let navigate: (ReaderRoute) -> Void
    @State private var query = ""
    @State private var message: String?

    private var route: ReaderRoute? { BibleReferenceParser.parse(query) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").font(.system(size: 16, weight: .bold)).foregroundStyle(theme.secondary)
                TextField("", text: $query, prompt: Text(placeholder).foregroundStyle(theme.secondary))
                    .font(ReaderFonts.ui(16))
                    .foregroundStyle(theme.text)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit(submit)
                    .onChange(of: query) { message = nil }
                    .accessibilityLabel("Go to a reference or search")
            }
            .padding(.horizontal, 16).frame(height: 48)
            .background(background, in: Capsule())
            .overlay { if let border { Capsule().strokeBorder(border, lineWidth: 1) } }
            if let route, let book = BibleCatalog.book(id: route.reference.bookID) {
                Button { navigate(route) } label: {
                    HStack {
                        Text("Go to \(book.id == "psalms" ? "Psalm" : book.name) \(route.reference.chapter)\(route.verse.map { ":\($0)" } ?? "")")
                        Spacer()
                        Image(systemName: "arrow.right").font(.system(size: 14, weight: .bold))
                    }
                    .font(ReaderFonts.ui(15, weight: .semibold))
                    .padding(.horizontal, 16).frame(minHeight: 44)
                    .background(theme.chip, in: Capsule())
                }
                .buttonStyle(.plain)
            } else if let message {
                Text(message).font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary).padding(.horizontal, 8)
            }
        }
    }

    private func submit() {
        if let route { navigate(route) } else if !query.trimmingCharacters(in: .whitespaces).isEmpty {
            message = "Word search is coming soon"
        }
    }
}

struct GoToView: View {
    let currentBook: Book
    let currentChapter: Int
    let theme: ReaderTheme
    let navigate: (ReaderRoute) -> Void
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<ChapterRead> { $0.checked }) private var reads: [ChapterRead]
    @State private var testament: String
    @State private var expandedBookID: String?
    private var translation = TranslationChoice()

    init(currentBook: Book, currentChapter: Int, theme: ReaderTheme, navigate: @escaping (ReaderRoute) -> Void) {
        self.currentBook = currentBook; self.currentChapter = currentChapter; self.theme = theme; self.navigate = navigate
        _testament = State(initialValue: currentBook.testament.rawValue)
        _expandedBookID = State(initialValue: currentBook.id)
    }

    private var chapterCounts: [String: [Int: Int]] {
        DailyReadRule.counted(reads).reduce(into: [:]) { $0[$1.bookID, default: [:]][$1.chapterNumber, default: 0] += 1 }
    }

    private var readChapters: [String: Set<Int>] {
        reads.reduce(into: [:]) { $0[$1.bookID, default: []].insert($1.chapterNumber) }
    }

    var body: some View {
        let read = readChapters
        let counts = chapterCounts
        ScrollViewReader { proxy in
          VStack(spacing: 0) {
            // The title, field and testament switch stay put; the books scroll beneath them.
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Go to").font(ReaderFonts.ui(32, weight: .black))
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.system(size: 15, weight: .bold))
                            .frame(width: 44, height: 44).background(theme.chip, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }
                ReferenceSearch(theme: theme, placeholder: "Search words, or type John 3:16", background: theme.field, border: theme.line, navigate: navigate)
                    .padding(.top, 16)
                HStack(spacing: 10) {
                    ReaderSegmentedControl(selection: $testament, theme: theme, options: [
                        (Testament.old.rawValue, "Old Testament", ReaderFonts.ui(15, weight: .semibold)),
                        (Testament.new.rawValue, "New", ReaderFonts.ui(15, weight: .semibold))
                    ])
                    translationChip
                }
                .padding(.top, 14).padding(.bottom, 6)
            }
            .zIndex(1)
            .background(theme.page)
            .padding(.horizontal, 20).padding(.top, 28)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(BibleBookSection.allCases.filter { $0.testament.rawValue == testament }) { section in
                        let total = section.books.reduce(0) { $0 + $1.chapterCount }
                        let done = section.books.reduce(0) { $0 + (read[$1.id]?.count ?? 0) }
                        HStack(alignment: .firstTextBaseline) {
                            Text(section.title.uppercased()).font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6)
                            Spacer()
                            Text("\(done) of \(total) chapters").font(ReaderFonts.ui(13))
                        }
                        .foregroundStyle(theme.secondary)
                        .padding(.horizontal, 4).padding(.top, 20).padding(.bottom, 10)
                        .id("section-\(section.id)")
                        ForEach(section.books) { book in
                            BookJumpRow(book: book, read: read[book.id] ?? [], counts: counts[book.id] ?? [:], current: book.id == currentBook.id ? currentChapter : nil,
                                        expanded: expandedBookID == book.id, theme: theme,
                                        toggle: {
                                            withAnimation(.easeInOut(duration: 0.2)) { expandedBookID = expandedBookID == book.id ? nil : book.id }
                                            // An opened book brings its chapters into view.
                                            if expandedBookID == book.id {
                                                Task { try? await Task.sleep(for: .milliseconds(220)); withAnimation { proxy.scrollTo(book.id, anchor: .top) } }
                                            }
                                        },
                                        navigate: navigate)
                                .id(book.id)
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 24)
            }
            .onAppear {
                Task {
                    try? await Task.sleep(for: .milliseconds(150))
                    proxy.scrollTo(currentBook.id, anchor: .top)
                }
            }
            .onChange(of: testament) { _, value in
                expandedBookID = value == currentBook.testament.rawValue ? currentBook.id : nil
                // Back on the current testament: its book; otherwise the start of the list.
                if value == currentBook.testament.rawValue {
                    proxy.scrollTo(currentBook.id, anchor: .top)
                } else if let first = BibleBookSection.allCases.first(where: { $0.testament.rawValue == value }) {
                    proxy.scrollTo("section-\(first.id)", anchor: .top)
                }
            }
          }
        }
    }

    @ViewBuilder private var translationChip: some View {
        let label = Text(translation.current?.abbreviation ?? "ASV").font(ReaderFonts.ui(15, weight: .black))
            .padding(.horizontal, 16).frame(height: 44).background(theme.chip, in: Capsule())
        if translation.available.count > 1 {
            Menu {
                ForEach(translation.available) { item in Button(item.name) { translation.select(item) } }
            } label: { label }
            .accessibilityLabel("Translation, \(translation.current?.name ?? "ASV")")
        } else {
            label.accessibilityLabel("Translation, \(translation.current?.name ?? "ASV")")
        }
    }
}

private struct BookJumpRow: View {
    let book: Book; let read: Set<Int>; let counts: [Int: Int]; let current: Int?; let expanded: Bool; let theme: ReaderTheme
    let toggle: () -> Void
    let navigate: (ReaderRoute) -> Void
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    var body: some View {
        if expanded {
            VStack(spacing: 14) {
                Button(action: toggle) {
                    HStack(spacing: 12) {
                        marker(height: 40)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(book.name).font(ReaderFonts.ui(19, weight: .black))
                            Text("\(read.count) of \(book.chapterCount) read").font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.up").font(.system(size: 15, weight: .bold))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(book.name), \(read.count) of \(book.chapterCount) read")
                .accessibilityHint("Hides the chapters")
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(book.chapterNumbers, id: \.self) { chapter in
                        ChapterTile(number: chapter, count: counts[chapter] ?? 0, current: chapter == current, ring: 2) {
                            navigate(ReaderRoute(reference: ChapterRef(bookID: book.id, chapter: chapter)))
                        }
                    }
                }
            }
            .padding(14)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 24))
            .padding(.vertical, 4)
        } else {
            Button(action: toggle) {
                HStack(spacing: 12) {
                    marker(height: 30)
                    Text(book.name).font(ReaderFonts.ui(17, weight: .semibold))
                    Spacer()
                    Text("\(book.chapterCount)").font(ReaderFonts.ui(14)).foregroundStyle(theme.secondary)
                }
                .padding(.horizontal, 14).frame(height: 54)
                .contentShape(Rectangle())
                .overlay(alignment: .bottom) { theme.line.frame(height: 1) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(book.name), \(book.chapterCount) \(book.chapterCount == 1 ? "chapter" : "chapters")")
            .accessibilityHint("Shows the chapters")
        }
    }

    private func marker(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 4).fill(Color(hex: ReaderTheme.bookMarkerHex)).frame(width: 12, height: height)
            .accessibilityHidden(true)
    }
}

/// A repeated jump to the same verse still needs to scroll and highlight again.
struct ReaderVerseJump: Equatable {
    let id = UUID()
    let verse: Int?
}

struct ReaderVerseAnchorID: Hashable {
    let verse: Int
}

/// A zero-impact scroll target inside a paragraph. Measuring the cited line avoids jumping
/// to a paragraph's beginning when its later verses are more than a screen away.
private struct ReaderVerseAnchor: View {
    let block: PassageBlock
    let style: PassageStyle
    let dropCap: Bool
    let verse: Int

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Color.clear.frame(height: ReaderVerseLocation.offset(block: block, style: style,
                                                                     dropCap: dropCap, verse: verse, width: geometry.size.width))
                Color.clear.frame(height: 1).id(ReaderVerseAnchorID(verse: verse))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

enum ReaderVerseLocation {
    static func offset(block: PassageBlock, style: PassageStyle, dropCap: Bool, verse: Int, width: CGFloat) -> CGFloat {
        guard width.isFinite, width > 0 else { return 0 }
        // Poetry/verse rows already start at the target verse; only prose needs an internal target.
        guard !["q1", "q2", "q3", "verse"].contains(block.kind) else { return 0 }
        var pieces = PassagePiece.pieces(for: block.runs, showNumbers: style.showNumbers,
                                        showItalics: style.showItalics, hiding: dropCap ? block.firstVerse : nil)
        var letter: String?
        if dropCap, let drop = PassagePiece.removingDropLetter(from: pieces) {
            letter = drop.letter
            pieces = drop.rest
        }
        guard let first = pieces.firstIndex(where: { $0.verse == verse }) else { return 0 }
        let character = pieces.prefix(first).reduce(0) { $0 + $1.string.utf16.count }
        let view = DropCapTextView()
        view.configure(letter: letter, text: PassageText.attributed(pieces, style: style, highlightedVerse: nil),
                       letterColor: .clear, bodyFont: style.bodyFont)
        return view.lineOffset(character: character, width: max(1, width - (block.kind == "pi" ? 16 : 0)))
    }
}
