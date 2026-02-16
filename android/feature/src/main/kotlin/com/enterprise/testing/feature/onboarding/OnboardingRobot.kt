// OnboardingRobot.kt
// Feature Module - Onboarding Robot

package com.enterprise.testing.feature.onboarding

import com.enterprise.testing.core.logging.Logger
import com.enterprise.testing.core.robot.BaseRobot
import com.enterprise.testing.feature.login.LoginRobot

class OnboardingRobot : BaseRobot<OnboardingRobot>() {

    private val screen = OnboardingScreen()

    init {
        screen.verifyLoaded()
    }

    fun skipOnboarding(): LoginRobot {
        Logger.info("[$robotName] Skipping onboarding")
        screen.tapSkip()
        return navigate<LoginRobot>()
    }

    fun tapNext(): OnboardingRobot {
        Logger.info("[$robotName] Tapping next")
        screen.tapNext()
        return self
    }

    fun assertTitle(expected: String): OnboardingRobot {
        return assertContains(
            screen.getTitleText(),
            expected,
            "Onboarding title should contain '$expected'"
        )
    }

    fun assertSkipButtonVisible(): OnboardingRobot {
        return assertCondition(
            screen.isSkipButtonVisible(),
            "Skip button should be visible"
        )
    }
}
