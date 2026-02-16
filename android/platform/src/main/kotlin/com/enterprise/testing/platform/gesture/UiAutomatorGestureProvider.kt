// UiAutomatorGestureProvider.kt
// Platform Adapter Module - UIAutomator Gesture Implementation

package com.enterprise.testing.platform.gesture

import android.graphics.Point
import androidx.test.uiautomator.By
import androidx.test.uiautomator.UiDevice
import com.enterprise.testing.core.element.Selector
import com.enterprise.testing.core.element.SelectorStrategy
import com.enterprise.testing.core.gesture.GestureProviding
import com.enterprise.testing.core.gesture.NormalizedPoint
import com.enterprise.testing.core.logging.Logger

/**
 * UIAutomator implementation of [GestureProviding].
 */
class UiAutomatorGestureProvider(
    private val device: UiDevice
) : GestureProviding {

    override fun swipe(from: NormalizedPoint, to: NormalizedPoint, durationMs: Long) {
        Logger.info("Gesture: swipe from (${from.x},${from.y}) to (${to.x},${to.y})")
        val displayWidth = device.displayWidth
        val displayHeight = device.displayHeight

        val startX = (from.x * displayWidth).toInt()
        val startY = (from.y * displayHeight).toInt()
        val endX = (to.x * displayWidth).toInt()
        val endY = (to.y * displayHeight).toInt()
        val steps = (durationMs / 5).toInt().coerceAtLeast(2)

        device.swipe(startX, startY, endX, endY, steps)
    }

    override fun dragAndDrop(from: Selector, to: Selector, holdDurationMs: Long) {
        Logger.info("Gesture: drag from ${from.name} to ${to.name}")
        val sourceCenter = findCenter(from)
        val targetCenter = findCenter(to)

        if (sourceCenter != null && targetCenter != null) {
            device.drag(sourceCenter.x, sourceCenter.y, targetCenter.x, targetCenter.y, 40)
        } else {
            Logger.error("Drag-and-drop failed: source or target not found")
        }
    }

    override fun pinch(scale: Double, velocity: Double) {
        Logger.warning("Gesture: pinch is not natively supported by UIAutomator. " +
            "Use a coordinate-based swipe pair as a workaround.")
        // UIAutomator does not support multi-touch pinch natively.
        // Document the limitation; teams can implement via Espresso or custom instrumentation.
    }

    override fun rotate(angle: Double, velocity: Double) {
        Logger.warning("Gesture: rotate is not natively supported by UIAutomator. " +
            "Document this as a known platform deviation.")
    }

    // -- Private --

    private fun findCenter(selector: Selector): Point? {
        val obj = when (val strategy = selector.strategy) {
            is SelectorStrategy.AccessibilityId -> device.findObject(By.desc(strategy.id))
            is SelectorStrategy.ResourceId -> device.findObject(By.res(strategy.id))
            is SelectorStrategy.UiSelectorExpr -> device.findObject(By.desc(strategy.expression))
        }
        val bounds = obj?.visibleBounds ?: return null
        return Point(bounds.centerX(), bounds.centerY())
    }
}
