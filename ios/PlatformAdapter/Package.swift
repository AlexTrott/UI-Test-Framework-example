// swift-tools-version: 5.9
// Package.swift – Platform Adapter Module (iOS / XCUITest)
//
// This module bridges Core abstractions to XCUITest.
// It is the ONLY module that imports XCTest.

import PackageDescription

let package = Package(
    name: "AutomationPlatformAdapter",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "AutomationPlatformAdapter", targets: ["AutomationPlatformAdapter"]),
    ],
    dependencies: [
        .package(path: "../Core"),
    ],
    targets: [
        .target(
            name: "AutomationPlatformAdapter",
            dependencies: [
                .product(name: "AutomationCore", package: "Core"),
            ],
            path: "Sources"
        ),
    ]
)
