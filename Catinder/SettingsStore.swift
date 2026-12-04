import Foundation
import Observation

/// Persists the active breed filter.
@MainActor
@Observable
final class SettingsStore {
    static let key = "catinder.breedFilter"

    var filter: BreedFilter {
        didSet { defaults.set(filter.rawValue, forKey: Self.key) }
    }
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        filter = defaults.string(forKey: Self.key).flatMap(BreedFilter.init(rawValue:)) ?? .all
    }

    static func clear(in defaults: UserDefaults) {
        defaults.removeObject(forKey: key)
    }
}
