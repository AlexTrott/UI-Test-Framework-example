// ElementProviding.kt
// Core Module - Element Factory
//
// Abstracts the creation of platform-specific elements.
// The platform adapter registers its factory at framework init time.

package com.enterprise.testing.core.element

/**
 * Factory interface that the platform adapter implements to vend elements.
 *
 * The Core module never imports UIAutomator. Instead, the platform adapter
 * injects its [ElementProviding] conformance at startup, and all
 * Screen subclasses use it to resolve selectors into concrete elements.
 */
interface ElementProviding {
    /** Resolves a [Selector] into a platform-specific [ElementProtocol] instance. */
    fun element(selector: Selector): ElementProtocol

    /** Resolves a [Selector] and scrolls it into view within a scrollable container. */
    fun scrollToElement(
        selector: Selector,
        containerSelector: Selector,
        direction: SwipeDirection = SwipeDirection.UP,
        maxSwipes: Int = 5
    ): ElementProtocol
}

/**
 * Global element provider registry.
 * The platform adapter sets this once during test suite setup.
 */
object ElementProviderRegistry {
    private var _provider: ElementProviding? = null

    /** The active element provider. Crashes at runtime if unset. */
    val provider: ElementProviding
        get() = _provider
            ?: error(
                "[FrameworkError] No ElementProviding registered. " +
                "Call ElementProviderRegistry.register() in your test setUp " +
                "with the platform adapter's provider."
            )

    /** Registers the platform-specific element provider. */
    fun register(provider: ElementProviding) {
        _provider = provider
    }

    /** Clears the provider. Intended for framework-internal tests only. */
    internal fun reset() {
        _provider = null
    }
}
