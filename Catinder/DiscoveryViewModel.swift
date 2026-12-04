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
    @ObservationIgnored private var requestAfterCurrent = false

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

    /// Switches breed filter immediately and requests a cat for it. If a request is
    /// already pending, one follow-up request for the new filter runs when it finishes
    /// (so only one request is ever in flight). Ignored if the filter is already active.
    func select(_ newFilter: BreedFilter) {
        guard newFilter != settings.filter else { return }
        settings.filter = newFilter
        if task == nil {
            request()
        } else {
            requestAfterCurrent = true
        }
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
            var result: State
            do {
                result = .loaded(try await service.nextCat(breedID: breedID))
            } catch {
                result = .error
            }
            task = nil
            if requestAfterCurrent {
                // Filter changed meanwhile: drop this stale result, request for the new one.
                requestAfterCurrent = false
                request()
            } else {
                state = result
            }
        }
    }
}
