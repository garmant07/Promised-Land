import SwiftUI

enum ReaderFirstTips {
    static let seenKey = "reader.firstTipsSeen"
    static func showsJourney(tipsSeen: Bool, isJourneyPsalm: Bool, guideVisible: Bool) -> Bool {
        tipsSeen && isJourneyPsalm && guideVisible
    }
}

/// A separate first-use flag leaves the verse-menu tip and journey progress untouched.
struct FirstTipsView: View {
    let theme: ReaderTheme
    let startReading: () -> Void
    @Environment(\.isWideWindow) private var isWide

    var body: some View {
        ZStack(alignment: isWide ? .center : .bottom) {
            Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()
                .onTapGesture { if isWide { startReading() } }
            VStack(alignment: .leading, spacing: 0) {
                Text("HOW READING WORKS").font(ReaderFonts.ui(13, weight: .semibold))
                    .tracking(1.6).foregroundStyle(theme.secondary)
                Text("Read, finish, watch it grow").font(ReaderFonts.ui(30, weight: .black))
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 6).padding(.bottom, 18)
                VStack(spacing: 16) {
                    FirstTipRow(number: 1, title: "Scroll the whole chapter",
                                detail: "Press and hold a verse to highlight it or write a note. Tap Aa to change the look.", theme: theme)
                    FirstTipRow(number: 2, title: "Hold to finish",
                                detail: "At the end, press and hold until it fills.", theme: theme)
                    FirstTipRow(number: 3, title: "Answer 3 quick questions",
                                detail: "Then something new grows on your island.", theme: theme)
                }
                Button(action: startReading) {
                    Text("Start reading").font(ReaderFonts.ui(17, weight: .black))
                        .frame(maxWidth: .infinity).frame(height: 58)
                        .foregroundStyle(theme.onText).background(theme.text, in: Capsule())
                }
                .buttonStyle(.plain).padding(.top, 22)
            }
            .padding(.horizontal, 22).padding(.top, 26).padding(.bottom, 22)
            .foregroundStyle(theme.text)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 32))
            .frame(maxWidth: isWide ? 560 : .infinity)
            .padding(12)
        }
        .accessibilityAddTraits(.isModal)
    }
}

private struct FirstTipRow: View {
    let number: Int
    let title: String
    let detail: String
    let theme: ReaderTheme

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)").font(ReaderFonts.ui(17, weight: .black))
                .foregroundStyle(Color(hex: number == 1 ? ReaderTheme.cream.textHex : ReaderTheme.cream.cardHex))
                .frame(width: 40, height: 40)
                .background(Color(hex: number == 1 ? ReaderTheme.cream.chipHex :
                                    number == 2 ? ReaderTheme.cream.textHex : ReaderTheme.tipsGrowthHex),
                            in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(ReaderFonts.ui(17, weight: .black))
                Text(detail).font(ReaderFonts.ui(15)).lineSpacing(3)
                    .foregroundStyle(theme.detail).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct ReaderReferenceNote: View {
    let note: String
    let theme: ReaderTheme
    @State private var visible = true

    var body: some View {
        if visible {
            Text(note).font(ReaderFonts.ui(14, weight: .semibold))
                .foregroundStyle(theme.text).padding(.horizontal, 16).padding(.vertical, 10)
                .background(theme.card, in: Capsule()).padding(.top, 8)
                .accessibilityAddTraits(.updatesFrequently)
                .task {
                    try? await Task.sleep(for: .seconds(5))
                    guard !Task.isCancelled else { return }
                    visible = false
                }
        }
    }
}

#Preview("First tips") {
    FirstTipsView(theme: .cream, startReading: {})
        .background(ReaderTheme.cream.page)
}
