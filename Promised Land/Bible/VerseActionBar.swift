import SwiftUI

extension ReaderTheme {
    /// Selected verses (`TapSelect`): a soft accent tint behind the words, and an accent underline.
    /// Never a highlight colour, so it can't be mistaken for one.
    var selectTint: UIColor {
        let alpha: Double = switch self { case .cream: 0.14; case .clay: 0.20; case .night: 0.18 }
        return UIColor(accent).withAlphaComponent(alpha)
    }
}

/// The bar that replaces the progress pill while verses are selected (`TapSelect`): the reference and
/// count, Done, the highlight colours, then Copy, Share and Note.
struct VerseActionBar: View {
    let theme: ReaderTheme
    let reference: String
    let countText: String
    let swatches: [HighlightSettings.Swatch]
    /// Base colour shared by every selected verse, if there is one (shown as ticked).
    let sharedColour: String?
    let onDone: () -> Void
    let onColour: (String) -> Void
    let onManage: () -> Void
    let onCopy: () -> Void
    let onShare: () -> Void
    let onNote: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    // The reference gives way first: it shortens, the buttons never do.
                    Text(reference).font(ReaderFonts.ui(16, weight: .heavy))
                        .lineLimit(1).minimumScaleFactor(0.75).truncationMode(.tail)
                        .accessibilityIdentifier("action-bar-reference")
                    Text(countText).font(ReaderFonts.ui(13)).foregroundStyle(theme.secondary).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(0)
                Button(action: onDone) {
                    Text("Done").font(ReaderFonts.ui(14, weight: .heavy)).fixedSize()
                        .padding(.horizontal, 16).frame(height: 36)
                        .background(theme.chip, in: Capsule())
                }
                .layoutPriority(1)
                .accessibilityLabel("Done selecting verses")
            }
            .padding(.horizontal, 4).padding(.bottom, 12)
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) { ForEach(swatches) { swatchButton($0) } }
                        .padding(.vertical, 2).padding(.horizontal, 2)
                }
                .frame(height: 44)
                Button(action: onManage) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 16, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .overlay { Circle().stroke(theme.line, lineWidth: 1.5) }
                }
                .accessibilityLabel("Manage highlight colours")
            }
            .padding(.horizontal, 2).padding(.bottom, 10)
            Rectangle().fill(theme.line).frame(height: 1).padding(.horizontal, 4).padding(.bottom, 6)
            HStack(spacing: 4) {
                action("Copy", symbol: "doc.on.doc", onCopy)
                action("Share", symbol: "square.and.arrow.up", onShare)
                action("Note", symbol: "doc.text", onNote)
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.text)
        .padding(.horizontal, 14).padding(.top, 14).padding(.bottom, 8)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(theme.line, lineWidth: 1) }
        .shadow(color: Color(hex: "28140A").opacity(0.22), radius: 15, y: 10)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Selected verses, \(reference)")
    }

    private func swatchButton(_ swatch: HighlightSettings.Swatch) -> some View {
        let on = sharedColour == swatch.base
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
        }
        .accessibilityLabel("\(on ? "Remove" : "Highlight") \(swatch.name)")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func action(_ title: String, symbol: String, _ perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 20)).frame(height: 24)
                Text(title).font(ReaderFonts.ui(13, weight: .semibold)).fixedSize()
            }
            .frame(maxWidth: .infinity, minHeight: 62)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(title)
        .accessibilityIdentifier("action-bar-\(title)")
    }
}

/// "Copied Genesis 1:3, 5" (`CopyDone`), above the bar.
struct VerseCopiedToast: View {
    let theme: ReaderTheme
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy))
            Text(message).font(ReaderFonts.ui(14, weight: .heavy)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(theme.onText)
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(theme.text, in: Capsule())
        .shadow(color: Color(hex: "28140A").opacity(0.2), radius: 9, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}

#Preview("Action bar · Cream") { barPreview(.cream) }
#Preview("Action bar · Clay") { barPreview(.clay) }
#Preview("Action bar · Night") { barPreview(.night) }

private func barPreview(_ theme: ReaderTheme) -> some View {
    ZStack(alignment: .bottom) {
        theme.page.ignoresSafeArea()
        VStack(spacing: 14) {
            VerseCopiedToast(theme: theme, message: "Copied Genesis 1:3, 5")
            VerseActionBar(theme: theme, reference: "Genesis 1:3, 5", countText: "2 verses selected",
                           swatches: HighlightSettings.menu(hiddenRaw: "", customRaw: "2C7F8A"), sharedColour: nil,
                           onDone: {}, onColour: { _ in }, onManage: {}, onCopy: {}, onShare: {}, onNote: {})
        }
        .padding(.horizontal, 16).padding(.bottom, 30)
    }
    .foregroundStyle(theme.text)
}
