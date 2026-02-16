// AssertionEngine.kt
// Core Module - Business-Readable Assertions
//
// ARCHITECTURAL RULE: Assertions live ONLY in the Robot layer.
// This engine provides the primitives that BaseRobot exposes
// to concrete Robot subclasses. Tests never call these directly.

package com.enterprise.testing.core.assertion

import com.enterprise.testing.core.config.FrameworkConfiguration
import com.enterprise.testing.core.logging.Logger

/**
 * A recorded soft-assertion failure.
 */
data class AssertionFailure(
    val message: String,
    val file: String,
    val line: Int
) {
    override fun toString(): String = "$message ($file:$line)"
}

/**
 * Hooks that reporting adapters can implement to receive assertion events.
 */
interface AssertionReportingHook {
    fun assertionPassed(message: String)
    fun assertionFailed(message: String)
    fun screenshotRequested(context: String)
}

/**
 * The core assertion engine.
 *
 * Usage (inside a Robot):
 *   assertionEngine.assertTrue(element.isVisible(), "Login button should be visible")
 */
class AssertionEngine {

    // -- State --

    private var softMode: Boolean = false
    private val collectedFailures: MutableList<AssertionFailure> = mutableListOf()

    /** Optional hook for reporting adapters. */
    var reportingHook: AssertionReportingHook? = null

    /** Failure handler provided by the test framework (e.g., JUnit). */
    var failureHandler: ((String) -> Unit)? = null

    /** Returns the current list of soft-assertion failures. */
    val pendingFailures: List<AssertionFailure> get() = collectedFailures.toList()

    // -- Soft Assertion Control --

    fun beginSoftAssertions() {
        softMode = true
        collectedFailures.clear()
        Logger.info("Soft assertion mode: ON")
    }

    fun endSoftAssertions() {
        softMode = false
        if (collectedFailures.isEmpty()) {
            Logger.info("Soft assertion mode: OFF — all passed")
            return
        }

        val summary = collectedFailures.mapIndexed { index, failure ->
            "  ${index + 1}. $failure"
        }.joinToString("\n")

        val message = "Soft assertions failed (${collectedFailures.size}):\n$summary"
        collectedFailures.clear()
        Logger.error(message)
        triggerFailure(message)
    }

    // -- Assertion Primitives --

    fun assertTrue(condition: Boolean, message: String) {
        if (condition) {
            reportingHook?.assertionPassed(message)
            Logger.debug("Assertion passed: $message")
        } else {
            handleFailure("assertTrue failed — $message")
        }
    }

    fun assertFalse(condition: Boolean, message: String) {
        assertTrue(!condition, message)
    }

    fun <T> assertEqual(actual: T, expected: T, message: String) {
        if (actual == expected) {
            reportingHook?.assertionPassed(message)
            Logger.debug("Assertion passed: $message (actual=$actual)")
        } else {
            handleFailure("assertEqual failed — $message. Expected: $expected, Got: $actual")
        }
    }

    fun assertContains(haystack: String, needle: String, message: String) {
        if (haystack.contains(needle)) {
            reportingHook?.assertionPassed(message)
            Logger.debug("Assertion passed: $message")
        } else {
            handleFailure("assertContains failed — $message. '$haystack' does not contain '$needle'")
        }
    }

    // -- Failure Handling --

    private fun handleFailure(message: String) {
        Logger.error("Assertion failed: $message")
        reportingHook?.assertionFailed(message)

        if (FrameworkConfiguration.screenshotOnFailure) {
            reportingHook?.screenshotRequested(message)
        }

        if (softMode) {
            // Capture call-site info from the stack trace.
            val callSite = Thread.currentThread().stackTrace
                .firstOrNull { frame ->
                    !frame.className.contains("AssertionEngine") &&
                    !frame.className.startsWith("java.") &&
                    !frame.className.startsWith("kotlin.")
                }
            collectedFailures.add(
                AssertionFailure(
                    message = message,
                    file = callSite?.fileName ?: "unknown",
                    line = callSite?.lineNumber ?: 0
                )
            )
        } else {
            triggerFailure(message)
        }
    }

    private fun triggerFailure(message: String) {
        val handler = failureHandler
        if (handler != null) {
            handler(message)
        } else {
            throw AssertionError(message)
        }
    }
}
