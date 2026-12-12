import SwiftUI

/// The scene stays full window; only the question scrolls inside its bounded card.
struct WideQuestionScene<Card: View>: View {
    let theme: ReaderTheme
    let landscape: Bool
    let questionNumber: Int
    let questionCount: Int
    let showsSkip: Bool
    let onClose: () -> Void
    let onSkip: () -> Void
    var cardWidth: CGFloat = 620
    var scrollPosition: Binding<ScrollPosition> = .constant(ScrollPosition())
    var isReflection = false
    @ViewBuilder let card: () -> Card
    /// The written-reflection card is only as tall as its content (measured), so there is no empty space under Save.
    @State private var contentHeight: CGFloat = 0

    private func fitHeight(_ limit: CGFloat) -> CGFloat? {
        guard isReflection, contentHeight > 0 else { return nil }
        return min(contentHeight, limit)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 16) {
                FinishQuestionHeader(theme: theme, questionNumber: questionNumber,
                                     questionCount: questionCount, showsSkip: showsSkip,
                                     onClose: onClose, onSkip: onSkip)
                let layout = landscape
                    ? AnyLayout(HStackLayout(alignment: .center, spacing: 24))
                    : AnyLayout(VStackLayout(spacing: 16))
                layout {
                    if !isReflection {
                    FinishIslandPicture(theme: theme)
                        .frame(width: 390)
                        .frame(width: landscape ? max(0, geometry.size.width - 724) : 390)
                        .frame(maxHeight: landscape ? .infinity : 150)
                    }
                    ScrollView {
                        card()
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                                // Ignore bad values and tiny changes so the layout never loops.
                                guard height.isFinite, height > 0, abs(height - contentHeight) > 0.5 else { return }
                                contentHeight = height
                            }
                    }
                    .scrollIndicators(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollPosition(scrollPosition)
                    .frame(maxWidth: cardWidth, maxHeight: fitHeight(landscape ? .infinity : 640) ?? (landscape ? .infinity : 640))
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 30))
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 40).padding(.vertical, 20)
            .background {
                if isReflection {
                    ReaderIslandBackdrop().ignoresSafeArea()
                    Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()
                } else {
                    theme.finishPage.ignoresSafeArea()
                }
            }
        }
    }
}

#Preview("iPad question") {
    WideQuestionScene(theme: .cream, landscape: true, questionNumber: 0, questionCount: 3,
                      showsSkip: true, onClose: {}, onSkip: {}) {
        Text("What did you read?").padding(24)
    }
}
