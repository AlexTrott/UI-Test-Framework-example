# Enterprise Mobile UI Automation Framework

## 1. Executive Architecture Overview

This framework provides a **production-grade, cross-platform UI automation layer** for iOS (XCUITest) and Android (UIAutomator). It enforces a strict **Robot Design Pattern** as the sole test abstraction, ensuring that test code reads like user stories and platform implementation details never leak into test files.

### Design Principles

| Principle | Implementation |
|-----------|---------------|
| **Robot Pattern Only** | Tests → Robot → Screen → Element → Platform API. Violations are structurally impossible. |
| **Cross-Platform Parity** | Identical Robot names, method names, and semantic behavior across iOS and Android. |
| **No Platform Leakage** | XCUIElement and UiObject2 are never visible outside their respective adapter modules. |
| **Flakiness Minimization** | Smart waits before every interaction, automatic retry with exponential backoff. |
| **Business-Readable Tests** | `LoginRobot().enterUsername("user").tapLogin().assertLoginSuccessful()` |
| **Enterprise Governance** | Lockstep versioning, deprecation policy, API change approval process. |

### Dependency Flow

```
┌─────────────────────────────────────────────────────────────┐
│                        TEST TARGET                          │
│  LoginTests : BaseUITest                                    │
│  (imports: Feature, TestSupport, PlatformAdapter)           │
│  Can see: Robots, TestDataBuilders, BaseUITest              │
│  Cannot see: Screens, Elements, Selectors                   │
└─────────────────┬───────────────────────────────────────────┘
                  │ depends on
┌─────────────────▼───────────────────────────────────────────┐
│                     FEATURE MODULE                          │
│  LoginRobot (public), LoginScreen (internal)                │
│  HomeRobot (public), HomeScreen (internal)                  │
│  (imports: Core, PlatformAdapter)                           │
└────────┬────────────────────────────┬───────────────────────┘
         │ depends on                 │ depends on
┌────────▼────────────┐    ┌──────────▼──────────────────────┐
│    CORE MODULE      │    │    PLATFORM ADAPTER MODULE      │
│  BaseRobot          │    │  XCUIElementAdapter (iOS)       │
│  BaseScreen         │    │  UiAutomatorElementAdapter (And)│
│  ElementProtocol    │◄───│  XCUIGestureProvider (iOS)      │
│  WaitEngine         │    │  UiAutomatorGestureProvider     │
│  RetryEngine        │    │  BaseUITest                     │
│  AssertionEngine    │    │  ScreenshotCapture              │
│  Logger             │    └─────────────────────────────────┘
│  Configuration      │
│  (ZERO platform deps)│
└─────────────────────┘
```

**Critical rule**: Arrows point downward only. No cyclic dependencies. Tests never reach past Robots.

---

## 2. Robot Pattern Enforcement Strategy

### The Problem
Without enforcement, engineers inevitably write tests that directly manipulate elements:
```swift
// BAD: This must be impossible
app.textFields["login_username"].tap()
app.textFields["login_username"].typeText("user")
XCTAssertTrue(app.staticTexts["Welcome"].exists)
```

### The Solution: Structural Enforcement via Visibility Modifiers

#### Swift (iOS)
- `BaseRobot` and concrete Robots are `public` → visible to test targets.
- `BaseScreen` is `open` (for subclassing) but Screen subclasses are `internal` to the Feature module → **invisible to test targets**.
- `ElementProtocol` is `public` (needed by Screens) but elements are only returned by `BaseScreen.element()` which is only called inside Screen methods.
- **Result**: Tests can only see Robots. They cannot instantiate Screens or obtain Elements.

#### Kotlin (Android)
- `BaseRobot` and concrete Robots are `public` → visible to test modules.
- Screen subclasses are `internal` to the Feature module → **invisible to test modules**.
- `ElementProtocol` is `public` but only accessed through `BaseScreen.element()` which is `protected`.
- **Result**: Identical structural enforcement as iOS.

#### Additional Safeguards
1. **Code review gate**: The parity checklist explicitly checks for Screen/Element references in test files.
2. **Linting rule** (recommended): A custom lint rule that flags imports of Screen classes or `ElementProtocol` in test targets.
3. **Module boundary**: In Gradle/SPM, the test target depends only on `Feature` and `TestSupport` — not on `Core` or `PlatformAdapter` directly.

### Assertion Enforcement
- `AssertionEngine` is instantiated inside `BaseRobot` as a protected member.
- Tests have no way to create or call an `AssertionEngine` directly.
- All assertion methods on `BaseRobot` return `Self`/`this`, making them fluent and Robots the only assertion surface.

---

## 3. Module & Dependency Diagram

### iOS Module Structure (Swift Package Manager)
```
ios/
├── Core/                          # AutomationCore
│   ├── Package.swift
│   └── Sources/
│       ├── Configuration/         # FrameworkConfiguration
│       ├── Logging/               # Logger, LogLevel, LogDestination
│       ├── Element/               # ElementProtocol, Selector, SwipeDirection, ElementProviding
│       ├── Screen/                # BaseScreen
│       ├── Robot/                 # BaseRobot
│       ├── Wait/                  # WaitEngine
│       ├── Retry/                 # RetryEngine
│       ├── Gesture/               # GestureEngine, NormalizedPoint
│       └── Assertion/             # AssertionEngine
│
├── PlatformAdapter/               # AutomationPlatformAdapter (imports XCTest)
│   ├── Package.swift
│   └── Sources/
│       ├── Element/               # XCUIElementAdapter, XCUIElementProvider
│       ├── Gesture/               # XCUIGestureProvider
│       ├── Screen/                # ScreenshotCapture, XCTestAssertionReporter
│       └── XCTestIntegration.swift # BaseUITest
│
├── Feature/                       # AutomationFeature
│   ├── Package.swift
│   └── Sources/
│       ├── Login/                 # LoginRobot (public), LoginScreen (internal)
│       ├── Home/                  # HomeRobot (public), HomeScreen (internal)
│       └── Onboarding/            # OnboardingRobot (public), OnboardingScreen (internal)
│
├── TestSupport/                   # AutomationTestSupport
│   ├── Package.swift
│   └── Sources/
│       ├── TestDataBuilder.swift
│       ├── EnvironmentConfiguration.swift
│       └── TestTags.swift
│
└── Tests/                         # Test target
    └── LoginTests/
        └── LoginTests.swift
```

### Android Module Structure (Gradle)
```
android/
├── build.gradle.kts               # Root build
├── settings.gradle.kts
│
├── core/                          # :core (pure Kotlin, no Android deps)
│   ├── build.gradle.kts
│   └── src/main/kotlin/.../core/
│       ├── config/                # FrameworkConfiguration
│       ├── logging/               # Logger, LogLevel, LogDestination
│       ├── element/               # ElementProtocol, Selector, SwipeDirection, ElementProviding
│       ├── screen/                # BaseScreen
│       ├── robot/                 # BaseRobot
│       ├── wait/                  # WaitEngine
│       ├── retry/                 # RetryEngine
│       ├── gesture/               # GestureEngine, NormalizedPoint
│       └── assertion/             # AssertionEngine
│
├── platform/                      # :platform (imports UIAutomator)
│   ├── build.gradle.kts
│   └── src/main/kotlin/.../platform/
│       ├── element/               # UiAutomatorElementAdapter, UiAutomatorElementProvider
│       ├── gesture/               # UiAutomatorGestureProvider
│       ├── screen/                # ScreenshotCapture, UiAutomatorAssertionReporter
│       └── UiAutomatorTestIntegration.kt # BaseUITest
│
├── feature/                       # :feature
│   ├── build.gradle.kts
│   └── src/main/kotlin/.../feature/
│       ├── login/                 # LoginRobot, LoginScreen (internal)
│       ├── home/                  # HomeRobot, HomeScreen (internal)
│       └── onboarding/            # OnboardingRobot, OnboardingScreen (internal)
│
├── testsupport/                   # :testsupport
│   ├── build.gradle.kts
│   └── src/main/kotlin/.../support/
│       ├── TestDataBuilder.kt
│       ├── EnvironmentConfiguration.kt
│       └── TestTags.kt
│
└── tests/                         # :tests (instrumentation test module)
    ├── build.gradle.kts
    └── src/androidTest/kotlin/.../tests/
        └── login/
            └── LoginTests.kt
```

### Dependency Rules (Enforced by Build System)

| Module | Can Depend On | Cannot Depend On |
|--------|---------------|------------------|
| Core | Nothing (leaf) | Everything else |
| PlatformAdapter | Core | Feature, Tests, TestSupport |
| Feature | Core, PlatformAdapter | Tests, TestSupport |
| TestSupport | Core | Feature, PlatformAdapter, Tests |
| Tests | Feature, PlatformAdapter, TestSupport | Core (transitive only) |

---

## 4. Core Layer Design

### Element Abstraction
The `ElementProtocol` defines 15+ operations that map to real user interactions:

| Method | Purpose | Returns |
|--------|---------|---------|
| `tap()` | Single tap | Self |
| `doubleTap()` | Double tap | Self |
| `longPress(duration)` | Long press | Self |
| `typeText(text)` | Enter text | Self |
| `clearText()` | Clear input | Self |
| `getText()` | Read element text | String |
| `isVisible()` | Check visibility | Bool |
| `isEnabled()` | Check enabled state | Bool |
| `exists()` | Check existence in hierarchy | Bool |
| `waitForVisible(timeout?)` | Poll until visible | Self |
| `waitForNotVisible(timeout?)` | Poll until hidden | Self |
| `waitForExistence(timeout?)` | Poll until exists | Self |
| `swipe(direction)` | Directional swipe | Self |

### Selector Strategy
Strict, prioritized locator hierarchy:
1. **Accessibility ID** (`accessibilityId`) — Preferred. Stable, cross-platform, works with accessibility tools.
2. **Resource/Test ID** (`testId`) — Fallback. Less portable but still stable.
3. **Predicate/XPath** (`predicate`) — Last resort. Fragile, slow, maintenance burden.

**Prevention of bad locator usage**:
- Selectors are defined as `static let` / `companion object` constants in Screen classes.
- Screens are `internal`, so test authors never see selectors.
- Robot methods are named after user intent (`enterUsername`), not element operations (`tapUsernameField`).
- Code review catches predicate usage; the team should prefer `accessibilityId` for >95% of elements.

### Smart Synchronization
Before every element interaction:
1. The adapter checks if the element exists.
2. If not, it waits up to `globalTimeout` using the `WaitEngine`.
3. The `WaitEngine` polls at `pollingInterval` (default 500ms).
4. After the wait, the action is wrapped in the `RetryEngine`.
5. If the action throws, it retries with exponential backoff.

This eliminates the most common source of flakiness: interacting with elements that are still animating or loading.

---

## 5. iOS Implementation Details

See `ios/` directory for full source. Key design decisions:

- **Swift Generics for Fluent API**: `BaseRobot<T>` where `T` is the concrete subclass. The `this` computed property returns `self as! T`, enabling `return this` in every method.
- **XCUIElement never exposed**: `XCUIElementAdapter` wraps `XCUIElement` and returns `ElementProtocol`. Screens call `element(selector)` which returns the protocol, not the concrete type.
- **BaseUITest**: Subclass of `XCTestCase` that registers providers, launches the app, and captures screenshots on teardown.
- **Package structure**: Each module is a Swift Package with explicit dependency declarations.

---

## 6. Android Implementation Details

See `android/` directory for full source. Key design decisions:

- **Kotlin Generics with @Suppress("UNCHECKED_CAST")**: `BaseRobot<T>` with `val self: T get() = this as T`. Standard pattern for self-referencing generics in Kotlin.
- **UiObject2 never exposed**: `UiAutomatorElementAdapter` wraps a `() -> UiObject2?` finder lambda. The element is re-found on every access to avoid stale references (a common UIAutomator pitfall).
- **Reflection-based navigation**: `navigate<R>()` uses `R::class.java.getDeclaredConstructor().newInstance()` for clean inline-reified navigation.
- **Gradle multi-module**: Five modules with strict dependency rules enforced by `build.gradle.kts` files.

### Platform Deviations
| Feature | iOS | Android | Impact |
|---------|-----|---------|--------|
| Pinch gesture | Native `XCUIElement.pinch()` | Not supported by UIAutomator | Low — use Espresso for multi-touch |
| Rotation gesture | Native `XCUIElement.rotate()` | Not supported | Low — test via device orientation |
| Double tap | Native `doubleTap()` | Simulated (two clicks, 50ms gap) | Negligible behavioral difference |

---

## 7. Cross-Platform API Contract Strategy

### Contract File
`contracts/api-parity-contract.yaml` is the single source of truth. It defines:
- Every Robot class and its methods (name, parameters, return type)
- Every Core abstraction method
- Every utility class
- All known platform deviations with severity and workarounds

### Enforcement Mechanisms

1. **Contract-First Development**: New APIs are added to the YAML contract BEFORE implementation. PRs that add implementation without updating the contract are rejected.

2. **Parity Checklist**: `contracts/parity-checklist.md` is a mandatory PR template checklist. Every reviewer verifies both platforms implement the contract.

3. **Lockstep Releases**: iOS and Android are released with identical version numbers. One platform blocking means both are blocked.

4. **Automated API Surface Comparison** (recommended for mature teams):
   - Parse Swift source to extract `public` Robot methods.
   - Parse Kotlin source to extract `public` Robot methods.
   - Compare against `api-parity-contract.yaml`.
   - Fail CI if there's a mismatch.

---

## 8. Governance & Versioning Strategy

See `docs/GOVERNANCE.md` for full details. Summary:

- **Semantic Versioning**: MAJOR.MINOR.PATCH with strict definitions.
- **Lockstep Versioning**: iOS and Android always share the same version number.
- **Deprecation Policy**: 2-minor-version survival period before removal in next MAJOR.
- **Breaking Change Process**: Proposal → team review (1 week) → migration guide → feature flag → removal.
- **Code Ownership**: Platform Engineering owns Core, Adapters, and shared Robots. Product teams own team-specific Robots.

---

## 9. CI/CD & Enterprise Scaling Strategy

See `ci/` directory for pipeline definitions. Summary:

### Pipeline Tiers

| Trigger | Scope | Environment | Duration Target |
|---------|-------|-------------|-----------------|
| PR | Smoke tests only | Single simulator/emulator | < 15 min |
| Merge to main | Full regression (sharded) | Device farm | < 45 min |
| Nightly | Full suite × device matrix | Device farm (multi-device) | < 2 hours |

### Sharding Strategy
- Tests are tagged with `TestTag` categories (`smoke`, `login`, `onboarding`, etc.).
- CI shards by tag, running each category in parallel.
- Firebase Test Lab supports `--num-uniform-shards` for automatic splitting.
- iOS uses Xcode's test plan filtering with `TEST_TAGS` env var.

### Device Farm Compatibility
- **iOS**: Xcode Cloud, AWS Device Farm, or BrowserStack. Tests run as standard XCUITest bundles.
- **Android**: Firebase Test Lab (recommended), AWS Device Farm, or BrowserStack. Tests run as standard instrumentation APKs.

### Environment Configuration
- `TEST_ENVIRONMENT` env var controls which backend (dev/staging/prod) tests hit.
- `TEST_TAGS` env var controls which test categories run.
- Both are injected via CI pipeline configuration, not hardcoded.

---

## 10. Example End-to-End Login Flow

### iOS (Swift)
```swift
final class LoginTests: BaseUITest {

    func testSuccessfulLoginNavigatesToHome() {
        let user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()                    // Returns HomeRobot
            .assertLoginSuccessful()
            .assertWelcomeMessage(user.displayName)
    }

    func testInvalidCredentialsShowsError() {
        let user = UserBuilder.invalidUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLoginExpectingFailure()     // Returns LoginRobot (stays)
            .assertErrorVisible()
            .assertErrorMessage("Invalid credentials")
    }

    func testLogoutReturnsToLogin() {
        let user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()                    // → HomeRobot
            .assertLoginSuccessful()
            .tapLogout()                   // → LoginRobot
            .assertLoginButtonEnabled()
    }
}
```

### Android (Kotlin)
```kotlin
@Tags(TestTag.LOGIN, TestTag.SMOKE)
class LoginTests : BaseUITest() {

    @Test
    fun testSuccessfulLoginNavigatesToHome() {
        val user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()                    // Returns HomeRobot
            .assertLoginSuccessful()
            .assertWelcomeMessage(user.displayName)
    }

    @Test
    fun testInvalidCredentialsShowsError() {
        val user = UserBuilder.invalidUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLoginExpectingFailure()     // Returns LoginRobot (stays)
            .assertErrorVisible()
            .assertErrorMessage("Invalid credentials")
    }

    @Test
    fun testLogoutReturnsToLogin() {
        val user = UserBuilder.validUser()

        LoginRobot()
            .enterUsername(user.username)
            .enterPassword(user.password)
            .tapLogin()                    // → HomeRobot
            .assertLoginSuccessful()
            .tapLogout()                   // → LoginRobot
            .assertLoginButtonEnabled()
    }
}
```

**Note the API parity**: The test code is character-for-character identical in structure. The only differences are language syntax (`let` vs `val`, `func` vs `fun`, annotations vs attributes). The Robot names, method names, parameter names, and assertion names are identical.
