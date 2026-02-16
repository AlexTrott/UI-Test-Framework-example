// ElementProviding.swift
// Core Module - Element Factory
//
// Abstracts the creation of platform-specific elements.
// The platform adapter registers its factory at framework init time.

import Foundation

/// Factory protocol that the platform adapter implements to vend elements.
///
/// The Core module never imports XCTest. Instead, the platform adapter
/// injects its `ElementProviding` conformance at startup, and all
/// Screen subclasses use it to resolve selectors into concrete elements.
public protocol ElementProviding {
    /// Resolves a `Selector` into a platform-specific `ElementProtocol` instance.
    func element(for selector: Selector) -> ElementProtocol

    /// Resolves a `Selector` and scrolls the matching element into view
    /// within a scrollable container identified by `containerSelector`.
    func scrollToElement(selector: Selector, in containerSelector: Selector, direction: SwipeDirection, maxSwipes: Int) -> ElementProtocol
}

/// Global element provider registry.
/// The platform adapter sets this once during test suite setup.
public enum ElementProviderRegistry {
    private static var _provider: ElementProviding?

    /// The active element provider. Crashes at runtime if unset—
    /// this is intentional; it surfaces misconfiguration immediately.
    public static var provider: ElementProviding {
        guard let p = _provider else {
            fatalError(
                "[FrameworkError] No ElementProviding registered. " +
                "Call ElementProviderRegistry.register(_:) in your test setUp " +
                "with the platform adapter's provider."
            )
        }
        return p
    }

    /// Registers the platform-specific element provider.
    public static func register(_ provider: ElementProviding) {
        _provider = provider
    }

    /// Clears the provider. Intended for framework-internal tests only.
    internal static func reset() {
        _provider = nil
    }
}
