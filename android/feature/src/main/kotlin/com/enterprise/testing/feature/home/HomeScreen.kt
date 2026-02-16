// HomeScreen.kt
// Feature Module - Home Screen (Page Object)
//
// Internal to the Feature module. Only HomeRobot can access this.

package com.enterprise.testing.feature.home

import com.enterprise.testing.core.element.Selector
import com.enterprise.testing.core.element.SelectorStrategy
import com.enterprise.testing.core.screen.BaseScreen

internal class HomeScreen : BaseScreen("Home Screen") {

    companion object {
        val welcomeLabel = Selector(
            name = "Welcome Label",
            strategy = SelectorStrategy.AccessibilityId("home_welcome_label")
        )

        val profileButton = Selector(
            name = "Profile Button",
            strategy = SelectorStrategy.AccessibilityId("home_profile_button")
        )

        val settingsButton = Selector(
            name = "Settings Button",
            strategy = SelectorStrategy.AccessibilityId("home_settings_button")
        )

        val logoutButton = Selector(
            name = "Logout Button",
            strategy = SelectorStrategy.AccessibilityId("home_logout_button")
        )

        val contentFeed = Selector(
            name = "Content Feed",
            strategy = SelectorStrategy.AccessibilityId("home_content_feed")
        )
    }

    override fun verifyLoaded() {
        element(welcomeLabel).waitForVisible()
    }

    // -- Actions --

    fun tapProfile() { element(profileButton).tap() }
    fun tapSettings() { element(settingsButton).tap() }
    fun tapLogout() { element(logoutButton).tap() }

    // -- Queries --

    fun getWelcomeText(): String = element(welcomeLabel).getText()
    fun isWelcomeLabelVisible(): Boolean = element(welcomeLabel).isVisible()
}
