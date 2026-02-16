// EnvironmentConfiguration.swift
// Testing Support Module - Environment-Based Configuration
//
// Provides environment-specific settings for running tests against
// different backends (dev, staging, production).
//
// The active environment is determined by:
//   1. The TEST_ENVIRONMENT env var (set in CI)
//   2. Fallback to .staging if unset

import Foundation

/// Supported test environments.
public enum TestEnvironment: String, CaseIterable {
    case development = "dev"
    case staging = "staging"
    case production = "prod"
}

/// Provides environment-specific configuration values.
public final class EnvironmentConfig {

    public static let shared = EnvironmentConfig()

    public let environment: TestEnvironment
    public let baseURL: String
    public let apiTimeout: TimeInterval
    public let mockServerEnabled: Bool

    private init() {
        let envString = ProcessInfo.processInfo.environment["TEST_ENVIRONMENT"] ?? "staging"
        self.environment = TestEnvironment(rawValue: envString) ?? .staging

        switch self.environment {
        case .development:
            baseURL = "https://dev-api.example.com"
            apiTimeout = 30.0
            mockServerEnabled = true
        case .staging:
            baseURL = "https://staging-api.example.com"
            apiTimeout = 20.0
            mockServerEnabled = false
        case .production:
            baseURL = "https://api.example.com"
            apiTimeout = 15.0
            mockServerEnabled = false
        }

        Logger.shared.info("Test environment: \(environment.rawValue) → \(baseURL)")
    }
}
