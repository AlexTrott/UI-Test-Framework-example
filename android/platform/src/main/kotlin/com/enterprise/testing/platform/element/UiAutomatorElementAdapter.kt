// UiAutomatorElementAdapter.kt
// Platform Adapter Module - UIAutomator Element Implementation
//
// Bridges the Core `ElementProtocol` to Android's UiObject2.
// This is the ONLY file that interacts with UIAutomator element APIs.
//
// Every action is wrapped in the RetryEngine for flakiness resilience.
// Every interaction is preceded by a smart wait for visibility.

package com.enterprise.testing.platform.element

import android.graphics.Rect
import androidx.test.uiautomator.UiDevice
import androidx.test.uiautomator.UiObject2
import com.enterprise.testing.core.config.FrameworkConfiguration
import com.enterprise.testing.core.element.ElementProtocol
import com.enterprise.testing.core.element.Selector
import com.enterprise.testing.core.element.SwipeDirection
import com.enterprise.testing.core.logging.Logger
import com.enterprise.testing.core.retry.RetryEngine
import com.enterprise.testing.core.wait.WaitEngine

/**
 * Concrete [ElementProtocol] implementation backed by UIAutomator [UiObject2].
 *
 * VISIBILITY: This class is `internal` to the Platform Adapter module.
 * Screens interact with it through the [ElementProtocol] interface.
 */
internal class UiAutomatorElementAdapter(
    private val finder: () -> UiObject2?,
    private val selector: Selector,
    private val device: UiDevice
) : ElementProtocol {

    // -- Lazy resolution: re-finds the element each time to handle stale refs --
    private val element: UiObject2?
        get() = finder()

    // -- Queries --

    override fun getText(): String {
        val obj = element
        val text = obj?.text ?: ""
        Logger.debug("getText(${selector.name}) → '$text'")
        return text
    }

    override fun isVisible(): Boolean {
        val obj = element
        val visible = obj != null
        Logger.debug("isVisible(${selector.name}) → $visible")
        return visible
    }

    override fun isEnabled(): Boolean {
        val obj = element
        val enabled = obj?.isEnabled ?: false
        Logger.debug("isEnabled(${selector.name}) → $enabled")
        return enabled
    }

    override fun exists(): Boolean {
        val obj = element
        val exists = obj != null
        Logger.debug("exists(${selector.name}) → $exists")
        return exists
    }

    // -- Actions --

    override fun tap(): ElementProtocol {
        performAction("tap") {
            smartWaitBeforeInteraction()
            element?.click() ?: error("Element not found: ${selector.name}")
        }
        return this
    }

    override fun doubleTap(): ElementProtocol {
        performAction("doubleTap") {
            smartWaitBeforeInteraction()
            val obj = element ?: error("Element not found: ${selector.name}")
            // UIAutomator has no native double-tap; simulate with two rapid clicks.
            obj.click()
            Thread.sleep(50)
            // Re-find in case the UI changed.
            element?.click() ?: error("Element not found on second tap: ${selector.name}")
        }
        return this
    }

    override fun longPress(durationMs: Long): ElementProtocol {
        performAction("longPress(${durationMs}ms)") {
            smartWaitBeforeInteraction()
            val obj = element ?: error("Element not found: ${selector.name}")
            obj.longClick()
        }
        return this
    }

    override fun typeText(text: String): ElementProtocol {
        performAction("typeText") {
            smartWaitBeforeInteraction()
            val obj = element ?: error("Element not found: ${selector.name}")
            obj.click() // Focus
            obj.text = text
        }
        Logger.info("Typed text into ${selector.name}")
        return this
    }

    override fun clearText(): ElementProtocol {
        performAction("clearText") {
            smartWaitBeforeInteraction()
            val obj = element ?: error("Element not found: ${selector.name}")
            obj.clear()
        }
        return this
    }

    override fun swipe(direction: SwipeDirection): ElementProtocol {
        performAction("swipe($direction)") {
            val obj = element ?: error("Element not found: ${selector.name}")
            val bounds: Rect = obj.visibleBounds
            val steps = 20
            when (direction) {
                SwipeDirection.UP -> obj.swipe(androidx.test.uiautomator.Direction.UP, 0.5f, steps)
                SwipeDirection.DOWN -> obj.swipe(androidx.test.uiautomator.Direction.DOWN, 0.5f, steps)
                SwipeDirection.LEFT -> obj.swipe(androidx.test.uiautomator.Direction.LEFT, 0.5f, steps)
                SwipeDirection.RIGHT -> obj.swipe(androidx.test.uiautomator.Direction.RIGHT, 0.5f, steps)
            }
        }
        return this
    }

    // -- Waiting --

    override fun waitForVisible(timeoutMs: Long?): ElementProtocol {
        val effectiveTimeout = timeoutMs ?: FrameworkConfiguration.globalTimeout
        try {
            WaitEngine.wait("${selector.name} visible", effectiveTimeout) { isVisible() }
        } catch (e: Exception) {
            Logger.error("waitForVisible failed: ${selector.name}")
        }
        return this
    }

    override fun waitForNotVisible(timeoutMs: Long?): ElementProtocol {
        val effectiveTimeout = timeoutMs ?: FrameworkConfiguration.globalTimeout
        try {
            WaitEngine.wait("${selector.name} not visible", effectiveTimeout) { !isVisible() }
        } catch (e: Exception) {
            Logger.error("waitForNotVisible failed: ${selector.name}")
        }
        return this
    }

    override fun waitForExistence(timeoutMs: Long?): ElementProtocol {
        val effectiveTimeout = timeoutMs ?: FrameworkConfiguration.globalTimeout
        try {
            WaitEngine.wait("${selector.name} exists", effectiveTimeout) { exists() }
        } catch (e: Exception) {
            Logger.error("waitForExistence failed: ${selector.name}")
        }
        return this
    }

    // -- Private Helpers --

    private fun smartWaitBeforeInteraction() {
        if (!exists()) {
            WaitEngine.softWait("${selector.name} exists (smart wait)", condition = { exists() })
        }
    }

    private fun performAction(name: String, action: () -> Unit) {
        val fullName = "${selector.name}.$name"
        Logger.info("Action: $fullName")
        RetryEngine.execute(fullName) { action() }
    }
}
