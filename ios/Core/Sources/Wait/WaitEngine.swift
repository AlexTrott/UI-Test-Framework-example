// WaitEngine.swift
// Core Module - Smart Synchronization Engine
//
// Provides a polling-based wait mechanism that is completely
// platform-agnostic. The engine uses a configurable polling interval
// and global timeout from FrameworkConfiguration.
//
// Design decision: we avoid XCTest's built-in `waitForExistence`
// because it doesn't support custom polling intervals or composable
// conditions. Our engine gives us full control over retry cadence
// and logging.

import Foundation

/// Errors thrown when a wait condition is not satisfied within the timeout.
public enum WaitError: Error, CustomStringConvertible {
    case timedOut(condition: String, timeout: TimeInterval)

    public var description: String {
        switch self {
        case .timedOut(let condition, let timeout):
            return "Wait timed out after \(timeout)s: \(condition)"
        }
    }
}

/// A composable wait engine that polls a condition at a fixed interval.
///
/// Usage:
///   try WaitEngine.wait(for: "Username field visible") {
///       element.isVisible()
///   }
public enum WaitEngine {

    /// Polls `condition` every `pollingInterval` until it returns `true`
    /// or `timeout` expires.
    ///
    /// - Parameters:
    ///   - description: Human-readable label for logging and error messages.
    ///   - timeout: Override the global timeout (nil uses config default).
    ///   - pollingInterval: Override the global polling interval (nil uses config default).
    ///   - condition: Closure that returns `true` when the desired state is reached.
    /// - Throws: `WaitError.timedOut` if the condition is never satisfied.
    @discardableResult
    public static func wait(
        for description: String,
        timeout: TimeInterval? = nil,
        pollingInterval: TimeInterval? = nil,
        condition: () -> Bool
    ) throws -> Bool {
        let config = FrameworkConfiguration.shared
        let effectiveTimeout = timeout ?? config.globalTimeout
        let effectiveInterval = pollingInterval ?? config.pollingInterval

        Logger.shared.debug("Waiting for: \(description) (timeout: \(effectiveTimeout)s)")

        let deadline = Date().addingTimeInterval(effectiveTimeout)

        while Date() < deadline {
            if condition() {
                Logger.shared.debug("Condition satisfied: \(description)")
                return true
            }
            Thread.sleep(forTimeInterval: effectiveInterval)
        }

        // One final check after the loop to avoid off-by-one on tight deadlines.
        if condition() {
            Logger.shared.debug("Condition satisfied (final check): \(description)")
            return true
        }

        Logger.shared.error("Wait timed out: \(description)")
        throw WaitError.timedOut(condition: description, timeout: effectiveTimeout)
    }

    /// Convenience: waits for a condition and returns a Bool instead of throwing.
    /// Returns `false` on timeout.
    public static func softWait(
        for description: String,
        timeout: TimeInterval? = nil,
        pollingInterval: TimeInterval? = nil,
        condition: () -> Bool
    ) -> Bool {
        (try? wait(for: description, timeout: timeout, pollingInterval: pollingInterval, condition: condition)) ?? false
    }
}
