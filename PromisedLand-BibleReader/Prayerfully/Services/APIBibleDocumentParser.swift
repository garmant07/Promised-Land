import Foundation

enum APIBibleDocumentParser {
    static func parse(data: Data, translation: String) throws -> ScriptureDocument {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let payload = root["data"] as? [String: Any],
              let content = payload["content"] else { throw ScriptureServiceError.invalidResponse }
        let reference = payload["reference"] as? String ?? ""
        let copyright = payload["copyright"] as? String
        var builder = Builder()
        builder.walk(content, inheritedVerse: nil, wordsOfJesus: false, divineName: false)
        let document = ScriptureDocument(reference: reference, translation: translation, copyright: copyright, blocks: builder.blocks)
        guard !document.verses.isEmpty else { throw ScriptureServiceError.invalidResponse }
        return document
    }

    private struct Builder {
        var blocks: [ScriptureBlock] = []
        var nextRunID = 0

        mutating func walk(_ value: Any, inheritedVerse: Int?, wordsOfJesus: Bool, divineName: Bool) {
            if let values = value as? [Any] {
                for value in values { walk(value, inheritedVerse: inheritedVerse, wordsOfJesus: wordsOfJesus, divineName: divineName) }
                return
            }
            guard let node = value as? [String: Any] else { return }
            let style = (node["style"] as? String) ?? ((node["attrs"] as? [String: Any])?["style"] as? String) ?? ""
            let verse = verseNumber(in: node) ?? inheritedVerse
            let nextWJ = wordsOfJesus || style == "wj"
            let nextND = divineName || style == "nd"
            let children = node["items"] ?? node["children"] ?? node["content"]
            let text = node["text"] as? String

            if ["s1", "ms", "s2", "d", "qa", "qac", "cl", "tl"].contains(style) {
                let heading = flattenedText(node)
                if !heading.isEmpty { blocks.append(.heading(text: heading, kind: headingKind(style))) }
            } else if ["p", "m"].contains(style) {
                let runs = runs(from: node, inheritedVerse: verse, wordsOfJesus: nextWJ, divineName: nextND)
                if !runs.isEmpty { blocks.append(.paragraph(style: style == "m" ? .continuation : .prose, runs: runs)) }
            } else if ["q", "q1", "q2", "q3", "qc", "qt"].contains(style) {
                let runs = runs(from: node, inheritedVerse: verse, wordsOfJesus: nextWJ, divineName: nextND)
                if !runs.isEmpty { blocks.append(.poetryLine(indent: poetryIndent(style), centered: style == "qc", runs: runs)) }
            } else if style == "b" {
                blocks.append(.stanzaBreak)
            } else if let text, !text.isEmpty {
                appendLooseRun(text, verse: verse, wordsOfJesus: nextWJ, divineName: nextND)
            } else if let children {
                walk(children, inheritedVerse: verse, wordsOfJesus: nextWJ, divineName: nextND)
            }
        }

        mutating func runs(from node: [String: Any], inheritedVerse: Int?, wordsOfJesus: Bool, divineName: Bool) -> [ScriptureRun] {
            var result: [ScriptureRun] = []
            var currentVerse = inheritedVerse
            var pendingVerseStart = false
            collectRuns(
                node,
                into: &result,
                currentVerse: &currentVerse,
                pendingVerseStart: &pendingVerseStart,
                wordsOfJesus: wordsOfJesus,
                divineName: divineName
            )
            return result
        }

        mutating func collectRuns(
            _ value: Any,
            into result: inout [ScriptureRun],
            currentVerse: inout Int?,
            pendingVerseStart: inout Bool,
            wordsOfJesus: Bool,
            divineName: Bool
        ) {
            if let values = value as? [Any] {
                for value in values {
                    collectRuns(
                        value,
                        into: &result,
                        currentVerse: &currentVerse,
                        pendingVerseStart: &pendingVerseStart,
                        wordsOfJesus: wordsOfJesus,
                        divineName: divineName
                    )
                }
                return
            }
            guard let node = value as? [String: Any] else { return }
            let style = (node["style"] as? String) ?? ((node["attrs"] as? [String: Any])?["style"] as? String) ?? ""
            if ["f", "x", "fr", "ft", "fq", "xo", "xt"].contains(style) { return }
            let nodeVerse = verseNumber(in: node)
            if let nodeVerse {
                currentVerse = nodeVerse
                pendingVerseStart = true
            }
            if isVerseNumberMarker(node, style: style, verseNumber: nodeVerse ?? currentVerse) {
                return
            }
            let nextWJ = wordsOfJesus || style == "wj"
            let nextND = divineName || style == "nd"
            if let text = node["text"] as? String, !text.isEmpty {
                result.append(
                    ScriptureRun(
                        id: nextRunID,
                        verseNumber: currentVerse,
                        isVerseStart: pendingVerseStart,
                        text: text,
                        isWordsOfJesus: nextWJ,
                        isDivineName: nextND
                    )
                )
                nextRunID += 1
                pendingVerseStart = false
            }
            if let children = node["items"] ?? node["children"] ?? node["content"] {
                collectRuns(
                    children,
                    into: &result,
                    currentVerse: &currentVerse,
                    pendingVerseStart: &pendingVerseStart,
                    wordsOfJesus: nextWJ,
                    divineName: nextND
                )
            }
        }

        mutating func appendLooseRun(_ text: String, verse: Int?, wordsOfJesus: Bool, divineName: Bool) {
            let run = ScriptureRun(id: nextRunID, verseNumber: verse, isVerseStart: verse != nil, text: text, isWordsOfJesus: wordsOfJesus, isDivineName: divineName)
            nextRunID += 1
            if case .paragraph(let style, var runs) = blocks.last { runs.append(run); blocks[blocks.count - 1] = .paragraph(style: style, runs: runs) }
            else { blocks.append(.paragraph(style: .prose, runs: [run])) }
        }

        func verseNumber(in node: [String: Any]) -> Int? {
            let attrs = node["attrs"] as? [String: Any]
            if let number = integerValue(node["number"] ?? attrs?["number"]) { return number }
            let id = (node["verseId"] as? String) ?? (node["verseID"] as? String) ?? (attrs?["verseId"] as? String) ?? (attrs?["sid"] as? String)
            guard let id else { return nil }
            let trailingDigits = id.reversed().prefix { $0.isNumber }.reversed()
            return Int(String(trailingDigits))
        }

        func isVerseNumberMarker(_ node: [String: Any], style: String, verseNumber: Int?) -> Bool {
            if style == "v" { return true }
            guard let verseNumber,
                  let text = node["text"] as? String else { return false }
            return text.trimmingCharacters(in: .whitespacesAndNewlines) == String(verseNumber)
                && ((node["verseId"] != nil) || (node["verseID"] != nil) || (node["attrs"] as? [String: Any])?["sid"] != nil)
        }

        func integerValue(_ value: Any?) -> Int? {
            if let value = value as? Int { return value }
            if let value = value as? NSNumber { return value.intValue }
            if let value = value as? String {
                return Int(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix { $0.isNumber })
            }
            return nil
        }

        func flattenedText(_ value: Any) -> String {
            if let values = value as? [Any] { return values.map(flattenedText).joined() }
            guard let node = value as? [String: Any] else { return "" }
            return (node["text"] as? String ?? "") + flattenedText(node["items"] ?? node["children"] ?? [])
        }

        func headingKind(_ style: String) -> ScriptureHeadingKind {
            switch style { case "s2": .subsection; case "d": .psalmTitle; case "qa", "qac": .acrostic; default: .section }
        }
        func poetryIndent(_ style: String) -> Int { style == "q2" ? 2 : (style == "q3" || style == "qt" ? 3 : 1) }
    }
}
