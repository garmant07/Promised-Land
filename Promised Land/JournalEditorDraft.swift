import Foundation
import Observation
import SwiftData

/// A sheet keeps the same saved entry when it saves in the background, then saves again on dismissal.
@Observable
@MainActor
final class JournalEditorDraft {
    var title = ""
    var text = ""
    var chapter = 0
    var notebook: JournalNotebook?
    var pinned = false
    private(set) var entry: JournalEntry?
    private(set) var loaded = false
    private(set) var deleted = false
    let created = Date.now

    func load(entry: JournalEntry?, notebook: JournalNotebook?) {
        guard !loaded else { return }
        loaded = true
        self.entry = entry
        title = entry?.title ?? ""
        text = entry?.text ?? ""
        chapter = entry?.chapter ?? 0
        self.notebook = entry?.notebook ?? notebook
        pinned = entry?.pinned ?? false
    }

    func save(in context: ModelContext, bookID: String?) throws {
        guard loaded, !deleted else { return }
        if entry == nil {
            guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            let destination = try notebook ?? JournalStore.preferredNotebook(in: context, bookID: bookID)
            entry = try JournalStore.save(in: context, notebook: destination, text: text,
                                          bookID: bookID, chapter: chapter == 0 ? nil : chapter, title: title)
            notebook = destination
            Haptics.play(.confirm)
        }
        guard let entry else { return }
        let previous = (entry.chapter, entry.notebook, entry.pinned)
        entry.chapter = chapter == 0 ? nil : chapter
        if let notebook { entry.notebook = notebook }
        entry.pinned = pinned
        do {
            try JournalStore.update(entry, title: title, text: text, persist: { try context.save() })
            // Chapter, destination and pin changes alone do not mark the words as edited.
            if context.hasChanges { try context.save() }
        } catch {
            entry.chapter = previous.0
            entry.notebook = previous.1
            entry.pinned = previous.2
            throw error
        }
    }

    func delete(in context: ModelContext) throws {
        if let entry {
            context.delete(entry)
            try context.save()
            Haptics.play(.deleteConfirmed)
        }
        deleted = true
    }

    var shareText: String {
        [title.trimmingCharacters(in: .whitespacesAndNewlines), entry?.quote ?? "", text]
            .filter { !$0.isEmpty }.joined(separator: "\n\n")
    }
}
