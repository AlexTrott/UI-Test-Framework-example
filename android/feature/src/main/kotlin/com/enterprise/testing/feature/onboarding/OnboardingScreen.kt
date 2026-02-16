// OnboardingScreen.kt
// Feature Module - Onboarding Screen

package com.enterprise.testing.feature.onboarding

import com.enterprise.testing.core.element.Selector
import com.enterprise.testing.core.element.SelectorStrategy
import com.enterprise.testing.core.screen.BaseScreen

internal class OnboardingScreen : BaseScreen("Onboarding Screen") {

    companion object {
        val skipButton = Selector(
            name = "Skip Button",
            strategy = SelectorStrategy.AccessibilityId("onboarding_skip_button")
        )

        val nextButton = Selector(
            name = "Next Button",
            strategy = SelectorStrategy.AccessibilityId("onboarding_next_button")
        )

        val pageIndicator = Selector(
            name = "Page Indicator",
            strategy = SelectorStrategy.AccessibilityId("onboarding_page_indicator")
        )

        val titleLabel = Selector(
            name = "Title Label",
            strategy = SelectorStrategy.AccessibilityId("onboarding_title")
        )
    }

    override fun verifyLoaded() {
        element(nextButton).waitForVisible()
    }

    fun tapSkip() { element(skipButton).tap() }
    fun tapNext() { element(nextButton).tap() }
    fun getTitleText(): String = element(titleLabel).getText()
    fun isSkipButtonVisible(): Boolean = element(skipButton).isVisible()
}
