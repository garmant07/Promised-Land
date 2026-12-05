import SwiftUI

struct SavedPromiseScriptureSelection: Equatable, Hashable, Sendable {
    var referenceDisplay: String
    var translationCode: String
    var canonicalRef: String
}

extension SavedPromise {
    static func scriptureBacked(
        selection: SavedPromiseScriptureSelection,
        linkedMomentID: UUID? = nil,
        createdAt: Date = .now
    ) -> SavedPromise {
        SavedPromise(
            reference: "",
            text: "",
            linkedMomentID: linkedMomentID,
            createdAt: createdAt,
            scriptureReferenceDisplay: selection.referenceDisplay,
            scriptureTranslationCode: selection.translationCode,
            scriptureCanonicalRef: selection.canonicalRef
        )
    }

    var scriptureSelection: SavedPromiseScriptureSelection? {
        ScriptureSelectionResolver.selection(
            referenceDisplay: scriptureReferenceDisplay,
            translationCode: scriptureTranslationCode,
            canonicalRef: scriptureCanonicalRef
        )
    }

    var needsScriptureReferenceReselection: Bool {
        ScriptureSelectionResolver.needsReselection(
            referenceDisplay: scriptureReferenceDisplay,
            translationCode: scriptureTranslationCode,
            canonicalRef: scriptureCanonicalRef
        )
    }

    var needsScriptureAttachment: Bool {
        scriptureReferenceDisplay?.trimmedNilIfEmpty == nil &&
            scriptureTranslationCode?.trimmedNilIfEmpty == nil &&
            scriptureCanonicalRef?.trimmedNilIfEmpty == nil
    }

    var unresolvedScriptureReferenceDisplay: String? {
        ScriptureSelectionResolver.unresolvedDisplay(
            referenceDisplay: scriptureReferenceDisplay,
            canonicalRef: scriptureCanonicalRef
        )
    }

    /// Stored verse text, surfaced only for unresolved legacy records (no scripture fields).
    var fallbackVerseText: String {
        scriptureSelection.map { _ in "" } ?? text
    }
}

extension AttachedVerse {
    var scriptureSelection: SavedPromiseScriptureSelection? {
        ScriptureSelectionResolver.selection(
            referenceDisplay: scriptureReferenceDisplay,
            translationCode: scriptureTranslationCode,
            canonicalRef: scriptureCanonicalRef
        )
    }

    var needsScriptureReferenceReselection: Bool {
        ScriptureSelectionResolver.needsReselection(
            referenceDisplay: scriptureReferenceDisplay,
            translationCode: scriptureTranslationCode,
            canonicalRef: scriptureCanonicalRef
        )
    }

    var unresolvedScriptureReferenceDisplay: String? {
        ScriptureSelectionResolver.unresolvedDisplay(
            referenceDisplay: scriptureReferenceDisplay,
            canonicalRef: scriptureCanonicalRef
        )
    }

    /// Stored verse text, surfaced only for unresolved legacy records (no scripture fields).
    var fallbackVerseText: String {
        scriptureSelection.map { _ in "" } ?? text
    }
}

extension Movement {
    var scriptureSelection: SavedPromiseScriptureSelection? {
        ScriptureSelectionResolver.selection(
            referenceDisplay: scriptureReferenceDisplay,
            translationCode: scriptureTranslationCode,
            canonicalRef: scriptureCanonicalRef
        )
    }

    var needsScriptureReferenceReselection: Bool {
        ScriptureSelectionResolver.needsReselection(
            referenceDisplay: scriptureReferenceDisplay,
            translationCode: scriptureTranslationCode,
            canonicalRef: scriptureCanonicalRef
        )
    }

    var unresolvedScriptureReferenceDisplay: String? {
        ScriptureSelectionResolver.unresolvedDisplay(
            referenceDisplay: scriptureReferenceDisplay,
            canonicalRef: scriptureCanonicalRef
        )
    }
}

enum ScriptureSelectionResolver {
    nonisolated static func selection(
        referenceDisplay: String?,
        translationCode: String?,
        canonicalRef: String?
    ) -> SavedPromiseScriptureSelection? {
        guard let referenceDisplay = referenceDisplay?.trimmingCharacters(in: .whitespacesAndNewlines),
              !referenceDisplay.isEmpty,
              let translationCode = translationCode?.trimmingCharacters(in: .whitespacesAndNewlines),
              !translationCode.isEmpty,
              let canonicalRef = canonicalRef?.trimmingCharacters(in: .whitespacesAndNewlines),
              isValidCanonicalRef(canonicalRef) else {
            return nil
        }
        return SavedPromiseScriptureSelection(
            referenceDisplay: referenceDisplay,
            translationCode: translationCode,
            canonicalRef: canonicalRef
        )
    }

    nonisolated static func needsReselection(
        referenceDisplay: String?,
        translationCode: String?,
        canonicalRef: String?
    ) -> Bool {
        let hasScriptureMetadata = referenceDisplay?.trimmedNilIfEmpty != nil ||
            translationCode?.trimmedNilIfEmpty != nil ||
            canonicalRef?.trimmedNilIfEmpty != nil
        guard hasScriptureMetadata else { return false }
        if let _ = selection(
            referenceDisplay: referenceDisplay,
            translationCode: translationCode,
            canonicalRef: canonicalRef
        ) {
            return false
        }
        return true
    }

    nonisolated static func unresolvedDisplay(referenceDisplay: String?, canonicalRef: String?) -> String? {
        referenceDisplay?.trimmedNilIfEmpty ?? canonicalRef?.trimmedNilIfEmpty
    }

    nonisolated static func isValidCanonicalRef(_ canonicalRef: String) -> Bool {
        (try? ScriptureReferenceNormalizer.apiBiblePassageID(from: canonicalRef)) != nil
    }
}

struct LiveScripturePassageView: View {
    private struct LoadKey: Hashable {
        let selection: SavedPromiseScriptureSelection
        let retryID: UUID
    }

    @Environment(\.colorScheme) private var scheme
    @State private var passage: ScriptureVersePassage?
    @State private var errorMessage: String?
    @State private var needsReferenceUpdate = false
    @State private var isLoading = false
    @State private var loadID = UUID()
    @State private var activeLoadKey: LoadKey?

    let selection: SavedPromiseScriptureSelection
    let textScale: CGFloat
    let scriptureSize: CGFloat
    let referenceSize: CGFloat
    let scriptureLineSpacing: CGFloat
    var textAlignment: TextAlignment = .center
    var horizontalAlignment: HorizontalAlignment = .center
    var showsReference = true
    var showsAttribution = true
    var showsVerseNumbers = true
    var fallbackErrorMessage: String? = nil
    var onPassageLoaded: ((ScripturePassage) -> Void)? = nil

    private var loadKey: LoadKey {
        LoadKey(selection: selection, retryID: loadID)
    }

    var body: some View {
        VStack(alignment: horizontalAlignment, spacing: 14) {
            if let passage {
                passageText(for: passage)
                    .multilineTextAlignment(textAlignment)
                    .lineSpacing(scriptureLineSpacing * textScale)
                    .fixedSize(horizontal: false, vertical: true)

                if showsReference {
                    referenceLine
                }

                if showsAttribution && !passage.copyrightNotice.isEmpty {
                    ScriptureAttribution(passage: legacyPassage(from: passage))
                        .frame(maxWidth: 520)
                        .padding(.top, 8)
                }
            } else if isLoading {
                HStack(spacing: 8) {
                    ProgressView()
                        .tint(PromiseReadingTheme.reference(scheme))
                    Text("Loading Scripture")
                        .font(.callout)
                        .foregroundStyle(PromiseReadingTheme.reference(scheme))
                }
                .accessibilityLabel("Loading Scripture")
            } else if let errorMessage {
                VStack(alignment: horizontalAlignment, spacing: 10) {
                    if showsReference {
                        referenceLine
                    }

                    Text(errorMessage)
                        .font(.callout)
                        .foregroundStyle(PromiseReadingTheme.reference(scheme))
                        .multilineTextAlignment(textAlignment)
                        .fixedSize(horizontal: false, vertical: true)

                    Button(needsReferenceUpdate ? "Update this reference" : "Tap to retry") {
                        retry()
                    }
                    .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: false))
                }
            }
        }
        .task(id: loadKey) {
            await loadPassage(for: loadKey)
        }
    }

    private func passageText(for passage: ScriptureVersePassage) -> Text {
        let bodyFont = PromiseReadingTheme.scriptureFont(size: scriptureSize, scale: textScale)
        let bodyColor = PromiseReadingTheme.scripture(scheme)
        guard showsVerseNumbers, passage.verses.count > 1 else {
            let text = showsVerseNumbers
                ? passage.verses.first?.text ?? ""
                : passage.verses.map(\.text).joined(separator: " ")
            return Text(text)
                .font(bodyFont)
                .foregroundStyle(bodyColor)
        }

        return passage.verses.enumerated().reduce(Text("")) { partial, item in
            let separator = Text(item.offset == 0 ? "" : " ")
            let verseNumber = Text("\(item.element.number)")
                .font(.system(size: max(10, scriptureSize * textScale * 0.48), weight: .semibold, design: .serif))
                .foregroundStyle(PromiseReadingTheme.reference(scheme))
                .baselineOffset(scriptureSize * textScale * 0.38)
            // U+00A0 non-breaking space keeps the verse number from being orphaned at a line end
            let numberSpacer = Text("\u{00A0}")
                .font(bodyFont)
                .foregroundStyle(bodyColor)
            let verseText = Text(item.element.text)
                .font(bodyFont)
                .foregroundStyle(bodyColor)
            return Text("\(partial)\(separator)\(verseNumber)\(numberSpacer)\(verseText)")
        }
    }

    private func legacyPassage(from passage: ScriptureVersePassage) -> ScripturePassage {
        ScripturePassage(
            reference: passage.reference,
            translationCode: passage.translationCode,
            text: passage.verses.map(\.text).joined(separator: " "),
            copyrightNotice: passage.copyrightNotice
        )
    }

    private var referenceLine: some View {
        Text("\(selection.referenceDisplay) \(selection.translationCode)")
            .font(PromiseReadingTheme.referenceFont(size: referenceSize, scale: textScale))
            .foregroundStyle(PromiseReadingTheme.reference(scheme))
            .multilineTextAlignment(textAlignment)
            .textCase(.uppercase)
            .tracking(1.1)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func retry() {
        loadID = UUID()
    }

    @MainActor
    private func applySuccess(_ passage: ScriptureVersePassage) {
        self.passage = passage
        errorMessage = nil
        needsReferenceUpdate = false
        isLoading = false
        onPassageLoaded?(legacyPassage(from: passage))
    }

    @MainActor
    private func applyFailure(_ error: Error, needsReferenceUpdate: Bool = false) {
        passage = nil
        errorMessage = needsReferenceUpdate ? "Update this reference to keep using live Scripture." : (fallbackErrorMessage ?? ScriptureLookupErrorMessage.message(for: error))
        self.needsReferenceUpdate = needsReferenceUpdate
        isLoading = false
    }

    private func loadPassage(for loadKey: LoadKey) async {
        await MainActor.run {
            activeLoadKey = loadKey
            passage = nil
            isLoading = true
            errorMessage = nil
            needsReferenceUpdate = false
        }

        let requestedSelection = loadKey.selection
        guard ScriptureSelectionResolver.isValidCanonicalRef(requestedSelection.canonicalRef) else {
            guard shouldApplyResult(for: loadKey) else { return }
            applyFailure(ScriptureServiceError.invalidReference(requestedSelection.referenceDisplay), needsReferenceUpdate: true)
            return
        }

        do {
            if let cachedText = try await ScriptureProviderRouter.shared.cachedVerseText(
                canonicalRef: requestedSelection.canonicalRef,
                translation: requestedSelection.translationCode
            ) {
                let translation = try ScriptureTranslation(code: requestedSelection.translationCode)
                let copyrightNotice = await ScriptureCopyrightRegistry.shared.notice(for: translation) ?? ""
                guard shouldApplyResult(for: loadKey) else { return }
                applySuccess(ScriptureVersePassage(
                    reference: requestedSelection.referenceDisplay,
                    translationCode: requestedSelection.translationCode,
                    verses: [ScriptureVerse(number: 1, text: cachedText)],
                    copyrightNotice: copyrightNotice
                ))
                return
            }

            let passage = try await ScriptureProviderRouter.shared.fetchVersePassage(
                canonicalRef: requestedSelection.canonicalRef,
                translation: requestedSelection.translationCode
            )
            guard shouldApplyResult(for: loadKey) else { return }
            applySuccess(passage)
        } catch {
            guard shouldApplyResult(for: loadKey) else { return }
            applyFailure(error)
        }
    }

    @MainActor
    private func shouldApplyResult(for loadKey: LoadKey) -> Bool {
        !Task.isCancelled && activeLoadKey == loadKey
    }
}

struct SavedScripturePassageView: View {
    @Environment(\.colorScheme) private var scheme

    let storedText: String?
    let reference: String?
    let selection: SavedPromiseScriptureSelection?
    let textScale: CGFloat
    let scriptureSize: CGFloat
    let referenceSize: CGFloat
    let scriptureLineSpacing: CGFloat
    var textAlignment: TextAlignment = .center
    var horizontalAlignment: HorizontalAlignment = .center
    var showsReference = true
    var showsAttribution = true
    var fallbackErrorMessage = "Reconnect to view this passage."
    var onPassageLoaded: ((ScripturePassage) -> Void)? = nil

    var body: some View {
        if let cleanText = storedText?.trimmingCharacters(in: .whitespacesAndNewlines), !cleanText.isEmpty {
            VStack(alignment: horizontalAlignment, spacing: 14) {
                Text(cleanText)
                    .font(PromiseReadingTheme.scriptureFont(size: scriptureSize, scale: textScale))
                    .foregroundStyle(PromiseReadingTheme.scripture(scheme))
                    .multilineTextAlignment(textAlignment)
                    .lineSpacing(scriptureLineSpacing * textScale)
                    .fixedSize(horizontal: false, vertical: true)

                if showsReference, let referenceLineText {
                    referenceLine(referenceLineText)
                }
            }
        } else if let selection {
            LiveScripturePassageView(
                selection: selection,
                textScale: textScale,
                scriptureSize: scriptureSize,
                referenceSize: referenceSize,
                scriptureLineSpacing: scriptureLineSpacing,
                textAlignment: textAlignment,
                horizontalAlignment: horizontalAlignment,
                showsReference: showsReference,
                showsAttribution: showsAttribution,
                fallbackErrorMessage: fallbackErrorMessage,
                onPassageLoaded: onPassageLoaded
            )
        } else {
            VStack(alignment: horizontalAlignment, spacing: 10) {
                if showsReference, let referenceLineText {
                    referenceLine(referenceLineText)
                }

                Text(fallbackErrorMessage)
                    .font(.callout)
                    .foregroundStyle(PromiseReadingTheme.reference(scheme))
                    .multilineTextAlignment(textAlignment)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var referenceLineText: String? {
        let cleanReference = reference?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let cleanReference, !cleanReference.isEmpty { return cleanReference }
        return selection.map { "\($0.referenceDisplay) \($0.translationCode)" }
    }

    private func referenceLine(_ text: String) -> some View {
        Text(text)
            .font(PromiseReadingTheme.referenceFont(size: referenceSize, scale: textScale))
            .foregroundStyle(PromiseReadingTheme.reference(scheme))
            .multilineTextAlignment(textAlignment)
            .textCase(.uppercase)
            .tracking(1.1)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct ScriptureAttribution: View {
    @Environment(\.colorScheme) private var scheme
    @State private var isExpanded = false
    let passage: ScripturePassage

    var body: some View {
        ScriptureCopyrightDisclosure(notice: passage.copyrightNotice)
    }
}

struct ScriptureCopyrightDisclosure: View {
    @Environment(\.colorScheme) private var scheme
    @State private var isExpanded = false
    let notice: String

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            Text(notice)
                .font(.caption2)
                .foregroundStyle(PrayerfullyTheme.primaryText(scheme).opacity(0.55))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
        } label: {
            Text("Full attribution")
                .font(.caption2.weight(.medium))
                .foregroundStyle(PrayerfullyTheme.primaryText(scheme).opacity(0.55))
        }
        .tint(PrayerfullyTheme.primaryText(scheme).opacity(0.55))
    }
}

enum ScriptureLookupErrorMessage {
    static func message(for error: Error) -> String {
        if let scriptureError = error as? ScriptureServiceError {
            switch scriptureError {
            case .networkUnavailable:
                return "The network is unavailable. The reference can still be saved and retried later."
            case .rateLimited:
                return "The Scripture provider is rate limited right now. The reference can still be saved and retried later."
            case .notFound, .invalidReference(_):
                return "That Scripture reference was not found. Check the reference, or save it and retry later."
            default:
                return scriptureError.localizedDescription
            }
        }
        return "Scripture could not be loaded. The reference can still be saved and retried later."
    }
}
