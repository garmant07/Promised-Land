import SwiftUI
import TipKit

/// The one-time tip (`TapTip`) shown the first time the reader opens. It goes away for good when it is
/// closed, or the first time a verse is selected. TipKit is configured once in `MyApp`.
struct TapSelectTip: Tip {
    var title: Text { Text("Tap a verse to select it") }
    var message: Text? { Text("Tap more verses to add them, even ones far apart. Press and hold a verse for more.") }
    var image: Image? { Image(systemName: "sun.max") }
    /// Once is enough, even if it is never closed by hand.
    var options: [any TipOption] { [Tips.MaxDisplayCount(1)] }
}

/// The tip dressed like the mockup: a card in the reader's theme, a sun in a round tile, a close button.
struct ReaderTipStyle: TipViewStyle {
    let theme: ReaderTheme

    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: 14) {
            configuration.image?
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(theme.accent)
                .frame(width: 40, height: 40)
                .background(theme.chip, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                configuration.title?.font(ReaderFonts.ui(17, weight: .heavy)).foregroundStyle(theme.text)
                configuration.message?.font(ReaderFonts.ui(15)).foregroundStyle(theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { configuration.tip.invalidate(reason: .tipClosed) } label: {
                Image(systemName: "xmark").font(.system(size: 14, weight: .bold))
                    .foregroundStyle(theme.text).frame(width: 32, height: 32).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close tip")
        }
        .padding(16)
        .background(theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(theme.line, lineWidth: 1) }
        .shadow(color: Color(hex: "28140A").opacity(0.18), radius: 14, y: 8)
    }
}

#Preview("Tap tip · Cream") { ReaderTipPreview(theme: .cream) }
#Preview("Tap tip · Clay") { ReaderTipPreview(theme: .clay) }
#Preview("Tap tip · Night") { ReaderTipPreview(theme: .night) }

private struct ReaderTipPreview: View {
    let theme: ReaderTheme
    var body: some View {
        ZStack {
            theme.page.ignoresSafeArea()
            TipView(TapSelectTip()).tipViewStyle(ReaderTipStyle(theme: theme)).padding(16)
        }
        .task { try? Tips.configure([.displayFrequency(.immediate)]) }
    }
}
