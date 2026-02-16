// TestTags.swift
// Testing Support Module - Test Tagging & Categorization
//
// Provides constants for categorizing tests. Used for:
//   - CI pipeline filtering (run only smoke tests on PR)
//   - Device farm sharding (run P0 on all devices, P2 on phone only)
//   - Reporting (group results by feature area)
//
// Usage in tests:
//   func testLogin() throws {
//       try XCTSkipUnless(TestTags.shouldRun(.smoke))
//       ...
//   }

import Foundation

/// Test category tags for filtering and sharding.
public enum TestTag: String, CaseIterable {
    case smoke = "smoke"
    case regression = "regression"
    case p0 = "p0"
    case p1 = "p1"
    case p2 = "p2"
    case login = "login"
    case onboarding = "onboarding"
    case settings = "settings"
    case payments = "payments"
}

public enum TestTags {

    /// Returns true if the given tag is included in the current test run.
    ///
    /// Controlled by the `TEST_TAGS` environment variable (comma-separated).
    /// If `TEST_TAGS` is unset, ALL tags are considered active (run everything).
    public static func shouldRun(_ tag: TestTag) -> Bool {
        guard let tagsEnv = ProcessInfo.processInfo.environment["TEST_TAGS"] else {
            return true // No filter → run everything.
        }

        let activeTags = Set(tagsEnv.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) })
        return activeTags.contains(tag.rawValue)
    }

    /// Returns true if ALL of the given tags are active.
    public static func shouldRunAll(_ tags: [TestTag]) -> Bool {
        tags.allSatisfy { shouldRun($0) }
    }

    /// Returns true if ANY of the given tags are active.
    public static func shouldRunAny(_ tags: [TestTag]) -> Bool {
        tags.contains { shouldRun($0) }
    }
}
