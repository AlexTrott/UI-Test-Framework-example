// HomeRobot.swift
// Feature Module - Home Robot
//
// Public API for tests to interact with the Home screen.
// Follows the same patterns as LoginRobot.

import Foundation

/// Robot for the Home screen after successful login.
public final class HomeRobot: BaseRobot<HomeRobot> {

    private let screen = HomeScreen()

    // MARK: - Init

    public override init() {
        super.init()
        screen.verifyLoaded()
    }

    // MARK: - Assertions

    /// Asserts that the login was successful by checking the welcome label.
    @discardableResult
    public func assertLoginSuccessful() -> HomeRobot {
        return assertCondition(
            screen.isWelcomeLabelVisible(),
            "Welcome label should be visible after successful login"
        )
    }

    /// Asserts the welcome message contains the expected username.
    @discardableResult
    public func assertWelcomeMessage(_ expectedName: String) -> HomeRobot {
        return assertContains(
            screen.getWelcomeText(),
            expectedName,
            "Welcome message should contain '\(expectedName)'"
        )
    }

    // MARK: - Actions

    /// Taps the logout button and returns to the Login screen.
    public func tapLogout() -> LoginRobot {
        Logger.shared.info("[\(robotName)] Tapping logout")
        screen.tapLogout()
        return navigate(to: LoginRobot.self)
    }

    /// Taps the profile button.
    @discardableResult
    public func tapProfile() -> HomeRobot {
        Logger.shared.info("[\(robotName)] Tapping profile")
        screen.tapProfile()
        return this
    }

    /// Taps the settings button.
    @discardableResult
    public func tapSettings() -> HomeRobot {
        Logger.shared.info("[\(robotName)] Tapping settings")
        screen.tapSettings()
        return this
    }
}
