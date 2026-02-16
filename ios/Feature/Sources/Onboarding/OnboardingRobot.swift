// OnboardingRobot.swift
// Feature Module - Onboarding Robot

import Foundation

/// Robot for the Onboarding flow.
public final class OnboardingRobot: BaseRobot<OnboardingRobot> {

    private let screen = OnboardingScreen()

    public override init() {
        super.init()
        screen.verifyLoaded()
    }

    // MARK: - Actions

    /// Skips the onboarding flow entirely.
    public func skipOnboarding() -> LoginRobot {
        Logger.shared.info("[\(robotName)] Skipping onboarding")
        screen.tapSkip()
        return navigate(to: LoginRobot.self)
    }

    /// Advances to the next onboarding page.
    @discardableResult
    public func tapNext() -> OnboardingRobot {
        Logger.shared.info("[\(robotName)] Tapping next")
        screen.tapNext()
        return this
    }

    // MARK: - Assertions

    @discardableResult
    public func assertTitle(_ expected: String) -> OnboardingRobot {
        return assertContains(
            screen.getTitleText(),
            expected,
            "Onboarding title should contain '\(expected)'"
        )
    }

    @discardableResult
    public func assertSkipButtonVisible() -> OnboardingRobot {
        return assertCondition(
            screen.isSkipButtonVisible(),
            "Skip button should be visible"
        )
    }
}
