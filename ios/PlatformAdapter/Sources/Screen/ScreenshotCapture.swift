// ScreenshotCapture.swift
// Platform Adapter Module - Screenshot Utility
//
// Captures screenshots using XCUIScreen and attaches them to the
// XCTest report as XCTAttachment objects.

import Foundation
import XCTest

/// Utility for capturing and attaching screenshots to test reports.
public enum ScreenshotCapture {

    /// Captures a full-screen screenshot and attaches it to the current test.
    ///
    /// - Parameters:
    ///   - name: Label for the attachment (appears in Xcode test report).
    ///   - activity: Optional XCTActivity to attach to. If nil, attaches to current.
    public static func capture(name: String, lifetime: XCTAttachment.Lifetime = .keepAlways) -> XCTAttachment {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = lifetime
        Logger.shared.info("Screenshot captured: \(name)")
        return attachment
    }
}

/// AssertionReportingHook implementation that captures screenshots on failure
/// and attaches them to XCTest reports.
public final class XCTestAssertionReporter: AssertionReportingHook {

    private weak var testCase: XCTestCase?

    public init(testCase: XCTestCase) {
        self.testCase = testCase
    }

    public func assertionPassed(message: String, file: String, line: Int) {
        // No-op for passing assertions; avoids log noise.
    }

    public func assertionFailed(message: String, file: String, line: Int) {
        Logger.shared.error("Assertion failed: \(message) at \((file as NSString).lastPathComponent):\(line)")
    }

    public func screenshotRequested(context: String) {
        let attachment = ScreenshotCapture.capture(name: "Failure: \(context)")
        testCase?.add(attachment)
    }
}
