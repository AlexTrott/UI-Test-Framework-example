// LoginTests.swift
// Test Target - End-to-End Login Tests
//
// ARCHITECTURAL COMPLIANCE:
//   ✓ Tests interact ONLY with Robots (LoginRobot, HomeRobot).
//   ✓ No Screen references.
//   ✓ No Element references.
//   ✓ No assertions in this file—all assertions are Robot methods.
//   ✓ No inline selectors.
//
// Each test reads like a user story:
//   GIVEN the login screen is displayed
//   WHEN the user enters valid credentials and taps login
//   THEN the home screen is displayed with a welcome message

import XCTest

// In a real Xcode project:
//   import AutomationFeature
//   import AutomationTestSupport
//   import AutomationPlatformAdapter

/// End-to-end tests for the Login flow.
final class LoginTests: BaseUITest {

    // MARK: - Happy Path

    func testSuccessfulLoginNavigatesToHome() {
        let user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()
            .assertLoginSuccessful()
            .assertWelcomeMessage(user.displayName)
    }

    func testSuccessfulLoginWithRememberMe() {
        let user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .toggleRememberMe()
            .tapLogin()
            .assertLoginSuccessful()
    }

    // MARK: - Error Cases

    func testInvalidCredentialsShowsError() {
        let user = UserBuilder.invalidUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLoginExpectingFailure()
            .assertErrorVisible()
            .assertErrorMessage("Invalid credentials")
    }

    func testEmptyUsernameDisablesLoginButton() {
        LoginRobot()
            .enterPassword("SomePassword123!")
            .assertLoginButtonDisabled()
    }

    func testEmptyPasswordDisablesLoginButton() {
        LoginRobot()
            .enterUsername("user@example.com")
            .assertLoginButtonDisabled()
    }

    // MARK: - Soft Assertions Demo

    func testLoginScreenElementsPresent() {
        LoginRobot()
            .beginSoftAssertions()
            .assertLoginButtonEnabled()   // Will check all and report at end
            .endSoftAssertions()
    }

    // MARK: - Navigation

    func testLogoutReturnsToLoginScreen() {
        let user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()
            .assertLoginSuccessful()
            .tapLogout()
            .assertLoginButtonEnabled()   // Back on login screen
    }
}
