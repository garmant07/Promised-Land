import AVFoundation
import AVKit
import CoreData
import CoreTransferable
import OSLog
import SwiftData
import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

struct VerseEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var scheme
    let moment: Moment
    let verse: AttachedVerse
    @State private var scriptureSelection: SavedPromiseScriptureSelection?
    @State private var showScripturePicker = false

    init(moment: Moment, verse: AttachedVerse) {
        self.moment = moment
        self.verse = verse
        _scriptureSelection = State(initialValue: verse.scriptureSelection)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let scriptureSelection {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(scriptureSelection.referenceDisplay)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(PrayerfullyTheme.primaryButtonBackground(scheme))
                                .fixedSize(horizontal: false, vertical: true)
                            Text(scriptureSelection.translationCode)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        }
                    } else {
                        // Unresolved legacy verse: the reference must be chosen from the selector.
                        VStack(alignment: .leading, spacing: 8) {
                            Text(verse.unresolvedScriptureReferenceDisplay ?? verse.reference.trimmedNilIfEmpty ?? "Saved Scripture")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                                .fixedSize(horizontal: false, vertical: true)
                            Text("Choose this passage from the selector before saving.")
                                .font(.callout)
                                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Button {
                        showScripturePicker = true
                    } label: {
                        Label(scriptureSelection == nil ? "Search Scripture" : "Change Scripture", systemImage: "magnifyingglass")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: true))
                    .accessibilityLabel("Search Scripture")
                }
                .padding(24)
                .padding(.bottom, 36)
            }
            .navigationTitle("Edit Promise")
            .prayerfullyInlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Keep Promise") { save() }
                        .disabled(scriptureSelection == nil)
                        .accessibilityLabel("Keep promise")
                }
            }
            .sheet(isPresented: $showScripturePicker) {
                ScriptureSearchSheet(initialSelection: scriptureSelection, selectionMode: .single) { selections in
                    if let first = selections.first {
                        scriptureSelection = first
                    }
                }
                .prayerfullySheetPresentation()
            }
            .prayerfullyBackground()
        }
    }

    private func save() {
        guard let scriptureSelection else { return }
        let oldReference = verse.reference
        let oldText = verse.text
        let oldReferenceDisplay = verse.scriptureReferenceDisplay
        let oldTranslationCode = verse.scriptureTranslationCode
        let oldCanonicalRef = verse.scriptureCanonicalRef
        let oldUpdatedAt = moment.updatedAt

        verse.scriptureReferenceDisplay = scriptureSelection.referenceDisplay
        verse.scriptureTranslationCode = scriptureSelection.translationCode
        verse.scriptureCanonicalRef = scriptureSelection.canonicalRef
        verse.text = ""
        if (try? ScriptureTranslation(code: scriptureSelection.translationCode).requiresReferenceOnlySavedText) == true {
            verse.reference = ""
        }
        moment.updatedAt = .now
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            verse.reference = oldReference
            verse.text = oldText
            verse.scriptureReferenceDisplay = oldReferenceDisplay
            verse.scriptureTranslationCode = oldTranslationCode
            verse.scriptureCanonicalRef = oldCanonicalRef
            moment.updatedAt = oldUpdatedAt
        }
    }
}
