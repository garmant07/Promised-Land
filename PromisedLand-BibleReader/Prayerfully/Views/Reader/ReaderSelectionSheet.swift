import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

extension ReaderView {
    var selectionActionSheet: some View {
        VStack(alignment: .leading, spacing: 18) {
            ReaderSelectionHeader(selectionCount: selectedVerseNumbers.count, textColor: readerTheme.primaryText) {
                selectedVerseNumbers.removeAll()
            }

            GeometryReader { proxy in
                let buttonWidth = max((proxy.size.width - 10) / 2, 0)

                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        selectionActionButton(title: "Save as Promise", systemImage: "bookmark.fill") {
                            let selections = buildPromiseSelections()
                            selectedVerseNumbers.removeAll()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                saveVersesAsPromise(selections)
                            }
                        }
                        .frame(width: buttonWidth)
                        selectionActionButton(title: "Lectio Divina", systemImage: "book.closed") {
                            if let passage = buildLectioPassage() {
                                selectedVerseNumbers.removeAll()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                    startLectioDivina(passage.reference, passage.text, passage.translationCode)
                                }
                            }
                        }
                        .frame(width: buttonWidth)
                    }

                    selectionActionButton(title: "Notes", systemImage: "square.and.pencil") {
                        journalSelections = buildPromiseSelections()
                        selectedVerseNumbers.removeAll()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            showJournalChoices = true
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 138)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(activeHighlightOptions) { option in
                        let displayStyle = HighlightColorDisplay.style(forStoredHex: option.hex, readerTheme: readerTheme)
                        Button {
                            applyOrRemoveHighlight(colorHex: option.hex)
                        } label: {
                            Circle()
                                .fill(displayStyle.color.opacity(displayStyle.opacity))
                                .frame(width: 38, height: 38)
                                .overlay {
                                    Circle()
                                        .stroke(readerTheme.controlBorder, lineWidth: 1)
                                }
                                .overlay {
                                    if selectionHighlightColorHex == option.hex {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                            .shadow(color: .black.opacity(0.45), radius: 1, x: 0, y: 1)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.name)
                    }

                    Button {
                        showHighlightColorSettings = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(readerTheme.iconTint)
                            .frame(width: 38, height: 38)
                            .background(readerTheme.controlSurface, in: Circle())
                            .overlay {
                                Circle()
                                    .stroke(readerTheme.controlBorder, lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Manage highlight colors")
                }
                .padding(.vertical, 2)
            }
            .sheet(isPresented: $showHighlightColorSettings) {
                HighlightColorSettingsSheet(
                    readerTheme: readerTheme,
                    hiddenPresetHighlightColorsJSON: $hiddenPresetHighlightColorsJSON,
                    customHighlightColorsJSON: $customHighlightColorsJSON
                )
            }
        }
        .padding(.horizontal, PrayerfullyTheme.Spacing.screenHorizontal)
        .padding(.top, 24)
        .padding(.bottom, PrayerfullyTheme.Spacing.screenBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(readerTheme.background)
    }

    func selectionActionButton(
        title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.callout.weight(.semibold))
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(readerTheme.iconTint)
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(.horizontal, 4)
            .background(readerTheme.controlSurface, in: RoundedRectangle(cornerRadius: PrayerfullyTheme.Radius.small, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: PrayerfullyTheme.Radius.small, style: .continuous)
                    .stroke(readerTheme.controlBorder, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    func buildPromiseSelections() -> [SavedPromiseScriptureSelection] {
        let baseReference = ScriptureReferenceRunFormatter.baseReference(
            from: chapters[selectedPage].displayReference
        )
        let runs = ScriptureVerseRun.contiguousRuns(from: selectedVerseNumbers)
        return runs.map { run in
            let reference = ScriptureReferenceRunFormatter.reference(base: baseReference, run: run)
            return SavedPromiseScriptureSelection(
                referenceDisplay: reference,
                translationCode: selectedTranslation.rawValue,
                canonicalRef: reference
            )
        }
    }

    func applyOrRemoveHighlight(colorHex: String) {
        let isRemoving = (selectionHighlightColorHex == colorHex)
        let base = ScriptureReferenceRunFormatter.baseReference(
            from: chapters[selectedPage].displayReference
        )
        let prefix = base + ":"
        let overlapping = allVerseHighlights.filter { highlight in
            guard !highlight.isDeleted, highlight.modelContext != nil else { return false }
            guard highlight.scriptureCanonicalRef.hasPrefix(prefix) else { return false }
            let numberPart = highlight.scriptureCanonicalRef.dropFirst(prefix.count)
            let parts = numberPart.split(separator: "-").compactMap { Int($0) }
            guard let start = parts.first else { return false }
            let end = parts.count > 1 ? parts[1] : start
            return selectedVerseNumbers.contains(where: { $0 >= start && $0 <= end })
        }
        for highlight in overlapping {
            modelContext.delete(highlight)
        }
        var insertedHighlights: [VerseHighlight] = []
        if !isRemoving {
            let runs = ScriptureVerseRun.contiguousRuns(from: selectedVerseNumbers)
            for run in runs {
                let reference = ScriptureReferenceRunFormatter.reference(base: base, run: run)
                let highlight = VerseHighlight(
                    scriptureReferenceDisplay: reference,
                    scriptureTranslationCode: selectedTranslation.rawValue,
                    scriptureCanonicalRef: reference,
                    colorHex: colorHex
                )
                modelContext.insert(highlight)
                insertedHighlights.append(highlight)
            }
        }
        do {
            try modelContext.save()
            let overlappingIDs = Set(overlapping.map(\.id))
            let updatedHighlights = allVerseHighlights.filter {
                !overlappingIDs.contains($0.id) && !$0.isDeleted && $0.modelContext != nil
            } + insertedHighlights
            renderingCache.refresh(
                chapterReference: chapters[selectedPage].displayReference,
                attachedVerses: allAttachedVerses,
                highlights: updatedHighlights
            )
        } catch {
            modelContext.rollback()
        }
        selectedVerseNumbers.removeAll()
    }

    func buildLectioPassage() -> (reference: String, text: String, translationCode: String)? {
        guard !selectedVerseNumbers.isEmpty else { return nil }
        let passage: ScriptureVersePassage
        switch chapterStore.state(for: chapters[selectedPage], translation: selectedTranslation) {
        case .loaded(let loadedPassage, _), .document(let loadedPassage, _):
            passage = loadedPassage
        case .loading, .error:
            return nil
        }
        let sortedNumbers = selectedVerseNumbers.sorted()
        guard let minVerse = sortedNumbers.first, let maxVerse = sortedNumbers.last else { return nil }
        let baseReference = ScriptureReferenceRunFormatter.baseReference(
            from: chapters[selectedPage].displayReference
        )
        let combinedRun = ScriptureVerseRun(start: minVerse, end: maxVerse)
        let reference = ScriptureReferenceRunFormatter.reference(base: baseReference, run: combinedRun)
        let text = passage.verses
            .filter { selectedVerseNumbers.contains($0.number) }
            .sorted { $0.number < $1.number }
            .map { $0.text }
            .joined(separator: " ")
        return (reference, text, selectedTranslation.rawValue)
    }

    func handleSelectionActionStub() {
        // TODO: Wire selection action in a later build.
    }

    func openAttachedMoments(_ moments: [Moment]) {
        guard !moments.isEmpty else { return }
        if moments.count == 1 {
            momentToOpen = moments[0]
        } else {
            momentsToChooseFrom = moments
        }
    }

    func readerHeaderIconButton<Label: View>(
        accessibilityLabel: String,
        action: @escaping () -> Void,
        isProminent: Bool = false,
        @ViewBuilder label: () -> Label
    ) -> some View {
        Button(action: action) {
            label()
                .foregroundStyle(isProminent ? readerTheme.activeForeground : readerTheme.iconTint)
                .frame(width: isProminent ? 44 : 36, height: isProminent ? 44 : 36)
                .modifier(ReaderHeaderControlStyle(readerTheme: readerTheme))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }

}

private struct ReaderSelectionHeader: View {
    let selectionCount: Int
    let textColor: Color
    let onClear: () -> Void

    private var selectionLabel: String {
        "\(selectionCount) \(selectionCount == 1 ? "verse" : "verses") selected"
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(selectionLabel)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(textColor)

            Spacer(minLength: 8)

            Button(action: onClear) {
                Label("Clear", systemImage: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(textColor)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Clear selection")
        }
    }
}

struct AttachedMomentChoiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let moments: [Moment]
    let onSelect: (Moment) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(moments) { moment in
                    Button {
                        onSelect(moment)
                        dismiss()
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(moment.resolvedTitle)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)

                            let body = moment.resolvedBody.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !body.isEmpty {
                                Text(body)
                                    .font(.callout)
                                    .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                                    .lineLimit(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(moment.resolvedTitle)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Attached entries")
            .prayerfullyInlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .prayerfullyBackground()
        }
    }
}
