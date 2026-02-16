// WaitEngine.kt
// Core Module - Smart Synchronization Engine
//
// Provides a polling-based wait mechanism that is completely
// platform-agnostic. Uses configurable polling interval and
// global timeout from FrameworkConfiguration.

package com.enterprise.testing.core.wait

import com.enterprise.testing.core.config.FrameworkConfiguration
import com.enterprise.testing.core.logging.Logger

/**
 * Exception thrown when a wait condition is not satisfied within the timeout.
 */
class WaitTimeoutException(
    val conditionDescription: String,
    val timeoutMs: Long
) : RuntimeException("Wait timed out after ${timeoutMs}ms: $conditionDescription")

/**
 * A composable wait engine that polls a condition at a fixed interval.
 *
 * Usage:
 *   WaitEngine.wait("Username field visible") { element.isVisible() }
 */
object WaitEngine {

    /**
     * Polls [condition] every [pollingIntervalMs] until it returns `true`
     * or [timeoutMs] expires.
     *
     * @param description Human-readable label for logging and error messages.
     * @param timeoutMs Override the global timeout. null = use config default.
     * @param pollingIntervalMs Override the global polling interval. null = use config default.
     * @param condition Closure that returns true when the desired state is reached.
     * @throws WaitTimeoutException if the condition is never satisfied.
     */
    fun wait(
        description: String,
        timeoutMs: Long? = null,
        pollingIntervalMs: Long? = null,
        condition: () -> Boolean
    ) {
        val effectiveTimeout = timeoutMs ?: FrameworkConfiguration.globalTimeout
        val effectiveInterval = pollingIntervalMs ?: FrameworkConfiguration.pollingInterval

        Logger.debug("Waiting for: $description (timeout: ${effectiveTimeout}ms)")

        val deadline = System.currentTimeMillis() + effectiveTimeout

        while (System.currentTimeMillis() < deadline) {
            if (condition()) {
                Logger.debug("Condition satisfied: $description")
                return
            }
            Thread.sleep(effectiveInterval)
        }

        // One final check after the loop.
        if (condition()) {
            Logger.debug("Condition satisfied (final check): $description")
            return
        }

        Logger.error("Wait timed out: $description")
        throw WaitTimeoutException(description, effectiveTimeout)
    }

    /**
     * Convenience: waits for a condition and returns a Boolean instead of throwing.
     * Returns false on timeout.
     */
    fun softWait(
        description: String,
        timeoutMs: Long? = null,
        pollingIntervalMs: Long? = null,
        condition: () -> Boolean
    ): Boolean {
        return try {
            wait(description, timeoutMs, pollingIntervalMs, condition)
            true
        } catch (_: WaitTimeoutException) {
            false
        }
    }
}
