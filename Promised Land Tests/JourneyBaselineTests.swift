import Foundation
import Testing
@testable import Promised_Land

// PERMANENT. These tests protect what players have already earned, so they must never change.
// A journey ID that changes would celebrate its character a second time, and a required chapter that
// changes could lock a character someone already unlocked. Text, stops and stop order are allowed to
// change later; they are checked separately in `JourneyMoveStage43Tests`.
@MainActor
struct JourneyBaselineTests {
    @Test func journeyIDsAreUnchanged() throws {
        let baseline = try JourneyBaseline.load()
        #expect(baseline.count == 13)
        #expect(Set(CharacterJourneys.all.map(\.id)) == Set(baseline.map(\.id)))
        #expect(CharacterJourneys.all.count == baseline.count)
    }

    @Test func characterIDsAndRarityAreUnchanged() throws {
        for old in try JourneyBaseline.load() {
            let journey = try #require(CharacterJourneys.journey(id: old.id), "\(old.id) is missing")
            #expect(journey.characterId == old.characterId, "\(old.id) characterId")
            #expect(journey.rarity.rawValue == old.rarity, "\(old.id) rarity")
        }
        #expect(Set(PresetAccess.ids) == Set(try JourneyBaseline.load().map(\.characterId)))
    }

    /// Compared as a set, because Stage 45 may reorder the chapters.
    @Test func requiredChaptersAreTheSameSet() throws {
        for old in try JourneyBaseline.load() {
            let journey = try #require(CharacterJourneys.journey(id: old.id))
            let now = JourneyBaseline.keys(journey.requiredChapters)
            #expect(Set(now) == Set(old.requiredChapters), "\(old.id) required chapters")
            #expect(now.count == Set(now).count, "\(old.id) lists a chapter twice")
        }
    }

    /// Everyone who already celebrated a character has its journey ID saved in `characters.celebrated`.
    /// Those IDs must still name a journey, and finishing journeys must never produce an ID outside the old set.
    @Test func celebratedIDsStayValid() throws {
        let baseline = try JourneyBaseline.load()
        let celebrated = Set(baseline.map(\.id).joined(separator: ",").split(separator: ",").map(String.init))
        for id in celebrated { #expect(CharacterJourneys.journey(id: id) != nil, "\(id) no longer resolves") }
        // Someone who has read everything has every journey unlocked, and none is new to them.
        let unlockedNow = CharacterJourneys.all.filter { JourneyProgress.make($0) { _, _ in true }.isComplete }.map(\.id)
        #expect(unlockedNow.allSatisfy { celebrated.contains($0) })
        #expect(Set(unlockedNow) == celebrated)
    }

    /// Reading exactly the old required chapters still unlocks the journey, and one fewer does not.
    @Test func oldReadingStillUnlocksEachJourney() throws {
        for old in try JourneyBaseline.load() {
            let journey = try #require(CharacterJourneys.journey(id: old.id))
            let read = Set(old.requiredChapters)
            #expect(JourneyProgress.make(journey) { read.contains("\($0)#\($1)") }.isComplete, "\(old.id) should unlock")
            var short = read
            short.remove(old.requiredChapters[0])
            #expect(!JourneyProgress.make(journey) { short.contains("\($0)#\($1)") }.isComplete, "\(old.id) needs every chapter")
        }
    }
}
