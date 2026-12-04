import Foundation
import Observation

/// Persists the active breed filter.
// nonisolated: a plain data holder. Main-actor isolated deinit crashes the Swift 26.3
// runtime when the object is freed from a synchronous context (e.g. unit tests).
@Observable
nonisolated final class SettingsStore {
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
