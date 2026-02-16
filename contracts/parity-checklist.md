# Cross-Platform Parity Checklist

Use this checklist for every PR that adds or modifies Robot, Screen, or Core APIs.

## Pre-Merge Checklist

### Robot Parity
- [ ] New Robot exists on **both** iOS and Android
- [ ] Robot class name is **identical** across platforms
- [ ] All public method names are **identical** across platforms
- [ ] All method signatures have **identical parameter names and types**
- [ ] All methods return the **same Robot type** (or equivalent)
- [ ] Fluent chaining behavior is **identical**

### Screen Parity
- [ ] New Screen exists on **both** platforms (internal visibility)
- [ ] Selector names are **identical** across platforms
- [ ] Accessibility IDs used in selectors are **identical** across platforms

### Core Parity
- [ ] Any new Core abstraction is implemented on **both** platforms
- [ ] Configuration keys are **identical**
- [ ] Default values are **identical** (accounting for unit differences: seconds vs milliseconds)

### Deviations
- [ ] Any platform-specific behavior is documented in `api-parity-contract.yaml`
- [ ] Deviation has a severity rating
- [ ] Deviation has a workaround documented

### Contract File
- [ ] `api-parity-contract.yaml` is updated with any new APIs
- [ ] Version number is bumped if this is a release

## Reviewer Checklist
- [ ] I have verified the iOS implementation matches the contract
- [ ] I have verified the Android implementation matches the contract
- [ ] I have checked for leaked platform APIs (XCUIElement, UiObject2)
- [ ] I have verified no assertions exist in test files
- [ ] I have verified no Screen references exist in test files
