// TestDataBuilder.swift
// Testing Support Module - Test Data Builders
//
// Provides builder-pattern objects for constructing test data.
// Prevents hardcoded strings scattered across test files.

import Foundation

/// Builder for user credentials used in login tests.
///
/// Usage:
///   let user = UserBuilder().withUsername("admin").withPassword("secret").build()
public final class UserBuilder {
    private var username: String = "testuser@example.com"
    private var password: String = "Test1234!"
    private var displayName: String = "Test User"

    public init() {}

    @discardableResult
    public func withUsername(_ username: String) -> UserBuilder {
        self.username = username
        return self
    }

    @discardableResult
    public func withPassword(_ password: String) -> UserBuilder {
        self.password = password
        return self
    }

    @discardableResult
    public func withDisplayName(_ name: String) -> UserBuilder {
        self.displayName = name
        return self
    }

    public func build() -> TestUser {
        TestUser(username: username, password: password, displayName: displayName)
    }

    // MARK: - Presets

    /// A valid user that can log in successfully.
    public static func validUser() -> TestUser {
        UserBuilder()
            .withUsername("valid.user@example.com")
            .withPassword("ValidPass123!")
            .withDisplayName("Valid User")
            .build()
    }

    /// A user with invalid credentials (wrong password).
    public static func invalidUser() -> TestUser {
        UserBuilder()
            .withUsername("valid.user@example.com")
            .withPassword("WrongPassword")
            .withDisplayName("Valid User")
            .build()
    }

    /// A locked-out user account.
    public static func lockedUser() -> TestUser {
        UserBuilder()
            .withUsername("locked.user@example.com")
            .withPassword("LockedPass123!")
            .withDisplayName("Locked User")
            .build()
    }
}

/// Immutable test user data.
public struct TestUser {
    public let username: String
    public let password: String
    public let displayName: String
}
