import Foundation
import Observation

/// Discovery state machine. At most one request is in flight at a time.
@MainActor
@Observable
final class DiscoveryViewModel {
    enum State: Equatable {
        case loading
        case loaded(Cat)
        case error
    }

    private(set) var state: State = .loading

    @ObservationIgnored private let service: CatService
    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var task: Task<Void, Never>?

    init(service: CatService, settings: SettingsStore) {
        self.service = service
        self.settings = settings
    }

    var isLoading: Bool { state == .loading }

    var currentCat: Cat? {
        if case .loaded(let cat) = state { return cat }
        return nil
    }

    /// Requests the first cat. Idempotent: only the first call does anything.
    func start() {
        guard !hasStarted else { return }
        hasStarted = true
        request()
    }

    var filter: BreedFilter { settings.filter }

    /// Switches breed filter and requests a cat for it. Ignored while a request is
    /// pending (single request in flight) or when the filter is already active.
    func select(_ newFilter: BreedFilter) {
        guard task == nil, newFilter != settings.filter else { return }
        settings.filter = newFilter
        request()
    }

    func next() { request() }
    func retry() { request() }

    /// Awaits the in-flight request (used by tests).
    func waitForIdle() async { await task?.value }

    private func request() {
        guard task == nil else { return }
        state = .loading
        let breedID = settings.filter.breedID
        task = Task { [service] in
            do {
                let cat = try await service.nextCat(breedID: breedID)
                state = .loaded(cat)
            } catch {
                state = .error
            }
            task = nil
        }
    }
}
