# Favorites (delta)

## ADDED Requirements

### Requirement: Save displayed cat
`cat.favorite` SHALL save the displayed cat once; saving an already-saved cat SHALL be idempotent.

#### Scenario: Re-add
- WHEN `milo` is favorited twice
- THEN favorites contains exactly one `favorite.milo`

### Requirement: Favorites screen
`nav.favorites` SHALL open favorites. Empty state exposes `favorites.empty`. Otherwise each cat has `favorite.<id>` (value = ID) and `favorite.remove.<id>`. Items are listed vertically in insertion order, earliest first.

#### Scenario: Order and removal
- GIVEN milo then luna saved
- WHEN milo is removed and saved again
- THEN order is luna, milo

### Requirement: Navigation
`nav.discovery` SHALL return to discovery without starting a request. Navigation controls SHALL stay available during a pending request. Switching screens SHALL NOT alter favorites. Discovery is the initially selected screen.

#### Scenario: Round trip
- WHEN user opens favorites and returns
- THEN the same cat is displayed and no new request started
