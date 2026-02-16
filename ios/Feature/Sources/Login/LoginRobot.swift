// LoginRobot.swift
// Feature Module - Login Robot
//
// VISIBILITY: This class is `public`—test files CAN and SHOULD use it.
// It is the ONLY entry point for tests to interact with the Login flow.
//
// The Robot encapsulates:
//   - User actions (enter username, tap login)
//   - Assertions (login succeeded, error visible)
//   - Navigation transitions (→ HomeRobot, → ForgotPasswordRobot)
//
// RULES:
//   - Every method returns `Self` (LoginRobot) for fluent chaining.
//   - Navigation methods return the destination Robot.
//   - The Screen is private—tests never see it.
//   - Assertions live HERE, not in tests.

import Foundation

/// Robot for the Login screen. Tests use this class exclusively.
///
/// Usage:
///   LoginRobot()
///       .enterUsername("user@example.com")
///       .enterPassword("password123")
///       .tapLogin()
///       .assertLoginSuccessful()
public final class LoginRobot: BaseRobot<LoginRobot> {

    // The screen is private—invisible to tests.
    private let screen = LoginScreen()

    // MARK: - Init

    public override init() {
        super.init()
        screen.verifyLoaded()
    }

    // MARK: - User Actions

    /// Enters the username into the username field.
    @discardableResult
    public func enterUsername(_ username: String) -> LoginRobot {
        Logger.shared.info("[\(robotName)] Entering username")
        screen.enterUsername(username)
        return this
    }

    /// Enters the password into the password field.
    @discardableResult
    public func enterPassword(_ password: String) -> LoginRobot {
        Logger.shared.info("[\(robotName)] Entering password")
        screen.enterPassword(password)
        return this
    }

    /// Taps the login button, expecting a successful login.
    /// Returns HomeRobot since successful login navigates to the home screen.
    public func tapLogin() -> HomeRobot {
        Logger.shared.info("[\(robotName)] Tapping login button")
        screen.tapLoginButton()
        screen.waitForLoadingToDisappear()
        return navigate(to: HomeRobot.self)
    }

    /// Taps the login button, expecting the login to fail (stays on login screen).
    @discardableResult
    public func tapLoginExpectingFailure() -> LoginRobot {
        Logger.shared.info("[\(robotName)] Tapping login button (expecting failure)")
        screen.tapLoginButton()
        screen.waitForLoadingToDisappear()
        return this
    }

    /// Toggles the "Remember Me" checkbox.
    @discardableResult
    public func toggleRememberMe() -> LoginRobot {
        Logger.shared.info("[\(robotName)] Toggling Remember Me")
        screen.toggleRememberMe()
        return this
    }

    // MARK: - Assertions

    /// Asserts that an error message is visible on the login screen.
    @discardableResult
    public func assertErrorVisible() -> LoginRobot {
        return assertCondition(
            screen.isErrorMessageVisible(),
            "Error message should be visible on login screen"
        )
    }

    /// Asserts that the error message contains the expected text.
    @discardableResult
    public func assertErrorMessage(_ expected: String) -> LoginRobot {
        return assertContains(
            screen.getErrorMessageText(),
            expected,
            "Error message should contain '\(expected)'"
        )
    }

    /// Asserts that the login button is disabled (e.g., empty form).
    @discardableResult
    public func assertLoginButtonDisabled() -> LoginRobot {
        return assertCondition(
            !screen.isLoginButtonEnabled(),
            "Login button should be disabled"
        )
    }

    /// Asserts that the login button is enabled.
    @discardableResult
    public func assertLoginButtonEnabled() -> LoginRobot {
        return assertCondition(
            screen.isLoginButtonEnabled(),
            "Login button should be enabled"
        )
    }
}
