import Foundation

nonisolated struct ScriptureDocument: Sendable {
    let reference: String
    let translation: String
    let copyright: String?
    let blocks: [ScriptureBlock]
    let verses: [ScriptureVerse]

    init(reference: String, translation: String, copyright: String?, blocks: [ScriptureBlock]) {
        self.reference = reference
        self.translation = translation
        self.copyright = copyright
        self.blocks = blocks
        self.verses = Self.makeVerses(from: blocks)
    }

    private static func makeVerses(from blocks: [ScriptureBlock]) -> [ScriptureVerse] {
        var order: [Int] = []
        var textByVerse: [Int: String] = [:]
        var currentVerse: Int?

        for block in blocks {
            for run in block.runs {
                if let verseNumber = run.verseNumber {
                    currentVerse = verseNumber
                    if textByVerse[verseNumber] == nil { order.append(verseNumber) }
                }
                guard let currentVerse else { continue }
                textByVerse[currentVerse, default: ""] += run.text
            }
        }

        return order.compactMap { number in
            guard let text = textByVerse[number], !text.isEmpty else { return nil }
            return ScriptureVerse(number: number, text: text)
        }
    }
}

nonisolated enum ScriptureBlock: Sendable, Equatable, Identifiable {
    case heading(text: String, kind: ScriptureHeadingKind)
    case paragraph(style: ScriptureParagraphStyle, runs: [ScriptureRun])
    case poetryLine(indent: Int, centered: Bool, runs: [ScriptureRun])
    case stanzaBreak

    var id: String {
        switch self {
        case .heading(let text, let kind): "heading-\(kind)-\(text)"
        case .paragraph(let style, let runs): "paragraph-\(style)-\(runs.first.map { String($0.id) } ?? "empty")"
        case .poetryLine(let indent, let centered, let runs): "poetry-\(indent)-\(centered)-\(runs.first.map { String($0.id) } ?? "empty")"
        case .stanzaBreak: "stanza-break"
        }
    }

    var runs: [ScriptureRun] {
        switch self {
        case .paragraph(_, let runs), .poetryLine(_, _, let runs): runs
        case .heading, .stanzaBreak: []
        }
    }
}

nonisolated enum ScriptureHeadingKind: String, Sendable, Equatable { case section, subsection, psalmTitle, acrostic }
nonisolated enum ScriptureParagraphStyle: String, Sendable, Equatable { case prose, continuation, blockIndent }

nonisolated struct ScriptureRun: Sendable, Equatable, Identifiable {
    let id: Int
    let verseNumber: Int?
    let isVerseStart: Bool
    let text: String
    let isWordsOfJesus: Bool
    let isDivineName: Bool
}

actor ScriptureDocumentCache {
    static let shared = ScriptureDocumentCache()
    private var documents: [String: ScriptureDocument] = [:]

    func document(reference: String, translation: String) -> ScriptureDocument? {
        documents[Self.key(reference: reference, translation: translation)]
    }

    func insert(_ document: ScriptureDocument, reference: String, translation: String) {
        documents[Self.key(reference: reference, translation: translation)] = document
    }

    func clear() { documents.removeAll() }

    private static func key(reference: String, translation: String) -> String {
        "\(translation.uppercased())|\(reference.lowercased())"
    }
}
