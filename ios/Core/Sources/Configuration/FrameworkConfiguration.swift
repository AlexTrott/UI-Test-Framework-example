// FrameworkConfiguration.swift
// Core Module - Configuration Management
//
// Centralizes all configurable behavior for the framework.
// Loaded once at test suite startup; immutable thereafter.

import Foundation

/// Global configuration for the UI testing framework.
/// Uses the builder pattern for ergonomic construction.
///
/// Usage:
///   FrameworkConfiguration.configure {
///       $0.globalTimeout = 15.0
///       $0.pollingInterval = 0.25
///       $0.retryCount = 2
///       $0.screenshotOnFailure = true
///   }
public final class FrameworkConfiguration {

    // MARK: - Singleton

    private static var _shared: FrameworkConfiguration = FrameworkConfiguration()
    public static var shared: FrameworkConfiguration { _shared }

    // MARK: - Timing

    /// Maximum time (seconds) any single wait operation will poll before failing.
    public private(set) var globalTimeout: TimeInterval = 10.0

    /// Interval (seconds) between successive polling checks inside wait loops.
    public private(set) var pollingInterval: TimeInterval = 0.5

    // MARK: - Retry

    /// Number of automatic retries for flaky element interactions.
    /// 0 = no retry (fail immediately on first failure).
    public private(set) var retryCount: Int = 1

    /// Back-off multiplier applied between retries. 1.0 = constant wait.
    public private(set) var retryBackoffMultiplier: Double = 1.5

    /// Base delay (seconds) before the first retry attempt.
    public private(set) var retryBaseDelay: TimeInterval = 0.5

    // MARK: - Failure Behavior

    /// When true, a screenshot is automatically captured on assertion failure.
    public private(set) var screenshotOnFailure: Bool = true

    /// When true, the first assertion failure immediately halts the test.
    /// When false, failures are collected and reported at test end (soft assertions).
    public private(set) var failFast: Bool = true

    // MARK: - Logging

    /// Minimum severity level that will be emitted by the logging subsystem.
    public private(set) var logLevel: LogLevel = .info

    // MARK: - Environment

    /// Arbitrary key-value pairs passed to the test run (e.g., base URL, feature flags).
    public private(set) var environment: [String: String] = [:]

    // MARK: - Builder

    /// Configures the shared instance using a closure that mutates a `Builder`.
    /// Must be called before any test execution—typically in a shared setUp.
    public static func configure(_ block: (Builder) -> Void) {
        let builder = Builder()
        block(builder)
        _shared = builder.build()
    }

    /// Resets configuration to defaults. Intended for test-framework tests only.
    internal static func reset() {
        _shared = FrameworkConfiguration()
    }

    public final class Builder {
        public var globalTimeout: TimeInterval = 10.0
        public var pollingInterval: TimeInterval = 0.5
        public var retryCount: Int = 1
        public var retryBackoffMultiplier: Double = 1.5
        public var retryBaseDelay: TimeInterval = 0.5
        public var screenshotOnFailure: Bool = true
        public var failFast: Bool = true
        public var logLevel: LogLevel = .info
        public var environment: [String: String] = [:]

        fileprivate func build() -> FrameworkConfiguration {
            let config = FrameworkConfiguration()
            config.globalTimeout = globalTimeout
            config.pollingInterval = pollingInterval
            config.retryCount = retryCount
            config.retryBackoffMultiplier = retryBackoffMultiplier
            config.retryBaseDelay = retryBaseDelay
            config.screenshotOnFailure = screenshotOnFailure
            config.failFast = failFast
            config.logLevel = logLevel
            config.environment = environment
            return config
        }
    }
}
