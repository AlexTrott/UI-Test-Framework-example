// EnvironmentConfiguration.kt
// Testing Support Module - Environment-Based Configuration

package com.enterprise.testing.support

import com.enterprise.testing.core.logging.Logger

/** Supported test environments. */
enum class TestEnvironment(val key: String) {
    DEVELOPMENT("dev"),
    STAGING("staging"),
    PRODUCTION("prod");

    companion object {
        fun fromKey(key: String): TestEnvironment =
            entries.firstOrNull { it.key == key } ?: STAGING
    }
}

/**
 * Provides environment-specific configuration values.
 *
 * The active environment is determined by:
 *   1. The `TEST_ENVIRONMENT` instrumentation argument
 *   2. Fallback to STAGING if unset
 */
object EnvironmentConfig {

    val environment: TestEnvironment
    val baseURL: String
    val apiTimeoutMs: Long
    val mockServerEnabled: Boolean

    init {
        val envKey = System.getProperty("TEST_ENVIRONMENT") ?: "staging"
        environment = TestEnvironment.fromKey(envKey)

        when (environment) {
            TestEnvironment.DEVELOPMENT -> {
                baseURL = "https://dev-api.example.com"
                apiTimeoutMs = 30_000L
                mockServerEnabled = true
            }
            TestEnvironment.STAGING -> {
                baseURL = "https://staging-api.example.com"
                apiTimeoutMs = 20_000L
                mockServerEnabled = false
            }
            TestEnvironment.PRODUCTION -> {
                baseURL = "https://api.example.com"
                apiTimeoutMs = 15_000L
                mockServerEnabled = false
            }
        }

        Logger.info("Test environment: ${environment.key} → $baseURL")
    }
}
