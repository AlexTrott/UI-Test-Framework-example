// GestureEngine.kt
// Core Module - Gesture Abstraction
//
// Defines the protocol for platform-specific gesture implementations.
// Coordinate-based gestures use normalized coordinates (0.0–1.0).

package com.enterprise.testing.core.gesture

import com.enterprise.testing.core.element.Selector
import com.enterprise.testing.core.logging.Logger

/**
 * Normalized screen coordinate. Values 0.0–1.0.
 */
data class NormalizedPoint(val x: Double, val y: Double) {
    init {
        require(x in 0.0..1.0 && y in 0.0..1.0) {
            "Normalized coordinates must be in 0.0–1.0 range, got ($x, $y)"
        }
    }
}

/**
 * Interface for platform-specific gesture providers.
 *
 * The Core module defines what gestures are available;
 * the Platform Adapter module implements them.
 */
interface GestureProviding {
    /** Swipes from one normalized point to another. */
    fun swipe(from: NormalizedPoint, to: NormalizedPoint, durationMs: Long = 300L)

    /** Performs a drag-and-drop from one element to another. */
    fun dragAndDrop(from: Selector, to: Selector, holdDurationMs: Long = 1000L)

    /** Performs a pinch gesture. scale > 1.0 = zoom in, < 1.0 = zoom out. */
    fun pinch(scale: Double, velocity: Double)

    /** Performs a rotation gesture. Angle in radians. */
    fun rotate(angle: Double, velocity: Double)
}

/**
 * Global gesture provider registry.
 */
object GestureProviderRegistry {
    private var _provider: GestureProviding? = null

    val provider: GestureProviding
        get() = _provider
            ?: error(
                "[FrameworkError] No GestureProviding registered. " +
                "Call GestureProviderRegistry.register() in your test setUp."
            )

    fun register(provider: GestureProviding) {
        _provider = provider
        Logger.info("GestureProviding registered: ${provider::class.simpleName}")
    }

    internal fun reset() {
        _provider = null
    }
}
