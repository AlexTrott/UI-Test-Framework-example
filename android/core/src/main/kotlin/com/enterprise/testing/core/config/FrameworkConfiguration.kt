// FrameworkConfiguration.kt
// Core Module - Configuration Management
//
// Centralizes all configurable behavior for the framework.
// Kotlin equivalent of the iOS FrameworkConfiguration.
// Uses a builder pattern with named parameters for ergonomic construction.

package com.enterprise.testing.core.config

import com.enterprise.testing.core.logging.LogLevel

/**
 * Global configuration for the UI testing framework.
 *
 * Usage:
 *   FrameworkConfiguration.configure {
 *       globalTimeout = 15_000L
 *       pollingInterval = 250L
 *       retryCount = 2
 *       screenshotOnFailure = true
 *   }
 */
object FrameworkConfiguration {

    // -- Timing --

    /** Maximum time (milliseconds) any single wait operation will poll before failing. */
    var globalTimeout: Long = 10_000L
        private set

    /** Interval (milliseconds) between successive polling checks inside wait loops. */
    var pollingInterval: Long = 500L
        private set

    // -- Retry --

    /** Number of automatic retries for flaky element interactions. 0 = no retry. */
    var retryCount: Int = 1
        private set

    /** Back-off multiplier applied between retries. 1.0 = constant wait. */
    var retryBackoffMultiplier: Double = 1.5
        private set

    /** Base delay (milliseconds) before the first retry attempt. */
    var retryBaseDelay: Long = 500L
        private set

    // -- Failure Behavior --

    /** When true, a screenshot is automatically captured on assertion failure. */
    var screenshotOnFailure: Boolean = true
        private set

    /** When true, the first assertion failure immediately halts the test. */
    var failFast: Boolean = true
        private set

    // -- Logging --

    /** Minimum severity level that will be emitted by the logging subsystem. */
    var logLevel: LogLevel = LogLevel.INFO
        private set

    // -- Environment --

    /** Arbitrary key-value pairs passed to the test run. */
    var environment: Map<String, String> = emptyMap()
        private set

    // -- Builder --

    /**
     * Configures the singleton using a lambda with receiver.
     * Must be called before any test execution—typically in a shared @BeforeClass.
     */
    fun configure(block: Builder.() -> Unit) {
        val builder = Builder()
        builder.block()
        builder.apply()
    }

    /** Resets to defaults. Intended for framework-internal tests only. */
    internal fun reset() {
        globalTimeout = 10_000L
        pollingInterval = 500L
        retryCount = 1
        retryBackoffMultiplier = 1.5
        retryBaseDelay = 500L
        screenshotOnFailure = true
        failFast = true
        logLevel = LogLevel.INFO
        environment = emptyMap()
    }

    class Builder {
        var globalTimeout: Long = FrameworkConfiguration.globalTimeout
        var pollingInterval: Long = FrameworkConfiguration.pollingInterval
        var retryCount: Int = FrameworkConfiguration.retryCount
        var retryBackoffMultiplier: Double = FrameworkConfiguration.retryBackoffMultiplier
        var retryBaseDelay: Long = FrameworkConfiguration.retryBaseDelay
        var screenshotOnFailure: Boolean = FrameworkConfiguration.screenshotOnFailure
        var failFast: Boolean = FrameworkConfiguration.failFast
        var logLevel: LogLevel = FrameworkConfiguration.logLevel
        var environment: Map<String, String> = FrameworkConfiguration.environment

        internal fun apply() {
            FrameworkConfiguration.globalTimeout = globalTimeout
            FrameworkConfiguration.pollingInterval = pollingInterval
            FrameworkConfiguration.retryCount = retryCount
            FrameworkConfiguration.retryBackoffMultiplier = retryBackoffMultiplier
            FrameworkConfiguration.retryBaseDelay = retryBaseDelay
            FrameworkConfiguration.screenshotOnFailure = screenshotOnFailure
            FrameworkConfiguration.failFast = failFast
            FrameworkConfiguration.logLevel = logLevel
            FrameworkConfiguration.environment = environment
        }
    }
}
