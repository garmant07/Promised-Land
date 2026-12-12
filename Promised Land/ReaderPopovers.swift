import SwiftUI

// iPad (wide windows): the reader's small controls open as popovers pointing at what opened them.
// iPhone and narrow windows never use these; they keep the inline panel and sheets.

/// Aa: text size, theme, translation and text layout (`iPadAaPopover`).
struct ReaderAaPopover: View {
    let theme: ReaderTheme
    @Binding var themeRaw: String
    @Binding var textSize: Double
    @Binding var fontRaw: String
    let textLayout: () -> Void

    @State private var showsTranslations = false
    private var translation = TranslationChoice()

    init(theme: ReaderTheme, themeRaw: Binding<String>, textSize: Binding<Double>, fontRaw: Binding<String>,
         textLayout: @escaping () -> Void) {
        self.theme = theme
        _themeRaw = themeRaw
        _textSize = textSize
        _fontRaw = fontRaw
        self.textLayout = textLayout
    }

    var body: some View {
        Group {
            if showsTranslations {
                // The translation picker opens in the same popover (never a popover on a popover).
                TranslationPickerView(theme: theme) { showsTranslations = false }
                    .frame(width: 400, height: 640)
            } else {
                main.frame(width: 360)
            }
        }
        .foregroundStyle(theme.text)
        .presentationCompactAdaptation(.popover)
        .presentationBackground(theme.card)
        .modifier(ReaderAppearanceScheme())
    }

    private var main: some View {
        VStack(alignment: .leading, spacing: 0) {
            label("TEXT SIZE")
            HStack(spacing: 12) {
                Text("A").font(ReaderFonts.ui(15, weight: .black))
                Slider(value: $textSize, in: 15...30, step: 1)
                    .tint(theme.text)
                    .accessibilityLabel("Text size")
                    .accessibilityValue("\(Int(textSize))")
                Text("A").font(ReaderFonts.ui(24, weight: .black))
            }
            .padding(.top, 8)
            label("THEME").padding(.top, 20)
            HStack(spacing: 10) {
                ForEach(ReaderTheme.allCases) { item in themeTile(item) }
            }
            .padding(.top, 10)
            label("FONT").padding(.top, 20)
            HStack(spacing: 10) {
                fontButton(.serif, title: "Serif")
                fontButton(.sans, title: "Sans")
            }
            .padding(.top, 10)
            theme.line.frame(height: 1).padding(.top, 14)
            row("Translation", value: translation.current?.abbreviation ?? "ASV") { showsTranslations = true }
            theme.line.frame(height: 1)
            row("Text layout", value: "", action: textLayout)
        }
        .padding(20)
    }

    private func label(_ title: String) -> some View {
        Text(title).font(ReaderFonts.ui(12, weight: .black)).tracking(1.4).foregroundStyle(theme.secondary)
    }

    private func fontButton(_ choice: ReaderFontChoice, title: String) -> some View {
        let selected = fontRaw == choice.rawValue
        return Button { fontRaw = choice.rawValue } label: {
            Text(title)
                .font(choice == .serif ? ReaderFonts.bible(18, choice: .serif) : ReaderFonts.ui(18, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 40)
                .contentShape(RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(selected ? theme.accent : theme.line, lineWidth: selected ? 3 : 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func themeTile(_ item: ReaderTheme) -> some View {
        Button { themeRaw = item.rawValue } label: {
            // Each tile wears its own theme, so the choice is visible before tapping.
            Text(item.title).font(ReaderFonts.ui(14, weight: .bold)).foregroundStyle(item.text)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .bottom).padding(.bottom, 8)
                .background(item.page, in: RoundedRectangle(cornerRadius: 16))
                .overlay { if item == .cream { RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "DCCBAE"), lineWidth: 1) } }
                .overlay {
                    if item == ReaderTheme(rawValue: themeRaw) {
                        RoundedRectangle(cornerRadius: 16).stroke(theme.accent, lineWidth: 3)
                    }
                }
                .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(item.title) theme")
        .accessibilityAddTraits(item.rawValue == themeRaw ? .isSelected : [])
    }

    private func row(_ title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).font(ReaderFonts.ui(17, weight: .semibold))
                Spacer()
                Text(value).font(ReaderFonts.ui(15, weight: .semibold)).foregroundStyle(theme.secondary)
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundStyle(theme.secondary)
            }
            .frame(minHeight: 50).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// The chapter picker under the chapter title: 8 tiles per row (`iPadChapters`).
struct ReaderChapterPopover: View {
    let book: Book
    let chapter: Int
    let theme: ReaderTheme
    let isRead: (Int) -> Bool
    let readCount: (Int) -> Int
    let navigate: (ReaderRoute) -> Void
    let allBooks: () -> Void
    let search: (ReaderSearchTarget) -> Void

    var body: some View {
        ChapterGridView(book: book, chapter: chapter, theme: theme, isRead: isRead, readCount: readCount,
                        navigate: navigate, allBooks: allBooks, columnCount: 8, onSearch: search)
            .frame(width: 520, height: min(470, 250 + 80 * ceil(Double(book.chapterCount) / 8)))
            .foregroundStyle(theme.text)
            .tint(theme.text)
            .presentationCompactAdaptation(.popover)
            .presentationBackground(theme.card)
            .modifier(ReaderAppearanceScheme())
    }
}

/// Which page the verse popover shows: the menu, or the highlight colour sheet grown in place.
enum VersePopoverPage { case menu, colours }

/// Press and hold a verse (`iPadVerseMenu`, `iPadColours`): colours, ⋯, Copy, Share, Note. ⋯ turns this
/// same popover into the colour sheet; Done returns.
struct VersePopover: View {
    /// The colour page's height on the boards (`iPadColours`).
    static let coloursHeight: CGFloat = 470
    let target: VerseActionTarget
    let theme: ReaderTheme
    @Binding var page: VersePopoverPage
    /// How tall the colour page may be (the room on the side the popover opened).
    var coloursHeight: CGFloat = VersePopover.coloursHeight
    let swatches: [HighlightSettings.Swatch]
    let current: String?
    let showsTip: Bool
    let onColour: (String) -> Void
    let onCopy: () -> Void
    let onShare: () -> Void
    let onNote: () -> Void

    var body: some View {
        Group {
            switch page {
            case .menu: menu.frame(width: 380)
            case .colours:
                HighlightColoursSheet(theme: theme) { page = .menu }
                    .frame(width: 440, height: coloursHeight)
            }
        }
        .foregroundStyle(theme.text)
        // The presenter supplies the native popover background and arrow.
        .modifier(ReaderAppearanceScheme())
    }

    private var menu: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                ForEach(swatches) { swatch in swatchButton(swatch) }
                    }
                }
                .scrollIndicators(.hidden)
                .frame(height: 44)
                Button { page = .colours } label: {
                    Text("···").font(ReaderFonts.ui(16, weight: .black)).frame(width: 40, height: 40)
                        .overlay { Circle().stroke(theme.line, lineWidth: 1.5) }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Manage highlight colours")
            }
            .padding(.bottom, 12)
            HStack(spacing: 4) {
                action("Copy", symbol: "doc.on.doc", onCopy)
                action("Share", symbol: "square.and.arrow.up", onShare)
                action("Note", symbol: "pencil", onNote)
            }
            if showsTip {
                Text("Tap a colour to highlight. Tap it again to remove. The ··· button lets you add your own colours.")
                    .font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        }
        .padding(16)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Verse actions for \(target.reference)")
    }

    private func swatchButton(_ swatch: HighlightSettings.Swatch) -> some View {
        let on = current == swatch.base
        return Button { onColour(swatch.base) } label: {
            Circle().fill(Color(hex: HighlightPalette.display(base: swatch.base, theme: theme)))
                .frame(width: 40, height: 40)
                .overlay { Circle().stroke(.black.opacity(0.12), lineWidth: 1) }
                .overlay {
                    if on {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .heavy))
                            .foregroundStyle(Color(hex: HighlightPalette.ink))
                    }
                }
                .padding(2)
                .overlay { if on { Circle().stroke(theme.text, lineWidth: 2) } }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(on ? "Remove" : "Highlight") \(swatch.name)")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func action(_ title: String, symbol: String, _ perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 6) {
                // A fixed-size icon frame keeps Copy, Share and Note on one baseline.
                Image(systemName: symbol).font(.system(size: 18)).frame(width: 24, height: 24)
                Text(title).font(ReaderFonts.ui(13, weight: .semibold))
            }
            .frame(maxWidth: .infinity, minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

#Preview("iPad Aa") {
    ReaderAaPopover(theme: .clay, themeRaw: .constant(ReaderTheme.clay.rawValue),
                    textSize: .constant(26), fontRaw: .constant(ReaderFontChoice.serif.rawValue), textLayout: {})
}
