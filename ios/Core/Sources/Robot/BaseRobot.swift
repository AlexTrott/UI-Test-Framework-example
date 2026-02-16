// BaseRobot.swift
// Core Module - Robot Pattern Base Class
//
// ARCHITECTURAL RULE:
//   Tests → Robot → Screen → Element → Platform API
//
//   - Tests may ONLY call Robot methods.
//   - Robots call Screen methods.
//   - Screens call Element methods.
//   - Assertions live ONLY in Robots (via the AssertionEngine).
//
// Enforcement:
//   - Robots are `public` and live in the Feature module.
//   - Screens are `internal` to Feature, invisible to Tests.
//   - Elements are accessed only through Screens.
//
// Every Robot method returns `Self` to enable fluent chaining.
// Navigation transitions return the destination Robot type.

import Foundation

/// Base class for all Robots in the framework.
///
/// Concrete Robots subclass this and:
///   1. Instantiate the Screen(s) they operate on.
///   2. Expose user-intent methods (tap, enter, assert).
///   3. Return `self` for chaining, or another Robot for navigation.
///
/// Example:
///   public final class LoginRobot: BaseRobot<LoginRobot> {
///       private let screen = LoginScreen()
///       @discardableResult
///       public func enterUsername(_ text: String) -> LoginRobot {
///           screen.enterUsername(text)
///           return self
///       }
///   }
open class BaseRobot<T: BaseRobot<T>> {

    // MARK: - Assertion Engine

    /// The assertion engine instance for this robot.
    /// Protected: only Robot subclasses should call assertion methods.
    public let assertionEngine = AssertionEngine()

    /// Human-readable name for logging.
    public let robotName: String

    // MARK: - Init

    public init() {
        self.robotName = String(describing: type(of: self))
        Logger.shared.info("Robot created: \(self.robotName)")
    }

    // MARK: - Fluent Self

    /// Returns `self` cast to the concrete subclass type.
    /// Enables `return this` pattern without manual casting.
    @inline(__always)
    public var this: T {
        guard let typed = self as? T else {
            fatalError("BaseRobot generic parameter must match the concrete subclass type")
        }
        return typed
    }

    // MARK: - Assertion Helpers (Robot-only API)

    /// Asserts that a condition is true. Triggers screenshot on failure.
    @discardableResult
    public func assertCondition(
        _ condition: @autoclosure () -> Bool,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) -> T {
        Logger.shared.info("[\(robotName)] Assert: \(message)")
        assertionEngine.assertTrue(condition(), message, file: file, line: line)
        return this
    }

    /// Asserts equality between two values.
    @discardableResult
    public func assertEqual<V: Equatable>(
        _ actual: @autoclosure () -> V,
        _ expected: @autoclosure () -> V,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) -> T {
        Logger.shared.info("[\(robotName)] Assert equal: \(message)")
        assertionEngine.assertEqual(actual(), expected(), message, file: file, line: line)
        return this
    }

    /// Asserts that a string contains a substring.
    @discardableResult
    public func assertContains(
        _ haystack: @autoclosure () -> String,
        _ needle: @autoclosure () -> String,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) -> T {
        Logger.shared.info("[\(robotName)] Assert contains: \(message)")
        assertionEngine.assertContains(haystack(), needle(), message, file: file, line: line)
        return this
    }

    // MARK: - Soft Assertions

    /// Begins a soft-assertion block. Failures are collected, not thrown.
    @discardableResult
    public func beginSoftAssertions() -> T {
        assertionEngine.beginSoftAssertions()
        return this
    }

    /// Ends the soft-assertion block. Throws if any assertions failed.
    @discardableResult
    public func endSoftAssertions(file: String = #file, line: Int = #line) -> T {
        assertionEngine.endSoftAssertions(file: file, line: line)
        return this
    }

    // MARK: - Navigation

    /// Transition helper: returns a new Robot of the specified type.
    /// Use when a user action navigates to a different screen.
    ///
    /// Example:
    ///   func tapLogin() -> HomeRobot { navigate(to: HomeRobot.self) }
    public func navigate<R: BaseRobot<R>>(to robotType: R.Type) -> R {
        Logger.shared.info("[\(robotName)] Navigating to: \(String(describing: robotType))")
        return R()
    }

    // MARK: - Lifecycle Hooks

    /// Override to perform setup before any action (e.g., verify screen loaded).
    open func onRobotReady() {
        // Default: no-op
    }
}
