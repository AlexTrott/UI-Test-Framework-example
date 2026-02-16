// LoginScreen.kt
// Feature Module - Login Screen (Page Object)
//
// VISIBILITY: This class is `internal` to the Feature module.
// Tests CANNOT import or instantiate it. Only LoginRobot can.

package com.enterprise.testing.feature.login

import com.enterprise.testing.core.element.Selector
import com.enterprise.testing.core.element.SelectorStrategy
import com.enterprise.testing.core.screen.BaseScreen

/**
 * Encapsulates all element selectors and low-level interactions
 * for the Login screen.
 *
 * NEVER reference this class in test files.
 */
internal class LoginScreen : BaseScreen("Login Screen") {

    // -- Selectors (centralized, static) --

    companion object {
        val usernameField = Selector(
            name = "Username Field",
            strategy = SelectorStrategy.AccessibilityId("login_username_field")
        )

        val passwordField = Selector(
            name = "Password Field",
            strategy = SelectorStrategy.AccessibilityId("login_password_field")
        )

        val loginButton = Selector(
            name = "Login Button",
            strategy = SelectorStrategy.AccessibilityId("login_submit_button")
        )

        val forgotPasswordLink = Selector(
            name = "Forgot Password Link",
            strategy = SelectorStrategy.AccessibilityId("login_forgot_password")
        )

        val errorMessage = Selector(
            name = "Error Message",
            strategy = SelectorStrategy.AccessibilityId("login_error_message")
        )

        val loadingIndicator = Selector(
            name = "Loading Indicator",
            strategy = SelectorStrategy.AccessibilityId("login_loading_indicator")
        )

        val rememberMeToggle = Selector(
            name = "Remember Me Toggle",
            strategy = SelectorStrategy.AccessibilityId("login_remember_me")
        )
    }

    // -- Screen Verification --

    override fun verifyLoaded() {
        element(usernameField).waitForVisible()
        element(loginButton).waitForVisible()
    }

    // -- Actions --

    fun enterUsername(text: String) {
        element(usernameField).clearText().typeText(text)
    }

    fun enterPassword(text: String) {
        element(passwordField).clearText().typeText(text)
    }

    fun tapLoginButton() {
        element(loginButton).tap()
    }

    fun tapForgotPassword() {
        element(forgotPasswordLink).tap()
    }

    fun toggleRememberMe() {
        element(rememberMeToggle).tap()
    }

    // -- Queries --

    fun isErrorMessageVisible(): Boolean = element(errorMessage).isVisible()

    fun getErrorMessageText(): String = element(errorMessage).getText()

    fun isLoadingIndicatorVisible(): Boolean = element(loadingIndicator).isVisible()

    fun isLoginButtonEnabled(): Boolean = element(loginButton).isEnabled()

    fun waitForLoadingToDisappear() {
        element(loadingIndicator).waitForNotVisible(15_000L)
    }
}
