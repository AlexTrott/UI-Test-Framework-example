// RetryEngine.swift
// Core Module - Automatic Retry for Flaky Interactions
//
// Wraps any throwing closure with configurable retry logic.
// Uses exponential back-off with an optional multiplier.
//
// This is used internally by the Element adapter layer to automatically
// retry taps, type actions, etc. It is NOT intended for test-level retry
// (re-running entire tests is a CI concern, not a framework concern).

import Foundation

/// Errors surfaced when all retry attempts are exhausted.
public enum RetryError: Error, CustomStringConvertible {
    case exhausted(action: String, attempts: Int, lastError: Error)

    public var description: String {
        switch self {
        case .exhausted(let action, let attempts, let lastError):
            return "Retry exhausted for '\(action)' after \(attempts) attempts. Last error: \(lastError)"
        }
    }
}

/// A stateless retry engine controlled by `FrameworkConfiguration`.
public enum RetryEngine {

    /// Executes `action` up to `maxAttempts` times. On each failure the
    /// engine sleeps for an exponentially increasing delay.
    ///
    /// - Parameters:
    ///   - actionName: Descriptive label for logging.
    ///   - maxAttempts: Override the configured retry count. nil = use config.
    ///   - action: The closure to execute. If it throws, we retry.
    /// - Returns: The value returned by `action` on success.
    /// - Throws: `RetryError.exhausted` when all attempts fail.
    @discardableResult
    public static func execute<T>(
        actionName: String,
        maxAttempts: Int? = nil,
        action: () throws -> T
    ) throws -> T {
        let config = FrameworkConfiguration.shared
        let attempts = (maxAttempts ?? config.retryCount) + 1 // +1 because first try is not a "retry"
        var lastError: Error?

        for attempt in 1...attempts {
            do {
                let result = try action()
                if attempt > 1 {
                    Logger.shared.info("Retry succeeded for '\(actionName)' on attempt \(attempt)/\(attempts)")
                }
                return result
            } catch {
                lastError = error
                Logger.shared.warning(
                    "Attempt \(attempt)/\(attempts) failed for '\(actionName)': \(error)"
                )
                if attempt < attempts {
                    let delay = config.retryBaseDelay * pow(config.retryBackoffMultiplier, Double(attempt - 1))
                    Thread.sleep(forTimeInterval: delay)
                }
            }
        }

        throw RetryError.exhausted(
            action: actionName,
            attempts: attempts,
            lastError: lastError!
        )
    }
}
