// HomeRobot.kt
// Feature Module - Home Robot

package com.enterprise.testing.feature.home

import com.enterprise.testing.core.logging.Logger
import com.enterprise.testing.core.robot.BaseRobot
import com.enterprise.testing.feature.login.LoginRobot

/**
 * Robot for the Home screen after successful login.
 */
class HomeRobot : BaseRobot<HomeRobot>() {

    private val screen = HomeScreen()

    init {
        screen.verifyLoaded()
    }

    // -- Assertions --

    /** Asserts that the login was successful. */
    fun assertLoginSuccessful(): HomeRobot {
        return assertCondition(
            screen.isWelcomeLabelVisible(),
            "Welcome label should be visible after successful login"
        )
    }

    /** Asserts the welcome message contains the expected username. */
    fun assertWelcomeMessage(expectedName: String): HomeRobot {
        return assertContains(
            screen.getWelcomeText(),
            expectedName,
            "Welcome message should contain '$expectedName'"
        )
    }

    // -- Actions --

    /** Taps the logout button and returns to the Login screen. */
    fun tapLogout(): LoginRobot {
        Logger.info("[$robotName] Tapping logout")
        screen.tapLogout()
        return navigate<LoginRobot>()
    }

    /** Taps the profile button. */
    fun tapProfile(): HomeRobot {
        Logger.info("[$robotName] Tapping profile")
        screen.tapProfile()
        return self
    }

    /** Taps the settings button. */
    fun tapSettings(): HomeRobot {
        Logger.info("[$robotName] Tapping settings")
        screen.tapSettings()
        return self
    }
}
