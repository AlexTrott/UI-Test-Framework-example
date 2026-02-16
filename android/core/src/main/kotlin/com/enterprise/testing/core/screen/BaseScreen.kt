// BaseScreen.kt
// Core Module - Screen Abstraction (Page Object)
//
// ARCHITECTURAL RULE:
//   - Screens encapsulate element selectors and low-level interactions.
//   - Screens are NEVER directly accessed by Tests—only by Robots.
//   - Element references must NOT leak beyond the Screen.
//
// Enforcement strategy (Kotlin):
//   Screen subclasses live in the Feature module with `internal` visibility.
//   Only Robots (also in Feature) can instantiate Screens.
//   Tests import the Feature module but cannot see `internal` classes.

package com.enterprise.testing.core.screen

import com.enterprise.testing.core.element.*
import com.enterprise.testing.core.logging.Logger

/**
 * Base class for all Screen (Page Object) definitions.
 *
 * Subclass this for each distinct screen or component in the app.
 * Define selectors as companion object properties and expose behavioral
 * methods (not raw elements) that Robots call.
 */
abstract class BaseScreen(
    val screenName: String = ""
) {
    private val elementProvider: ElementProviding = ElementProviderRegistry.provider

    init {
        val name = if (screenName.isNotEmpty()) screenName else this::class.simpleName ?: "Unknown"
        Logger.info("Screen initialized: $name")
    }

    // -- Element Resolution --

    /**
     * Resolves a Selector into a platform-specific element.
     *
     * This method is the ONLY way to obtain an element reference.
     * It is `protected` so only Screen subclasses can call it.
     */
    protected fun element(selector: Selector): ElementProtocol {
        Logger.debug("Resolving element: ${selector.name} via ${selector.strategy.description}")
        return elementProvider.element(selector)
    }

    /**
     * Scrolls to find an element inside a scrollable container.
     */
    protected fun scrollToElement(
        selector: Selector,
        containerSelector: Selector,
        direction: SwipeDirection = SwipeDirection.UP,
        maxSwipes: Int = 5
    ): ElementProtocol {
        Logger.info("Scrolling to element: ${selector.name} in ${containerSelector.name}")
        return elementProvider.scrollToElement(selector, containerSelector, direction, maxSwipes)
    }

    // -- Screen Verification --

    /**
     * Override in subclasses to define elements that prove this screen is loaded.
     * Called by Robots before interacting with the screen.
     */
    open fun verifyLoaded() {
        // Default: no-op. Subclasses should wait for a key element.
    }
}
