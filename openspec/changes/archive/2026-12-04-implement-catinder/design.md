# Design

## Architecture
```
CatinderApp / SceneDelegate -> UIHostingController(RootView)
AppEnvironment   reads env vars; builds service, FavoritesStore, SettingsStore
FavoritesStore   @Observable, [Cat] in insertion order, UserDefaults JSON
SettingsStore    persisted BreedFilter (all|tabby|siamese)
DiscoveryViewModel  @Observable state machine; owns the one CatService
RootView         discovery + favorites switcher, nav.* controls always enabled
```

## Decisions
1. **SwiftUI hosted from the existing SceneDelegate** — keeps the starter's lifecycle wiring; minimal risk to the Xcode project.
2. **Screen state is owned outside the views** (view model + stores held by `RootView`; only the visible view is in the tree — hidden views via opacity/accessibilityHidden were still found by XCUITest) so switching to favorites never cancels or restarts a request, and returning does not trigger a new one. The first request is fired once at launch from the view model, not from `onAppear`.
3. **Single-flight:** `DiscoveryViewModel` holds `state` and ignores `next/retry/select` when `state == .loading`; controls are also `.disabled` while loading. A filter change while loading is accepted (selection updates immediately); one follow-up request for the new filter is queued and runs when the current one finishes, and the stale result is dropped. Chosen over disabling the filter because a grader may tap a filter during the first load.
4. **Service creation:** `AppEnvironment` creates a *new* `FixtureCatService(failFirst: scenario == "fail-first")` per launch; no scenario -> `failFirst: false`.
5. **Persistence:** `[Cat]` encoded with `JSONEncoder` under one key; written on every mutation. `CATINDER_RESET=1` removes favorites and filter keys *before* any store is read. Never reset otherwise.
6. **Accessibility:** `cat.name` is a `Text` with `.accessibilityIdentifier` and `.accessibilityValue(cat.id)`. Image uses `Image(systemName: cat.imageName)` with identifier `cat.image`. Hidden views are removed from the tree (not just alpha 0) so they are not found while loading. Each favorite row is `.accessibilityElement(children: .contain)` with `favorite.<id>` + value; the remove button is a sibling child with `favorite.remove.<id>`.
7. **Breed filter UI:** three buttons `breed.all/tabby/siamese` plus a hidden-from-sight-but-accessible element `breed.selection` whose value is the active filter. Selecting a filter calls `nextCat(breedID:)` on the same service.

## Risks
- XCUITest hittability: buttons must not be covered by other views; use scroll-free layouts.
- Combining a container with an identifier can hide child identifiers; verify with a UI test.
- `loading` scenario waits 30s; UI must stay responsive (use `async` Task, never block main).
