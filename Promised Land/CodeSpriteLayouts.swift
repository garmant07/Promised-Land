import Foundation

extension SceneLayout {
    // Keep the source events for chapter cards. Only island art uses this substitution.
    func islandEvents(bookID: String, at stage: Int) -> [SceneEvent] {
        CodeSpriteLayouts.layout(for: bookID, source: self).events(at: stage)
    }
}

enum CodeSpriteLayouts {
    private static let landmarks: [String: (slot: String, sprite: CodeSprite)] = [
        "genesis": ("L", .life), "exodus": ("T", .mountain),
        "leviticus": ("T", .tabernacle), "numbers": ("SE", .serpent),
        "deuteronomy": ("NE", .stone), "joshua": ("AL", .altar),
        "judges": ("FM", .house), "ruth": ("SV", .sheaves),
        "1samuel": ("SH", .shiloh), "2samuel": ("CI", .citadel),
        "1kings": ("TE", .temple),
        "2kings": ("HO", .house), "1chronicles": ("RH", .house),
        "2chronicles": ("AL", .altar), "ezra": ("TE", .temple),
        "nehemiah": ("GA", .gate), "esther": ("KG", .gate),
        "job": ("HO", .house)
    ]

    static func layout(for bookID: String, source: SceneLayout) -> SceneLayout {
        guard let landmark = landmarks[bookID] else { return source }
        var events = source.events.map { event in
            let art = event.slot == landmark.slot ? landmark.sprite : softArt(event.sprite)
            // The final flock is drawn as one animal, at the horse's width.
            if bookID == "job", event.chapter == 42, event.slot == "FO", event.sprite == "obj_flock_4" {
                return SceneEvent(original: event, art: art, widthOverride: 0.0688)
            }
            return SceneEvent(original: event, art: art)
        }
        func decorate(_ art: CodeSprite, _ u: CGFloat, _ v: CGFloat) {
            events.insert(SceneEvent(decoration: art, chapter: source.chapters,
                                     slot: "extra-\(events.count)", u: u, v: v), at: events.count - 1)
        }
        switch bookID {
        case "ruth":
            decorate(.flowers, 0.10, 0.83)
            decorate(.grass, 0.40, 0.39)
            decorate(.bush, 0.88, 0.12)
            decorate(.pebbles, 0.64, 0.74)
            decorate(.grass, 0.95, 0.46)
            decorate(.flowers, 0.46, 0.14)
        case "judges":
            decorate(.bush, 0.60, 0.55)
            decorate(.flowers, 0.94, 0.65)
        default: break
        }
        // Some books finish on a different slot. Grow the landmark
        // in place after that event so the final chapter retains every original piece.
        if events.last?.slot != landmark.slot,
           let prior = events.last(where: { $0.slot == landmark.slot }) {
            events.append(SceneEvent(original: prior, art: landmark.sprite, finish: source.chapters))
        }
        return SceneLayout(book: source.book, chapters: source.chapters, events: events)
    }

    private static func softArt(_ name: String) -> CodeSprite {
        switch name {
        case "obj_camel", "obj_donkey", "obj_goat", "obj_ox", "obj_horse": return .animal
        case "obj_grain_sacks", "obj_esther_banquet_table": return .jars
        case "obj_esther_pavilion": return .tent
        case "obj_nehemiah_reading_platform", "obj_2chronicles_scaffold": return .field
        case "obj_2kings_chariot", "obj_1chronicles_cart": return .banner
        default: break
        }
        let parts = name.split(separator: "_")
        func has(_ words: String...) -> Bool { words.contains { parts.contains(Substring($0)) } }
        if has("water", "stream", "spring", "well", "basin", "sea") { return .water }
        if has("tree", "oak", "palm", "terebinth", "cedar") { return .tree }
        if has("burning", "campfire", "hearth", "altar") { return .campfire }
        if has("bush", "seedling", "sheepfold") { return .bush }
        if has("flowers", "butterflies") { return .flowers }
        if has("bird", "sheep", "flock") { return .animal }
        if has("banner", "pillar", "fence", "wall") { return .banner }
        if has("tent", "town", "house", "shade", "palace", "village", "tower") { return .tent }
        if has("lamp", "lampstand", "harp") { return .lamp }
        if has("jars", "basket", "bread", "winepress", "manna") { return .jars }
        if has("reeds", "sheaves") { return .reeds }
        if has("field", "floor", "terraces") { return .field }
        if has("grass") { return .grass }
        return .pebbles
    }
}

private extension SceneEvent {
    init(original: SceneEvent, art: CodeSprite, finish: Int? = nil, widthOverride: CGFloat? = nil) {
        chapter = finish ?? original.chapter
        action = finish == nil ? original.action : "grow"
        slot = original.slot
        sprite = art.rawValue
        u = original.u
        v = original.v
        width = widthOverride ?? original.width * (finish == nil ? 1 : 1.08)
        mirror = original.mirror
        shadowWidth = nil
        tall = nil
        caption = finish == nil ? original.caption : nil
    }

    init(decoration: CodeSprite, chapter: Int, slot: String, u: CGFloat, v: CGFloat) {
        self.chapter = chapter
        action = "add"
        self.slot = slot
        sprite = decoration.rawValue
        self.u = u
        self.v = v
        width = 0.09
        mirror = false
        shadowWidth = nil
        tall = false
        caption = nil
    }
}
