// LoginScreen.swift
// Feature Module - Login Screen (Page Object)
//
// VISIBILITY: This class is `internal` to the Feature module.
// Tests CANNOT import or instantiate it. Only LoginRobot can.
//
// All selectors are defined as static constants here—no inline
// strings anywhere in the codebase.

import Foundation

// Imports from Core (via the umbrella module).
// In a real Xcode project, this would be:
//   import AutomationCore

/// Encapsulates all element selectors and low-level interactions
/// for the Login screen.
///
/// NEVER reference this class in test files.
final class LoginScreen: BaseScreen {

    // MARK: - Selectors (centralized, static)

    static let usernameField = Selector(
        name: "Username Field",
        strategy: .accessibilityId("login_username_field")
    )

    static let passwordField = Selector(
        name: "Password Field",
        strategy: .accessibilityId("login_password_field")
    )

    static let loginButton = Selector(
        name: "Login Button",
        strategy: .accessibilityId("login_submit_button")
    )

    static let forgotPasswordLink = Selector(
        name: "Forgot Password Link",
        strategy: .accessibilityId("login_forgot_password")
    )

    static let errorMessage = Selector(
        name: "Error Message",
        strategy: .accessibilityId("login_error_message")
    )

    static let loadingIndicator = Selector(
        name: "Loading Indicator",
        strategy: .accessibilityId("login_loading_indicator")
    )

    static let rememberMeToggle = Selector(
        name: "Remember Me Toggle",
        strategy: .accessibilityId("login_remember_me")
    )

    // MARK: - Init

    init() {
        super.init(screenName: "Login Screen")
    }

    // MARK: - Screen Verification

    override func verifyLoaded() {
        element(LoginScreen.usernameField).waitForVisible()
        element(LoginScreen.loginButton).waitForVisible()
    }

    // MARK: - Actions

    func enterUsername(_ text: String) {
        element(LoginScreen.usernameField).clearText().typeText(text)
    }

    func enterPassword(_ text: String) {
        element(LoginScreen.passwordField).clearText().typeText(text)
    }

    func tapLoginButton() {
        element(LoginScreen.loginButton).tap()
    }

    func tapForgotPassword() {
        element(LoginScreen.forgotPasswordLink).tap()
    }

    func toggleRememberMe() {
        element(LoginScreen.rememberMeToggle).tap()
    }

    // MARK: - Queries

    func isErrorMessageVisible() -> Bool {
        element(LoginScreen.errorMessage).isVisible()
    }

    func getErrorMessageText() -> String {
        element(LoginScreen.errorMessage).getText()
    }

    func isLoadingIndicatorVisible() -> Bool {
        element(LoginScreen.loadingIndicator).isVisible()
    }

    func isLoginButtonEnabled() -> Bool {
        element(LoginScreen.loginButton).isEnabled()
    }

    func waitForLoadingToDisappear() {
        element(LoginScreen.loadingIndicator).waitForNotVisible(timeout: 15.0)
    }
}
