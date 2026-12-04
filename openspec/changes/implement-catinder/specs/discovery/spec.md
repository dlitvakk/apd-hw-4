# Discovery (delta)

## ADDED Requirements

### Requirement: Initial request and loading state
The app SHALL launch on discovery and request the first cat. While a request is pending it SHALL show `cat.loading` and hide `cat.image` and `cat.name`.

#### Scenario: Pending request
- WHEN the app launches with `CATINDER_SCENARIO=loading`
- THEN `cat.loading` exists and `cat.image`, `cat.name` do not
- AND `cat.next` and `cat.favorite` are not hittable
- AND `nav.favorites` remains hittable

#### Scenario: Successful first cat
- WHEN the app launches with `CATINDER_SCENARIO=success`
- THEN after the request `cat.image` exists and `cat.name` has value `milo`

### Requirement: Error and retry
On failure the app SHALL show `cat.error` and `cat.retry`. Retry SHALL request the next result from the same service instance.

#### Scenario: fail-first
- WHEN launched with `CATINDER_SCENARIO=fail-first`
- THEN `cat.error` and `cat.retry` appear
- WHEN `cat.retry` is tapped
- THEN `cat.name` has value `milo`

### Requirement: Next cat
`cat.next` SHALL request another cat and replace the displayed one on success. A failed request SHALL leave an error state with retry available.

#### Scenario: Cycle
- WHEN `cat.next` is tapped three times after `milo`
- THEN names are `luna`, `leo`, `milo`

### Requirement: Single request in flight
The app SHALL allow at most one request at a time and SHALL stay responsive while pending.

#### Scenario: Double tap
- WHEN next is tapped while loading
- THEN no second request is made
