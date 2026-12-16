import SwiftUI

/// One picker shared by the reader chip, Text layout and Go to.
struct TranslationPickerView: View {
    let theme: ReaderTheme
    /// iPad popover: Done goes back to the page that opened it instead of closing everything.
    var onDone: (() -> Void)? = nil
    private var choice = TranslationChoice()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Translation").font(ReaderFonts.ui(24, weight: .black))
                    Spacer()
                    Button("Done") { if let onDone { onDone() } else { dismiss() } }.buttonStyle(ReaderPillButtonStyle(theme: theme))
                }
                group("Built in · works offline", translations: TranslationCatalog.builtIn)
                group("Online · recent chapters work offline", translations: TranslationCatalog.online)
                Text("Your reading counts the same in every translation. Online translations need the internet the first time you open a chapter.")
                    .font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20).padding(.top, 24).padding(.bottom, 24)
        }
        .foregroundStyle(theme.text)
        .presentationBackground(theme.card)
        .presentationCornerRadius(32)
        .presentationDragIndicator(.visible)
        .modifier(ReaderAppearanceScheme())
    }

    private func group(_ title: String, translations: [BibleTranslation]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased()).font(ReaderFonts.ui(12, weight: .black))
                .tracking(1.3).foregroundStyle(theme.secondary).padding(.horizontal, 4)
            VStack(spacing: 0) {
                ForEach(translations) { translation in
                    TranslationPickerRow(translation: translation, theme: theme,
                                         selected: choice.current == translation,
                                         available: choice.available.contains(translation)) { choice.select(translation) }
                    if translation != translations.last { theme.line.frame(height: 1) }
                }
            }
            .background(theme.page, in: RoundedRectangle(cornerRadius: 22))
            .clipShape(RoundedRectangle(cornerRadius: 22))

        }
    }
}

private struct TranslationPickerRow: View {
    let translation: BibleTranslation
    let theme: ReaderTheme
    let selected: Bool
    let available: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 14) {
                Text(translation.abbreviation).font(ReaderFonts.ui(14, weight: .black))
                    .frame(width: 52, height: 36).background(theme.chip, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text(translation.name).font(ReaderFonts.ui(16, weight: .semibold))
                    HStack(spacing: 6) {
                        if !translation.isBuiltIn { Image(systemName: "wifi").accessibilityHidden(true) }
                        Text(available ? translation.publisher : "Coming soon")
                    }
                    .font(ReaderFonts.ui(13)).foregroundStyle(available ? theme.secondary : theme.faded)
                }
                Spacer(minLength: 0)
                if selected { Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundStyle(theme.accent) }
            }
            .foregroundStyle(available ? theme.text : theme.faded)
            .padding(.horizontal, 16).padding(.vertical, 10).frame(minHeight: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain).disabled(!available)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(translation.name), \(translation.abbreviation)")
        .accessibilityValue(available ? (selected ? "selected" : "not selected") : "Coming soon")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityHint("Radio button. Select translation.")
    }
}

struct BibleTranslationNoticesView: View {
    @Environment(\.appTheme) private var theme
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bible translations").font(.headline)
            ForEach(TranslationCatalog.online) { translation in
                VStack(alignment: .leading, spacing: 4) {
                    Text(translation.name).font(.subheadline.bold())
                    Text(translation.chapterNotice).font(.footnote).foregroundStyle(theme.secondary)
                    if translation == .esv { Link("ESV · esv.org", destination: URL(string: "https://www.esv.org")!) }
                }
            }
        }
    }
}

#Preview { TranslationPickerView(theme: .cream) }
#Preview("Notices") { ScrollView { BibleTranslationNoticesView().padding() } }
