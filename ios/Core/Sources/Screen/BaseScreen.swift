// BaseScreen.swift
// Core Module - Screen Abstraction (Page Object)
//
// ARCHITECTURAL RULE:
//   - Screens encapsulate element selectors and low-level interactions.
//   - Screens are NEVER directly accessed by Tests—only by Robots.
//   - Element references must NOT leak beyond the Screen.
//
// Enforcement strategy (Swift):
//   Screen subclasses live in the Feature module. Their initializers
//   are `internal`, making them invisible to the Tests module.
//   Only Robots (also in Feature) can instantiate Screens.

import Foundation

/// Base class for all Screen (Page Object) definitions.
///
/// Subclass this for each distinct screen or component in the app.
/// Define selectors as `static let` properties and expose behavioral
/// methods (not raw elements) that Robots call.
///
/// Example:
///   final class LoginScreen: BaseScreen {
///       static let usernameField = Selector(name: "Username", strategy: .accessibilityId("login_username"))
///       ...
///       func enterUsername(_ text: String) { element(LoginScreen.usernameField).clearText().typeText(text) }
///   }
open class BaseScreen {

    /// The element provider (resolved from the registry at init time).
    private let elementProvider: ElementProviding

    /// Human-readable name of this screen, used in logs.
    public let screenName: String

    // MARK: - Init

    public init(screenName: String? = nil) {
        self.elementProvider = ElementProviderRegistry.provider
        self.screenName = screenName ?? String(describing: type(of: self))
        Logger.shared.info("Screen initialized: \(self.screenName)")
    }

    // MARK: - Element Resolution

    /// Resolves a Selector into a platform-specific element.
    ///
    /// This method is the ONLY way to obtain an element reference.
    /// It is `public` so Feature-module Screens can call it, but the
    /// Screens themselves are `internal` to Feature, preventing Tests
    /// from reaching through.
    public func element(_ selector: Selector) -> ElementProtocol {
        Logger.shared.debug("Resolving element: \(selector.name) via \(selector.strategy.description)")
        return elementProvider.element(for: selector)
    }

    /// Scrolls to find an element inside a scrollable container.
    public func scrollToElement(
        _ selector: Selector,
        in containerSelector: Selector,
        direction: SwipeDirection = .up,
        maxSwipes: Int = 5
    ) -> ElementProtocol {
        Logger.shared.info("Scrolling to element: \(selector.name) in \(containerSelector.name)")
        return elementProvider.scrollToElement(
            selector: selector,
            in: containerSelector,
            direction: direction,
            maxSwipes: maxSwipes
        )
    }

    // MARK: - Screen Verification

    /// Override in subclasses to define elements that prove this screen is loaded.
    /// Called by Robots before interacting with the screen.
    open func verifyLoaded() {
        // Default: no-op. Subclasses should wait for a key element.
    }
}
