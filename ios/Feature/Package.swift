// swift-tools-version: 5.9
// Package.swift – Feature Module
//
// Contains app-specific Robots and Screens.
// Depends on Core (for base classes) and PlatformAdapter (for providers).
//
// VISIBILITY:
//   - Robot classes are `public` — visible to test targets.
//   - Screen classes are `internal` — invisible outside this module.
//   - Selector constants are `internal` — invisible outside this module.

import PackageDescription

let package = Package(
    name: "AutomationFeature",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "AutomationFeature", targets: ["AutomationFeature"]),
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../PlatformAdapter"),
    ],
    targets: [
        .target(
            name: "AutomationFeature",
            dependencies: [
                .product(name: "AutomationCore", package: "Core"),
                .product(name: "AutomationPlatformAdapter", package: "PlatformAdapter"),
            ],
            path: "Sources"
        ),
    ]
)
