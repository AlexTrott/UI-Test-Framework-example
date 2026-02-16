// GestureEngine.swift
// Core Module - Gesture Abstraction
//
// Defines the protocol for platform-specific gesture implementations.
// The platform adapter provides the concrete implementation.
//
// Coordinate-based gestures use normalized coordinates (0.0–1.0)
// so they are screen-size independent.

import Foundation

/// Normalized screen coordinate. Values 0.0–1.0.
public struct NormalizedPoint: Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        precondition((0...1).contains(x) && (0...1).contains(y),
                     "Normalized coordinates must be in 0.0–1.0 range")
        self.x = x
        self.y = y
    }
}

/// Protocol for platform-specific gesture providers.
///
/// The Core module defines what gestures are available;
/// the Platform Adapter module implements them.
public protocol GestureProviding {

    /// Swipes from one normalized point to another.
    func swipe(from: NormalizedPoint, to: NormalizedPoint, duration: TimeInterval)

    /// Performs a drag-and-drop from one element to another.
    func dragAndDrop(from: Selector, to: Selector, pressDuration: TimeInterval)

    /// Performs a pinch gesture (zoom in/out) centered on the screen.
    /// `scale` > 1.0 = zoom in, < 1.0 = zoom out.
    func pinch(scale: Double, velocity: Double)

    /// Performs a rotation gesture.
    /// `angle` is in radians.
    func rotate(angle: Double, velocity: Double)
}

/// Global gesture provider registry, mirrors `ElementProviderRegistry`.
public enum GestureProviderRegistry {
    private static var _provider: GestureProviding?

    public static var provider: GestureProviding {
        guard let p = _provider else {
            fatalError(
                "[FrameworkError] No GestureProviding registered. " +
                "Call GestureProviderRegistry.register(_:) in your test setUp."
            )
        }
        return p
    }

    public static func register(_ provider: GestureProviding) {
        _provider = provider
    }

    internal static func reset() {
        _provider = nil
    }
}
