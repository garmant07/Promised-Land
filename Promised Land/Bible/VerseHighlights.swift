import SwiftUI
import SwiftData

// MARK: - Palette (DESIGN_SPEC §8, a port of the HlPicker.dc.html script)

/// Highlight colours. Colours are stored as a "base" hex (no #, upper case); the colour that is
/// drawn is picked per theme at draw time. Highlighted words are always `ink`.
enum HighlightPalette {
    struct Preset: Identifiable, Equatable {
        let id: String
        let name: String
        let base: String
        let cream: String
        let clayAndNight: String
    }

    static let presets: [Preset] = [
        Preset(id: "wheat", name: "Wheat", base: "E9B949", cream: "F7D96B", clayAndNight: "FBEBCB"),
        Preset(id: "sage", name: "Sage", base: "9DB36A", cream: "BFD88C", clayAndNight: "DCE6C2"),
        Preset(id: "sky", name: "Sky", base: "6FB2C2", cream: "A9D4DE", clayAndNight: "D2E5EA"),
        Preset(id: "rose", name: "Rose", base: "E08A74", cream: "F2B3A6", clayAndNight: "F6D2C6"),
        Preset(id: "lavender", name: "Lavender", base: "A98BD1", cream: "D2BEEB", clayAndNight: "E3D8F2"),
    ]

    /// The 18-colour "make your own" grid, row by row.
    static let grid: [(name: String, hex: String)] = [
        ("Gold", "F2C94C"), ("Orange", "F2994A"), ("Coral", "EB6F5C"), ("Pink", "E57BA6"), ("Violet", "A77BD6"),
        ("Blue", "5B8DEF"), ("Teal", "4FB3BF"), ("Green", "6FBF73"), ("Olive", "A3A651"),
        ("Deep gold", "B8860B"), ("Rust", "C0612B"), ("Brick", "A63D32"), ("Plum", "A84B78"), ("Purple", "6E4BA6"),
        ("Navy", "2F5FB3"), ("Deep teal", "2C7F8A"), ("Forest", "3F8A4A"), ("Moss", "6E6F2A"),
    ]

    static let ink = "2B1A10"
    static let customLimit = 6
    static let minimumContrast = 7.0

    static func name(of base: String) -> String {
        let key = normalized(base)
        return presets.first { $0.base == key }?.name ?? grid.first { $0.hex == key }?.name ?? "Custom"
    }

    /// The colour drawn for a stored base colour in a theme.
    static func display(base: String, theme: ReaderTheme) -> String {
        let key = normalized(base)
        if let preset = presets.first(where: { $0.base == key }) {
            return theme == .cream ? preset.cream : preset.clayAndNight
        }
        return tuned(key, theme: theme)
    }

    /// A custom colour mixed with white (30% on Cream, 70% on Clay and Night), then lightened
    /// further until dark ink on it reaches 7:1.
    static func tuned(_ base: String, theme: ReaderTheme) -> String {
        var t = theme == .cream ? 0.3 : 0.7
        var colour = mix(base, "FFFFFF", t)
        while contrast(colour, ink) < minimumContrast && t < 0.95 {
            t += 0.03
            colour = mix(base, "FFFFFF", t)
        }
        return colour
    }

    static func normalized(_ hex: String) -> String { hex.trimmingCharacters(in: CharacterSet(charactersIn: "# ")).uppercased() }

    static func channels(_ hex: String) -> [Double] {
        let h = normalized(hex)
        guard h.count == 6 else { return [0, 0, 0] }
        return stride(from: 0, to: 6, by: 2).map { offset in
            let start = h.index(h.startIndex, offsetBy: offset)
            return Double(Int(h[start..<h.index(start, offsetBy: 2)], radix: 16) ?? 0)
        }
    }

    static func mix(_ a: String, _ b: String, _ t: Double) -> String {
        let x = channels(a), y = channels(b)
        return (0..<3).map { i in
            let value = Int((x[i] + (y[i] - x[i]) * t).rounded())
            return String(format: "%02X", min(255, max(0, value)))
        }.joined()
    }

    static func luminance(_ hex: String) -> Double {
        let c = channels(hex).map { value -> Double in
            let v = value / 255
            return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
    }

    static func contrast(_ a: String, _ b: String) -> Double {
        let x = luminance(a), y = luminance(b)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }
}

// MARK: - Settings stored on this device

/// The colour list lives in `@AppStorage` (small, device-only, no migration); the highlights
/// themselves are `VerseHighlight` records.
enum HighlightSettings {
    static let everyTranslation = "highlights.everyTranslation"
    static let hiddenPresets = "highlights.hiddenPresets"
    static let customColours = "highlights.customColours"

    static func list(_ raw: String) -> [String] {
        raw.split(separator: ",").map { HighlightPalette.normalized(String($0)) }.filter { $0.count == 6 }
    }

    static func raw(_ values: [String]) -> String { values.joined(separator: ",") }

    struct Swatch: Identifiable, Equatable {
        let base: String
        let name: String
        var id: String { base }
    }

    /// The colours in the verse menu: shown presets first, then the reader's own.
    static func menu(hiddenRaw: String, customRaw: String) -> [Swatch] {
        let hidden = Set(hiddenRaw.split(separator: ",").map(String.init))
        let presets = HighlightPalette.presets.filter { !hidden.contains($0.id) }.map { Swatch(base: $0.base, name: $0.name) }
        let own = list(customRaw).prefix(HighlightPalette.customLimit).map { Swatch(base: $0, name: HighlightPalette.name(of: $0)) }
        return presets + own
    }
}

// MARK: - Stored highlights

/// A verse highlight, saved with the translation it was made in. The base colour is stored;
/// the drawn colour depends on the theme.
@Model
final class VerseHighlight {
    var bookID: String = ""
    var chapter: Int = 0
    var verse: Int = 0
    var colorHex: String = ""
    var translation: String = ""
    var created: Date = Date.now

    init(bookID: String, chapter: Int, verse: Int, colorHex: String, translation: String, created: Date = .now) {
        self.bookID = bookID
        self.chapter = chapter
        self.verse = verse
        self.colorHex = colorHex
        self.translation = translation
        self.created = created
    }
}

@MainActor
enum HighlightStore {
    /// The base colour showing on each verse. On: the most recent highlight whatever the translation.
    /// Off: only highlights made in `translation`.
    static func visible(_ records: [VerseHighlight], translation: String, everyTranslation: Bool) -> [Int: String] {
        var newest: [Int: VerseHighlight] = [:]
        for record in records where everyTranslation || record.translation == translation {
            if let current = newest[record.verse], current.created >= record.created { continue }
            newest[record.verse] = record
        }
        return newest.mapValues(\.colorHex)
    }

    static func records(in context: ModelContext, bookID: String, chapter: Int) -> [VerseHighlight] {
        let descriptor = FetchDescriptor<VerseHighlight>(predicate: #Predicate { $0.bookID == bookID && $0.chapter == chapter })
        return (try? context.fetch(descriptor)) ?? []
    }

    /// Tap a colour: highlights the verse, or removes the highlight if that colour is already showing.
    /// Removing with the switch on clears the verse in every translation (otherwise an older
    /// highlight would show again); with it off, only this translation's highlight goes.
    @discardableResult
    static func toggle(in context: ModelContext, bookID: String, chapter: Int, verse: Int, colorHex: String,
                       translation: String, everyTranslation: Bool, now: Date = .now) throws -> [Int: String] {
        let colour = HighlightPalette.normalized(colorHex)
        let all = records(in: context, bookID: bookID, chapter: chapter)
        let showing = visible(all, translation: translation, everyTranslation: everyTranslation)[verse]
        let forVerse = all.filter { $0.verse == verse }
        if showing == colour {
            for record in forVerse where everyTranslation || record.translation == translation { context.delete(record) }
        } else if let mine = forVerse.first(where: { $0.translation == translation }) {
            mine.colorHex = colour
            mine.created = now
        } else {
            context.insert(VerseHighlight(bookID: bookID, chapter: chapter, verse: verse, colorHex: colour,
                                          translation: translation, created: now))
        }
        try context.save()
        return visible(records(in: context, bookID: bookID, chapter: chapter), translation: translation,
                       everyTranslation: everyTranslation)
    }
}

// MARK: - Copy and quote text

enum VerseQuote {
    /// "Genesis 1:3", or "Psalm 23:1" for the Psalms.
    static func reference(bookID: String, bookName: String, chapter: Int, verse: Int) -> String {
        "\(bookID == "psalms" ? "Psalm" : bookName) \(chapter):\(verse)"
    }

    /// What Copy puts on the clipboard: the verse, then "— John 3:16 ESV".
    static func copyText(verseText: String, reference: String, translation: String) -> String {
        "\(clean(verseText)) — \(reference) \(translation)"
    }

    static func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
    }
}
