import SwiftUI

/// Settings › About Promised Land: the translation notices, privacy and typeface credits, and the version.
struct AboutView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .frame(width: 44, height: 44)
                        .background(theme.chip, in: Circle())
                }
                .accessibilityLabel("Back to Settings")
                Text("About Promised Land")
                    .font(.custom("BricolageGrotesque-ExtraBold", size: 22, relativeTo: .title2))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("ASV, KJV and BSB are built in and work offline. ESV comes from Crossway; NIV, NLT and CSB come from API.Bible.")
                        .foregroundStyle(theme.secondary)
                    BibleTranslationNoticesView()
                    Text("Only Bible text is downloaded. Your reading, island and journal stay on this device, with no account, and everything else works offline. Your journal is private: it never leaves your phone. \"Reset reading progress\" clears reading only; journal entries are kept.")
                        .foregroundStyle(theme.secondary)
                    Text("Reader typefaces: Literata and Bricolage Grotesque, licensed under the SIL Open Font License 1.1. Licence files are included with the app.")
                        .foregroundStyle(theme.secondary)
                    Text("Version \(AppInfo.version)")
                        .font(.footnote)
                        .foregroundStyle(theme.secondary)
                }
                .cardStyle()
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 20)
            }
        }
        .background(theme.page.ignoresSafeArea())
        .foregroundStyle(theme.text)
        .tint(theme.accent)
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview("About") {
    NavigationStack { AboutView() }
}
