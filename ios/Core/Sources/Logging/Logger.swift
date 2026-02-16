// Logger.swift
// Core Module - Logging Abstraction
//
// Provides a pluggable logging facade. The framework ships with a
// console logger; teams can inject their own LogDestination to route
// logs to Allure, XCTest attachments, or any CI reporter.

import Foundation

// MARK: - LogDestination Protocol

/// Implement this protocol to redirect framework logs to custom sinks.
public protocol LogDestination: AnyObject {
    func log(level: LogLevel, message: String, file: String, function: String, line: Int)
}

// MARK: - Default Console Logger

/// Prints formatted log messages to stdout. Used when no custom destination is set.
public final class ConsoleLogDestination: LogDestination {
    public init() {}

    public func log(level: LogLevel, message: String, file: String, function: String, line: Int) {
        let fileName = (file as NSString).lastPathComponent
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("[\(timestamp)] [\(level.label)] [\(fileName):\(line)] \(message)")
    }
}

// MARK: - Logger

/// Central logging facade for all framework components.
///
/// Usage:
///   Logger.shared.info("Tapping login button")
///   Logger.shared.error("Element not found: \(identifier)")
///
/// Custom destination:
///   Logger.shared.destination = MyAllureLogDestination()
public final class Logger {

    public static let shared = Logger()

    /// Pluggable output sink. Defaults to console.
    public var destination: LogDestination = ConsoleLogDestination()

    private init() {}

    public func debug(_ message: @autoclosure () -> String,
                      file: String = #file, function: String = #function, line: Int = #line) {
        emit(.debug, message: message(), file: file, function: function, line: line)
    }

    public func info(_ message: @autoclosure () -> String,
                     file: String = #file, function: String = #function, line: Int = #line) {
        emit(.info, message: message(), file: file, function: function, line: line)
    }

    public func warning(_ message: @autoclosure () -> String,
                        file: String = #file, function: String = #function, line: Int = #line) {
        emit(.warning, message: message(), file: file, function: function, line: line)
    }

    public func error(_ message: @autoclosure () -> String,
                      file: String = #file, function: String = #function, line: Int = #line) {
        emit(.error, message: message(), file: file, function: function, line: line)
    }

    private func emit(_ level: LogLevel, message: String, file: String, function: String, line: Int) {
        guard level >= FrameworkConfiguration.shared.logLevel else { return }
        destination.log(level: level, message: message, file: file, function: function, line: line)
    }
}
