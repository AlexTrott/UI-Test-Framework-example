// XCUIGestureProvider.swift
// Platform Adapter Module - XCUITest Gesture Implementation

import Foundation
import XCTest

/// XCUITest implementation of `GestureProviding`.
public final class XCUIGestureProvider: GestureProviding {

    private let app: XCUIApplication

    public init(app: XCUIApplication) {
        self.app = app
    }

    public func swipe(from start: NormalizedPoint, to end: NormalizedPoint, duration: TimeInterval) {
        Logger.shared.info("Gesture: swipe from (\(start.x),\(start.y)) to (\(end.x),\(end.y))")
        let startCoord = app.coordinate(
            withNormalizedOffset: CGVector(dx: start.x, dy: start.y)
        )
        let endCoord = app.coordinate(
            withNormalizedOffset: CGVector(dx: end.x, dy: end.y)
        )
        startCoord.press(forDuration: 0.05, thenDragTo: endCoord, withVelocity: .default, thenHoldForDuration: 0.0)
    }

    public func dragAndDrop(from: Selector, to: Selector, pressDuration: TimeInterval) {
        Logger.shared.info("Gesture: drag from \(from.name) to \(to.name)")
        let provider = ElementProviderRegistry.provider as! XCUIElementProvider
        let sourceElement = provider.element(for: from)
        let targetElement = provider.element(for: to)

        // We need the raw XCUIElement references for drag-and-drop.
        // Since we can't access them directly, we use coordinate-based approach.
        let sourceCoord = app.descendants(matching: .any)
            .matching(identifier: extractId(from: from))
            .firstMatch
            .coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))

        let targetCoord = app.descendants(matching: .any)
            .matching(identifier: extractId(from: to))
            .firstMatch
            .coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))

        sourceCoord.press(forDuration: pressDuration, thenDragTo: targetCoord)
    }

    public func pinch(scale: Double, velocity: Double) {
        Logger.shared.info("Gesture: pinch scale=\(scale) velocity=\(velocity)")
        app.pinch(withScale: CGFloat(scale), velocity: CGFloat(velocity))
    }

    public func rotate(angle: Double, velocity: Double) {
        Logger.shared.info("Gesture: rotate angle=\(angle) velocity=\(velocity)")
        app.rotate(CGFloat(angle), withVelocity: CGFloat(velocity))
    }

    // MARK: - Private

    private func extractId(from selector: Selector) -> String {
        switch selector.strategy {
        case .accessibilityId(let id), .testId(let id):
            return id
        case .predicate(let pred):
            return pred
        }
    }
}
