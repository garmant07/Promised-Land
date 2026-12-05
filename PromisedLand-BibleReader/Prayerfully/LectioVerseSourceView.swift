import SwiftUI
import SwiftData

struct LectioVerseSourceView: View {
    enum Source: String, CaseIterable, Identifiable {
        case promises, moments, custom
        var id: String { rawValue }

        var title: String {
            switch self {
            case .promises:
                "Saved Promises"
            case .moments:
                "Notes"
            case .custom:
                "Custom"
            }
        }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Moment.updatedAt, order: .reverse) private var moments: [Moment]
    @Query(sort: \SavedPromise.createdAt, order: .reverse) private var savedPromises: [SavedPromise]

    @State private var selectedSource: Source = .promises
    @State private var searchText: String = ""
    @State private var customReference: String = ""
    @State private var customText: String = ""
    @State private var selectedVerse: PromiseVerse?
    @State private var loadedReferenceOnlyText: [String: String] = [:]

    let onShowAbout: () -> Void
    let onStart: (_ reference: String, _ text: String) -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Choose Passage")
                        .font(PrayerfullyTheme.Typography.cardTitle)
                        .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 12)

                    Button("About this practice") {
                        onShowAbout()
                    }
                    .buttonStyle(.plain)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                    .accessibilityLabel("About this practice")
                }

                sourceSelector

                if selectedSource == .custom {
                    customEntry
                } else {
                    searchField
                    verseResults
                }

                Spacer(minLength: 0)

                Button("Begin Lectio") {
                    let (ref, txt) = selectedValues
                    onStart(ref, txt)
                    dismiss()
                }
                .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: true))
                .disabled(!canStart)
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 52)
                .accessibilityLabel("Begin Lectio")
            }
            .padding(.horizontal, 24)
            .padding(.top, 34)
            .padding(.bottom, 24)
            .prayerfullyBackground()
            .onChange(of: selectedSource) { _, _ in
                selectedVerse = nil
                searchText = ""
            }
        }
    }

    private var canStart: Bool {
        let (ref, txt) = selectedValues
        return !ref.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !txt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var selectedValues: (String, String) {
        switch selectedSource {
        case .custom:
            return (customReference, customText)
        case .promises, .moments:
            guard let selectedVerse else { return ("", "") }
            return (displayReference(for: selectedVerse), displayText(for: selectedVerse))
        }
    }

    private var sourceSelector: some View {
        HStack(spacing: 6) {
            ForEach(Source.allCases) { source in
                Button {
                    withAnimation(PrayerfullyTheme.Motion.calm(reduceMotion)) {
                        selectedSource = source
                    }
                } label: {
                    Text(source.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.82)
                        .foregroundStyle(selectedSource == source ? PrayerfullyTheme.primaryButtonForeground(scheme) : PrayerfullyTheme.primaryText(scheme))
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .padding(.horizontal, 6)
                        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .background {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(selectedSource == source ? PrayerfullyTheme.primaryButtonBackground(scheme) : Color.clear)
                }
                .accessibilityAddTraits(selectedSource == source ? .isSelected : [])
            }
        }
        .padding(4)
        .background(roundedBackground())
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(PrayerfullyTheme.selectionBorder(scheme), lineWidth: 1)
        }
    }

    private var versesFromPromises: [PromiseVerse] {
        PromiseVerse.collect(savedPromises: savedPromises, moments: [])
    }

    private var versesFromMoments: [PromiseVerse] {
        PromiseVerse.collect(savedPromises: [], moments: moments)
    }

    private var filteredVerses: [PromiseVerse] {
        let base = selectedSource == .promises ? versesFromPromises : versesFromMoments
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return base }
        return base.filter { verse in
            let haystack = [
                displayReference(for: verse),
                verse.text,
                verse.context ?? "",
                verse.scriptureSelection?.translationCode ?? ""
            ].joined(separator: " ")
            return haystack.localizedCaseInsensitiveContains(q)
        }
    }

    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                .font(.title3)
            TextField("Search promises, passages, or entries", text: $searchText)
                .font(.title3)
                .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        .font(.title3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .background(roundedBackground())
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(PrayerfullyTheme.selectionBorder(scheme), lineWidth: 1)
        }
    }

    private var verseResults: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if filteredVerses.isEmpty {
                    Text("No passages found yet")
                        .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        .font(.title3)
                        .padding(.top, 40)
                } else {
                    ForEach(filteredVerses) { verse in
                        Button {
                            withAnimation(PrayerfullyTheme.Motion.calm(reduceMotion)) {
                                selectedVerse = verse
                            }
                        } label: {
                            verseRow(verse, isSelected: selectedVerse?.id == verse.id)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.vertical, 6)
        }
    }

    private func verseRow(_ verse: PromiseVerse, isSelected: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(isSelected ? PrayerfullyTheme.primaryButtonBackground(scheme) : PrayerfullyTheme.secondaryText(scheme))
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 10) {
                let reference = displayReference(for: verse)
                if !reference.isEmpty {
                    Text(reference)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(PrayerfullyTheme.primaryButtonBackground(scheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let context = verse.context {
                    Text(context)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                verseTextPreview(verse)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .background(verseBackground())
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(PrayerfullyTheme.selectionBorder(scheme, isSelected: isSelected), lineWidth: 1)
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func verseTextPreview(_ verse: PromiseVerse) -> some View {
        SavedScripturePassageView(
            storedText: verse.text,
            reference: verse.reference,
            selection: verse.scriptureSelection,
            textScale: 1,
            scriptureSize: 17,
            referenceSize: 12,
            scriptureLineSpacing: 6,
            textAlignment: .leading,
            horizontalAlignment: .leading,
            showsReference: false,
            showsAttribution: false,
            fallbackErrorMessage: "Reconnect to view this passage."
        ) { passage in
            loadedReferenceOnlyText[verse.id] = passage.text
        }
    }

    private func displayReference(for verse: PromiseVerse) -> String {
        verse.scriptureSelection?.referenceDisplay ?? verse.reference
    }

    private func displayText(for verse: PromiseVerse) -> String {
        if verse.scriptureSelection != nil {
            return loadedReferenceOnlyText[verse.id] ?? ""
        }
        return verse.text
    }

    private var customEntry: some View {
        VStack(alignment: .leading, spacing: 20) {
            TextField("John 15:5", text: $customReference, axis: .vertical)
                .font(.title3.weight(.semibold))
                .foregroundStyle(PrayerfullyTheme.primaryButtonBackground(scheme))
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)

            Text("Example: John 15:5")
                .font(.caption)
                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))

            TextEditor(text: $customText)
                .font(.title3)
                .foregroundColor(PrayerfullyTheme.primaryText(scheme))
                .lineSpacing(7)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 180, alignment: .top)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(PrayerfullyTheme.selectionBorder(scheme), lineWidth: 1)
                )
                .padding(.top, -8)
        }
        .padding(22)
        .background(roundedBackground())
    }

    @ViewBuilder
    private func roundedBackground() -> some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(PrayerfullyTheme.selectionSurface(scheme))
    }

    @ViewBuilder
    private func verseBackground() -> some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(PrayerfullyTheme.selectionSurface(scheme))
    }
}
