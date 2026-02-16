// Selector.kt
// Core Module - Locator Strategy
//
// Defines a strict, prioritized locator hierarchy:
//   1. Accessibility ID / content-description (preferred)
//   2. Resource ID (stable fallback)
//   3. XPath / UiSelector string (last resort)
//
// All selectors are centralized in Screen definitions.
// No inline selectors are allowed in Robots.

package com.enterprise.testing.core.element

/**
 * Represents a single locator strategy for finding a UI element.
 *
 * Modeled as a sealed class so the compiler enforces exhaustive matching.
 * This prevents engineers from accidentally inlining arbitrary strings.
 */
sealed class SelectorStrategy {
    /** Content-description / accessibility identifier — the preferred locator. */
    data class AccessibilityId(val id: String) : SelectorStrategy()

    /** Android resource ID (e.g., "com.example:id/login_button"). */
    data class ResourceId(val id: String) : SelectorStrategy()

    /** UiSelector expression string. Use sparingly; fragile and slower. */
    data class UiSelectorExpr(val expression: String) : SelectorStrategy()

    /** Human-readable description for logging. */
    val description: String
        get() = when (this) {
            is AccessibilityId -> "accessibilityId(${id})"
            is ResourceId -> "resourceId(${id})"
            is UiSelectorExpr -> "uiSelector(${expression})"
        }
}

/**
 * A named selector that binds a human-readable label to a strategy.
 *
 * Usage in Screen definitions:
 *   companion object {
 *       val usernameField = Selector("Username Field", SelectorStrategy.AccessibilityId("login_username"))
 *   }
 */
data class Selector(
    /** Human-readable name used in logs and failure messages. */
    val name: String,
    /** The locator strategy used to resolve this element on screen. */
    val strategy: SelectorStrategy
)
