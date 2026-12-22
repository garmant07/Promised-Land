import Foundation

extension SceneLayout {
    func islandEvents(bookID: String, at stage: Int) -> [SceneEvent] {
        CodeSpriteLayouts.layout(for: bookID, source: self).events(at: stage)
    }
}

enum CodeSpriteLayouts {
    // F1_0 through F1_8 belong to B1, and likewise for the other beds.
    // Only defer flowers whose bed is still ahead in this drawing pass.
    static func psalmDrawOrder(_ sorted: [SceneEvent]) -> [SceneEvent] {
        var remaining = Set(sorted.filter { $0.sprite == CodeSprite.field.rawValue }.map(\.slot))
        var pending: [String: [SceneEvent]] = [:]
        var result: [SceneEvent] = []
        for event in sorted {
            if event.sprite == CodeSprite.flowers.rawValue, event.slot.hasPrefix("F") {
                let bed = "B" + event.slot.dropFirst().prefix { $0 != "_" }
                if remaining.contains(bed) {
                    pending[bed, default: []].append(event)
                    continue
                }
            }
            result.append(event)
            if remaining.remove(event.slot) != nil {
                result.append(contentsOf: pending.removeValue(forKey: event.slot) ?? [])
            }
        }
        return result
    }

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

    private static let batchThree: [String: (slot: String, sprite: CodeSprite)] = [
        "psalms": ("TR", .terrace),
        "proverbs": ("WH", .house),
        "ecclesiastes": ("WE", .well),
        "songofsongs": ("GD", .garden),
        "isaiah": ("OS", .oasis),
        "jeremiah": ("HS", .house),
        "lamentations": ("HS", .ruinedHouse),
        "ezekiel": ("AL", .altar),
        "daniel": ("DG", .gate),
        "hosea": ("HH", .house),
        "joel": ("TF", .sheaves)
    ]

    static func chapterSprite(for bookID: String, event: SceneEvent) -> String {
        guard let landmark = batchThree[bookID] else { return event.sprite }
        return (event.slot == landmark.slot ? landmark.sprite : batchThreeSoftArt(event.sprite)).rawValue
    }

    // Landmark slots take precedence, including Joel's TF. Its copy is a field.
    private static func batchThreeSoftArt(_ name: String) -> CodeSprite {
        switch name {
        case "obj_apple_tree", "obj_ecclesiastes_almond_1", "obj_ecclesiastes_almond_2",
             "obj_ecclesiastes_almond_3", "obj_ecclesiastes_fig_1", "obj_ecclesiastes_fig_2",
             "obj_ecclesiastes_fig_3", "obj_ecclesiastes_oak_1", "obj_ecclesiastes_oak_2",
             "obj_ecclesiastes_oak_3", "obj_ecclesiastes_pomegranate_1", "obj_ecclesiastes_pomegranate_2",
             "obj_ecclesiastes_pomegranate_3", "obj_ezekiel_palm", "obj_hosea_fig",
             "obj_isaiah_palm_1", "obj_isaiah_palm_2", "obj_isaiah_palm_3",
             "obj_isaiah_willow_1", "obj_isaiah_willow_2", "obj_isaiah_willow_3",
             "obj_jeremiah_almond", "obj_job_tree_3", "obj_job_tree_4",
             "obj_joel_fig", "obj_lamentations_dead_tree", "obj_proverbs_tree_of_life",
             "obj_terebinth": return .tree
        case "obj_cistern_well", "obj_ecclesiastes_garden_pool", "obj_isaiah_river_0_0",
             "obj_isaiah_river_0_1", "obj_isaiah_river_0_2", "obj_isaiah_river_1_0",
             "obj_isaiah_river_1_1", "obj_isaiah_river_1_2", "obj_isaiah_river_2_0",
             "obj_isaiah_river_2_1", "obj_isaiah_river_2_2", "obj_isaiah_river_3_0",
             "obj_isaiah_river_3_1", "obj_isaiah_river_3_2", "obj_jeremiah_cistern",
             "obj_stream": return .water
        case "obj_daniel_kiln", "obj_hosea_oven": return .campfire
        case "obj_daniel_palace", "obj_ezekiel_house": return .tent
        case "obj_doves_rock", "obj_fox", "obj_gazelle",
             "obj_isaiah_wolf_lamb", "obj_sheep": return .animal
        case "obj_ecclesiastes_bread_table", "obj_ecclesiastes_pitcher_bowl", "obj_isaiah_potter",
             "obj_jeremiah_deeds_jar": return .jars
        case "obj_ecclesiastes_stone_pile", "obj_isaiah_corner", "obj_lamentations_rubble",
             "obj_pebbles", "obj_proverbs_ant_hill", "obj_rocks": return .pebbles
        case "obj_field_1", "obj_field_2", "obj_field_3",
             "obj_jeremiah_vineyard_1", "obj_jeremiah_vineyard_2", "obj_jeremiah_vineyard_3",
             "obj_psalms_garden_bed", "obj_vineyard_1", "obj_vineyard_2",
             "obj_vineyard_3", "obj_joel_threshing_floor": return .field
        case "obj_flower_bud", "obj_flower_purple", "obj_flower_seed",
             "obj_flower_sprout", "obj_flower_white", "obj_flowers",
             "obj_song_lily": return .flowers
        case "obj_grass": return .grass
        case "obj_lamentations_oil_lamp", "obj_proverbs_lamp": return .lamp
        case "obj_isaiah_stump", "obj_jeremiah_sheepfold", "obj_joel_vine",
             "obj_myrrh_bush", "obj_seedling": return .bush
        case "obj_isaiah_reed_1", "obj_isaiah_reed_2", "obj_isaiah_reed_3": return .reeds
        case "obj_ezekiel_wall", "obj_jeremiah_wall", "obj_lamentations_broken_wall": return .wallSegment
        case "obj_ezekiel_gate": return .softGate
        case "obj_ecclesiastes_threefold_cord": return .cord
        case "obj_harp": return .harp
        case "obj_isaiah_eagle": return .bird
        case "obj_isaiah_plough": return .plough
        case "obj_jeremiah_yoke": return .yoke
        case "obj_beehive": return .beehive
        case "obj_daniel_statue": return .statue
        case "obj_proverbs_distaff": return .distaff
        default: return softArt(name)
        }
    }

    static func layout(for bookID: String, source: SceneLayout) -> SceneLayout {
        let usesCodeCards = batchThree[bookID] != nil
        guard let landmark = batchThree[bookID] ?? landmarks[bookID] else { return source }
        var events = source.events.map { event in
            let art = event.slot == landmark.slot ? landmark.sprite
                : (usesCodeCards ? batchThreeSoftArt(event.sprite) : softArt(event.sprite))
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
        case "ecclesiastes":
            decorate(.grass, 0.93, 0.76)
        case "songofsongs":
            decorate(.flowers, 0.13, 0.57)
        case "lamentations":
            decorate(.bush, 0.88, 0.44)
        case "joel":
            decorate(.pebbles, 0.32, 0.89)
            decorate(.grass, 0.74, 0.69)
            decorate(.flowers, 0.12, 0.34)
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
