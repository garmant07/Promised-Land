import SwiftUI

struct ScriptureCopyrightsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var apiBibleNotices: [ScriptureTranslation: String] = [:]

    private let translations: [ScriptureTranslation] = [.esv, .bsb, .kjv, .niv, .nlt, .csb]
    private let pendingAPIBibleNotice = "Full copyright information will appear here after you view a passage from this translation."

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PrayerfullyTheme.Spacing.sectionGap) {
                    header

                    ForEach(translations, id: \.self) { translation in
                        copyrightSection(for: translation)
                    }
                }
                .padding(.horizontal, PrayerfullyTheme.Spacing.screenHorizontal)
                .padding(.top, PrayerfullyTheme.Spacing.screenTop)
                .padding(.bottom, PrayerfullyTheme.Spacing.screenBottom)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("Scripture Copyrights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                apiBibleNotices = await ScriptureCopyrightRegistry.shared.apiBibleNoticesSnapshot()
            }
            .prayerfullyBackground()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PrayerfullyTheme.Spacing.headerTitleStack) {
            Text("Scripture Copyrights")
                .font(PrayerfullyTheme.Typography.pageTitle)
                .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text("Attribution for Bible translations available in Prayerfully.")
                .font(PrayerfullyTheme.Typography.body)
                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func copyrightSection(for translation: ScriptureTranslation) -> some View {
        VStack(alignment: .leading, spacing: PrayerfullyTheme.Spacing.sm) {
            Text("\(translation.rawValue) — \(translation.displayName)")
                .font(PrayerfullyTheme.Typography.metaLabel)
                .foregroundStyle(PrayerfullyTheme.inactiveText(scheme))
                .textCase(.uppercase)
                .tracking(PrayerfullyTheme.Typography.metaTracking)
                .fixedSize(horizontal: false, vertical: true)

            Text(copyrightNotice(for: translation))
                .font(PrayerfullyTheme.Typography.body)
                .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)

            if let publisherName = publisherName(for: translation),
               let publisherURLString = ScriptureCopyrightText.publisherURLs[translation],
               let publisherURL = URL(string: publisherURLString) {
                Link(publisherName, destination: publisherURL)
                    .font(PrayerfullyTheme.Typography.body)
                    .foregroundStyle(PrayerfullyTheme.accent(scheme))
                    .accessibilityLabel("\(publisherName) website, opens in browser")
            }
        }
    }

    private func copyrightNotice(for translation: ScriptureTranslation) -> String {
        switch translation {
        case .esv:
            ScriptureCopyrightText.esv
        case .bsb:
            ScriptureCopyrightText.bsb
        case .kjv:
            ScriptureCopyrightText.kjv
        case .niv, .nlt, .csb:
            apiBibleNotices[translation]?.trimmedNilIfEmpty ?? pendingAPIBibleNotice
        }
    }

    private func publisherName(for translation: ScriptureTranslation) -> String? {
        switch translation {
        case .esv:
            "Crossway"
        case .niv:
            "Biblica"
        case .nlt:
            "Tyndale House Publishers"
        case .csb:
            "Holman Bible Publishers"
        case .bsb:
            "Berean Bible"
        case .kjv:
            nil
        }
    }
}

#Preview {
    ScriptureCopyrightsView()
}
