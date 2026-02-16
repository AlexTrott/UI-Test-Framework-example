// XCUIElementAdapter.swift
// Platform Adapter Module - XCUITest Element Implementation
//
// Bridges the Core `ElementProtocol` to Apple's XCUIElement.
// This is the ONLY file in the entire framework that imports XCTest
// for element interactions.
//
// Every action is wrapped in the RetryEngine for flakiness resilience.
// Every interaction is preceded by a smart wait for visibility.

import Foundation
import XCTest

/// Concrete `ElementProtocol` implementation backed by XCUIElement.
///
/// VISIBILITY: This class is `public` only within the PlatformAdapter module.
/// Screens interact with it through the `ElementProtocol` interface—they
/// never see `XCUIElement` directly.
public final class XCUIElementAdapter: ElementProtocol {

    private let xcuiElement: XCUIElement
    private let selector: Selector
    private let app: XCUIApplication

    // MARK: - Init

    init(element: XCUIElement, selector: Selector, app: XCUIApplication) {
        self.xcuiElement = element
        self.selector = selector
        self.app = app
    }

    // MARK: - Queries

    public func getText() -> String {
        let value = (xcuiElement.value as? String) ?? xcuiElement.label
        Logger.shared.debug("getText(\(selector.name)) → '\(value)'")
        return value
    }

    public func isVisible() -> Bool {
        let visible = xcuiElement.exists && xcuiElement.isHittable
        Logger.shared.debug("isVisible(\(selector.name)) → \(visible)")
        return visible
    }

    public func isEnabled() -> Bool {
        let enabled = xcuiElement.exists && xcuiElement.isEnabled
        Logger.shared.debug("isEnabled(\(selector.name)) → \(enabled)")
        return enabled
    }

    public func exists() -> Bool {
        let exists = xcuiElement.exists
        Logger.shared.debug("exists(\(selector.name)) → \(exists)")
        return exists
    }

    // MARK: - Actions

    @discardableResult
    public func tap() -> Self {
        performAction("tap") {
            self.smartWaitBeforeInteraction()
            self.xcuiElement.tap()
        }
        return self
    }

    @discardableResult
    public func doubleTap() -> Self {
        performAction("doubleTap") {
            self.smartWaitBeforeInteraction()
            self.xcuiElement.doubleTap()
        }
        return self
    }

    @discardableResult
    public func longPress(duration: TimeInterval) -> Self {
        performAction("longPress(\(duration)s)") {
            self.smartWaitBeforeInteraction()
            self.xcuiElement.press(forDuration: duration)
        }
        return self
    }

    @discardableResult
    public func typeText(_ text: String) -> Self {
        performAction("typeText") {
            self.smartWaitBeforeInteraction()
            self.xcuiElement.tap()
            self.xcuiElement.typeText(text)
        }
        Logger.shared.info("Typed text into \(selector.name)")
        return self
    }

    @discardableResult
    public func clearText() -> Self {
        performAction("clearText") {
            self.smartWaitBeforeInteraction()
            self.xcuiElement.tap()
            // Select-all and delete approach—works reliably across iOS versions.
            guard let currentValue = self.xcuiElement.value as? String, !currentValue.isEmpty else {
                return
            }
            let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: currentValue.count)
            self.xcuiElement.typeText(deleteString)
        }
        return self
    }

    @discardableResult
    public func swipe(direction: SwipeDirection) -> Self {
        performAction("swipe(\(direction))") {
            switch direction {
            case .up:    self.xcuiElement.swipeUp()
            case .down:  self.xcuiElement.swipeDown()
            case .left:  self.xcuiElement.swipeLeft()
            case .right: self.xcuiElement.swipeRight()
            }
        }
        return self
    }

    // MARK: - Waiting

    @discardableResult
    public func waitForVisible(timeout: TimeInterval?) -> Self {
        let effectiveTimeout = timeout ?? FrameworkConfiguration.shared.globalTimeout
        do {
            try WaitEngine.wait(for: "\(selector.name) visible", timeout: effectiveTimeout) {
                self.isVisible()
            }
        } catch {
            Logger.shared.error("waitForVisible failed: \(selector.name)")
        }
        return self
    }

    @discardableResult
    public func waitForNotVisible(timeout: TimeInterval?) -> Self {
        let effectiveTimeout = timeout ?? FrameworkConfiguration.shared.globalTimeout
        do {
            try WaitEngine.wait(for: "\(selector.name) not visible", timeout: effectiveTimeout) {
                !self.isVisible()
            }
        } catch {
            Logger.shared.error("waitForNotVisible failed: \(selector.name)")
        }
        return self
    }

    @discardableResult
    public func waitForExistence(timeout: TimeInterval?) -> Self {
        let effectiveTimeout = timeout ?? FrameworkConfiguration.shared.globalTimeout
        _ = xcuiElement.waitForExistence(timeout: effectiveTimeout)
        return self
    }

    // MARK: - Private Helpers

    /// Waits for the element to exist before performing any interaction.
    /// This "smart wait" prevents most flakiness caused by animation lag.
    private func smartWaitBeforeInteraction() {
        let timeout = FrameworkConfiguration.shared.globalTimeout
        if !xcuiElement.exists {
            _ = xcuiElement.waitForExistence(timeout: timeout)
        }
    }

    /// Wraps an interaction in the RetryEngine.
    private func performAction(_ name: String, action: @escaping () -> Void) {
        let fullName = "\(selector.name).\(name)"
        Logger.shared.info("Action: \(fullName)")
        do {
            try RetryEngine.execute(actionName: fullName) {
                action()
            }
        } catch {
            Logger.shared.error("Action failed after retries: \(fullName) — \(error)")
        }
    }
}
