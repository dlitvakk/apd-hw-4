# Tasks

## 1. Foundations
- [x] 1.1 `AppEnvironment` (scenario + reset parsing, service factory)
- [x] 1.2 `FavoritesStore` + unit tests
- [x] 1.3 `SettingsStore`/`BreedFilter` + unit tests

## 2. Discovery
- [x] 2.1 `DiscoveryViewModel` state machine (single-flight, retry, next) + unit tests with a stub service
- [x] 2.2 `DiscoveryView` with identifiers `cat.loading/image/name/error/retry/next/favorite`
- [x] 2.3 Disable next/favorite/retry while loading

## 3. Favorites & navigation
- [x] 3.1 `FavoritesView` (`favorites.empty`, `favorite.<id>`, `favorite.remove.<id>`)
- [x] 3.2 `RootView` with `nav.discovery` / `nav.favorites`, discovery selected first
- [x] 3.3 Wire `SceneDelegate` to host `RootView`

## 4. Persistence
- [ ] 4.1 Relaunch retains favorites; `CATINDER_RESET=1` clears
- [ ] 4.2 UI test: add, relaunch, remove, relaunch

## 5. Bonus: breed filter
- [ ] 5.1 `breed.*` controls + `breed.selection` value
- [ ] 5.2 Filter-aware next/retry; persist filter; reset -> `all`
- [ ] 5.3 UI tests for tabby cycle (milo, leo, milo), siamese (luna), persistence

## 6. Evidence & verification
- [ ] 6.1 Fill `PLAN.md` and `AGENT_WORKLOG.md` (>=100 non-whitespace chars each)
- [ ] 6.2 Run the README `xcodebuild ... test` command; record results in worklog
- [ ] 6.3 Archive change into `openspec/specs/`
