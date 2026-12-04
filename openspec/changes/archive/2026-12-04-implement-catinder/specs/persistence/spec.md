# Persistence (delta)

## ADDED Requirements

### Requirement: Favorites survive relaunch
Favorite IDs and their cat data SHALL persist across termination and relaunch.

#### Scenario: Retained then removed
- GIVEN launch with `CATINDER_RESET=1`, milo and luna saved
- WHEN app is relaunched without reset
- THEN both appear in order
- WHEN luna is removed and the app relaunched
- THEN only milo remains

### Requirement: Reset flag
`CATINDER_RESET=1` SHALL clear persisted favorites (and filter) before the first screen is shown. The app SHALL NOT clear data on ordinary relaunch.

#### Scenario: Reset
- WHEN launched with `CATINDER_RESET=1`
- THEN `favorites.empty` is shown on the favorites screen

### Requirement: Scenario-bound service
For `success`, `loading`, `fail-first` the app SHALL use a new `FixtureCatService` (`failFirst` true only for `fail-first`). No scenario SHALL behave like `success`.
