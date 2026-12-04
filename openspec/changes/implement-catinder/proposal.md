# Proposal: implement-catinder

## Why
The starter only shows a placeholder. The assignment requires a discovery screen backed by `CatService`, a persistent favorites screen, and an optional breed filter, all addressable by exact accessibility identifiers.

## What changes
- New SwiftUI discovery screen with loading / loaded / error states and a single-flight request model.
- New favorites screen with ordered, persistent, idempotent storage.
- Launch configuration from `CATINDER_SCENARIO` / `CATINDER_RESET`.
- Breed filter (bonus) persisted across launches.
- Unit + UI tests; fill in `PLAN.md` and `AGENT_WORKLOG.md`.

## Capabilities
- `discovery` (new)
- `favorites` (new)
- `persistence` (new)
- `breed-filter` (new, bonus)

## Out of scope
Live network, custom image assets, visual polish beyond usability.

## Impact
Replaces `SceneDelegate` placeholder UI. `Fixtures.swift` untouched.
