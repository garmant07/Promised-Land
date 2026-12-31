import Foundation
import Testing
@testable import Promised_Land

// STAGE 43 ONLY. These compare the JSON files with the Swift literals they replaced: stop IDs, stop order,
// the ordered required list and every word of text. Stages 45–46 may update them on purpose when Paul's
// new stops and the reordered chapters arrive. The permanent checks are in `JourneyBaselineTests`.
@MainActor
struct JourneyMoveStage43Tests {
    @Test func listOrderIsUnchanged() throws {
        #expect(CharacterJourneys.all.map(\.id) == (try JourneyBaseline.load().map(\.id)))
    }

    @Test func requiredChaptersAreInTheSameOrder() throws {
        for old in try JourneyBaseline.load() {
            let journey = try #require(CharacterJourneys.journey(id: old.id))
            #expect(JourneyBaseline.keys(journey.requiredChapters) == old.requiredChapters, "\(old.id)")
            #expect(journey.required.map { "\($0.bookID)#\($0.chapters)" } == old.required.map { "\($0.book)#\($0.from)...\($0.to)" },
                    "\(old.id) spans")
        }
    }

    @Test func stopIDsOrderAndChaptersAreUnchanged() throws {
        var stopCount = 0
        for old in try JourneyBaseline.load() {
            let journey = try #require(CharacterJourneys.journey(id: old.id))
            #expect(journey.stops.map(\.id) == old.stops.map(\.id), "\(old.id) stops")
            for (stop, was) in zip(journey.stops, old.stops) {
                let chapters = stop.spans.flatMap { span in span.chapters.map { "\(span.bookID)#\($0)" } }
                #expect(chapters == was.chapters, "\(stop.id) chapters")
                stopCount += 1
            }
        }
        #expect(stopCount == 84)
    }

    @Test func everyWordOfTextIsUnchanged() throws {
        for old in try JourneyBaseline.load() {
            let journey = try #require(CharacterJourneys.journey(id: old.id))
            #expect(journey.title == old.title)
            #expect(journey.subtitle == old.subtitle)
            #expect(journey.reference == old.reference)
            #expect(journey.source == old.source)
            #expect(journey.note == old.note)
            #expect(journey.reviewed == old.reviewed)
            #expect(journey.unlockLine == old.unlockLine)
            #expect(journey.unlockReference == old.unlockReference)
            #expect(journey.order == old.order)
            for (stop, was) in zip(journey.stops, old.stops) {
                #expect(stop.title == was.title, "\(stop.id) title")
                #expect(stop.place == was.place, "\(stop.id) place")
                #expect(stop.placeType == was.placeType, "\(stop.id) placeType")
                #expect(stop.reference == was.reference, "\(stop.id) reference")
                #expect(stop.happened == was.happened, "\(stop.id) happened")
                #expect(stop.lookedLike == was.lookedLike, "\(stop.id) lookedLike")
                #expect(stop.whyItMatters == was.whyItMatters, "\(stop.id) whyItMatters")
                #expect(stop.source == was.source, "\(stop.id) source")
                #expect(stop.reviewed == was.reviewed, "\(stop.id) reviewed")
            }
        }
    }

    @Test func newFieldsAreEmpty() {
        for journey in CharacterJourneys.all {
            // Stage 44: Paul now has his three Meet cards and their sources. Everyone else is still empty.
            if journey.id == "paul" {
                #expect(journey.biography.count == 3 && journey.sources.count == 3, "paul")
            } else {
                #expect(journey.biography.isEmpty && journey.sources.isEmpty, "\(journey.id)")
            }
            for stop in journey.stops {
                #expect(stop.date == nil && stop.context.isEmpty && stop.scholarsDiffer == nil
                        && stop.letter == nil && stop.sourceIDs.isEmpty, "\(stop.id)")
            }
        }
    }
}
