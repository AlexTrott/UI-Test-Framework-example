// ElementProtocol.swift
// Core Module - Element Abstraction
//
// Defines the platform-agnostic contract for all UI element interactions.
// The platform adapter module provides the concrete implementation.
//
// VISIBILITY RULE: This protocol is `public` so that Screen subclasses
// (in the Feature module) can declare element properties. However, the
// actual element instances are only used inside Screens—never in Robots
// or Tests. This is enforced by making Screen's element-returning
// methods `internal` to the Feature module.

import Foundation

/// Platform-agnostic contract for a single UI element.
///
/// Every method that mutates or queries the element returns `Self` or a
/// value type, enabling fluent usage inside Screen implementations.
public protocol ElementProtocol {

    // MARK: - Queries

    /// Returns the current text content of the element (value, label, or placeholder).
    func getText() -> String

    /// Returns `true` if the element exists in the hierarchy and is hittable.
    func isVisible() -> Bool

    /// Returns `true` if the element is present and enabled for interaction.
    func isEnabled() -> Bool

    /// Returns `true` if the element exists in the hierarchy (visible or not).
    func exists() -> Bool

    // MARK: - Actions

    /// Performs a single tap on the element.
    @discardableResult func tap() -> Self

    /// Performs a double-tap on the element.
    @discardableResult func doubleTap() -> Self

    /// Performs a long press for the given duration (seconds).
    @discardableResult func longPress(duration: TimeInterval) -> Self

    /// Types the given text into the element. Assumes the element is a text input.
    @discardableResult func typeText(_ text: String) -> Self

    /// Clears all text from the element.
    @discardableResult func clearText() -> Self

    /// Performs a swipe in the given direction.
    @discardableResult func swipe(direction: SwipeDirection) -> Self

    // MARK: - Waiting

    /// Blocks until the element is visible or the timeout expires.
    /// Throws if the element does not become visible within the timeout.
    @discardableResult func waitForVisible(timeout: TimeInterval?) -> Self

    /// Blocks until the element is no longer visible or the timeout expires.
    @discardableResult func waitForNotVisible(timeout: TimeInterval?) -> Self

    /// Blocks until the element exists in the hierarchy.
    @discardableResult func waitForExistence(timeout: TimeInterval?) -> Self
}

// MARK: - Default Timeout Extensions

public extension ElementProtocol {
    @discardableResult
    func waitForVisible() -> Self {
        waitForVisible(timeout: nil)
    }

    @discardableResult
    func waitForNotVisible() -> Self {
        waitForNotVisible(timeout: nil)
    }

    @discardableResult
    func waitForExistence() -> Self {
        waitForExistence(timeout: nil)
    }

    @discardableResult
    func longPress() -> Self {
        longPress(duration: 1.0)
    }
}
