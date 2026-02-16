// OnboardingScreen.swift
// Feature Module - Onboarding Screen (Page Object)

import Foundation

final class OnboardingScreen: BaseScreen {

    // MARK: - Selectors

    static let skipButton = Selector(
        name: "Skip Button",
        strategy: .accessibilityId("onboarding_skip_button")
    )

    static let nextButton = Selector(
        name: "Next Button",
        strategy: .accessibilityId("onboarding_next_button")
    )

    static let pageIndicator = Selector(
        name: "Page Indicator",
        strategy: .accessibilityId("onboarding_page_indicator")
    )

    static let titleLabel = Selector(
        name: "Title Label",
        strategy: .accessibilityId("onboarding_title")
    )

    // MARK: - Init

    init() {
        super.init(screenName: "Onboarding Screen")
    }

    override func verifyLoaded() {
        element(OnboardingScreen.nextButton).waitForVisible()
    }

    // MARK: - Actions

    func tapSkip() {
        element(OnboardingScreen.skipButton).tap()
    }

    func tapNext() {
        element(OnboardingScreen.nextButton).tap()
    }

    // MARK: - Queries

    func getTitleText() -> String {
        element(OnboardingScreen.titleLabel).getText()
    }

    func isSkipButtonVisible() -> Bool {
        element(OnboardingScreen.skipButton).isVisible()
    }
}
