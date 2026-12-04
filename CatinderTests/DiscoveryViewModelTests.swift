import XCTest
@testable import Catinder

/// Service whose requests complete only when the test says so.
@MainActor
private final class StubService: CatService {
    var calls: [String?] = []
    var results: [Result<Cat, Error>] = []
    private var continuations: [CheckedContinuation<Void, Never>] = []

    func nextCat(breedID: String?) async throws -> Cat {
        calls.append(breedID)
        await withCheckedContinuation { continuations.append($0) }
        return try results.removeFirst().get()
    }

    func finishPending() {
        continuations.forEach { $0.resume() }
        continuations.removeAll()
    }
}

@MainActor
final class DiscoveryViewModelTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!
    private let milo = FixtureCatService.cats[0]
    private let luna = FixtureCatService.cats[1]

    override func setUp() {
        super.setUp()
        suite = "catinder.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func makeModel(_ service: CatService) -> DiscoveryViewModel {
        DiscoveryViewModel(service: service, settings: SettingsStore(defaults: defaults))
    }

    func testStartsLoadingThenLoadsFirstCat() async {
        let service = StubService()
        service.results = [.success(milo)]
        let model = makeModel(service)
        model.start()
        XCTAssertEqual(model.state, .loading)
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()
        XCTAssertEqual(model.state, .loaded(milo))
    }

    func testStartIsIdempotent() async {
        let service = StubService()
        service.results = [.success(milo)]
        let model = makeModel(service)
        model.start()
        model.start()
        await Task.yield()
        XCTAssertEqual(service.calls.count, 1)
    }

    func testOnlyOneRequestInFlight() async {
        let service = StubService()
        service.results = [.success(milo)]
        let model = makeModel(service)
        model.start()
        model.next()
        model.retry()
        await Task.yield()
        XCTAssertEqual(service.calls.count, 1)
    }

    func testFailureShowsErrorAndRetryRequestsAgain() async {
        let service = StubService()
        service.results = [.failure(FixtureFailure.unavailable), .success(milo)]
        let model = makeModel(service)
        model.start()
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()
        XCTAssertEqual(model.state, .error)

        model.retry()
        XCTAssertEqual(model.state, .loading)
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()
        XCTAssertEqual(model.state, .loaded(milo))
    }

    func testNextReplacesCat() async {
        let service = StubService()
        service.results = [.success(milo), .success(luna)]
        let model = makeModel(service)
        model.start()
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()

        model.next()
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()
        XCTAssertEqual(model.currentCat, luna)
    }

    func testRequestUsesActiveFilter() async {
        let service = StubService()
        service.results = [.success(milo)]
        let settings = SettingsStore(defaults: defaults)
        settings.filter = .tabby
        let model = DiscoveryViewModel(service: service, settings: settings)
        model.start()
        await Task.yield()
        XCTAssertEqual(service.calls, ["tabby"])
    }

    func testRealFixtureFailFirstThenMilo() async {
        let model = makeModel(FixtureCatService(failFirst: true))
        model.start()
        await model.waitForIdle()
        XCTAssertEqual(model.state, .error)
        model.retry()
        await model.waitForIdle()
        XCTAssertEqual(model.currentCat?.id, "milo")
    }

    func testSelectRequestsForFilterAndPersists() async {
        let service = StubService()
        service.results = [.success(milo), .success(luna)]
        let settings = SettingsStore(defaults: defaults)
        let model = DiscoveryViewModel(service: service, settings: settings)
        model.start()
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()

        model.select(.siamese)
        await Task.yield()
        XCTAssertEqual(service.calls, [nil, "siamese"])
        service.finishPending()
        await model.waitForIdle()
        XCTAssertEqual(model.currentCat, luna)
        XCTAssertEqual(SettingsStore(defaults: defaults).filter, .siamese)
    }

    func testSelectWhileLoadingUpdatesFilterAndQueuesOneRequest() async {
        let service = StubService()
        service.results = [.success(milo), .success(luna)]
        let model = makeModel(service)
        model.start()                          // request 1 (all) in flight
        model.select(.tabby)                   // accepted immediately
        model.select(.siamese)                 // last one wins
        XCTAssertEqual(model.filter, .siamese)
        await Task.yield()
        XCTAssertEqual(service.calls, [nil])   // still one in flight
        service.finishPending()
        await model.waitForIdle()              // first request done, follow-up scheduled
        await Task.yield()
        XCTAssertEqual(service.calls, [nil, "siamese"])  // one follow-up, new filter
        XCTAssertEqual(model.state, .loading)  // stale result not shown
        service.finishPending()
        await model.waitForIdle()
        XCTAssertEqual(model.currentCat, luna)
    }

    func testSelectSameFilterIgnored() async {
        let service = StubService()
        service.results = [.success(milo)]
        let model = makeModel(service)
        model.start()
        await Task.yield()
        service.finishPending()
        await model.waitForIdle()
        model.select(.all)
        XCTAssertEqual(service.calls.count, 1)
    }

    func testRealFixtureFilterCycles() async {
        let model = makeModel(FixtureCatService())
        model.start()
        await model.waitForIdle()                 // milo (all)
        model.select(.tabby); await model.waitForIdle()
        XCTAssertEqual(model.currentCat?.id, "milo")
        model.next(); await model.waitForIdle()
        XCTAssertEqual(model.currentCat?.id, "leo")
        model.next(); await model.waitForIdle()
        XCTAssertEqual(model.currentCat?.id, "milo")
        model.select(.siamese); await model.waitForIdle()
        XCTAssertEqual(model.currentCat?.id, "luna")
        model.next(); await model.waitForIdle()
        XCTAssertEqual(model.currentCat?.id, "luna")
    }
}
