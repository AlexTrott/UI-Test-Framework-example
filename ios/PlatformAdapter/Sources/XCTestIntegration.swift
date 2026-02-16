// XCTestIntegration.swift
// Platform Adapter Module - XCTest Bootstrap
//
// Provides a base test class that wires up the entire framework:
//   - Registers the XCUIElementProvider
//   - Registers the XCUIGestureProvider
//   - Configures the assertion failure handler to route to XCTFail
//   - Attaches the screenshot reporter
//
// All test classes should inherit from `BaseUITest` instead of `XCTestCase`.

import Foundation
import XCTest

/// Base class for all UI tests.
///
/// Subclass this in your test target:
///
///   final class LoginTests: BaseUITest {
///       func testSuccessfulLogin() {
///           LoginRobot()
///               .enterUsername("user@example.com")
///               .enterPassword("password123")
///               .tapLogin()
///               .assertLoginSuccessful()
///       }
///   }
open class BaseUITest: XCTestCase {

    /// The application under test. Subclasses can override launch arguments.
    public private(set) var app: XCUIApplication!

    // MARK: - Lifecycle

    open override func setUp() {
        super.setUp()
        continueAfterFailure = !FrameworkConfiguration.shared.failFast

        app = XCUIApplication()
        configureLaunchArguments(app)
        app.launch()

        // Register platform providers.
        ElementProviderRegistry.register(XCUIElementProvider(app: app))
        GestureProviderRegistry.register(XCUIGestureProvider(app: app))

        Logger.shared.info("===== Test started: \(name) =====")
    }

    open override func tearDown() {
        Logger.shared.info("===== Test finished: \(name) =====")

        if FrameworkConfiguration.shared.screenshotOnFailure {
            let attachment = ScreenshotCapture.capture(name: "Test end: \(name)", lifetime: .deleteOnSuccess)
            add(attachment)
        }

        app = nil
        super.tearDown()
    }

    // MARK: - Configuration Hooks

    /// Override to add launch arguments or environment variables.
    /// Called before `app.launch()`.
    open func configureLaunchArguments(_ app: XCUIApplication) {
        // Inject any environment-based config.
        let env = FrameworkConfiguration.shared.environment
        for (key, value) in env {
            app.launchEnvironment[key] = value
        }
    }

    // MARK: - Assertion Failure Routing

    /// Creates an assertion failure handler that routes to XCTFail.
    /// Robots call this to wire their AssertionEngine to XCTest.
    public func makeFailureHandler() -> (String, String, Int) -> Void {
        return { [weak self] message, file, line in
            self?.recordFailure(
                withDescription: message,
                inFile: file,
                atLine: line,
                expected: true
            )
        }
    }
}
