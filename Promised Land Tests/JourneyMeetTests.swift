import Foundation
import Testing
@testable import Promised_Land

/// Stage 44, checkpoint A: the Meet cards, the two new optional fields, the visibility rules and the "seen" key.
@MainActor
struct JourneyMeetTests {
    private func paul() throws -> CharacterJourney { try #require(CharacterJourneys.journey(id: "paul")) }

    /// A throwaway preferences suite, so no test touches the real one.
    private func freshDefaults() throws -> UserDefaults {
        let name = "PromisedLand.MeetTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    // MARK: Decoding

    @Test func cardDecodesWithAndWithoutReferences() throws {
        let with = try JSONDecoder().decode(JourneyBiographyCard.self, from: Data(
            #"{"title":"T","text":"X","references":["Acts 22:3"],"sourceIDs":["S1"]}"#.utf8))
        #expect(with.references == ["Acts 22:3"])
        let without = try JSONDecoder().decode(JourneyBiographyCard.self, from: Data(
            #"{"title":"T","text":"X","sourceIDs":["S1"]}"#.utf8))
        #expect(without.references.isEmpty)
    }

    @Test func dateDecodesWithAndWithoutNote() throws {
        let with = try JSONDecoder().decode(JourneyDate.self, from: Data(#"{"label":"AD 51","approx":false,"note":"Fixed date"}"#.utf8))
        #expect(with.note == "Fixed date")
        let without = try JSONDecoder().decode(JourneyDate.self, from: Data(#"{"label":"AD 51","approx":true}"#.utf8))
        #expect(without.note == nil)
    }

    // MARK: Paul's content

    @Test func paulHasThreeCardsWithTheirSources() throws {
        let paul = try paul()
        #expect(paul.biography.map(\.title) == ["Between two worlds", "The turning point", "Why his letters matter"])
        #expect(paul.biography[0].references == ["Acts 22:3", "Acts 22:25–28", "Philippians 3:5", "Acts 13:9"])
        #expect(paul.biography[2].references.isEmpty)
        for card in paul.biography {
            let found = paul.sources(for: card.sourceIDs)
            #expect(found.count == card.sourceIDs.count, "\(card.title) cites a source that isn't in the file")
        }
        #expect(paul.sources(for: paul.biography[1].sourceIDs).map(\.id) == ["S4-2", "S6-5"])
        #expect(!paul.reviewed, "Paul stays a draft until Rome signs it off")
    }

    @Test func unknownAndRepeatedSourceIDsAreSkipped() throws {
        let paul = try paul()
        #expect(paul.sources(for: ["nope"]).isEmpty)
        #expect(paul.sources(for: ["S6-5", "S6-5"]).count == 1)
    }

    @Test func onlyPaulHasMeetCardsInDebug() {
        for journey in CharacterJourneys.all {
            #expect(journey.meetCards(showsDrafts: true).isEmpty == (journey.id != "paul"), "\(journey.id)")
        }
    }

    // MARK: Visibility

    @Test func releaseHidesUnreviewedMeetCardsAndDebugShowsThem() throws {
        var journey = try paul()
        #expect(journey.meetCards(showsDrafts: false).isEmpty)
        #expect(journey.meetCards(showsDrafts: true).count == 3)
        journey.reviewed = true
        #expect(journey.meetCards(showsDrafts: false).count == 3)
    }

    @Test func journeyWithoutCardsNeverOpensMeet() throws {
        let defaults = try freshDefaults()
        let ruth = try #require(CharacterJourneys.journey(id: "ruth"))
        #expect(!JourneyMeetSeen.shouldOpenAutomatically(ruth, in: defaults, showsDrafts: true))
    }

    // MARK: The seen key

    @Test func meetOpensOnceThenStaysClosed() throws {
        let defaults = try freshDefaults()
        let paul = try paul()
        #expect(JourneyMeetSeen.shouldOpenAutomatically(paul, in: defaults, showsDrafts: true))
        JourneyMeetSeen.mark("paul", in: defaults)
        #expect(!JourneyMeetSeen.shouldOpenAutomatically(paul, in: defaults, showsDrafts: true))
        #expect(JourneyMeetSeen.isSeen("paul", in: defaults))
        #expect(!JourneyMeetSeen.isSeen("ruth", in: defaults), "seen is remembered per journey")
    }

    @Test func markingKeepsEarlierJourneys() throws {
        let defaults = try freshDefaults()
        JourneyMeetSeen.mark("paul", in: defaults)
        JourneyMeetSeen.mark("moses", in: defaults)
        JourneyMeetSeen.mark("paul", in: defaults)
        #expect(JourneyMeetSeen.seen(in: defaults) == ["paul", "moses"])
    }

    @Test func resetClearsTheKey() throws {
        let defaults = try freshDefaults()
        JourneyMeetSeen.mark("paul", in: defaults)
        JourneyMeetSeen.reset(in: defaults)
        #expect(JourneyMeetSeen.seen(in: defaults).isEmpty)
        #expect(defaults.object(forKey: "journeys.meetSeen") == nil)
        #expect(StorageKeys.journeyMeetSeen == "journeys.meetSeen")
    }

    /// Reset progress in Settings must clear the key. It is private to the view, so check the source line is there.
    @Test func settingsResetClearsMeetSeen() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Promised Land/SettingsView.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let reset = try #require(source.range(of: "private func resetProgress()"))
        #expect(source[reset.upperBound...].prefix(900).contains("JourneyMeetSeen.reset()"))
    }

    @Test func sourcesCountLabel() {
        #expect(JourneySourcesInfo.countLabel(1) == "1 source")
        #expect(JourneySourcesInfo.countLabel(2) == "2 sources")
    }

    @Test func sourceDetailLeavesOutWhatIsMissing() throws {
        let paul = try paul()
        #expect(journeySourceDetail(try #require(paul.sources.first { $0.id == "S4-7" }))
                == "A Chronology of the Apostle Paul, 2nd ed. (teaching paper) (2003), p. 6–7")
        #expect(journeySourceDetail(try #require(paul.sources.first { $0.id == "S6-5" }))
                .hasSuffix("(IVP Academic, 2017), p. 5–7"))
    }
}
