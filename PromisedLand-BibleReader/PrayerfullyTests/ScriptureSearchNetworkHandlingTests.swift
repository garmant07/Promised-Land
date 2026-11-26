import Foundation
import Testing
@testable import Prayerfully

struct ScriptureSearchNetworkHandlingTests {
    @Test func cancellationIsIgnored() {
        #expect(ScriptureSearchNetworkHandling.failure(for: CancellationError()) == .cancelled)
        #expect(ScriptureSearchNetworkHandling.failure(for: URLError(.cancelled)) == .cancelled)
        #expect(ScriptureSearchNetworkHandling.failure(for: URLError(.cancelled)).message == nil)
    }

    @Test func offlineAndOtherMessagesAreMapped() {
        #expect(
            ScriptureSearchNetworkHandling.failure(for: URLError(.notConnectedToInternet)).message
                == "You're offline. Connect to the internet to search Scripture."
        )
        #expect(
            ScriptureSearchNetworkHandling.failure(for: URLError(.badServerResponse)).message
                == "Couldn't reach the Bible service. Please try again."
        )
    }

    @Test func transientFailureRetriesOnce() async throws {
        let attempts = AttemptCounter()

        let value: String = try await ScriptureSearchNetworkHandling.withOneRetry(delay: .zero) {
            let attempt = await attempts.increment()
            if attempt == 1 {
                throw URLError(.timedOut)
            }
            return "loaded"
        }

        #expect(value == "loaded")
        #expect(await attempts.count == 2)
    }

    @Test func transientFailureDoesNotRetryTwice() async {
        let attempts = AttemptCounter()

        await #expect(throws: URLError.self) {
            try await ScriptureSearchNetworkHandling.withOneRetry(delay: .zero) {
                _ = await attempts.increment()
                throw URLError(.networkConnectionLost)
            } as Void
        }

        #expect(await attempts.count == 2)
    }
}

private actor AttemptCounter {
    private(set) var count = 0

    func increment() -> Int {
        count += 1
        return count
    }
}
