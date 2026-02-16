// LoginRobot.kt
// Feature Module - Login Robot
//
// VISIBILITY: This class is `public`—test files CAN and SHOULD use it.
// It is the ONLY entry point for tests to interact with the Login flow.

package com.enterprise.testing.feature.login

import com.enterprise.testing.core.logging.Logger
import com.enterprise.testing.core.robot.BaseRobot
import com.enterprise.testing.feature.home.HomeRobot

/**
 * Robot for the Login screen. Tests use this class exclusively.
 *
 * Usage:
 *   LoginRobot()
 *       .enterUsername("user@example.com")
 *       .enterPassword("password123")
 *       .tapLogin()
 *       .assertLoginSuccessful()
 */
class LoginRobot : BaseRobot<LoginRobot>() {

    // The screen is private—invisible to tests.
    private val screen = LoginScreen()

    init {
        screen.verifyLoaded()
    }

    // -- User Actions --

    /** Enters the username into the username field. */
    fun enterUsername(username: String): LoginRobot {
        Logger.info("[$robotName] Entering username")
        screen.enterUsername(username)
        return self
    }

    /** Enters the password into the password field. */
    fun enterPassword(password: String): LoginRobot {
        Logger.info("[$robotName] Entering password")
        screen.enterPassword(password)
        return self
    }

    /** Taps the login button, expecting a successful login. */
    fun tapLogin(): HomeRobot {
        Logger.info("[$robotName] Tapping login button")
        screen.tapLoginButton()
        screen.waitForLoadingToDisappear()
        return navigate<HomeRobot>()
    }

    /** Taps the login button, expecting the login to fail. */
    fun tapLoginExpectingFailure(): LoginRobot {
        Logger.info("[$robotName] Tapping login button (expecting failure)")
        screen.tapLoginButton()
        screen.waitForLoadingToDisappear()
        return self
    }

    /** Toggles the "Remember Me" checkbox. */
    fun toggleRememberMe(): LoginRobot {
        Logger.info("[$robotName] Toggling Remember Me")
        screen.toggleRememberMe()
        return self
    }

    // -- Assertions --

    /** Asserts that an error message is visible on the login screen. */
    fun assertErrorVisible(): LoginRobot {
        return assertCondition(
            screen.isErrorMessageVisible(),
            "Error message should be visible on login screen"
        )
    }

    /** Asserts that the error message contains the expected text. */
    fun assertErrorMessage(expected: String): LoginRobot {
        return assertContains(
            screen.getErrorMessageText(),
            expected,
            "Error message should contain '$expected'"
        )
    }

    /** Asserts that the login button is disabled. */
    fun assertLoginButtonDisabled(): LoginRobot {
        return assertCondition(
            !screen.isLoginButtonEnabled(),
            "Login button should be disabled"
        )
    }

    /** Asserts that the login button is enabled. */
    fun assertLoginButtonEnabled(): LoginRobot {
        return assertCondition(
            screen.isLoginButtonEnabled(),
            "Login button should be enabled"
        )
    }
}
