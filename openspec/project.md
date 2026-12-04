# Project: Catinder (HW4)

Two-screen iOS app (discovery + favorites) graded by hidden offline XCUITests.

## Stack
- Swift, SwiftUI, `@Observable` view models (MVVM). Xcode 26.3, iPhone 17 simulator, iOS 26.
- Persistence: `UserDefaults` with JSON-encoded `Cat` values.
- Data source: `FixtureCatService` from `Catinder/Fixtures.swift` (never edited).

## Constraints
- Do not edit fixture values/delay; no network access.
- Keep `Catinder.xcodeproj`, scheme `Catinder`, and the `CatinderUITests` target. `HW4GradingTests.swift` is reserved.
- Env vars: `CATINDER_SCENARIO` (success | loading | fail-first), `CATINDER_RESET=1`.
- Accessibility identifiers are an exact contract (see specs).

## Conventions
- Spec-driven: changes live in `openspec/changes/<name>/`; specs are merged into `openspec/specs/` on archive.
- Local commits only. No push. No Co-Authored-By trailer. User approves essential steps.
