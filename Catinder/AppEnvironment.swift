import Foundation

/// Launch configuration derived from environment variables.
nonisolated struct LaunchConfig: Equatable {
    var scenario: String?
    var reset: Bool

    init(environment: [String: String]) {
        scenario = environment["CATINDER_SCENARIO"]
        reset = environment["CATINDER_RESET"] == "1"
    }

    var failFirst: Bool { scenario == "fail-first" }
}

/// Wires the service and persistence stores for one app launch.
@MainActor
struct AppEnvironment {
    let service: CatService
    let favorites: FavoritesStore
    let settings: SettingsStore

    init(
        config: LaunchConfig? = nil,
        defaults: UserDefaults = .standard
    ) {
        let config = config ?? LaunchConfig(environment: ProcessInfo.processInfo.environment)
        if config.reset {
            FavoritesStore.clear(in: defaults)
            SettingsStore.clear(in: defaults)
        }
        service = FixtureCatService(failFirst: config.failFirst)
        favorites = FavoritesStore(defaults: defaults)
        settings = SettingsStore(defaults: defaults)
    }
}
