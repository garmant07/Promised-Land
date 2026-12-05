import Foundation

enum ScriptureSearchFailure: Equatable {
    case cancelled
    case offline
    case other

    var message: String? {
        switch self {
        case .cancelled:
            nil
        case .offline:
            "You're offline. Connect to the internet to search Scripture."
        case .other:
            "Couldn't reach the Bible service. Please try again."
        }
    }
}

enum ScriptureSearchNetworkHandling {
    static func failure(for error: Error) -> ScriptureSearchFailure {
        if error is CancellationError {
            return .cancelled
        }

        if let urlError = urlError(from: error) {
            switch urlError.code {
            case .cancelled:
                return .cancelled
            case .notConnectedToInternet:
                return .offline
            default:
                return .other
            }
        }

        return .other
    }

    static func isTransient(_ error: Error) -> Bool {
        guard let code = urlError(from: error)?.code else { return false }
        return code == .networkConnectionLost || code == .timedOut || code == .cannotConnectToHost
    }

    static func withOneRetry<Value: Sendable>(
        delay: Duration = .milliseconds(500),
        operation: @Sendable () async throws -> Value
    ) async throws -> Value {
        do {
            return try await operation()
        } catch {
            guard !Task.isCancelled, isTransient(error) else { throw error }
            try await Task.sleep(for: delay)
            try Task.checkCancellation()
            return try await operation()
        }
    }

    private static func urlError(from error: Error) -> URLError? {
        if let urlError = error as? URLError {
            return urlError
        }

        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            return URLError(URLError.Code(rawValue: nsError.code))
        }
        if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? Error {
            return urlError(from: underlying)
        }
        return nil
    }
}
