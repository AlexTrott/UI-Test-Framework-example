// LoginTests.kt
// Test Target - End-to-End Login Tests
//
// ARCHITECTURAL COMPLIANCE:
//   ✓ Tests interact ONLY with Robots (LoginRobot, HomeRobot).
//   ✓ No Screen references.
//   ✓ No Element references.
//   ✓ No assertions in this file—all assertions are Robot methods.
//   ✓ No inline selectors.

package com.enterprise.testing.tests.login

import com.enterprise.testing.feature.login.LoginRobot
import com.enterprise.testing.platform.BaseUITest
import com.enterprise.testing.support.Tags
import com.enterprise.testing.support.TestTag
import com.enterprise.testing.support.UserBuilder
import org.junit.Test

/**
 * End-to-end tests for the Login flow.
 */
@Tags(TestTag.LOGIN, TestTag.SMOKE)
class LoginTests : BaseUITest() {

    // -- Happy Path --

    @Test
    fun testSuccessfulLoginNavigatesToHome() {
        val user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()
            .assertLoginSuccessful()
            .assertWelcomeMessage(user.displayName)
    }

    @Test
    fun testSuccessfulLoginWithRememberMe() {
        val user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .toggleRememberMe()
            .tapLogin()
            .assertLoginSuccessful()
    }

    // -- Error Cases --

    @Test
    fun testInvalidCredentialsShowsError() {
        val user = UserBuilder.invalidUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLoginExpectingFailure()
            .assertErrorVisible()
            .assertErrorMessage("Invalid credentials")
    }

    @Test
    fun testEmptyUsernameDisablesLoginButton() {
        LoginRobot()
            .enterPassword("SomePassword123!")
            .assertLoginButtonDisabled()
    }

    @Test
    fun testEmptyPasswordDisablesLoginButton() {
        LoginRobot()
            .enterUsername("user@example.com")
            .assertLoginButtonDisabled()
    }

    // -- Soft Assertions Demo --

    @Test
    fun testLoginScreenElementsPresent() {
        LoginRobot()
            .beginSoftAssertions()
            .assertLoginButtonEnabled()
            .endSoftAssertions()
    }

    // -- Navigation --

    @Test
    fun testLogoutReturnsToLoginScreen() {
        val user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()
            .assertLoginSuccessful()
            .tapLogout()
            .assertLoginButtonEnabled()
    }
}
