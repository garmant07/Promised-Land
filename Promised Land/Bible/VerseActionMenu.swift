import SwiftUI

/// The verse or verses an action (Copy, Share, Note) acts on: from the action bar, the hold menu or VoiceOver.
struct VerseActionTarget: Identifiable, Equatable {
    let id = UUID()
    let verse: Int
    let text: String
    let reference: String
    let translation: String
    /// Unused now that the system menu places itself; always `nil`.
    let rect: CGRect?
    /// The last verse when several are selected (`verse` is the first). `nil` for a single verse.
    var lastVerse: Int? = nil
    /// Exact selected runs, encoded with ASCII hyphens and commas for storage.
    var verseRuns: String? = nil

    var copyText: String { VerseQuote.copyText(verseText: text, reference: reference, translation: translation) }
}
