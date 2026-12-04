# Breed filter (delta, bonus)

## ADDED Requirements

### Requirement: Filter controls and selection
Discovery SHALL expose `breed.all`, `breed.tabby`, `breed.siamese`. `breed.selection` SHALL have accessibility value `all`, `tabby` or `siamese`.

#### Scenario: Select
- WHEN `breed.siamese` is tapped
- THEN `breed.selection` value is `siamese`

### Requirement: Filtered requests
Selecting a filter SHALL request a cat with `nil`, `"tabby"` or `"siamese"` from the same service instance. Next and retry SHALL use the active filter.

#### Scenario: Cycles
- WHEN tabby is selected and next is tapped twice
- THEN cats are `milo`, `leo`, `milo`
- WHEN siamese is selected
- THEN the cat is `luna`

### Requirement: Filter persistence
The active filter SHALL persist across relaunch; `CATINDER_RESET=1` SHALL restore `all`.

#### Scenario: Relaunch
- GIVEN tabby selected
- WHEN relaunched without reset
- THEN `breed.selection` is `tabby`

### Requirement: Favorites unaffected
Switching filters SHALL NOT change favorites; a filtered cat SHALL be savable and removable.
