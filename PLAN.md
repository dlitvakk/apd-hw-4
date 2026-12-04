# Plan

Catinder is a two-screen SwiftUI app: a discovery screen that requests cats from the supplied `FixtureCatService`, and a persistent favorites screen. The work was specified first with OpenSpec (`openspec/`): proposal, design, tasks and per-capability specs with WHEN/THEN scenarios. After the change was finished the specs were archived into `openspec/specs/`.

## Design
- **SwiftUI hosted from the starter `SceneDelegate`** via `UIHostingController(rootView: RootView)`. MVVM with `@Observable` types.
- `AppEnvironment` reads `CATINDER_SCENARIO` and `CATINDER_RESET`. It creates a **new** `FixtureCatService` per launch, with `failFirst` true only for `fail-first`. Reset clears favorites and the breed filter before any store is read; a normal relaunch never clears anything.
- `FavoritesStore`: ordered `[Cat]` (earliest first), JSON in `UserDefaults`. Adding is idempotent; removing then re-adding appends. Full `Cat` data is persisted, not only IDs.
- `SettingsStore`: the active `BreedFilter` (`all`, `tabby`, `siamese`), persisted.
- `DiscoveryViewModel`: state machine `loading | loaded(Cat) | error`. One stored `Task` guarantees a single request in flight. `start()` fires the first request once at launch. Selecting a breed filter during a pending request updates the selection immediately and queues one follow-up request for the new filter; the stale result is dropped.
- `RootView` shows only the active screen plus always-enabled `nav.discovery` / `nav.favorites` controls. State lives in the view model and stores, so switching screens never cancels or restarts a request.
- While loading, `cat.next` and `cat.favorite` are removed from the view (a disabled SwiftUI button can still report hittable to XCUITest).
- Pink theme (`Theme.swift`, accent color) and a custom app icon; no identifier or behavior changes.

## Milestones
1. Foundations: launch config, favorites store, settings store.
2. Discovery: view model, view, loading/error/retry/next.
3. Favorites screen and navigation.
4. Persistence across relaunch and reset.
5. Bonus: breed filter (controls, selection value, persistence, favorites unaffected).
6. Repository evidence, final verification, spec archive.

## Acceptance criteria
- Every identifier and behavior in `TASKS_AND_GRADES.md` holds in the `success`, `loading` and `fail-first` scenarios and with no scenario, offline.
- Unit tests cover the stores, launch config and the view model (including single-flight, failure, retry, filter queueing). UI tests cover loading, recovery, next cycle, favorites order and removal, navigation, relaunch persistence, reset and the breed filter.
- The README `xcodebuild ... test` command succeeds.

## Known limits
- The fixture, its delay and its values are untouched; the app makes no network calls.
- The staff tests are hidden, so timing-sensitive checks (for example seeing `cat.loading` in a 1-second scenario) cannot be confirmed locally.
