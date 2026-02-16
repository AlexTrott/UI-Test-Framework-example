// XCUIElementProvider.swift
// Platform Adapter Module - Element Factory
//
// Implements `ElementProviding` using XCUIApplication queries.
// This is the single integration point between the Core's selector
// abstraction and Apple's XCUIElement query system.

import Foundation
import XCTest

/// XCUITest implementation of `ElementProviding`.
///
/// Registered once in test setUp:
///   let app = XCUIApplication()
///   ElementProviderRegistry.register(XCUIElementProvider(app: app))
public final class XCUIElementProvider: ElementProviding {

    private let app: XCUIApplication

    public init(app: XCUIApplication) {
        self.app = app
    }

    // MARK: - ElementProviding

    public func element(for selector: Selector) -> ElementProtocol {
        let xcuiElement = resolveElement(selector)
        return XCUIElementAdapter(element: xcuiElement, selector: selector, app: app)
    }

    public func scrollToElement(
        selector: Selector,
        in containerSelector: Selector,
        direction: SwipeDirection,
        maxSwipes: Int
    ) -> ElementProtocol {
        let target = resolveElement(selector)
        let container = resolveElement(containerSelector)

        for attempt in 1...maxSwipes {
            if target.exists && target.isHittable {
                Logger.shared.info("Element \(selector.name) found after \(attempt - 1) swipe(s)")
                break
            }
            Logger.shared.debug("Scrolling \(direction) in \(containerSelector.name) (attempt \(attempt)/\(maxSwipes))")
            switch direction {
            case .up:    container.swipeUp()
            case .down:  container.swipeDown()
            case .left:  container.swipeLeft()
            case .right: container.swipeRight()
            }
        }

        return XCUIElementAdapter(element: target, selector: selector, app: app)
    }

    // MARK: - Private

    private func resolveElement(_ selector: Selector) -> XCUIElement {
        switch selector.strategy {
        case .accessibilityId(let id):
            // Query across all element types for the accessibility identifier.
            // This is the fastest and most stable lookup.
            return app.descendants(matching: .any).matching(identifier: id).firstMatch

        case .testId(let id):
            // Fall back to label matching for elements tagged with test IDs.
            return app.descendants(matching: .any).matching(
                NSPredicate(format: "label == %@ OR identifier == %@", id, id)
            ).firstMatch

        case .predicate(let predicateString):
            return app.descendants(matching: .any).matching(
                NSPredicate(format: predicateString)
            ).firstMatch
        }
    }
}
