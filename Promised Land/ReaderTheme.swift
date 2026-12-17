import SwiftUI
import UIKit

enum AppThemeChoice: String, CaseIterable, Identifiable {
    case system, cream, clay, night

    var id: String { rawValue }
    var title: String { self == .system ? "Match iPhone" : rawValue.capitalized }

    func resolved(for style: UIUserInterfaceStyle) -> ReaderTheme {
        switch self {
        case .system: style == .dark ? .night : .cream
        case .cream: .cream
        case .clay: .clay
        case .night: .night
        }
    }

    /// A missing key distinguishes an existing Cream user from a new installation.
    static func initializeDefault(in defaults: UserDefaults = AppPreferences.defaults) {
        guard defaults.object(forKey: ReaderSettings.theme) == nil else { return }
        defaults.set(defaults.bool(forKey: StorageKeys.hasOnboarded) ? cream.rawValue : system.rawValue,
                     forKey: ReaderSettings.theme)
    }
}

extension EnvironmentValues {
    @Entry var appTheme: ReaderTheme = .cream
}

enum ReaderTheme: String, CaseIterable, Identifiable {
    case cream
    case clay
    case night

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    /// Supporting copy in search banners, empty states and FirstTips.
    var detail: Color { Color(hex: detailHex) }
    var detailHex: String { switch self { case .cream: "5C4434"; case .clay: "F3E2D3"; case .night: "D6C3AA" } }
    static let sproutGroundHex = "EADCC2"
    static let tipsShadeHex = "2B170E"
    static let tipsGrowthHex = "8FA866"

    var page: Color { Color(hex: pageHex) }
    var card: Color { Color(hex: cardHex) }
    var chip: Color { Color(hex: chipHex) }
    var text: Color { Color(hex: textHex) }
    var secondary: Color { Color(hex: displaySecondaryHex) }
    var faded: Color { Color(hex: displayFadedHex) }
    var accent: Color { Color(hex: displayAccentHex) }

    var pageHex: String { switch self { case .cream: "F7EEDD"; case .clay: "8C5847"; case .night: "211710" } }
    var cardHex: String { switch self { case .cream: "FFF9EE"; case .clay: "7E4D3E"; case .night: "2E2118" } }
    var chipHex: String { switch self { case .cream: "EFE2C9"; case .clay: "7A4A3B"; case .night: "3A2A1F" } }
    var textHex: String { switch self { case .cream: "3B2417"; case .clay: "FBEFE2"; case .night: "F1E3CC" } }
    var secondaryHex: String { switch self { case .cream: "7A5A45"; case .clay: "EAD3C2"; case .night: "BFA88E" } }
    var fadedHex: String { switch self { case .cream: "A8957E"; case .clay: "D9B8A6"; case .night: "8C7864" } }
    var accentHex: String { switch self { case .cream: "A84A28"; case .clay: "FFDDC9"; case .night: "EBA07D" } }

    // Clay secondary and Cream faded remain display-adjusted to meet their contrast thresholds.
    var displaySecondaryHex: String { self == .clay ? textHex : secondaryHex }
    var displayAccentHex: String { accentHex }
    var displayFadedHex: String { self == .cream ? secondaryHex : fadedHex }

    /// Ink on a text-coloured fill: Done, All books and the selected segment.
    var onTextHex: String { switch self { case .cream: "FFF9EE"; case .clay: "3B2417"; case .night: "2B1A10" } }
    /// The reference field on the chapter sheet and Go to screen.
    var fieldHex: String { switch self { case .cream: "F3E8D4"; case .clay: "8C5847"; case .night: "33251B" } }
    /// Hairlines: field borders and the dividers between books in Go to.
    var lineHex: String { switch self { case .cream: "E6D7BB"; case .clay: "A87563"; case .night: "4A3628" } }

    /// Accent text or icons on a `chip` fill. Cream's accent is 4.46:1 on its chip, so it is a touch
    /// darker there; Clay and Night use the normal accent.
    var chipAccentHex: String { self == .cream ? "9E4423" : accentHex }
    var chipAccent: Color { Color(hex: chipAccentHex) }
    var onText: Color { Color(hex: onTextHex) }
    var field: Color { Color(hex: fieldHex) }
    var line: Color { Color(hex: lineHex) }
    /// The drop capital is large text, so the source accent (3:1 for large text) is used in every theme.
    var dropCap: Color { Color(hex: accentHex) }
    var colorScheme: ColorScheme { self == .cream ? .light : .dark }

    /// Cream → Clay → Night → Cream: the Library theme button and its label.
    var next: ReaderTheme {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }

    // Shared across themes (DESIGN_SPEC §1 and the Seed to Harvest tiles, stage 30 adds the rest).
    static let switchOnHex = "5F8A4A", switchOffHex = "D9C7A6"
    static let tileUnreadHex = "F3E8D4", tileReadHex = "DCE4BF", tileInkHex = "3B2417", tileBorderHex = "E2D2B4"
    static let bookMarkerHex = "E7B9A3"
}

/// Uses the app root's resolved theme, so Match iPhone also reaches sheets and system controls.
/// The status bar has dark icons on Cream and light icons on Clay and Night; the island keeps its sky rule.
/// Applied at the app root and on stacks and sheets that carry their own scheme.
struct ReaderAppearanceScheme: ViewModifier {
    @Environment(\.appTheme) private var theme
    func body(content: Content) -> some View {
        content.preferredColorScheme(IslandSkyStatusBar.scheme(
            showingIsland: IslandSkyState.shared.showingIsland, theme: theme))
    }
}

/// The home island's status bar follows its sky, not the theme: dark icons over a light sky, light icons
/// over a dark one. Today the sky is always the light sea colour. Every other screen keeps the theme rule.
enum IslandSkyStatusBar {
    /// The sky behind the status bar on the island (same value as `Earthy.sea`).
    static let skyHex = "BFD9DE"

    /// Dark icons when they read better than light ones on this background (the contrast crossover).
    static func prefersDarkIcons(backgroundHex: String) -> Bool {
        HighlightPalette.luminance(backgroundHex) > 0.179
    }

    static func scheme(showingIsland: Bool, theme: ReaderTheme, skyHex: String = skyHex) -> ColorScheme {
        guard showingIsland else { return theme.colorScheme }
        return prefersDarkIcons(backgroundHex: skyHex) ? .light : .dark
    }
}

/// Set by the home screen while the island itself is what's on screen, read by the app's colour scheme
/// (a nested `preferredColorScheme` can't beat the root one, so the root asks this instead).
@Observable
final class IslandSkyState {
    static let shared = IslandSkyState()
    var showingIsland = false
}

enum ReaderFontChoice: String, CaseIterable { case serif, sans }
enum ReaderTextLayout: String, CaseIterable { case paragraphs, verses }

struct ReaderRoute: Hashable {
    let reference: ChapterRef
    var verse: Int? = nil
    var note: String? = nil
}

/// Turns typed references ("John 3", "jn 3:16", "ps 23", "1 cor 13", "Song 2") into a place to go.
/// Book names and ids come from `BibleCatalog`; common abbreviations from the table below. Anything
/// else that is an unambiguous start of a book name ("deut", "philem") also works.
enum BibleReferenceParser {
    /// Common abbreviations (SBL style and everyday ones). Numbered books are written "1 cor";
    /// "1cor" and "1 cor." are normalised to that before lookup.
    static let abbreviations: [String: [String]] = [
        "genesis": ["gen", "ge", "gn"], "exodus": ["ex", "exod", "exo"], "leviticus": ["lev", "le", "lv"],
        "numbers": ["num", "nu", "nm", "nb"], "deuteronomy": ["deut", "dt", "deu"], "joshua": ["josh", "jos", "jsh"],
        "judges": ["judg", "jdg", "jg", "jdgs"], "ruth": ["ru", "rth"],
        "1samuel": ["1 sam", "1 sa", "1 sm"], "2samuel": ["2 sam", "2 sa", "2 sm"],
        "1kings": ["1 kgs", "1 ki", "1 kin"], "2kings": ["2 kgs", "2 ki", "2 kin"],
        "1chronicles": ["1 chr", "1 chron", "1 ch"], "2chronicles": ["2 chr", "2 chron", "2 ch"],
        "ezra": ["ezr"], "nehemiah": ["neh", "ne"], "esther": ["esth", "est", "es"], "job": ["jb"],
        "psalms": ["ps", "psa", "psalm", "pss", "psm"], "proverbs": ["prov", "pro", "prv", "pr"],
        "ecclesiastes": ["eccl", "ecc", "eccles", "qoh"],
        "songofsongs": ["song", "sos", "sg", "song of solomon", "canticles", "cant"],
        "isaiah": ["isa", "is"], "jeremiah": ["jer", "je", "jr"], "lamentations": ["lam", "la"],
        "ezekiel": ["ezek", "eze", "ezk"], "daniel": ["dan", "da", "dn"], "hosea": ["hos", "ho"],
        "joel": ["jl"], "amos": ["am"], "obadiah": ["obad", "ob"], "jonah": ["jon", "jnh"],
        "micah": ["mic", "mc"], "nahum": ["nah", "na"], "habakkuk": ["hab", "hb"], "zephaniah": ["zeph", "zep", "zp"],
        "haggai": ["hag", "hg"], "zechariah": ["zech", "zec", "zc"], "malachi": ["mal", "ml"],
        "matthew": ["matt", "mt", "mat"], "mark": ["mk", "mrk", "mar"], "luke": ["lk", "luk"],
        "john": ["jn", "jhn", "joh"], "acts": ["ac", "act"], "romans": ["rom", "ro", "rm"],
        "1corinthians": ["1 cor", "1 co"], "2corinthians": ["2 cor", "2 co"],
        "galatians": ["gal", "ga"], "ephesians": ["eph", "ephes"], "philippians": ["phil", "php", "pp"],
        "colossians": ["col", "co"], "1thessalonians": ["1 thess", "1 thes", "1 th"],
        "2thessalonians": ["2 thess", "2 thes", "2 th"], "1timothy": ["1 tim", "1 ti"], "2timothy": ["2 tim", "2 ti"],
        "titus": ["tit", "ti"], "philemon": ["philem", "phm", "pm"], "hebrews": ["heb"],
        "james": ["jas", "jm"], "1peter": ["1 pet", "1 pe", "1 pt"], "2peter": ["2 pet", "2 pe", "2 pt"],
        "1john": ["1 jn", "1 jhn", "1 jo"], "2john": ["2 jn", "2 jhn", "2 jo"], "3john": ["3 jn", "3 jhn", "3 jo"],
        "jude": ["jud", "jd"], "revelation": ["rev", "re", "rv", "revelations"]
    ]

    private static let aliases: [String: String] = {
        var result: [String: String] = [:]
        for book in BibleCatalog.books {
            result[normalize(book.name)] = book.id
            result[normalize(book.id)] = book.id
        }
        for (id, names) in abbreviations { names.forEach { result[normalize($0)] = id } }
        return result
    }()

    static func parse(_ input: String) -> ReaderRoute? {
        let cleaned = normalize(input)
        guard let match = cleaned.range(of: #"\s+(\d+)(?:\s*:\s*(\d+))?$"#, options: .regularExpression) else { return nil }
        let bookText = String(cleaned[..<match.lowerBound])
        let numbers = cleaned[match].filter { !$0.isWhitespace }.split(separator: ":")
        guard let id = bookID(for: bookText), let book = BibleCatalog.book(id: id),
              let chapter = Int(numbers[0]), book.chapterNumbers.contains(chapter) else { return nil }
        let verse = numbers.count == 2 ? Int(numbers[1]) : nil
        return ReaderRoute(reference: ChapterRef(bookID: id, chapter: chapter), verse: verse)
    }

    /// Recognizes a reference even when its chapter is outside the book; it must not become an online word search.
    static func isReference(_ input: String) -> Bool {
        let cleaned = normalize(input)
        guard let match = cleaned.range(of: #"\s+(\d+)(?:\s*:\s*(\d+))?$"#, options: .regularExpression) else { return false }
        return bookID(for: String(cleaned[..<match.lowerBound])) != nil
    }

    /// Resolve bounds using only a built-in chapter. Opening the route retains the reader's translation.
    static func resolved(_ input: String, translation: BibleTranslation) -> ReaderRoute? {
        guard var route = parse(input), let requested = route.verse else { return parse(input) }
        let localTranslation = translation.isBuiltIn ? translation : .asv
        guard let text = LocalBibleService.shared.cachedChapter(bookID: route.reference.bookID,
                                                                chapter: route.reference.chapter, translation: localTranslation),
              let last = text.verses.last?.number else { return route }
        if requested > last || requested < 1 {
            route.verse = requested > last ? last : 1
            let book = BibleCatalog.book(id: route.reference.bookID)
            let name = book?.id == "psalms" ? "Psalm" : book?.name ?? ""
            route.note = "\(name) \(route.reference.chapter) has \(last) verses"
        }
        return route
    }

    /// Exact name or abbreviation first, then a unique start of a book's name.
    static func bookID(for text: String) -> String? {
        let key = normalize(text)
        if let id = aliases[key] { return id }
        guard key.count >= 3 else { return nil }
        let matches = BibleCatalog.books.filter { normalize($0.name).hasPrefix(key) }
        return matches.count == 1 ? matches[0].id : nil
    }

    /// Lowercased, no dots, single spaces, and "1cor" → "1 cor".
    private static func normalize(_ value: String) -> String {
        var text = value.lowercased().replacingOccurrences(of: ".", with: " ")
        text = text.replacingOccurrences(of: #"^([123])\s*([a-z])"#, with: "$1 $2", options: .regularExpression)
        return text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
    }
}

enum BibleBookSection: CaseIterable, Identifiable {
    case law, history, poetry, majorProphets, minorProphets, gospels, historyNT, letters, prophecy
    var id: Self { self }
    var title: String { switch self { case .law: "The Law"; case .history, .historyNT: "History"; case .poetry: "Poetry & Wisdom"; case .majorProphets: "Major Prophets"; case .minorProphets: "Minor Prophets"; case .gospels: "Gospels"; case .letters: "Letters"; case .prophecy: "Prophecy" } }
    var testament: Testament { switch self { case .law, .history, .poetry, .majorProphets, .minorProphets: .old; default: .new } }
    var books: [Book] {
        let ranges: [BibleBookSection: Range<Int>] = [.law: 0..<5, .history: 5..<17, .poetry: 17..<22,
            .majorProphets: 22..<27, .minorProphets: 27..<39, .gospels: 39..<43, .historyNT: 43..<44,
            .letters: 44..<65, .prophecy: 65..<66]
        return ranges[self].map { Array(BibleCatalog.books[$0]) } ?? []
    }
}

enum ReaderFonts {
    static func ui(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name = switch weight {
        case .semibold, .bold: "BricolageGrotesque-SemiBold"
        case .heavy, .black: "BricolageGrotesque-ExtraBold"
        default: "BricolageGrotesque-Regular"
        }
        return .custom(name, fixedSize: size)
    }

    static func uiUIFont(_ size: CGFloat, weight: Font.Weight = .regular) -> UIFont {
        let name = switch weight {
        case .semibold, .bold: "BricolageGrotesque-SemiBold"
        case .heavy, .black: "BricolageGrotesque-ExtraBold"
        default: "BricolageGrotesque-Regular"
        }
        return UIFont(name: name, size: size) ?? .systemFont(ofSize: size, weight: .bold)
    }

    static func bible(_ size: CGFloat, choice: ReaderFontChoice, italic: Bool = false) -> Font {
        if choice == .sans { return .custom("BricolageGrotesque-Regular", fixedSize: size) }
        return .custom(italic ? "Literata18pt-Italic" : "Literata18pt-Regular", fixedSize: size)
    }

    static func bibleUIFont(_ size: CGFloat, choice: ReaderFontChoice, italic: Bool = false) -> UIFont {
        let name = choice == .sans ? "BricolageGrotesque-Regular" : (italic ? "Literata18pt-Italic" : "Literata18pt-Regular")
        return UIFont(name: name, size: size) ?? .systemFont(ofSize: size)
    }
}

struct ReaderSettings {
    static let theme = "reader.theme"
    static let size = "reader.textSize"
    static let font = "reader.font"
    static let layout = "reader.layout"
    static let verseNumbers = "reader.verseNumbers"
    static let headings = "reader.sectionHeadings"
    static let italics = "reader.suppliedWordItalics"
}

nonisolated enum ReaderContrast {
    static func ratio(_ foreground: String, _ background: String) -> Double {
        func luminance(_ hex: String) -> Double {
            let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            let value = UInt64(clean, radix: 16) ?? 0
            return [16, 8, 0].map { shift -> Double in
                let value = Double((value >> UInt64(shift)) & 255) / 255
                return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
            }.enumerated().reduce(0) { $0 + $1.element * [0.2126, 0.7152, 0.0722][$1.offset] }
        }
        let a = luminance(foreground), b = luminance(background)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
