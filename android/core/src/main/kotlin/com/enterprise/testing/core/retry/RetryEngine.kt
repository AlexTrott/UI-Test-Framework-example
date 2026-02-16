// RetryEngine.kt
// Core Module - Automatic Retry for Flaky Interactions
//
// Wraps any throwing closure with configurable retry logic.
// Uses exponential back-off with an optional multiplier.

package com.enterprise.testing.core.retry

import com.enterprise.testing.core.config.FrameworkConfiguration
import com.enterprise.testing.core.logging.Logger
import kotlin.math.pow

/**
 * Exception surfaced when all retry attempts are exhausted.
 */
class RetryExhaustedException(
    val actionName: String,
    val attempts: Int,
    val lastError: Throwable
) : RuntimeException(
    "Retry exhausted for '$actionName' after $attempts attempts. Last error: ${lastError.message}",
    lastError
)

/**
 * A stateless retry engine controlled by [FrameworkConfiguration].
 */
object RetryEngine {

    /**
     * Executes [action] up to [maxAttempts] times. On each failure,
     * sleeps for an exponentially increasing delay.
     *
     * @param actionName Descriptive label for logging.
     * @param maxAttempts Override the configured retry count. null = use config.
     * @param action The closure to execute. If it throws, we retry.
     * @return The value returned by [action] on success.
     * @throws RetryExhaustedException when all attempts fail.
     */
    fun <T> execute(
        actionName: String,
        maxAttempts: Int? = null,
        action: () -> T
    ): T {
        val attempts = (maxAttempts ?: FrameworkConfiguration.retryCount) + 1
        var lastError: Throwable? = null

        for (attempt in 1..attempts) {
            try {
                val result = action()
                if (attempt > 1) {
                    Logger.info("Retry succeeded for '$actionName' on attempt $attempt/$attempts")
                }
                return result
            } catch (e: Throwable) {
                lastError = e
                Logger.warning("Attempt $attempt/$attempts failed for '$actionName': ${e.message}")
                if (attempt < attempts) {
                    val delay = (FrameworkConfiguration.retryBaseDelay *
                        FrameworkConfiguration.retryBackoffMultiplier.pow(attempt - 1)).toLong()
                    Thread.sleep(delay)
                }
            }
        }

        throw RetryExhaustedException(actionName, attempts, lastError!!)
    }
}
