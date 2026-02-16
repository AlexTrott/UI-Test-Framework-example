// Selector.swift
// Core Module - Locator Strategy
//
// Defines a strict, prioritized locator hierarchy:
//   1. Accessibility Identifier (preferred)
//   2. Stable resource/test ID
//   3. XPath / predicate string (last resort)
//
// All selectors are centralized here. Robots and Screens reference
// Selector values—never raw strings.

import Foundation

/// Represents a single locator strategy for finding a UI element.
///
/// Design decision: we model this as an enum rather than a string so
/// the compiler enforces which locator type is used. This prevents
/// engineers from accidentally inlining arbitrary strings.
public enum SelectorStrategy: Sendable {
    /// Accessibility identifier — the preferred locator.
    /// Stable across UI changes, works with accessibility tools.
    case accessibilityId(String)

    /// A secondary stable identifier (e.g., `accessibilityLabel` or test-specific tag).
    case testId(String)

    /// NSPredicate string evaluated against the element tree.
    /// Use sparingly; fragile and slower than ID-based lookups.
    case predicate(String)

    /// Human-readable description for logging.
    public var description: String {
        switch self {
        case .accessibilityId(let id):
            return "accessibilityId(\(id))"
        case .testId(let id):
            return "testId(\(id))"
        case .predicate(let expr):
            return "predicate(\(expr))"
        }
    }
}

/// A named selector that binds a human-readable label to a strategy.
///
/// Usage in Screen definitions:
///   static let usernameField = Selector(name: "Username Field", strategy: .accessibilityId("login_username"))
public struct Selector: Sendable {
    /// Human-readable name used in logs and failure messages.
    public let name: String

    /// The locator strategy used to resolve this element on screen.
    public let strategy: SelectorStrategy

    public init(name: String, strategy: SelectorStrategy) {
        self.name = name
        self.strategy = strategy
    }
}
