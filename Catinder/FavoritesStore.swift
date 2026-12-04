import Foundation
import Observation

/// Ordered, persistent set of favorite cats (earliest first).
// nonisolated: a plain data holder. Main-actor isolated deinit crashes the Swift 26.3
// runtime when the object is freed from a synchronous context (e.g. unit tests).
@Observable
nonisolated final class FavoritesStore {
    static let key = "catinder.favorites"

    private(set) var cats: [Cat]
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let decoded = try? JSONDecoder().decode([Cat].self, from: data) {
            cats = decoded
        } else {
            cats = []
        }
    }

    func contains(_ id: String) -> Bool { cats.contains { $0.id == id } }

    /// Appends the cat; no-op if already saved.
    func add(_ cat: Cat) {
        guard !contains(cat.id) else { return }
        cats.append(cat)
        save()
    }

    func remove(id: String) {
        guard contains(id) else { return }
        cats.removeAll { $0.id == id }
        save()
    }

    static func clear(in defaults: UserDefaults) {
        defaults.removeObject(forKey: key)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(cats) {
            defaults.set(data, forKey: Self.key)
        }
    }
}
