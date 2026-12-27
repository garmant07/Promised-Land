import Foundation
import Testing
@testable import Promised_Land

/// The frozen record of the 13 journeys as they were before Stage 43 moved them into JSON files
/// (`Fixtures/JourneysBaseline.json`). It is never regenerated.
struct JourneyBaseline {
    struct Span: Decodable { let book: String; let from: Int; let to: Int }

    struct Stop: Decodable {
        let id: String
        let title: String
        let place: String
        let placeType: String
        let reference: String
        let happened: String
        let lookedLike: String
        let whyItMatters: String
        let source: String
        let reviewed: Bool
        let spans: [Span]
        /// "book#chapter", in order.
        let chapters: [String]
    }

    struct Journey: Decodable {
        let id: String
        let characterId: String
        let title: String
        let subtitle: String
        let rarity: String
        let reference: String
        let source: String
        let note: String
        let reviewed: Bool
        let unlockLine: String
        let unlockReference: String
        let order: Int
        let required: [Span]
        /// "book#chapter", in order.
        let requiredChapters: [String]
        let stops: [Stop]
    }

    private final class Resources {}

    /// In the same order as `CharacterJourneys.all` was before the move.
    static func load() throws -> [Journey] {
        let url = try #require(Bundle(for: Resources.self).url(forResource: "JourneysBaseline", withExtension: "json"))
        return try JSONDecoder().decode([Journey].self, from: Data(contentsOf: url))
    }

    static func keys(_ chapters: [(book: String, chapter: Int)]) -> [String] {
        chapters.map { "\($0.book)#\($0.chapter)" }
    }
}
