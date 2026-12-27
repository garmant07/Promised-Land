import Foundation
import Testing
@testable import Promised_Land

/// Checks on the journey files themselves. These apply to every journey, now and when Paul's new stops arrive.
@MainActor
struct JourneyFileTests {
    private func contentURL(_ id: String) -> URL {
        // .../Promised-Land/Promised Land Tests/<this file> -> .../Promised-Land/Content/Journeys/<id>.json
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Content/Journeys/\(id).json")
    }

    private func appData(_ id: String) throws -> Data {
        try Data(contentsOf: #require(JourneyStore.url(for: id), "journey_\(id).json is not in the app"))
    }

    private func files() throws -> [JourneyFile] {
        try JourneyStore.journeyIDs.map { try JSONDecoder().decode(JourneyFile.self, from: appData($0)) }
    }

    @Test func everyFileLoads() {
        #expect(JourneyStore.journeys.count == JourneyStore.journeyIDs.count)
        #expect(CharacterJourneys.all.count == 13)
    }

    @Test func contentAndAppCopiesAreIdentical() throws {
        for id in JourneyStore.journeyIDs {
            let content = try Data(contentsOf: contentURL(id))
            #expect(content == (try appData(id)), "\(id).json differs from the app copy")
        }
    }

    @Test func idsAreUniqueAndFilesAgreeWithTheirNames() throws {
        let files = try files()
        #expect(Set(files.map(\.id)).count == files.count)
        #expect(Set(files.map(\.characterId)).count == files.count)
        #expect(Set(files.map(\.order)).count == files.count)
        let stopIDs = files.flatMap { $0.stops.map(\.id) }
        #expect(Set(stopIDs).count == stopIDs.count, "stop IDs must be unique across all journeys")
        #expect(files.map(\.id) == JourneyStore.journeyIDs)
    }

    @Test func schemaVersionIsOne() throws {
        for file in try files() { #expect(file.schemaVersion == 1, "\(file.id)") }
    }

    @Test func everyBookAndChapterExists() throws {
        for file in try files() {
            let spans = file.required + file.stops.flatMap(\.spans)
            #expect(!file.required.isEmpty, "\(file.id)")
            for span in spans { #expect(span.chapterSpan() != nil, "\(file.id): \(span.book) \(span.from ?? 0)-\(span.to ?? 0)") }
            // Each stop's chapters must be part of what the journey requires.
            let required = Set(try JourneyStore.journey(from: file).requiredChapters.map { "\($0.book)#\($0.chapter)" })
            for stop in try JourneyStore.journey(from: file).stops {
                for span in stop.spans { for ch in span.chapters { #expect(required.contains("\(span.bookID)#\(ch)"), "\(stop.id)") } }
            }
        }
    }

    @Test func sourceIDsNameASourceInTheSameFile() throws {
        for file in try files() {
            let known = Set(file.sources.map(\.id))
            #expect(known.count == file.sources.count, "\(file.id) repeats a source id")
            #expect(file.biography.count <= 3, "\(file.id) has more than 3 biography cards")
            var used = file.biography.flatMap(\.sourceIDs)
            for stop in file.stops {
                used += stop.sourceIDs + stop.context.flatMap(\.sourceIDs) + (stop.scholarsDiffer?.sourceIDs ?? [])
            }
            for id in used { #expect(known.contains(id), "\(file.id) uses unknown source \(id)") }
        }
    }

    @Test func lettersNameRealBooks() throws {
        for file in try files() {
            for stop in file.stops {
                for book in stop.letter?.books ?? [] { #expect(BibleCatalog.book(id: book) != nil, "\(stop.id): \(book)") }
            }
        }
    }

    /// `encouragement` may only appear inside a `letter`.
    @Test func encouragementOnlyInsideALetter() throws {
        func walk(_ value: Any, insideLetter: Bool, id: String) {
            if let dict = value as? [String: Any] {
                for (key, child) in dict {
                    if key == "encouragement" { #expect(insideLetter, "\(id) has encouragement outside a letter") }
                    walk(child, insideLetter: insideLetter || key == "letter", id: id)
                }
            } else if let list = value as? [Any] {
                for child in list { walk(child, insideLetter: insideLetter, id: id) }
            }
        }
        for id in JourneyStore.journeyIDs {
            walk(try JSONSerialization.jsonObject(with: appData(id)), insideLetter: false, id: id)
        }
    }

    // The checks above prove the files are sound. These prove the checks and the loader can fail.

    @Test func loaderRejectsBadFiles() throws {
        let sample = try #require(JSONSerialization.jsonObject(with: appData("ruth")) as? [String: Any])
        func load(overriding key: String, with value: Any) throws -> CharacterJourney {
            var file = sample
            file[key] = value
            return try JourneyStore.journey(from: JSONSerialization.data(withJSONObject: file))
        }
        _ = try JourneyStore.journey(from: JSONSerialization.data(withJSONObject: sample))
        #expect(throws: JourneyFileError.unsupportedSchema(2)) {
            try load(overriding: "schemaVersion", with: 2)
        }
        #expect(throws: JourneyFileError.unknownRarity("mythic")) {
            try load(overriding: "rarity", with: "mythic")
        }
        #expect(throws: JourneyFileError.badSpan(journey: "ruth")) {
            try load(overriding: "required", with: [["book": "ruth", "from": 1, "to": 40]])
        }
        #expect(throws: DecodingError.self) {
            try JourneyStore.journey(from: Data("{}".utf8))
        }
    }

    @Test func wholeBookSpanNeedsNoBounds() throws {
        let file = try JSONDecoder().decode(JourneySpanFile.self, from: Data(#"{"book":"daniel"}"#.utf8))
        #expect(file.chapterSpan() == ChapterSpan("daniel", 1...12))
        let half = try JSONDecoder().decode(JourneySpanFile.self, from: Data(#"{"book":"daniel","from":3}"#.utf8))
        #expect(half.chapterSpan() == nil)
    }

    /// Release hides unreviewed text exactly as before: every stop and journey is still a draft.
    @Test func releaseGatingStillHidesDrafts() {
        #expect(CharacterJourneys.all.allSatisfy { !$0.reviewed })
        let stops = CharacterJourneys.all.flatMap(\.stops)
        #expect(stops.allSatisfy { !$0.reviewed })
        #expect(stops.allSatisfy { ContentGate.isVisible($0) == ContentGate.showsDrafts })
        if !ContentGate.showsDrafts { #expect(ContentGate.visible(stops).isEmpty) }
        var reviewed = stops[0]
        reviewed.reviewed = true
        #expect(ContentGate.isVisible(reviewed))
    }
}
