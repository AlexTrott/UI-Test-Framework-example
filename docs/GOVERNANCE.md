# Governance & Versioning Strategy

## Semantic Versioning

The framework follows [Semantic Versioning 2.0.0](https://semver.org/):

```
MAJOR.MINOR.PATCH
```

- **MAJOR**: Breaking changes to Robot public APIs, Core abstractions, or configuration.
- **MINOR**: New Robots, new Robot methods, new utilities. Backwards-compatible.
- **PATCH**: Bug fixes, flakiness improvements, documentation updates.

## Lockstep Versioning

iOS and Android frameworks are released with **identical version numbers**.

| Rule | Example |
|------|---------|
| Both platforms release together | iOS 2.3.0 and Android 2.3.0 ship simultaneously |
| One platform blocking = both blocked | If Android has a bug, iOS waits |
| Hotfixes follow the same rule | iOS 2.3.1 and Android 2.3.1 |

**Rationale**: Teams write cross-platform tests. Version divergence creates confusion about which APIs are available. The cost of lockstep (occasional delays) is lower than the cost of version drift.

## Deprecation Policy

1. **Deprecation Notice**: The method is annotated with `@available(*, deprecated)` (Swift) or `@Deprecated` (Kotlin) with a message pointing to the replacement.
2. **Minimum Survival Period**: Deprecated APIs survive for **2 minor versions** after the deprecation notice.
3. **Removal**: The API is removed in the next **major** version after the survival period.

Example timeline:
```
v2.1.0 → enterEmail() deprecated, message: "Use enterUsername() instead"
v2.2.0 → enterEmail() still present (survival period)
v2.3.0 → enterEmail() still present (survival period)
v3.0.0 → enterEmail() removed
```

## API Change Approval Process

### Adding a New Robot or Method
1. Author creates a PR updating `contracts/api-parity-contract.yaml` FIRST.
2. Both iOS and Android implementations are included in the same PR (or linked PRs).
3. At least **one Staff+ engineer** reviews the API design.
4. The parity checklist must be completed before merge.

### Breaking Changes
1. A **Breaking Change Proposal** (BCP) document is created.
2. The BCP is reviewed by all consuming teams (minimum 1-week review period).
3. A migration guide is provided.
4. The change is implemented behind a feature flag for one minor release.
5. The flag is removed and the old API is deleted in the next major release.

### Emergency Fixes
1. Hotfixes that fix test failures can bypass the BCP process.
2. A post-mortem is required if the hotfix changes public API.

## Backwards Compatibility Strategy

### What We Guarantee
- Robot public method signatures do not change within a major version.
- Configuration keys do not change within a major version.
- Selector strategies (accessibilityId, testId, predicate) do not change.

### What We Do NOT Guarantee
- Internal Screen implementations may change at any time.
- Element interaction timing may change (we tune for reliability).
- Log output format may change.

## Code Ownership

| Area | Owner |
|------|-------|
| Core module | Platform Engineering team |
| Platform Adapters | Platform Engineering team |
| Feature Robots (shared) | Platform Engineering team |
| Feature Robots (team-specific) | Respective product team |
| Test Support | Platform Engineering team |
| CI/CD Pipeline | DevOps + Platform Engineering |
| API Contract | Platform Engineering team (approval required) |

## Release Process

1. All tests pass on both platforms.
2. `api-parity-contract.yaml` version matches release version.
3. CHANGELOG is updated.
4. Git tag is created: `v{MAJOR}.{MINOR}.{PATCH}`.
5. Both platform artifacts are published simultaneously.
6. Consuming teams are notified via release announcement.
