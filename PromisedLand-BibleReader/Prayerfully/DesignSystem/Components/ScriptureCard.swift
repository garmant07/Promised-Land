import SwiftUI

struct ScriptureCard: View {
    let reference: String
    let translation: String
    let verseText: String

    var body: some View {
        CardSurface {
            VStack(alignment: .leading, spacing: DS.Spacing.small) {
                Text(verseText)
                    .font(DS.TextStyles.scripture)
                    .foregroundStyle(DS.Colors.primaryText)
                HStack(spacing: DS.Spacing.xSmall) {
                    Text(reference).font(DS.TextStyles.footnote.weight(.semibold))
                    Text("· \(translation)").font(DS.TextStyles.footnote).foregroundStyle(DS.Colors.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
        }
    }
}
