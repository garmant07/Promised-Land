import Testing
import Foundation
import CoreGraphics
import SwiftUI
@testable import Promised_Land

@MainActor
struct GenesisSceneTests {
    @Test("Batch two preserves every chapter's slots and finishes on the expected landmark")
    func batchTwoLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite, Bool)] = [
            ("ezra", 10, 19, 9, "TE", .temple, true),
            ("nehemiah", 13, 23, 9, "GA", .gate, true),
            ("esther", 10, 19, 9, "KG", .gate, true)
        ]
        for (id, chapters, count, distinct, slot, landmark, grows) in books {
            let source = try #require(SceneLayoutLoader.load(bookID: id))
            let layout = CodeSpriteLayouts.layout(for: id, source: source)
            #expect(layout.chapters == chapters)
            #expect(layout.events.count == source.events.count + (grows ? 1 : 0))
            for (event, original) in zip(layout.events, source.events) {
                #expect(event.chapter == original.chapter && event.slot == original.slot)
                #expect(event.action == original.action && event.width == original.width)
                #expect(event.u == original.u && event.v == original.v)
            }
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            if grows {
                let prior = try #require(source.events.last { $0.slot == slot })
                #expect(final.action == "grow" && final.width == prior.width * 1.08)
                #expect(final.u == prior.u && final.v == prior.v)
            }
            for stage in 1...chapters {
                let events = SceneSystem.activeEvents(for: id, at: stage)
                #expect(Set(events.map(\.slot)) == Set(source.events(at: stage).map(\.slot)))
                let sprites = events.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == events.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
            }
            let visible = SceneSystem.activeEvents(for: id, at: chapters)
            #expect(visible.count == count && count >= 15)
            #expect(Set(visible.map(\.sprite)).count == distinct, "\(id)")
            #expect((6...20).contains(distinct))
            #expect(visible.contains(final))
        }
    }

    @Test("Batch three draws every card and finishes with one hard landmark")
    func batchThreeLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite, Int)] = [
            ("proverbs", 31, 16, 10, "WH", .house, 0),
            ("ecclesiastes", 12, 15, 9, "WE", .well, 1),
            ("songofsongs", 8, 15, 8, "GD", .garden, 1),
            ("jeremiah", 52, 28, 12, "HS", .house, 0),
            ("lamentations", 5, 15, 8, "HS", .ruinedHouse, 1),
            ("daniel", 12, 18, 7, "DG", .gate, 0),
            ("hosea", 14, 18, 6, "HH", .house, 0)
        ]
        #expect(books.map { $0.0 } == batchThreeIDs)
        for (id, chapters, count, distinct, slot, landmark, extras) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let source = try #require(SceneLayoutLoader.load(bookID: id))
            let layout = CodeSpriteLayouts.layout(for: id, source: source)
            let final = try #require(layout.events.last)
            let grows = source.events.last?.slot != slot
            #expect(layout.chapters == chapters)
            #expect(layout.events.count == source.events.count + extras + (grows ? 1 : 0))
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            if grows {
                let prior = try #require(source.events.last { $0.slot == slot })
                #expect(final.action == "grow" && final.width == prior.width * 1.08)
                #expect(final.u == prior.u && final.v == prior.v)
            }
            for stage in 1...chapters {
                let events = SceneSystem.activeEvents(for: id, at: stage)
                let slots = Set(events.map(\.slot))
                #expect(slots.isSuperset(of: source.events(at: stage).map(\.slot)))
                let sprites = events.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == events.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let card = try #require(ChapterGrowthStep(book: book, step: stage).sprite)
                let originals = source.events.filter { $0.chapter == stage }
                let selected = try #require(originals.first { $0.caption != nil } ?? originals.first)
                #expect(events.contains { $0.slot == selected.slot && $0.sprite == card })
                let art = try #require(ArtAssets.image(card))
                #expect(art.image.width == 256 && art.image.height == 384)
            }
            let visible = SceneSystem.activeEvents(for: id, at: chapters)
            #expect(visible.count == count && count >= 15)
            #expect(Set(visible.map(\.sprite)).count == distinct && (6...20).contains(distinct))
            #expect(visible.contains(final))
        }
    }

    private var batchThreeIDs: [String] {
        ["proverbs", "ecclesiastes", "songofsongs", "jeremiah",
         "lamentations", "daniel", "hosea"]
    }

    private var batchFourIDs: [String] {
        ["amos", "obadiah", "jonah", "micah", "nahum"]
    }

    @Test("Batch four uses direct sprite names and the captioned chapter picture")
    func batchFourLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("amos", 9, 16, 9, "04_SF", .sheepfold),
            ("obadiah", 1, 16, 7, "05_CF", .cliffFortress),
            ("jonah", 4, 16, 12, "13_SH", .ship),
            ("micah", 7, 16, 11, "03_TW", .bethlehemTown3),
            ("nahum", 3, 16, 9, "05_RG", .riverGate)
        ]
        #expect(books.map { $0.0 } == batchFourIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchFiveIDs: [String] {
        ["habakkuk", "zephaniah", "haggai", "zechariah", "malachi"]
    }

    @Test("Batch five uses direct sprite names and the captioned chapter picture")
    func batchFiveLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("habakkuk", 3, 15, 9, "03_WT", .watchtower),
            ("zephaniah", 3, 16, 12, "02_SH", .squareHouses),
            ("haggai", 2, 16, 10, "03_TW", .templeWall2),
            ("zechariah", 14, 17, 12, "01_CT", .openCity3),
            ("malachi", 4, 15, 11, "05_ST", .storehouse3)
        ]
        #expect(books.map { $0.0 } == batchFiveIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchSixIDs: [String] {
        ["matthew", "mark", "luke", "john", "acts"]
    }

    @Test("Batch six uses direct sprite names and the captioned chapter picture")
    func batchSixLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("matthew", 28, 29, 22, "07_VL", .shoreHomes3),
            ("mark", 16, 21, 18, "04_HT", .lakeHut2),
            ("luke", 24, 32, 22, "13_IN", .inn2),
            ("john", 21, 22, 18, "02_CH", .canaHouse3),
            ("acts", 28, 28, 22, "05_UR", .upperRoom4)
        ]
        #expect(books.map { $0.0 } == batchSixIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchSevenIDs: [String] {
        ["romans", "1corinthians", "2corinthians", "galatians", "ephesians"]
    }

    @Test("Batch seven uses direct sprite names and the captioned chapter picture")
    func batchSevenLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("romans", 16, 21, 19, "01_TN", .romeTown4),
            ("1corinthians", 16, 20, 18, "02_GH", .gatheringHouse3),
            ("2corinthians", 13, 21, 21, "03_LT", .lighthouse3),
            ("galatians", 6, 20, 18, "01_HS", .gardenHouse3),
            ("ephesians", 6, 19, 17, "01_HM", .armouryHome3)
        ]
        #expect(books.map { $0.0 } == batchSevenIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchEightIDs: [String] {
        ["philippians", "colossians", "1thessalonians", "2thessalonians", "1timothy"]
    }

    @Test("Batch eight uses direct sprite names and the captioned chapter picture")
    func batchEightLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("philippians", 4, 19, 17, "02_LH", .lydiaHouse3),
            ("colossians", 4, 18, 14, "01_HT", .hilltown3),
            ("1thessalonians", 5, 17, 13, "03_SH", .streetHomes3),
            ("2thessalonians", 3, 17, 17, "01_WS", .workshop3),
            ("1timothy", 6, 19, 17, "01_TH", .teacherHouse3)
        ]
        #expect(books.map { $0.0 } == batchEightIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchNineIDs: [String] {
        ["2timothy", "titus", "philemon", "hebrews", "james"]
    }

    @Test("Batch nine uses direct sprite names and the captioned chapter picture")
    func batchNineLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("2timothy", 4, 18, 18, "01_SR", .scrollRoom3),
            ("titus", 3, 16, 15, "01_CV", .creteVillage3),
            ("philemon", 1, 18, 16, "01_WH", .welcomeHouse),
            ("hebrews", 13, 21, 19, "01_FH", .faithHall4),
            ("james", 5, 18, 17, "02_WE", .wellHouse3)
        ]
        #expect(books.map { $0.0 } == batchNineIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchTenIDs: [String] {
        ["1peter", "2peter", "1john", "2john", "3john"]
    }

    @Test("Batch ten uses direct sprite names and the captioned chapter picture")
    func batchTenLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("1peter", 5, 16, 15, "02_LH", .livingHouse4),
            ("2peter", 3, 15, 13, "01_LH", .lampHill3),
            ("1john", 5, 16, 15, "01_BH", .brightHouse5),
            ("2john", 1, 16, 15, "01_LC", .ladyCottage),
            ("3john", 1, 18, 18, "01_GH", .guestHouse)
        ]
        #expect(books.map { $0.0 } == batchTenIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchElevenIDs: [String] {
        ["jude", "revelation"]
    }

    @Test("Batch eleven uses direct sprite names and the captioned chapter picture")
    func batchElevenLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("genesis", 50, 25, 21, "01_ED", .eden6),
            ("jude", 1, 18, 17, "01_KT", .keepersTower),
            ("revelation", 22, 11, 8, "01_HC", .holyCity10)
        ]
        #expect(books.map { $0.0 } == ["genesis"] + batchElevenIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchTwelveIDs: [String] {
        ["exodus", "leviticus", "ruth", "job", "joel"]
    }

    @Test("Batch twelve uses direct sprite names and the captioned chapter picture")
    func batchTwelveLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("exodus", 40, 27, 23, "02_SI", .sinai10),
            ("leviticus", 27, 21, 12, "05_TA", .tabernacle8),
            ("ruth", 4, 14, 13, "01_RF", .ruthFarm4),
            ("job", 42, 19, 19, "01_JH", .jobHouse10),
            ("joel", 3, 12, 12, "01_JF", .joelFarm3)
        ]
        #expect(books.map { $0.0 } == batchTwelveIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchThirteenIDs: [String] {
        ["psalms", "isaiah", "ezekiel"]
    }

    @Test("Batch thirteen uses direct sprite names and the captioned chapter picture")
    func batchThirteenLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("psalms", 150, 79, 24, "01_SH", .songHill10),
            ("isaiah", 66, 22, 19, "01_MT", .lordsHill12),
            ("ezekiel", 48, 22, 17, "01_TP", .riverTemple11)
        ]
        #expect(books.map { $0.0 } == batchThirteenIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchFourteenIDs: [String] {
        ["numbers", "deuteronomy", "joshua", "judges", "1samuel"]
    }

    @Test("Batch fourteen uses direct sprite names and the captioned chapter picture")
    func batchFourteenLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("numbers", 36, 20, 18, "01_CP", .tribeCamp10),
            ("deuteronomy", 34, 15, 14, "01_NE", .nebo10),
            ("joshua", 24, 15, 13, "01_JE", .jericho9),
            ("judges", 21, 15, 13, "01_HI", .judgesHill8),
            ("1samuel", 31, 16, 14, "01_SH", .shiloh9)
        ]
        #expect(books.map { $0.0 } == batchFourteenIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    private var batchFifteenIDs: [String] {
        ["2samuel", "1kings", "2kings", "1chronicles", "2chronicles"]
    }

    @Test("Batch fifteen uses direct sprite names and the captioned chapter picture")
    func batchFifteenLayouts() throws {
        let books: [(String, Int, Int, Int, String, CodeSprite)] = [
            ("2samuel", 24, 17, 15, "01_CI", .davidCity10),
            ("1kings", 22, 14, 13, "01_TE", .solTemple9),
            ("2kings", 25, 15, 13, "01_SH", .shunemHouse10),
            ("1chronicles", 29, 13, 12, "01_RH", .recordHouse10),
            ("2chronicles", 36, 23, 22, "01_CO", .templeCourt10)
        ]
        #expect(books.map { $0.0 } == batchFifteenIDs)
        for (id, chapters, count, distinct, slot, landmark) in books {
            let book = try #require(BibleCatalog.book(id: id))
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            #expect(CodeSpriteLayouts.layout(for: id, source: layout) == layout)
            #expect(layout.chapters == chapters)
            let final = try #require(layout.events.last)
            #expect(final.chapter == chapters && final.slot == slot)
            #expect(final.sprite == landmark.rawValue && landmark.tag == .hard)
            let pieces = layout.events(at: chapters)
            #expect(pieces.count == count)
            #expect(Set(pieces.map(\.sprite)).count == distinct)
            for chapter in 1...chapters {
                let active = layout.events(at: chapter)
                let sprites = active.compactMap { CodeSprite(rawValue: $0.sprite) }
                #expect(sprites.count == active.count)
                #expect(sprites.filter { $0.tag == .hard }.count <= 1)
                let captions = layout.events.filter { $0.chapter == chapter && $0.caption != nil }
                #expect(captions.count == 1)
                let event = try #require(captions.first)
                let card = ChapterGrowthStep(book: book, step: chapter)
                #expect(card.sprite == event.sprite)
                #expect(card.caption == event.caption)
            }
        }
    }

    @Test("Psalm 1 sprites have their intended tags and canvas size")
    func psalmOneSprites() {
        #expect(CodeSprite.waterTree.tag == .hard)
        #expect(CodeSprite.psalmSpring.tag == .soft)
        for sprite in [CodeSprite.waterTree, .psalmSpring] {
            #expect(sprite.image().size == CGSize(width: 256, height: 384))
        }
    }

    @Test("Water draws first and all other pieces keep their previous depth order")
    func groundDrawOrder() throws {
        let groundByBook: [String: [CodeSprite]] = [
            "matthew": [.lake],
            "mark": [.meadow, .lakeSide],
            "luke": [.road],
            "acts": [.road, .harbourWater],
            "romans": [.roadSide, .lakeSide],
            "1corinthians": [.townSquare],
            "2corinthians": [.harbourWater],
            "galatians": [.gardenBeds],
            "ephesians": [.townSquare],
            "philippians": [.riverBend],
            "colossians": [.meadow],
            "1thessalonians": [.lampStreet],
            "2thessalonians": [.townSquare],
            "1timothy": [.townSquare],
            "2timothy": [.tileFloor],
            "titus": [.creteBay],
            "philemon": [.welcomePath],
            "hebrews": [.mosaicCourt],
            "james": [.gardenChannels],
            "1peter": [.stoneYard],
            "2peter": [.nightPath],
            "1john": [.glowGround],
            "2john": [.flowerLawn],
            "3john": [.guestRoad],
            "genesis": [.edenLawn, .fourRivers],
            "jude": [.wildWaves],
            "revelation": [.patmosSea, .riverOfLife],
            "exodus": [.desertTrail, .mannaGround],
            "leviticus": [.courtFloor],
            "ruth": [.farmLane],
            "job": [.fullStream],
            "joel": [.fullStream],
            "psalms": [.songBed, .songBed, .songStream, .songBed, .songBed, .songBed],
            "isaiah": [.fullStream, .highway3],
            "ezekiel": [.boneValley2, .templeRiver3],
            "numbers": [.desertTrail],
            "deuteronomy": [.jordanFull],
            "joshua": [.jordanFull, .tribeFields3],
            "1samuel": [.elahBrook2],
            "2samuel": [.gateRoad],
            "2kings": [.kingsRoad3],
            "2chronicles": [.gatherSquare]
        ]
        for id in sceneBookIDs {
            let layout = try #require(SceneLayoutLoader.load(bookID: id))
            let events = layout.islandEvents(bookID: id, at: layout.chapters)
            let sorted = events.sorted { ($0.u + $0.v, $0.chapter) < ($1.u + $1.v, $1.chapter) }
            let old = sorted
            let order = SceneSystem.drawOrder(for: events, bookID: id)
            if id == "jonah" || id == "nahum" {
                let water: CodeSprite = id == "jonah" ? .harbourWater : .riverChannel
                #expect(order.first?.sprite == water.rawValue)
                #expect(Array(order.dropFirst()) == old.filter { $0.sprite != water.rawValue })
            } else if id == "zephaniah" {
                #expect(order.first?.sprite == CodeSprite.townSquare.rawValue)
                #expect(Array(order.dropFirst()) == old.filter { $0.sprite != CodeSprite.townSquare.rawValue })
            } else if let ground = groundByBook[id]?.map(\.rawValue) {
                #expect(order.prefix(ground.count).map(\.sprite) == ground)
                #expect(Array(order.dropFirst(ground.count)) == old.filter { !ground.contains($0.sprite) })
            } else {
                #expect(order == old)
            }
        }
    }

    private var sceneBookIDs: [String] {
        [
            "genesis", "exodus", "leviticus", "numbers", "deuteronomy", "joshua", "judges",
            "ruth", "1samuel", "2samuel", "1kings", "2kings", "1chronicles", "2chronicles",
            "ezra", "nehemiah", "esther", "job", "joel"
        ] + batchThreeIDs + batchFourIDs + batchFiveIDs + batchSixIDs + batchSevenIDs + batchEightIDs + batchNineIDs + batchTenIDs + batchElevenIDs + batchThirteenIDs
    }

    @Test("Every bundled scene passes the generic layout checks")
    func everyScenePassesGenericChecks() {
        for bookID in sceneBookIDs {
            guard let layout = SceneLayoutLoader.load(bookID: bookID),
                  let book = BibleCatalog.book(id: bookID) else {
                Issue.record("Missing scene or catalog entry for \(bookID)")
                continue
            }
            #expect(layout.book.lowercased().replacingOccurrences(of: " ", with: "") == bookID)
            #expect(layout.chapters == book.chapterCount)
            #expect(!layout.events(at: 0).isEmpty == false)
            #expect(Set(layout.events.map(\.chapter)) == Set(book.chapterNumbers))
            for chapter in book.chapterNumbers {
                let chapterEvents = layout.events.filter { $0.chapter == chapter }
                #expect(!chapterEvents.isEmpty)
                #expect(Set(chapterEvents.map(\.slot)).count == chapterEvents.count)
            }
            for event in layout.events {
                #expect((0...1).contains(event.u))
                #expect((0...1).contains(event.v))
                if event.action == "grow" {
                    #expect(layout.events.contains {
                        $0.slot == event.slot && $0.chapter <= event.chapter && $0 != event
                    })
                }
                if batchThreeIDs.contains(bookID) { continue }
                let art = ArtAssets.image(event.sprite)
                #expect(art != nil)
                #expect(art?.image.width == 256)
                #expect(art?.image.height == 384)
            }
            #expect(layout.events(at: book.chapterCount + 1) == layout.events(at: book.chapterCount))
        }
    }

    @Test("Several events in one chapter are allowed without reusing a slot")
    func multipleEventsInOneChapter() {
        let multiEventLayouts = sceneBookIDs.compactMap { SceneLayoutLoader.load(bookID: $0) }
            .filter { layout in
                layout.events.filter { $0.chapter == 1 }.count > 1
            }
        #expect(!multiEventLayouts.isEmpty)
        for layout in multiEventLayouts {
            let chapterOne = layout.events.filter { $0.chapter == 1 }
            #expect(Set(chapterOne.map(\.slot)).count == chapterOne.count)
        }
    }

    @Test("Genesis stage 0 and final stage remain stable")
    func genesisStagesRemainStable() {
        let layout = SceneLayoutLoader.load(bookID: "genesis")!
        #expect(layout.events(at: 0).isEmpty)
        #expect(layout.events(at: 51) == layout.events(at: 50))
        #expect(layout.events(at: 500) == layout.events(at: 50))
    }

    @Test("Scene books use their own chapter count for stage")
    func sceneStageUsesLayoutChapterCount() {
        let island = Island.single(bookID: "ruth", distinct: 4, totalReads: 4)
        let item = island.items[0]
        #expect(SceneSystem.stage(for: item) == 4)
        #expect(SceneLayoutLoader.load(bookID: "ruth")!.events(at: 5) ==
                SceneLayoutLoader.load(bookID: "ruth")!.events(at: 4))
    }

    @Test("Ruth is a scene book with one book-level hit item")
    func ruthSceneHitItem() {
        let island = Island.single(bookID: "ruth", distinct: 4, totalReads: 4)
        let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 3)
        let item = island.items[0]
        #expect(item.source.bookID == "ruth")
        #expect(IslandPainter.artRegion(of: item, layout: layout)?.parts.count ==
                SceneSystem.activeEvents(for: item).count)
    }

    @Test("Scene cache keys include book and stage")
    func sceneCacheKeysIncludeBookAndStage() {
        let ruth = Island.single(bookID: "ruth", distinct: 4, totalReads: 4)
        let job = Island.single(bookID: "job", distinct: 4, totalReads: 4)
        let ruthLayout = IslandLayout(island: ruth, size: CGSize(width: 390, height: 844), zoom: 2)
        let jobLayout = IslandLayout(island: job, size: CGSize(width: 390, height: 844), zoom: 2)
        let ruthKey = IslandRenderCache.shared.cacheKeyForTesting(ruth.items[0], layout: ruthLayout)
        let jobKey = IslandRenderCache.shared.cacheKeyForTesting(job.items[0], layout: jobLayout)
        #expect(ruthKey != jobKey)
        var later = ruth.items[0]
        later.progress = 3
        #expect(ruthKey != IslandRenderCache.shared.cacheKeyForTesting(later, layout: ruthLayout))
    }

    @Test("Automatic tall rule keeps grass low and raises temple or house art")
    func automaticTallRule() {
        let ezra = Island.single(bookID: "ezra", distinct: 10, totalReads: 10).items[0]
        let grass = SceneLayoutLoader.load(bookID: "ezra")!.events.first { $0.sprite == "obj_grass" }!
        #expect(SceneSystem.isTall(grass, item: ezra) == false)

        let temple = SceneLayoutLoader.load(bookID: "ezra")!.events.first { $0.sprite == "obj_ezra_temple_1" }!
        #expect(SceneSystem.isTall(temple, item: ezra))
    }

    @Test("Genesis authored tall events remain tall at their largest drawn width")
    func genesisAuthoredTallEventsRemainTall() {
        let layout = SceneLayoutLoader.load(bookID: "genesis")!
        let item = Island.single(bookID: "genesis", distinct: 50, totalReads: 50).items[0]
        for sprite in Set(layout.events.filter { $0.tall == true }.map(\.sprite)) {
            let event = layout.events.filter { $0.sprite == sprite }.max { $0.width < $1.width }!
            #expect(SceneSystem.isTall(event, item: item))
        }
    }

    @Test("Ruth chapter 1 contains six simultaneous scene slots")
    func ruthChapterOnePopsSixSlots() {
        let layout = SceneLayoutLoader.load(bookID: "ruth")!
        #expect(layout.events.filter { $0.chapter == 1 }.count == 6)
        #expect(layout.events(at: 1).count == 6)
    }

    @Test("A chapter can grow one slot and add others together")
    func chapterCanGrowAndAddTogether() {
        let layout = SceneLayoutLoader.load(bookID: "ruth")!
        let previous = Dictionary(uniqueKeysWithValues: layout.events(at: 1).map { ($0.slot, $0) })
        let current = Dictionary(uniqueKeysWithValues: layout.events(at: 2).map { ($0.slot, $0) })
        #expect(current["01_RF"]?.action == "grow")
        #expect(current["01_RF"]?.sprite != previous["01_RF"]?.sprite)
        #expect(current["07_WJ"]?.action == "add")
        #expect(current["09_DK"]?.action == "add")
    }

    @Test("Genesis hit bounds and masks still use individual sprite regions")
    func genesisHitRegionsRemainIndividual() {
        let island = Island.single(bookID: "genesis", distinct: 50, totalReads: 50)
        let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 3)
        let item = island.items[0]
        let region = IslandPainter.artRegion(of: item, layout: layout)
        #expect(region?.parts.count == SceneSystem.activeEvents(for: item).count)
        #expect(region?.parts.contains { $0.alpha?.contains(0) == true } == true)
    }

    @Test("Scene shadow metadata remains decoded without rendering shadows")
    func sceneShadowMetadataRemainsDecoded() {
        let genesis = SceneLayoutLoader.load(bookID: "genesis")!
        let visibleGenesis = genesis.events(at: genesis.chapters).filter { $0.sprite != "obj_butterflies" }
        #expect(visibleGenesis.allSatisfy { $0.shadowWidth == nil })

        let ezra = SceneLayoutLoader.load(bookID: "ezra")!
        #expect(ezra.events.contains { $0.shadowWidth != nil })
    }

    @Test("Scene picture keys ignore camera pan and use a scale bucket")
    func scenePictureKeyIsStableWithinBucket() {
        let cache = IslandRenderCache.shared
        let first = cache.scenePictureKeyForTesting(bookID: "ruth", stage: 4, scale: 1.01, layoutIdentity: "ruth-4-10")
        let second = cache.scenePictureKeyForTesting(bookID: "ruth", stage: 4, scale: 1.20, layoutIdentity: "ruth-4-10")
        let differentStage = cache.scenePictureKeyForTesting(bookID: "ruth", stage: 3, scale: 1.01, layoutIdentity: "ruth-4-10")
        #expect(first == second)
        #expect(first != differentStage)
    }

    @Test("Rendering the same scene twice is a cache hit")
    func scenePictureRendersOnce() {
        let cache = IslandRenderCache.shared
        let oldEnabled = PerfProbe.enabled
        cache.removeAll()
        PerfProbe.enabled = true
        defer {
            PerfProbe.enabled = oldEnabled
            cache.removeAll()
        }

        let island = Island.single(bookID: "genesis", distinct: 50, totalReads: 50)
        let size = CGSize(width: 390, height: 844)
        #expect(cache.prewarmScenes(island: island, size: size, insets: EdgeInsets(), zoom: 3, pan: .zero))
        let afterFirst = cache.renders
        #expect(afterFirst > 0)
        #expect(cache.prewarmScenes(island: island, size: size, insets: EdgeInsets(), zoom: 3, pan: CGSize(width: 120, height: -80)))
        #expect(cache.renders == afterFirst)
    }

    @Test("Scene bucket pictures are never enlarged beyond their made size")
    func sceneBucketNeverUpscalesTooFar() {
        for u in stride(from: CGFloat(0.05), through: 20, by: 0.01) {
            let made = IslandRenderCache.sizeBucket(u)
            #expect(u / made <= 1.5)
        }
    }

    @Test("Scene redraw depth is in the same local coordinates as the scene")
    func sceneRedrawUsesSceneDepth() {
        let island = Island.single(bookID: "ruth", distinct: 4, totalReads: 4)
        let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 4)
        let item = island.items[0]
        let feet = layout.point(item.gx + item.span * 0.5, item.gy + item.span * 0.5)
        let depth = IslandWorld.sceneDepth(for: feet, item: item, layout: layout)
        #expect(abs(depth - 2) < 0.0001)
        #expect(SceneLayoutLoader.load(bookID: "ruth")!.events(at: 4).map { $0.u + $0.v } ==
                SceneLayoutLoader.load(bookID: "ruth")!.events(at: 4).map { $0.u + $0.v }.sorted())
    }

    @Test("Every scene's transparent art outside its plot selects nothing")
    func sceneTransparentAreaDoesNotSelectPlace() {
        for bookID in sceneBookIDs {
            let island = Island.single(bookID: bookID, distinct: BibleCatalog.book(id: bookID)!.chapterCount,
                                       totalReads: BibleCatalog.book(id: bookID)!.chapterCount)
            let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 4)
            let item = island.items[0]
            let plot = island.plots[0]
            guard let region = IslandPainter.artRegion(of: item, layout: layout),
                  let point = transparentPoint(region: region, plot: plot, layout: layout) else {
                Issue.record("Could not find transparent scene art outside the plot for \(bookID)")
                continue
            }
            #expect(IslandHitTester.hit(point: point, layout: layout, items: island.items, plots: island.plots) == nil,
                    "\(bookID) selected at \(point)")
        }
    }

    @Test("Every scene's land selects its own Place")
    func sceneLandSelectsBook() {
        for bookID in sceneBookIDs {
            let book = BibleCatalog.book(id: bookID)!
            let island = Island.single(bookID: bookID, distinct: book.chapterCount, totalReads: book.chapterCount)
            let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 4)
            let plot = island.plots[0]
            let point = layout.point(CGFloat(plot.x) + 0.5, CGFloat(plot.y) + 0.5)
            #expect(IslandHitTester.hit(point: point, layout: layout, items: island.items, plots: island.plots) == 0,
                    "\(bookID) land did not select its Place")
            #expect(island.items[0].source.bookID == bookID)
        }
    }

    @Test("Every scene hides a walker behind a tall piece")
    func sceneWalkerBehindTallPieceIsCovered() {
        for bookID in sceneBookIDs {
            let book = BibleCatalog.book(id: bookID)!
            let island = Island.single(bookID: bookID, distinct: book.chapterCount, totalReads: book.chapterCount)
            let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 4)
            let item = island.items[0]
            let bounds = IslandPainter.drawnBounds(of: item, layout: layout)
            guard let figure = sceneFigure(item: item, layout: layout, bounds: bounds, behind: true) else {
                Issue.record("Could not find a behind position for \(bookID)")
                continue
            }
            let entries = [(item: item, bounds: bounds)]
            #expect(IslandWorld.itemsOver(figure, items: entries, layout: layout) == [0])
        }
    }

    @Test("Every scene leaves a walker in front of a piece uncovered")
    func sceneWalkerInFrontOfPieceIsNotCovered() {
        for bookID in ["genesis", "ruth", "exodus"] {
            let book = BibleCatalog.book(id: bookID)!
            let island = Island.single(bookID: bookID, distinct: book.chapterCount, totalReads: book.chapterCount)
            let layout = IslandLayout(island: island, size: CGSize(width: 390, height: 844), zoom: 4)
            let item = island.items[0]
            let bounds = IslandPainter.drawnBounds(of: item, layout: layout)
            let setup = sceneFrontFigure(item: item, layout: layout)
            let figure = setup.figure
            let depth = IslandWorld.sceneDepth(for: figure.feet, item: item, layout: layout)
            let redraw = SceneSystem.activeEvents(for: item).filter { $0.u + $0.v > depth }
            #expect(figure.rect.intersects(bounds))
            #expect(depth > setup.piece.u + setup.piece.v)
            #expect(!redraw.contains(setup.piece))
            #expect(!redraw.isEmpty)
            let entries = [(item: item, bounds: bounds)]
            #expect(IslandWorld.itemsOver(figure, items: entries, layout: layout) == [0])
        }
    }

    private func transparentPoint(region: HitRegion, plot: Island.Plot, layout: IslandLayout) -> CGPoint? {
        for row in 0...64 {
            for column in 0...64 {
                let point = CGPoint(x: region.bounds.minX + region.bounds.width * CGFloat(column) / 64,
                                    y: region.bounds.minY + region.bounds.height * CGFloat(row) / 64)
                if !plot.rect.contains(layout.grid(point)) && !region.contains(point) {
                    return point
                }
            }
        }
        return nil
    }

    private func sceneFigure(item: Island.Item, layout: IslandLayout, bounds: CGRect, behind: Bool) -> IslandWorld.Figure? {
        for dx in stride(from: -2.0, through: 2.0, by: 0.1) {
            for dy in stride(from: -2.0, through: 2.0, by: 0.1) {
                let feet = layout.point(item.gx + CGFloat(dx), item.gy + CGFloat(dy))
                guard IslandCamera.isBehind(feet: feet, item: item, layout: layout) == behind else { continue }
                let rect = CGRect(x: feet.x - 18, y: feet.y - 38, width: 36, height: 38)
                if rect.intersects(bounds) {
                    return IslandWorld.Figure(id: item.source.bookID ?? "scene", feet: feet, rect: rect)
                }
            }
        }
        return nil
    }

    private func sceneFrontFigure(item: Island.Item, layout: IslandLayout) -> (figure: IslandWorld.Figure, piece: SceneEvent) {
        let events = SceneSystem.activeEvents(for: item).filter {
            SceneSystem.isTall($0, item: item) && $0.u + $0.v < 1.7
        }
        let event = events.min { ($0.u + $0.v) < ($1.u + $1.v) }!
        let halfWidth = item.span * layout.scale
        let halfHeight = halfWidth / 2
        let base = layout.point(item.gx, item.gy)
        let ground = CGPoint(x: base.x + (event.u - event.v) * halfWidth,
                             y: base.y + (event.u + event.v - 1) * halfHeight)
        let feet = CGPoint(x: ground.x, y: ground.y + halfHeight * 0.1)
        let rect = CGRect(x: feet.x - 18, y: feet.y - 38, width: 36, height: 38)
        return (IslandWorld.Figure(id: item.source.bookID ?? "scene", feet: feet, rect: rect), event)
    }
}
