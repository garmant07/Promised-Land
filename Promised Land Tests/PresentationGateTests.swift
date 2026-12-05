import Testing
@testable import Promised_Land

@MainActor
struct PresentationGateTests {
    @Test func avatarUpdateWaitsForTheReveal() {
        let gate = PresentationGate()
        // Reading closes with the avatar update due and a reveal queued.
        #expect(AvatarUpdateRouting.shouldPresent(hasOnboarded: true, sex: nil, gate: gate))
        gate.revealQueued()
        #expect(!AvatarUpdateRouting.shouldPresent(hasOnboarded: true, sex: nil, gate: gate))
        // The reveal plays fully.
        #expect(gate.revealHolding)
        #expect(!gate.canShowArrivals)
        // Only then does the avatar update show.
        gate.revealEnded()
        #expect(AvatarUpdateRouting.shouldPresent(hasOnboarded: true, sex: nil, gate: gate))
    }

    @Test func aSkippedRevealReleasesTheQueueToo() {
        let gate = PresentationGate()
        gate.revealQueued()
        gate.revealEnded()   // skipping ends the reveal the same way
        #expect(gate.canShowAvatarUpdate)
        #expect(gate.canShowArrivals)
    }

    @Test func characterArrivalsWaitForTheRevealThenTheAvatarUpdate() {
        let gate = PresentationGate()
        gate.revealQueued()
        #expect(!gate.canShowArrivals)
        gate.revealEnded()
        gate.avatarUpdateShowing = true
        #expect(!gate.canShowArrivals)
        gate.avatarUpdateShowing = false
        #expect(gate.canShowArrivals)
    }

    @Test func theGateDoesNotChangeTheOldRule() {
        let gate = PresentationGate()
        #expect(!AvatarUpdateRouting.shouldPresent(hasOnboarded: false, sex: nil, gate: gate))
        #expect(!AvatarUpdateRouting.shouldPresent(hasOnboarded: true, sex: .male, gate: gate))
    }

    @Test func readingOpensFullScreenFromEverywhere() {
        #expect(ActiveSheet.read.isReading)
        #expect(ActiveSheet.chapter(ChapterRef(bookID: "gen", chapter: 1)).isReading)
        #expect(!ActiveSheet.profile.isReading)
        #expect(!ActiveSheet.character("moses").isReading)
    }
}
