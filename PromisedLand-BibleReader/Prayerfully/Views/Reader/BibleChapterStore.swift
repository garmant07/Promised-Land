import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

struct BibleChapterPosition: Identifiable, Hashable {
    let index: Int
    let book: ScriptureBook
    let chapter: Int

    var id: String { "\(book.id).\(chapter)" }
    var displayReference: String { "\(book.name) \(chapter)" }
    var shortDisplayReference: String { "\(book.abbreviation) \(chapter)" }

    init(index: Int = 0, book: ScriptureBook, chapter: Int) {
        self.index = index
        self.book = book
        self.chapter = chapter
    }

    static let all: [BibleChapterPosition] = {
        var positions: [BibleChapterPosition] = []
        for book in ScriptureCanon.books {
            for chapter in 1...book.chapterCount {
                positions.append(BibleChapterPosition(index: positions.count, book: book, chapter: chapter))
            }
        }
        return positions
    }()

    static func index(bookID: String, chapter: Int) -> Int {
        guard let book = ScriptureCanon.book(id: bookID) else {
            return all.first { $0.book.id == "JHN" && $0.chapter == 1 }?.index ?? 0
        }
        let clampedChapter = min(max(chapter, 1), book.chapterCount)
        return all.first { $0.book.id == book.id && $0.chapter == clampedChapter }?.index ?? 0
    }

    init(book: ScriptureBook, chapter: Int) {
        let index = Self.index(bookID: book.id, chapter: chapter)
        self = Self.all[index]
    }
}

private struct BibleChapterRequestKey: Hashable {
    let positionID: String
    let reference: String
    let translationCode: String

    init(position: BibleChapterPosition, translation: ScriptureTranslation) {
        positionID = position.id
        reference = position.displayReference
        translationCode = translation.rawValue
    }
}

@Observable
final class BibleChapterStore {
    private static let logger = Logger(subsystem: "Prayerfully", category: "ReaderView")
    private static let offlineMessage = "This translation needs a connection. BSB and KJV are available offline."
    private static let loadFailureMessage = "This chapter could not be loaded. Try again in a moment."
    private static let offlineSystemImage = "wifi.exclamationmark"
    private static let loadFailureSystemImage = "exclamationmark.triangle"

    private var states: [BibleChapterRequestKey: BibleChapterLoadingState] = [:]
    private var tasks: [BibleChapterRequestKey: Task<Void, Never>] = [:]

    func state(for position: BibleChapterPosition, translation: ScriptureTranslation) -> BibleChapterLoadingState {
        states[BibleChapterRequestKey(position: position, translation: translation)] ?? .loading
    }

    func loadWindow(
        chapters: [BibleChapterPosition],
        centerIndex: Int,
        translation: ScriptureTranslation,
        onlineAvailable: Bool
    ) {
        let windowIndices = [centerIndex - 1, centerIndex, centerIndex + 1]
            .filter { chapters.indices.contains($0) }
        let positions = windowIndices.map { chapters[$0] }
        let desiredKeys = Set(positions.map { BibleChapterRequestKey(position: $0, translation: translation) })

        trim(to: desiredKeys)

        for position in positions {
            loadIfNeeded(position: position, translation: translation, onlineAvailable: onlineAvailable)
        }
    }

    func keepOnlyCurrent(position: BibleChapterPosition, translation: ScriptureTranslation) {
        trim(to: [BibleChapterRequestKey(position: position, translation: translation)])
    }

    private func trim(to desiredKeys: Set<BibleChapterRequestKey>) {
        states = states.filter { desiredKeys.contains($0.key) }
        for (key, task) in tasks where !desiredKeys.contains(key) {
            task.cancel()
            tasks[key] = nil
        }
    }

    private func loadIfNeeded(
        position: BibleChapterPosition,
        translation: ScriptureTranslation,
        onlineAvailable: Bool
    ) {
        let key = BibleChapterRequestKey(position: position, translation: translation)

        switch states[key] {
        case .loaded, .document:
            return
        default:
            break
        }

        if tasks[key] != nil {
            return
        }

        if !translation.isBundled && !onlineAvailable {
            Self.logger.error("Bible reader skipped loading \(key.reference, privacy: .public) in \(key.translationCode, privacy: .public): network unavailable")
            states[key] = .error(Self.offlineMessage, systemImage: Self.offlineSystemImage)
            return
        }

        states[key] = .loading
        tasks[key] = Task { [key, translation] in
            do {
                let loadedState: BibleChapterLoadingState
                if translation.isBundled {
                    let passage = try await ScriptureProviderRouter.shared.fetchVersePassage(canonicalRef: key.reference, translation: key.translationCode)
                    let tokens = BibleReaderTokenizer.tokens(for: passage.verses)
                    loadedState = .loaded(passage, tokens: tokens)
                } else {
                    do {
                        let document = try await ScriptureDocumentService().fetch(reference: key.reference, translation: translation)
                        let preparedBlocks = Self.prepareBlocks(document.blocks)
                        let passage = ScriptureVersePassage(
                            reference: document.reference,
                            translationCode: document.translation,
                            verses: document.verses,
                            copyrightNotice: document.copyright ?? ""
                        )
                        loadedState = .document(passage, blocks: preparedBlocks)
                    } catch {
                        let passage = try await ScriptureProviderRouter.shared.fetchVersePassage(canonicalRef: key.reference, translation: key.translationCode)
                        let tokens = BibleReaderTokenizer.tokens(for: passage.verses)
                        loadedState = .loaded(passage, tokens: tokens)
                    }
                }
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self.tasks[key] = nil
                    self.states[key] = loadedState
                }
            } catch {
                guard !Task.isCancelled else { return }
                Self.logger.error("Bible reader failed to load \(key.reference, privacy: .public) in \(key.translationCode, privacy: .public): \(String(describing: error), privacy: .public)")
                await MainActor.run {
                    self.tasks[key] = nil
                    self.states[key] = .error(
                        Self.message(for: error, translation: translation),
                        systemImage: Self.systemImage(for: error, translation: translation)
                    )
                }
            }
        }
    }

    nonisolated private static func prepareBlocks(_ blocks: [ScriptureBlock]) -> [PreparedScriptureBlock] {
        var tokenIndex = 0
        var seenVerseNumbers: Set<Int> = []
        return blocks.enumerated().map { blockIndex, block in
            let tokens = BibleReaderTokenizer.tokens(
                for: block.runs,
                startingAt: tokenIndex,
                excludingVerseNumbers: seenVerseNumbers
            )
            tokenIndex += tokens.count
            seenVerseNumbers.formUnion(tokens.map(\.verseNumber))
            return PreparedScriptureBlock(id: blockIndex, block: block, tokens: tokens)
        }
    }

    private static func message(for error: Error, translation: ScriptureTranslation) -> String {
        if !translation.isBundled, let scriptureError = error as? ScriptureServiceError, scriptureError == .networkUnavailable {
            return offlineMessage
        }
        return loadFailureMessage
    }

    private static func systemImage(for error: Error, translation: ScriptureTranslation) -> String {
        if !translation.isBundled, let scriptureError = error as? ScriptureServiceError, scriptureError == .networkUnavailable {
            return offlineSystemImage
        }
        return loadFailureSystemImage
    }
}

@Observable
final class BibleReaderNetworkStatus {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "Prayerfully.BibleReaderNetworkStatus")

    var isConnected = true

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
