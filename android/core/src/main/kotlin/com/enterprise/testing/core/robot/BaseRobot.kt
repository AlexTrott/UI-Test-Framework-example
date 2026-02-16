// BaseRobot.kt
// Core Module - Robot Pattern Base Class
//
// ARCHITECTURAL RULE:
//   Tests → Robot → Screen → Element → Platform API
//
//   - Tests may ONLY call Robot methods.
//   - Robots call Screen methods.
//   - Screens call Element methods.
//   - Assertions live ONLY in Robots (via the AssertionEngine).
//
// Every Robot method returns `this` to enable fluent chaining.
// Navigation transitions return the destination Robot type.

package com.enterprise.testing.core.robot

import com.enterprise.testing.core.assertion.AssertionEngine
import com.enterprise.testing.core.logging.Logger

/**
 * Base class for all Robots in the framework.
 *
 * Concrete Robots subclass this and:
 *   1. Instantiate the Screen(s) they operate on.
 *   2. Expose user-intent methods (tap, enter, assert).
 *   3. Return `this` for chaining, or another Robot for navigation.
 *
 * The generic parameter [T] must be the concrete subclass itself.
 * This enables fluent `return this` without manual casting.
 *
 * Example:
 *   class LoginRobot : BaseRobot<LoginRobot>() {
 *       private val screen = LoginScreen()
 *       fun enterUsername(text: String): LoginRobot { screen.enterUsername(text); return this }
 *   }
 */
@Suppress("UNCHECKED_CAST")
abstract class BaseRobot<T : BaseRobot<T>> {

    // -- Assertion Engine --

    val assertionEngine = AssertionEngine()

    val robotName: String = this::class.simpleName ?: "Unknown"

    init {
        Logger.info("Robot created: $robotName")
    }

    // -- Fluent Self --

    /** Returns `this` cast to the concrete subclass type. */
    @Suppress("UNCHECKED_CAST")
    protected val self: T
        get() = this as T

    // -- Assertion Helpers (Robot-only API) --

    /** Asserts that a condition is true. */
    fun assertCondition(condition: Boolean, message: String): T {
        Logger.info("[$robotName] Assert: $message")
        assertionEngine.assertTrue(condition, message)
        return self
    }

    /** Asserts equality between two values. */
    fun <V> assertEqual(actual: V, expected: V, message: String): T {
        Logger.info("[$robotName] Assert equal: $message")
        assertionEngine.assertEqual(actual, expected, message)
        return self
    }

    /** Asserts that a string contains a substring. */
    fun assertContains(haystack: String, needle: String, message: String): T {
        Logger.info("[$robotName] Assert contains: $message")
        assertionEngine.assertContains(haystack, needle, message)
        return self
    }

    // -- Soft Assertions --

    fun beginSoftAssertions(): T {
        assertionEngine.beginSoftAssertions()
        return self
    }

    fun endSoftAssertions(): T {
        assertionEngine.endSoftAssertions()
        return self
    }

    // -- Navigation --

    /**
     * Transition helper: returns a new Robot of the specified type.
     * Use when a user action navigates to a different screen.
     */
    protected inline fun <reified R : BaseRobot<R>> navigate(): R {
        Logger.info("[$robotName] Navigating to: ${R::class.simpleName}")
        return R::class.java.getDeclaredConstructor().newInstance()
    }

    // -- Lifecycle Hooks --

    /** Override to perform setup before any action (e.g., verify screen loaded). */
    open fun onRobotReady() {
        // Default: no-op
    }
}
