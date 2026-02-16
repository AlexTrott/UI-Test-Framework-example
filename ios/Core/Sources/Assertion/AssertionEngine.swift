// AssertionEngine.swift
// Core Module - Business-Readable Assertions
//
// ARCHITECTURAL RULE: Assertions live ONLY in the Robot layer.
// This engine provides the primitives that BaseRobot exposes
// to concrete Robot subclasses. Tests never call these directly.
//
// Supports two modes:
//   1. Fail-fast (default): first failure stops the test.
//   2. Soft assertions: failures are collected and reported at the end.

import Foundation

/// A recorded soft-assertion failure.
public struct AssertionFailure: CustomStringConvertible {
    public let message: String
    public let file: String
    public let line: Int

    public var description: String {
        "\(message) (\((file as NSString).lastPathComponent):\(line))"
    }
}

/// Hooks that reporting adapters can implement to receive assertion events.
public protocol AssertionReportingHook: AnyObject {
    func assertionPassed(message: String, file: String, line: Int)
    func assertionFailed(message: String, file: String, line: Int)
    func screenshotRequested(context: String)
}

/// The core assertion engine.
///
/// Usage (inside a Robot):
///   assertionEngine.assertTrue(element.isVisible(), "Login button should be visible")
///
/// Soft assertion mode:
///   assertionEngine.beginSoftAssertions()
///   // ... multiple assertions ...
///   assertionEngine.endSoftAssertions() // throws if any failed
public final class AssertionEngine {

    // MARK: - State

    private var softMode: Bool = false
    private var collectedFailures: [AssertionFailure] = []

    /// Optional hook for reporting adapters (Allure, XCTest attachments, etc.).
    public var reportingHook: AssertionReportingHook?

    // MARK: - Init

    public init() {}

    // MARK: - Soft Assertion Control

    /// Enters soft-assertion mode. Failures are collected instead of thrown.
    public func beginSoftAssertions() {
        softMode = true
        collectedFailures = []
        Logger.shared.info("Soft assertion mode: ON")
    }

    /// Exits soft-assertion mode and reports any collected failures.
    /// If there are failures, they are joined into a single failure message.
    public func endSoftAssertions(file: String = #file, line: Int = #line) {
        softMode = false
        guard !collectedFailures.isEmpty else {
            Logger.shared.info("Soft assertion mode: OFF — all passed")
            return
        }

        let summary = collectedFailures
            .enumerated()
            .map { "  \($0.offset + 1). \($0.element.description)" }
            .joined(separator: "\n")

        let message = "Soft assertions failed (\(collectedFailures.count)):\n\(summary)"
        collectedFailures = []
        Logger.shared.error(message)
        triggerFailure(message: message, file: file, line: line)
    }

    /// Returns the current list of soft-assertion failures (for inspection in tests).
    public var pendingFailures: [AssertionFailure] { collectedFailures }

    // MARK: - Assertion Primitives

    public func assertTrue(
        _ condition: @autoclosure () -> Bool,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) {
        if condition() {
            reportingHook?.assertionPassed(message: message, file: file, line: line)
            Logger.shared.debug("Assertion passed: \(message)")
        } else {
            handleFailure(message: "assertTrue failed — \(message)", file: file, line: line)
        }
    }

    public func assertFalse(
        _ condition: @autoclosure () -> Bool,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) {
        assertTrue(!condition(), message, file: file, line: line)
    }

    public func assertEqual<T: Equatable>(
        _ actual: @autoclosure () -> T,
        _ expected: @autoclosure () -> T,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) {
        let a = actual()
        let e = expected()
        if a == e {
            reportingHook?.assertionPassed(message: message, file: file, line: line)
            Logger.shared.debug("Assertion passed: \(message) (actual=\(a))")
        } else {
            handleFailure(
                message: "assertEqual failed — \(message). Expected: \(e), Got: \(a)",
                file: file,
                line: line
            )
        }
    }

    public func assertContains(
        _ haystack: @autoclosure () -> String,
        _ needle: @autoclosure () -> String,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) {
        let h = haystack()
        let n = needle()
        if h.contains(n) {
            reportingHook?.assertionPassed(message: message, file: file, line: line)
            Logger.shared.debug("Assertion passed: \(message)")
        } else {
            handleFailure(
                message: "assertContains failed — \(message). '\(h)' does not contain '\(n)'",
                file: file,
                line: line
            )
        }
    }

    // MARK: - Failure Handling

    private func handleFailure(message: String, file: String, line: Int) {
        Logger.shared.error("Assertion failed: \(message)")
        reportingHook?.assertionFailed(message: message, file: file, line: line)

        if FrameworkConfiguration.shared.screenshotOnFailure {
            reportingHook?.screenshotRequested(context: message)
        }

        if softMode {
            collectedFailures.append(AssertionFailure(message: message, file: file, line: line))
        } else {
            triggerFailure(message: message, file: file, line: line)
        }
    }

    /// Triggers an actual test failure. Subclasses or adapters override this
    /// to hook into XCTest or JUnit.
    ///
    /// Default implementation calls `preconditionFailure` which crashes the process.
    /// The platform adapter should override via `failureHandler`.
    public var failureHandler: ((String, String, Int) -> Void)?

    private func triggerFailure(message: String, file: String, line: Int) {
        if let handler = failureHandler {
            handler(message, file, line)
        } else {
            // Fallback when no XCTest failure handler is registered.
            preconditionFailure(message, file: file, line: line)
        }
    }
}
