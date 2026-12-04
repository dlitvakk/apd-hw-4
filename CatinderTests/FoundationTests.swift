import XCTest
@testable import Catinder

@MainActor
final class FoundationTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "catinder.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private var milo: Cat { FixtureCatService.cats[0] }
    private var luna: Cat { FixtureCatService.cats[1] }

    // MARK: FavoritesStore

    func testFavoritesStartEmpty() {
        XCTAssertTrue(FavoritesStore(defaults: defaults).cats.isEmpty)
    }

    func testAddIsIdempotent() {
        let store = FavoritesStore(defaults: defaults)
        store.add(milo)
        store.add(milo)
        XCTAssertEqual(store.cats.map(\.id), ["milo"])
    }

    func testInsertionOrderAndReappendAfterRemove() {
        let store = FavoritesStore(defaults: defaults)
        store.add(milo)
        store.add(luna)
        store.remove(id: "milo")
        store.add(milo)
        XCTAssertEqual(store.cats.map(\.id), ["luna", "milo"])
    }

    func testPersistsFullCatDataAcrossInstances() {
        let first = FavoritesStore(defaults: defaults)
        first.add(milo)
        first.add(luna)
        let second = FavoritesStore(defaults: defaults)
        XCTAssertEqual(second.cats, [milo, luna])
        second.remove(id: "milo")
        XCTAssertEqual(FavoritesStore(defaults: defaults).cats, [luna])
    }

    // MARK: SettingsStore

    func testFilterDefaultsToAllAndPersists() {
        let settings = SettingsStore(defaults: defaults)
        XCTAssertEqual(settings.filter, .all)
        settings.filter = .siamese
        XCTAssertEqual(SettingsStore(defaults: defaults).filter, .siamese)
    }

    func testBreedIDMapping() {
        XCTAssertNil(BreedFilter.all.breedID)
        XCTAssertEqual(BreedFilter.tabby.breedID, "tabby")
        XCTAssertEqual(BreedFilter.siamese.breedID, "siamese")
    }

    // MARK: LaunchConfig / AppEnvironment

    func testLaunchConfigParsing() {
        XCTAssertTrue(LaunchConfig(environment: ["CATINDER_SCENARIO": "fail-first"]).failFirst)
        XCTAssertFalse(LaunchConfig(environment: ["CATINDER_SCENARIO": "success"]).failFirst)
        XCTAssertFalse(LaunchConfig(environment: [:]).failFirst)
        XCTAssertTrue(LaunchConfig(environment: ["CATINDER_RESET": "1"]).reset)
        XCTAssertFalse(LaunchConfig(environment: [:]).reset)
    }

    func testResetClearsFavoritesAndFilter() async {
        let seed = FavoritesStore(defaults: defaults)
        seed.add(milo)
        SettingsStore(defaults: defaults).filter = .tabby

        let env = AppEnvironment(config: LaunchConfig(environment: ["CATINDER_RESET": "1"]), defaults: defaults)
        XCTAssertTrue(env.favorites.cats.isEmpty)
        XCTAssertEqual(env.settings.filter, .all)
    }

    func testNoResetKeepsData() async {
        FavoritesStore(defaults: defaults).add(milo)
        SettingsStore(defaults: defaults).filter = .tabby

        let env = AppEnvironment(config: LaunchConfig(environment: [:]), defaults: defaults)
        XCTAssertEqual(env.favorites.cats, [milo])
        XCTAssertEqual(env.settings.filter, .tabby)
    }
}
