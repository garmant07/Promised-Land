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
                ForEach(AppThemeChoice.allCases) { choice in
                    AppThemeTile(choice: choice, selection: $themeRaw, compact: true, compactHeight: 64)
                }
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

#Preview("iPad Aa") {
    ReaderAaPopover(theme: .clay, themeRaw: .constant(ReaderTheme.clay.rawValue),
                    textSize: .constant(26), fontRaw: .constant(ReaderFontChoice.serif.rawValue), textLayout: {})
        .environment(\.appTheme, .clay)
}
