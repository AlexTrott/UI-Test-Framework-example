// UiAutomatorElementProvider.kt
// Platform Adapter Module - Element Factory
//
// Implements `ElementProviding` using UIAutomator's UiDevice queries.
// This is the single integration point between the Core's selector
// abstraction and Android's UIAutomator query system.

package com.enterprise.testing.platform.element

import androidx.test.uiautomator.By
import androidx.test.uiautomator.UiDevice
import androidx.test.uiautomator.UiObject2
import com.enterprise.testing.core.element.*
import com.enterprise.testing.core.logging.Logger

/**
 * UIAutomator implementation of [ElementProviding].
 *
 * Registered once in test setUp:
 *   val device = UiDevice.getInstance(InstrumentationRegistry.getInstrumentation())
 *   ElementProviderRegistry.register(UiAutomatorElementProvider(device))
 */
class UiAutomatorElementProvider(
    private val device: UiDevice
) : ElementProviding {

    override fun element(selector: Selector): ElementProtocol {
        return UiAutomatorElementAdapter(
            finder = { resolveElement(selector) },
            selector = selector,
            device = device
        )
    }

    override fun scrollToElement(
        selector: Selector,
        containerSelector: Selector,
        direction: SwipeDirection,
        maxSwipes: Int
    ): ElementProtocol {
        for (attempt in 1..maxSwipes) {
            val target = resolveElement(selector)
            if (target != null) {
                Logger.info("Element ${selector.name} found after ${attempt - 1} swipe(s)")
                break
            }

            Logger.debug("Scrolling $direction in ${containerSelector.name} (attempt $attempt/$maxSwipes)")
            val container = resolveElement(containerSelector)
            if (container != null) {
                val uiDirection = when (direction) {
                    SwipeDirection.UP -> androidx.test.uiautomator.Direction.UP
                    SwipeDirection.DOWN -> androidx.test.uiautomator.Direction.DOWN
                    SwipeDirection.LEFT -> androidx.test.uiautomator.Direction.LEFT
                    SwipeDirection.RIGHT -> androidx.test.uiautomator.Direction.RIGHT
                }
                container.scroll(uiDirection, 0.8f)
            }
        }

        return element(selector)
    }

    // -- Private --

    private fun resolveElement(selector: Selector): UiObject2? {
        return when (val strategy = selector.strategy) {
            is SelectorStrategy.AccessibilityId ->
                device.findObject(By.desc(strategy.id))
                    ?: device.findObject(By.text(strategy.id))

            is SelectorStrategy.ResourceId ->
                device.findObject(By.res(strategy.id))

            is SelectorStrategy.UiSelectorExpr ->
                // For complex UiSelector expressions, use the description as a fallback.
                device.findObject(By.desc(strategy.expression))
        }
    }
}
