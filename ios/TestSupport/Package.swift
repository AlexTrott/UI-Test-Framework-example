// swift-tools-version: 5.9
// Package.swift – Testing Support Module

import PackageDescription

let package = Package(
    name: "AutomationTestSupport",
    platforms: [.iOS(.v15), .macOS(.v13)],
    products: [
        .library(name: "AutomationTestSupport", targets: ["AutomationTestSupport"]),
    ],
    dependencies: [
        .package(path: "../Core"),
    ],
    targets: [
        .target(
            name: "AutomationTestSupport",
            dependencies: [
                .product(name: "AutomationCore", package: "Core"),
            ],
            path: "Sources"
        ),
    ]
)
