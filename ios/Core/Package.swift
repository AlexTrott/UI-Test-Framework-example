// swift-tools-version: 5.9
// Package.swift – Core Module
//
// The Core module contains all platform-agnostic abstractions:
//   - BaseRobot, BaseScreen
//   - ElementProtocol, Selector
//   - WaitEngine, RetryEngine, GestureEngine
//   - AssertionEngine
//   - Logger, Configuration
//
// This module has ZERO platform dependencies. It never imports XCTest,
// UIKit, or any Apple framework beyond Foundation.

import PackageDescription

let package = Package(
    name: "AutomationCore",
    platforms: [.iOS(.v15), .macOS(.v13)],
    products: [
        .library(name: "AutomationCore", targets: ["AutomationCore"]),
    ],
    targets: [
        .target(
            name: "AutomationCore",
            path: "Sources"
        ),
    ]
)
