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
                    }
                    .scrollIndicators(.hidden)
                    .scrollPosition(scrollPosition)
                    .frame(maxWidth: cardWidth, maxHeight: landscape ? .infinity : 640)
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
