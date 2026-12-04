# Agent worklog

AI disclosure: this project was built with Claude Code (an AI coding agent) working interactively with the student. The student chose the approach, approved decisions and ran or reviewed all test runs. Nothing was pushed by the agent, and the student made the commits.

## Process
1. **Read and plan.** The agent read all markdown files and the starter code, summarized the task, and proposed an implementation. The student approved an OpenSpec-style approach (hand-written markdown, no CLI), SwiftUI, and including the breed-filter bonus.
2. **Spec first.** `openspec/project.md`, `changes/implement-catinder/{proposal,design,tasks}.md` and four capability specs were written and reviewed before any Swift code.
3. **Implementation in test-backed groups.** After each group the agent ran the tests, and the student ran them and approved the next group.

## Groups and verification
- **Group 1, foundations.** `AppEnvironment`, `FavoritesStore`, `SettingsStore`, `BreedFilter`; 9 unit tests; passed.
- **Group 2, discovery.** View model, view, scene wiring; 7 unit tests and 4 UI tests. One UI test initially failed because it asserted the loading indicator in the 1-second `success` scenario, which XCUITest can miss. That assertion was removed; the 30-second `loading` scenario covers it.
- **Group 3, favorites and navigation.** First version hid the inactive screen with opacity and accessibility-hidden, but XCUITest still found its controls, so the failing UI test caught a real problem. Fixed by rendering only the active screen while keeping state in the view model and stores.
- **Group 4, persistence.** 3 UI tests: relaunch retains favorites in order, removal sticks after another relaunch, reset clears, new service restarts at `milo`.
- **Group 5, breed filter.** Controls, selection value, persistence, favorites unaffected. A wrong test expectation (re-selecting `all` gives `luna`, not `leo`) was fixed.
- **Later changes.** App icon asset catalog; a Swift isolation error in the `AppEnvironment` default argument (fixed with a `nonisolated` config and resolving the default in the init body); pink theme.
- **Review decision.** The breed buttons were first disabled while loading (as the student agreed). Because a staff test might tap a filter during the first load, the student chose to always accept the tap: selection updates at once and one follow-up request is queued. A unit test and a UI test were added; a timing bug in the new unit test was fixed.

## Problems and how they were handled
- The agent's first `git commit` was blocked by the permission classifier; the student committed instead.
- One full test run once reported failure after the unit tests passed, and a rerun of the UI tests passed; the cause of that single failure was not captured. A later full run hung for over an hour and was killed; the rerun passed. The `timeout` command is not available on macOS, which made some reruns print nothing.
- The machine has Xcode 26.6 while the README asks for 26.3; builds and tests worked.

## Final results
Unit tests: 21 passed. UI tests: 17 passed. See the end of this file for the final run of the exact README command.

## Final run (2026-12-04)
Command: `xcodebuild -project Catinder.xcodeproj -scheme Catinder -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath /tmp/catinder-derived -parallel-testing-enabled NO test`
Result: TEST SUCCEEDED. 21 unit tests and 17 UI tests, 0 failures (Xcode 26.6, iPhone 17 simulator, iOS 26.5).

## CI crash on Xcode 26.3 (fixed)
GitHub Actions (Xcode 26.3) crashed the unit-test process with `malloc: pointer being freed was not allocated` in the synchronous `FoundationTests`, while Xcode 26.6 locally was fine and AddressSanitizer was clean. Xcode 26.3 and its iOS 26.3.1 simulator were installed locally to reproduce it. The crash report showed `swift_task_deinitOnExecutor...` → `TaskLocal::StopLookupScope` in the deinit of main-actor-isolated classes (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`), a Swift 26.3 runtime bug when such objects are freed from a synchronous context.
Fix: `FavoritesStore` and `SettingsStore` are `nonisolated` (plain data holders), and the two tests that build an `AppEnvironment` (which owns the provided `FixtureCatService`, not editable) are `async`.
Re-run on Xcode 26.3 with the iOS 26.3.1 simulator: 21 unit tests and 17 UI tests passed, no malloc errors.
