import SwiftUI

/// The verse a press-and-hold landed on, with what the menu needs to act on it.
struct VerseActionTarget: Identifiable, Equatable {
    let id = UUID()
    let verse: Int
    let text: String
    let reference: String
    let translation: String
    /// Where the verse sits in the reader's coordinate space. `nil` (VoiceOver) centres the menu.
    let rect: CGRect?
    /// The last verse when several are selected (`verse` is the first). `nil` for a single verse.
    var lastVerse: Int? = nil

    var copyText: String { VerseQuote.copyText(verseText: text, reference: reference, translation: translation) }
}

extension ReaderTheme {
    /// The dark (or on Night, light) menu surface and the ink on it (`VerseMenu*`).
    var menuHex: String { self == .night ? "F1E3CC" : "3B2417" }
    var menuInkHex: String { self == .night ? "2B1A10" : "FBEFE2" }
    /// The first-use tip under the menu.
    var tipHex: String { switch self { case .cream: "EFE2C9"; case .clay: "7A4A3B"; case .night: "3A2A1F" } }
    var tipInkHex: String { switch self { case .cream: "5C4434"; case .clay: "F3E2D3"; case .night: "D6C3AA" } }
}

/// Press and hold a verse: the verse lifts on a card and the menu sits beside it. Tap outside or
/// scroll to dismiss.
struct VerseActionOverlay: View {
    let target: VerseActionTarget
    let theme: ReaderTheme
    let size: Double
    let fontChoice: ReaderFontChoice
    let swatches: [HighlightSettings.Swatch]
    /// The base colour showing on this verse, if any.
    let current: String?
    let showsTip: Bool
    let onColour: (String) -> Void
    let onManage: () -> Void
    let onCopy: () -> Void
    let onShare: () -> Void
    let onNote: () -> Void
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Height of the card and menu together, measured once drawn, to decide whether they fit below the verse.
    @State private var stackHeight: CGFloat = 0

    /// The card and menu sit this far in from the screen edges (`VerseMenu`: card 18 pt, menu 16 pt).
    private let menuSide: CGFloat = 16
    private let cardBleed: CGFloat = 10

    var body: some View {
        GeometryReader { geometry in
            let height = geometry.size.height
            let rect = target.rect ?? CGRect(x: 28, y: height * 0.38, width: geometry.size.width - 56, height: 24)
            let cardTop = max(8, rect.minY - cardBleed)
            // The menu goes straight under the card; above it only when there is no room below.
            let fits = stackHeight == 0 || cardTop + stackHeight <= height - (showsTip ? 130 : 24)
            let above = !fits
            ZStack {
                theme.page.opacity(0.88)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onDismiss)
                    .gesture(DragGesture(minimumDistance: 12).onChanged { _ in onDismiss() })
                    .accessibilityHidden(true)
                VStack(spacing: 0) {
                    if above { menu.padding(.horizontal, menuSide) }
                    card(maxHeight: height * 0.36)
                        .padding(.horizontal, max(0, rect.minX - cardBleed))
                    if !above { menu.padding(.horizontal, menuSide) }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { value in
                    if value.isFinite, abs(value - stackHeight) > 0.5 { stackHeight = value }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: above ? .bottom : .top)
                .padding(above ? .bottom : .top, above ? max(8, height - rect.maxY - cardBleed) : cardTop)
                .opacity(stackHeight == 0 ? 0 : 1)
            }
            .overlay(alignment: .bottom) {
                if showsTip {
                    // The first-use tip always sits at the bottom of the screen (`VerseMenu`: 20 pt sides, 30 pt up).
                    Text("Tap a colour to highlight. Tap it again to remove. The sliders button lets you add your own colours.")
                        .font(ReaderFonts.ui(14)).lineSpacing(2)
                        .foregroundStyle(Color(hex: theme.tipInkHex))
                        .padding(.horizontal, 16).padding(.vertical, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(hex: theme.tipHex), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .padding(.horizontal, 20).padding(.bottom, 30)
                        .allowsHitTesting(false)
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.97)))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onDismiss)
    }

    private var ink: Color { Color(hex: theme.menuInkHex) }

    /// The verse lifted off the page: the same text and marker stroke as the reader, on a raised card
    /// that sits exactly where the verse was (the card reaches 10 pt past the text on every side).
    private func card(maxHeight: CGFloat) -> some View {
        let style = PassageStyle(theme: theme, size: size, fontChoice: fontChoice, showNumbers: true, showItalics: false)
        let pieces = [PassagePiece(kind: .number, string: "\(target.verse)", verse: target.verse),
                      PassagePiece(kind: .text(italic: false), string: target.text, verse: target.verse)]
        let marks = current.map { [target.verse: HighlightPalette.display(base: $0, theme: theme)] } ?? [:]
        return ScrollView {
            HangingLine(pieces: pieces, style: style, highlightedVerse: nil, verse: nil, hangingIndent: 0, marks: marks)
                .readerBleed()
                .padding(10)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: maxHeight)
        .fixedSize(horizontal: false, vertical: true)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color(hex: "28140A").opacity(0.18), radius: 12, y: 8)
        .accessibilityHidden(true)
    }

    private var menu: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(swatches) { swatch in swatchButton(swatch) }
                    }
                    .padding(.vertical, 3).padding(.horizontal, 3)
                }
                Button(action: onManage) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(ink).frame(width: 40, height: 40)
                        .overlay { Circle().stroke(ink.opacity(0.33), lineWidth: 1.5) }
                }
                .accessibilityLabel("Manage highlight colours")
            }
            .padding(.horizontal, 2).padding(.bottom, 10)
            Rectangle().fill(ink.opacity(0.13)).frame(height: 1).padding(.horizontal, 4).padding(.bottom, 6)
            HStack(spacing: 4) {
                action("Copy", symbol: "doc.on.doc", onCopy)
                action("Share", symbol: "square.and.arrow.up", onShare)
                action("Note", symbol: "doc.text", onNote)
                Spacer(minLength: 0).frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12).padding(.top, 14).padding(.bottom, 8)
        .background(Color(hex: theme.menuHex), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color(hex: "28140A").opacity(0.3), radius: 15, y: 10)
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
                .overlay { if on { Circle().stroke(ink, lineWidth: 2) } }
        }
        .accessibilityLabel("\(on ? "Remove" : "Highlight") \(swatch.name)")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func action(_ title: String, symbol: String, _ perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 20, weight: .regular))
                Text(title).font(ReaderFonts.ui(13, weight: .semibold))
            }
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

#Preview("Verse menu · Cream") {
    ZStack {
        ReaderTheme.cream.page.ignoresSafeArea()
        VerseActionOverlay(
            target: VerseActionTarget(verse: 3, text: "And God said, Let there be light: and there was light.",
                                      reference: "Genesis 1:3", translation: "ASV", rect: CGRect(x: 28, y: 280, width: 330, height: 60)),
            theme: .cream, size: 19, fontChoice: .serif,
            swatches: HighlightSettings.menu(hiddenRaw: "", customRaw: "2C7F8A"), current: "E9B949", showsTip: true,
            onColour: { _ in }, onManage: {}, onCopy: {}, onShare: {}, onNote: {}, onDismiss: {})
    }
}
