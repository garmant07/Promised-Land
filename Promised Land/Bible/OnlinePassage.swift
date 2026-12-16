import Foundation

/// API.Bible's JSON nodes preserve USFM styles without HTML layout guesses.
nonisolated struct ScriptureNode: Decodable {
    let name: String?
    let text: String?
    let attrs: [String: String]?
    let items: [ScriptureNode]?

    private enum CodingKeys: String, CodingKey { case name, text, attrs, items }
    private struct Attributes: Decodable { let style: String?; let number: String? }

    init(from decoder: Decoder) throws {
        let value = try decoder.container(keyedBy: CodingKeys.self)
        name = try value.decodeIfPresent(String.self, forKey: .name)
        text = try value.decodeIfPresent(String.self, forKey: .text)
        items = try value.decodeIfPresent([ScriptureNode].self, forKey: .items)
        let attributes = try value.decodeIfPresent(Attributes.self, forKey: .attrs)
        attrs = attributes.map { attributes in
            var result: [String: String] = [:]
            result["style"] = attributes.style
            result["number"] = attributes.number
            return result
        }
    }
}

nonisolated enum APIChapterContent: Decodable {
    case nodes([ScriptureNode])
    case plain(String)

    init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer()
        if let nodes = try? value.decode([ScriptureNode].self) { self = .nodes(nodes) }
        else { self = .plain(try value.decode(String.self)) }
    }

    var blocks: [PassageBlock] {
        switch self {
        case .plain(let text):
            return ChapterParser.verses(fromText: text).map {
                PassageBlock(kind: "p", runs: [.marker($0.number), .words($0.text)])
            }
        case .nodes(let nodes):
            return nodes.compactMap { node in
                guard node.name == "para" else { return nil }
                let style = node.attrs?["style"] ?? "p"
                guard let kind = OnlinePassage.kind(forStyle: style) else { return nil }
                return PassageBlock(kind: kind, runs: OnlinePassage.runs(node))
            }
        }
    }
}

nonisolated enum OnlinePassage {
    /// The reader's block kind for a USFM paragraph style, or nil for chapter labels that belong to the
    /// header. Translations use different styles for the same thing (NLT's Genesis 1 is `li1` and `pm`),
    /// so every body style is folded into the kinds the reader and `verses` know.
    static func kind(forStyle style: String) -> String? {
        switch style {
        case "cl", "cp": return nil
        case "q", "q1", "qm", "qm1": return "q1"
        case "q2", "qm2", "qr": return "q2"
        case "q3", "q4", "qm3", "qm4": return "q3"
        case "s1", "s2", "s3": return "s"
        case "ms1", "ms2": return "ms"
        case "pi1", "pi2", "pi3", "mi": return "pi"
        case "li", "li1", "li2", "li3", "li4", "lim", "lim1", "lim2", "lim3",
             "pm", "pmo", "pmc", "pmr", "pc", "po", "pr", "cls": return "p"
        default: return style
        }
    }

    /// Kinds that are headings or spacing, never Scripture words. Everything else counts as text.
    private static let nonText: Set<String> = ["s", "ms", "mr", "sr", "r", "sp", "d", "qa", "qc", "h", "colophon", "b"]

    static func runs(_ node: ScriptureNode, jesus: Bool = false, italic: Bool = false) -> [PassageRun] {
        let style = node.attrs?["style"]
        if node.name == "note" || ["f", "x"].contains(style ?? "") { return [] }
        if style == "v", let number = Int(node.attrs?["number"] ?? "") { return [.marker(number)] }
        let jesus = jesus || style == "wj"
        let italic = italic || style == "add"
        if let text = node.text {
            // CSB occasionally leaves USFM line-break markers in JSON text even with notes off.
            return [.words(text.replacingOccurrences(of: "#", with: ""), jesus: jesus, italic: italic)]
        }
        return (node.items ?? []).flatMap { runs($0, jesus: jesus, italic: italic) }
    }

    /// Flat verses are derived from the same runs the reader draws. Headings never count as words.
    static func verses(_ blocks: [PassageBlock]) -> [Verse] {
        var order: [Int] = []
        var texts: [Int: String] = [:]
        var current: Int?
        for block in blocks where !nonText.contains(block.kind) {
            if let current, !(texts[current] ?? "").hasSuffix(" ") { texts[current, default: ""] += " " }
            for run in block.runs {
                if let number = run.verse {
                    current = number
                    if texts[number] == nil { order.append(number); texts[number] = "" }
                }
                if let current, let text = run.displayedText { texts[current, default: ""] += text }
            }
        }
        return order.map { Verse(number: $0, text: (texts[$0] ?? "").split(whereSeparator: \.isWhitespace).joined(separator: " ")) }
    }
}

extension PassageRun {
    nonisolated static func marker(_ number: Int) -> Self {
        Self(verse: number, text: nil, italic: nil, wordsOfJesus: nil)
    }

    nonisolated static func words(_ text: String, jesus: Bool = false, italic: Bool = false) -> Self {
        Self(verse: nil, text: jesus || italic ? nil : text,
             italic: italic && !jesus ? text : nil, wordsOfJesus: jesus ? text : nil)
    }
}

/// A small HTML tree avoids treating headings, footnotes or verse numbers as Scripture words.
nonisolated final class ESVHTMLParser: NSObject, XMLParserDelegate {
    final class Node {
        let name: String
        let attrs: [String: String]
        var children: [Node] = []
        var text = ""
        init(_ name: String, _ attrs: [String: String] = [:]) { self.name = name; self.attrs = attrs }
        var classes: Set<String> { Set((attrs["class"] ?? "").split(separator: " ").map(String.init)) }
        var allText: String { text + children.map(\.allText).joined() }
    }

    private let root = Node("root")
    private var stack: [Node] = []

    static func blocks(_ html: String) throws -> [PassageBlock] {
        let delegate = ESVHTMLParser()
        delegate.stack = [delegate.root]
        var xml = html.replacingOccurrences(of: #"<(br|hr)(\s[^>]*?)?\s*/?>"#, with: "<$1$2/>", options: .regularExpression)
        let entities = ["nbsp": "&#160;", "ndash": "&#8211;", "mdash": "&#8212;", "lsquo": "&#8216;",
                        "rsquo": "&#8217;", "ldquo": "&#8220;", "rdquo": "&#8221;", "hellip": "&#8230;"]
        for (name, replacement) in entities { xml = xml.replacingOccurrences(of: "&\(name);", with: replacement) }
        let parser = XMLParser(data: Data(("<root>" + xml + "</root>").utf8))
        parser.delegate = delegate
        guard parser.parse() else { throw BibleError.unreadable }
        var result: [PassageBlock] = []
        func collect(_ node: Node) {
            if node.classes.contains("extra_text") || node.classes.contains("copyright") || node.classes.contains("footnotes") { return }
            let kind: String?
            if node.name == "h3" { kind = "s" }
            else if node.classes.contains("psalm-title") { kind = "d" }
            else if node.classes.contains("line") { kind = node.classes.contains("indent") ? "q2" : "q1" }
            else if node.name == "p" && !hasLines(node) { kind = "p" }
            else { kind = nil }
            if let kind {
                let runs = render(node)
                if !runs.isEmpty { result.append(PassageBlock(kind: kind, runs: runs)) }
            } else {
                for child in node.children { collect(child) }
            }
        }
        func hasLines(_ node: Node) -> Bool {
            node.children.contains { $0.classes.contains("line") || hasLines($0) }
        }
        func render(_ node: Node, jesus: Bool = false) -> [PassageRun] {
            if node.classes.contains("footnote") || node.name == "a" { return [] }
            if node.classes.contains("verse-num") || node.classes.contains("chapter-num") {
                let digits = node.allText.filter(\.isNumber)
                guard let number = Int(digits) else { return [] }
                // Chapter numerals stand for verse 1, regardless of the chapter number.
                return [.marker(node.classes.contains("chapter-num") ? 1 : number)]
            }
            let jesus = jesus || node.classes.contains("woc")
            var out: [PassageRun] = node.text.isEmpty ? [] : [.words(node.text, jesus: jesus)]
            for child in node.children { out += render(child, jesus: jesus) }
            return out
        }
        collect(delegate.root)
        guard !OnlinePassage.verses(result).isEmpty else { throw BibleError.unreadable }
        return result
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String]) {
        let node = Node(elementName, attributes)
        stack.last?.children.append(node)
        stack.append(node)
    }
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        // Text nodes retain order between nested spans (Jesus' words, divine names, verse numbers).
        let node = Node("text"); node.text = string
        stack.last?.children.append(node)
    }
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName: String?) {
        stack.removeLast()
    }
}
