// ElementProtocol.kt
// Core Module - Element Abstraction
//
// Defines the platform-agnostic contract for all UI element interactions.
// The platform adapter module provides the concrete implementation.
//
// VISIBILITY RULE: This interface is `public` so that Screen subclasses
// can declare element properties. However, element instances are only
// used inside Screens—never in Robots or Tests.

package com.enterprise.testing.core.element

/**
 * Platform-agnostic contract for a single UI element.
 *
 * Every mutating method returns `ElementProtocol` for fluent usage
 * inside Screen implementations.
 */
interface ElementProtocol {

    // -- Queries --

    /** Returns the current text content of the element. */
    fun getText(): String

    /** Returns true if the element is visible and interactable. */
    fun isVisible(): Boolean

    /** Returns true if the element is present and enabled for interaction. */
    fun isEnabled(): Boolean

    /** Returns true if the element exists in the hierarchy (visible or not). */
    fun exists(): Boolean

    // -- Actions --

    /** Performs a single tap on the element. */
    fun tap(): ElementProtocol

    /** Performs a double-tap on the element. */
    fun doubleTap(): ElementProtocol

    /** Performs a long press for the given duration (milliseconds). */
    fun longPress(durationMs: Long = 1000L): ElementProtocol

    /** Types the given text into the element. Assumes the element is a text input. */
    fun typeText(text: String): ElementProtocol

    /** Clears all text from the element. */
    fun clearText(): ElementProtocol

    /** Performs a swipe in the given direction. */
    fun swipe(direction: SwipeDirection): ElementProtocol

    // -- Waiting --

    /** Blocks until the element is visible or the timeout expires. */
    fun waitForVisible(timeoutMs: Long? = null): ElementProtocol

    /** Blocks until the element is no longer visible or the timeout expires. */
    fun waitForNotVisible(timeoutMs: Long? = null): ElementProtocol

    /** Blocks until the element exists in the hierarchy. */
    fun waitForExistence(timeoutMs: Long? = null): ElementProtocol
}
