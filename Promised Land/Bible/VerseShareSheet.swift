import SwiftUI
import UIKit

/// The three verse-card looks (`ShareCard`).
enum VerseCardStyle: String, CaseIterable, Identifiable {
    case cream, clay, sage

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var backgroundHex: String { switch self { case .cream: "F7EEDD"; case .clay: "8C5847"; case .sage: "DCE4BF" } }
    var inkHex: String { switch self { case .cream: "3B2417"; case .clay: "FBEFE2"; case .sage: "2B1A10" } }
}

/// The card that is drawn, shared and saved: tree, verse, reference and translation.
struct VerseShareCard: View {
    let text: String
    let reference: String
    let translation: String
    let style: VerseCardStyle
    var size: CGFloat = 350

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if let tree = UIImage(named: "obj_tree") {
                    Image(uiImage: tree).resizable().scaledToFit()
                } else {
                    Image(systemName: "leaf.fill").resizable().scaledToFit().padding(40).foregroundStyle(Color(hex: "7F9A55"))
                }
            }
            .frame(width: 120, height: 150)
            .accessibilityHidden(true)
            Text(text)
                .font(ReaderFonts.bible(text.count > 520 ? 14 : (text.count > 260 ? 17 : 22), choice: .serif)).lineSpacing(6)
                .multilineTextAlignment(.center).minimumScaleFactor(0.6)
                .padding(.top, 6)
            Text("\(reference) · \(translation)")
                .font(ReaderFonts.ui(15, weight: .heavy)).padding(.top, 12)
            Text("FROM MY PROMISED LAND")
                .font(ReaderFonts.ui(12, weight: .semibold)).tracking(1.4).opacity(0.7).padding(.top, 18)
        }
        .foregroundStyle(Color(hex: style.inkHex))
        .padding(.horizontal, 24).padding(.top, 26).padding(.bottom, 20)
        .frame(width: size, height: size == 350 ? nil : size)
        .background(Color(hex: style.backgroundHex), in: RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    /// The card as a picture (three times the screen size, so it stays sharp when shared).
    @MainActor func render() -> UIImage? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = 3
        return renderer.uiImage
    }
}

/// "Share a verse": pick one of three card looks, then Share or Save image.
struct VerseShareSheet: View {
    @Environment(\.appTheme) private var theme
    let target: VerseActionTarget
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isWideWindow) private var isWide
    @State private var style = VerseCardStyle.cream
    @State private var image: UIImage?
    @State private var savedNote: String?
    @State private var showsActivity = false

    private var ink: Color { theme.text }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(ink)
                        .frame(width: 44, height: 44).background(theme.chip, in: Circle())
                }
                .accessibilityLabel("Close")
                Spacer()
                Text("Share a verse").font(ReaderFonts.ui(isWide ? 18 : 16, weight: .semibold))
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }
            ScrollView {
                VStack(spacing: 18) {
                    VerseShareCard(text: VerseQuote.clean(target.text), reference: target.reference,
                                   translation: target.translation, style: style, size: isWide ? 420 : 350)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(target.copyText)
                    HStack(spacing: 10) {
                        ForEach(VerseCardStyle.allCases) { option in
                            Button { style = option } label: {
                                RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: option.backgroundHex))
                                    .frame(width: 48, height: 48)
                                    .padding(style == option ? 3 : 0)
                                    .overlay { if style == option { RoundedRectangle(cornerRadius: 19, style: .continuous).stroke(ink, lineWidth: 2) } }
                            }
                            .accessibilityLabel("\(option.title) card")
                            .accessibilityAddTraits(style == option ? .isSelected : [])
                        }
                    }
                    if let savedNote { Text(savedNote).font(ReaderFonts.ui(14)).foregroundStyle(ink.opacity(0.8)) }
                }
                .padding(.top, isWide ? 12 : 22)
            }
            HStack(spacing: 10) {
                Button(action: save) {
                    Text("Save image").font(ReaderFonts.ui(16, weight: .semibold)).foregroundStyle(ink)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .overlay { Capsule().stroke(theme.line, lineWidth: 1) }
                }
                if let image {
                    if isWide {
                        Button { showsActivity = true } label: { shareLabel }
                            .background { VerseActivityPresenter(image: image, isPresented: $showsActivity) }
                    } else {
                    ShareLink(item: Image(uiImage: image), preview: SharePreview(target.reference, image: Image(uiImage: image))) {
                        shareLabel
                    }
                    }
                } else {
                    shareLabel.opacity(0.5)
                }
            }
        }
        .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 18)
        .foregroundStyle(ink)
        .background(theme.page.ignoresSafeArea())
        .preferredColorScheme(theme.colorScheme)
        .presentationDragIndicator(.visible)
        .task(id: style) { image = card.render() }
        .readerCard(width: 620, height: 720)
    }

    private var card: VerseShareCard {
        VerseShareCard(text: VerseQuote.clean(target.text), reference: target.reference,
                       translation: target.translation, style: style)
    }

    private var shareLabel: some View {
        Text("Share").font(ReaderFonts.ui(16, weight: .heavy)).foregroundStyle(theme.onText)
            .frame(maxWidth: .infinity, minHeight: 56).background(theme.text, in: Capsule())
    }

    private func save() {
        guard let image = image ?? card.render() else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        savedNote = "Saved to your photos."
    }
}

#Preview("Share a verse") {
    VerseShareSheet(target: VerseActionTarget(verse: 3, text: "And God said, Let there be light: and there was light.",
                                              reference: "Genesis 1:3", translation: "ASV", rect: nil))
}
