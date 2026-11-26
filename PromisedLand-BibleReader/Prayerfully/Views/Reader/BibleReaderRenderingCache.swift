import Observation
import SwiftData
import SwiftUI

nonisolated struct ScriptureWordToken: Identifiable, Sendable {
    let index: Int
    let verseNumber: Int
    let segments: [ScriptureTokenSegment]
    let isFirstWordInVerse: Bool
    let isOmittedVerse: Bool
    let previousVerseNumber: Int?
    let nextVerseNumber: Int?

    var id: Int { index }
    var text: String { segments.map(\.text).joined() }
}

nonisolated struct ScriptureTokenSegment: Sendable {
    let text: String
    let isWordsOfJesus: Bool
    let isDivineName: Bool
}

nonisolated enum BibleReaderTokenizer {
    private static let omittedVerseText = "[Not included in the BSB translation]"

    static func tokens(for verses: [ScriptureVerse]) -> [ScriptureWordToken] {
        var rawTokens: [(verseNumber: Int, segments: [ScriptureTokenSegment], isFirst: Bool, isOmitted: Bool)] = []

        for verse in verses {
            let words = verse.text.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            for (wordOffset, word) in words.enumerated() {
                rawTokens.append((
                    verse.number,
                    [ScriptureTokenSegment(text: word, isWordsOfJesus: false, isDivineName: false)],
                    wordOffset == 0,
                    verse.text == omittedVerseText
                ))
            }
        }

        return rawTokens.indices.map { index in
            let token = rawTokens[index]
            return ScriptureWordToken(
                index: index,
                verseNumber: token.verseNumber,
                segments: token.segments,
                isFirstWordInVerse: token.isFirst,
                isOmittedVerse: token.isOmitted,
                previousVerseNumber: index > 0 ? rawTokens[index - 1].verseNumber : nil,
                nextVerseNumber: index + 1 < rawTokens.count ? rawTokens[index + 1].verseNumber : nil
            )
        }
    }

    static func tokens(
        for runs: [ScriptureRun],
        startingAt startIndex: Int = 0,
        excludingVerseNumbers excludedVerseNumbers: Set<Int> = []
    ) -> [ScriptureWordToken] {
        var rawTokens: [(verseNumber: Int, segments: [ScriptureTokenSegment], isFirst: Bool)] = []
        var seenVerses = excludedVerseNumbers
        var currentVerse: Int?
        var tokenVerse: Int?
        var tokenSegments: [ScriptureTokenSegment] = []

        func appending(
            _ text: String,
            isWordsOfJesus: Bool,
            isDivineName: Bool,
            to segments: inout [ScriptureTokenSegment]
        ) {
            guard !text.isEmpty else { return }
            if let last = segments.last,
               last.isWordsOfJesus == isWordsOfJesus,
               last.isDivineName == isDivineName {
                segments[segments.count - 1] = ScriptureTokenSegment(
                    text: last.text + text,
                    isWordsOfJesus: isWordsOfJesus,
                    isDivineName: isDivineName
                )
            } else {
                segments.append(
                    ScriptureTokenSegment(
                        text: text,
                        isWordsOfJesus: isWordsOfJesus,
                        isDivineName: isDivineName
                    )
                )
            }
        }

        func flushToken() {
            guard let verseNumber = tokenVerse, !tokenSegments.isEmpty else { return }
            let isFirst = !seenVerses.contains(verseNumber)
            seenVerses.insert(verseNumber)
            rawTokens.append((verseNumber, tokenSegments, isFirst))
            tokenSegments = []
            tokenVerse = nil
        }

        for run in runs {
            if let verseNumber = run.verseNumber, verseNumber != currentVerse {
                flushToken()
                currentVerse = verseNumber
            }
            guard let verseNumber = currentVerse else { continue }
            for character in run.text {
                if character.isWhitespace {
                    flushToken()
                } else {
                    if tokenVerse == nil { tokenVerse = verseNumber }
                    appending(
                        String(character),
                        isWordsOfJesus: run.isWordsOfJesus,
                        isDivineName: run.isDivineName,
                        to: &tokenSegments
                    )
                }
            }
        }
        flushToken()

        return rawTokens.indices.map { offset in
            let token = rawTokens[offset]
            return ScriptureWordToken(
                index: startIndex + offset,
                verseNumber: token.verseNumber,
                segments: token.segments,
                isFirstWordInVerse: token.isFirst,
                isOmittedVerse: false,
                previousVerseNumber: offset > 0 ? rawTokens[offset - 1].verseNumber : nil,
                nextVerseNumber: offset + 1 < rawTokens.count ? rawTokens[offset + 1].verseNumber : nil
            )
        }
    }
}

@MainActor
@Observable
final class BibleReaderRenderingCache {
    private(set) var attachedMomentsByVerse: [Int: [Moment]] = [:]
    private(set) var highlightColorByVerse: [Int: String] = [:]
    private(set) var highlightSignature: [String] = []

    func refresh(
        chapterReference: String,
        attachedVerses: [AttachedVerse],
        highlights: [VerseHighlight]
    ) {
        let base = ScriptureReferenceRunFormatter.baseReference(from: chapterReference)
        let prefix = base + ":"
        var momentsByVerse: [Int: [Moment]] = [:]
        var colorsByVerse: [Int: String] = [:]

        for attachedVerse in attachedVerses {
            guard let reference = attachedVerse.scriptureCanonicalRef,
                  reference.hasPrefix(prefix),
                  let moment = attachedVerse.moment,
                  let range = Self.verseRange(in: reference, prefix: prefix) else { continue }
            for verseNumber in range where !(momentsByVerse[verseNumber] ?? []).contains(where: { $0.id == moment.id }) {
                momentsByVerse[verseNumber, default: []].append(moment)
            }
        }

        for highlight in highlights where !highlight.isDeleted && highlight.modelContext != nil {
            guard highlight.scriptureCanonicalRef.hasPrefix(prefix),
                  let range = Self.verseRange(in: highlight.scriptureCanonicalRef, prefix: prefix) else { continue }
            for verseNumber in range {
                colorsByVerse[verseNumber] = highlight.colorHex
            }
        }

        attachedMomentsByVerse = momentsByVerse
        highlightColorByVerse = colorsByVerse
        highlightSignature = Self.highlightSignature(for: highlights)
    }

    static func highlightSignature(for highlights: [VerseHighlight]) -> [String] {
        highlights
            .filter { !$0.isDeleted && $0.modelContext != nil }
            .map {
                "\($0.id.uuidString)|\($0.scriptureCanonicalRef)|\($0.colorHex)"
            }
            .sorted()
    }

    private static func verseRange(in reference: String, prefix: String) -> ClosedRange<Int>? {
        let parts = reference.dropFirst(prefix.count).split(separator: "-").compactMap { Int($0) }
        guard let start = parts.first else { return nil }
        return start...(parts.count > 1 ? parts[1] : start)
    }
}

func scriptureVerseScrollAnchorID(_ verseNumber: Int) -> String {
    "scripture-verse-\(verseNumber)"
}

func scriptureBlockScrollAnchorID(_ blockID: Int) -> String {
    "scripture-block-\(blockID)"
}

struct ScriptureVerseScrollAnchorModifier: ViewModifier {
    let verseNumber: Int?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let verseNumber {
            content.id(scriptureVerseScrollAnchorID(verseNumber))
        } else {
            content
        }
    }
}
