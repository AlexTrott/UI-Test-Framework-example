// HomeScreen.swift
// Feature Module - Home Screen (Page Object)
//
// Internal to the Feature module. Only HomeRobot can access this.

import Foundation

final class HomeScreen: BaseScreen {

    // MARK: - Selectors

    static let welcomeLabel = Selector(
        name: "Welcome Label",
        strategy: .accessibilityId("home_welcome_label")
    )

    static let profileButton = Selector(
        name: "Profile Button",
        strategy: .accessibilityId("home_profile_button")
    )

    static let settingsButton = Selector(
        name: "Settings Button",
        strategy: .accessibilityId("home_settings_button")
    )

    static let logoutButton = Selector(
        name: "Logout Button",
        strategy: .accessibilityId("home_logout_button")
    )

    static let contentFeed = Selector(
        name: "Content Feed",
        strategy: .accessibilityId("home_content_feed")
    )

    // MARK: - Init

    init() {
        super.init(screenName: "Home Screen")
    }

    // MARK: - Screen Verification

    override func verifyLoaded() {
        element(HomeScreen.welcomeLabel).waitForVisible()
    }

    // MARK: - Actions

    func tapProfile() {
        element(HomeScreen.profileButton).tap()
    }

    func tapSettings() {
        element(HomeScreen.settingsButton).tap()
    }

    func tapLogout() {
        element(HomeScreen.logoutButton).tap()
    }

    // MARK: - Queries

    func getWelcomeText() -> String {
        element(HomeScreen.welcomeLabel).getText()
    }

    func isWelcomeLabelVisible() -> Bool {
        element(HomeScreen.welcomeLabel).isVisible()
    }
}
