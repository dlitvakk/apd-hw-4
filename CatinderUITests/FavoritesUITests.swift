import XCTest

final class FavoritesUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch(_ scenario: String = "success") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        return app
    }

    private func el(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any)[id].firstMatch
    }

    private func waitForName(_ app: XCUIApplication, _ expected: String) {
        let name = el(app, "cat.name")
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        expectation(for: NSPredicate(format: "value == %@", expected), evaluatedWith: name)
        waitForExpectations(timeout: 5)
    }

    private func ids(_ app: XCUIApplication, _ names: [String]) -> [String] {
        names.filter { el(app, "favorite.\($0)").exists }
            .sorted { el(app, "favorite.\($0)").frame.minY < el(app, "favorite.\($1)").frame.minY }
    }

    func testNavigationControlsAndInitialSelection() {
        let app = launch()
        XCTAssertTrue(el(app, "nav.discovery").isHittable)
        XCTAssertTrue(el(app, "nav.favorites").isHittable)
        XCTAssertTrue(el(app, "nav.discovery").isSelected)
        XCTAssertFalse(el(app, "nav.favorites").isSelected)
    }

    func testEmptyState() {
        let app = launch()
        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorites.empty").waitForExistence(timeout: 3))
        XCTAssertFalse(el(app, "cat.next").exists)
    }

    func testNavigationAvailableWhileLoading() {
        let app = launch("loading")
        XCTAssertTrue(el(app, "cat.loading").waitForExistence(timeout: 5))
        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorites.empty").waitForExistence(timeout: 3))
        el(app, "nav.discovery").tap()
        XCTAssertTrue(el(app, "cat.loading").waitForExistence(timeout: 3))
    }

    func testAddIdempotentOrderRemoveAndNavigationKeepsDiscovery() {
        let app = launch()
        waitForName(app, "milo")
        el(app, "cat.favorite").tap()
        el(app, "cat.favorite").tap()          // idempotent

        el(app, "cat.next").tap()
        waitForName(app, "luna")
        el(app, "cat.favorite").tap()

        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorite.milo").waitForExistence(timeout: 3))
        XCTAssertEqual(el(app, "favorite.milo").value as? String, "milo")
        XCTAssertEqual(el(app, "favorite.luna").value as? String, "luna")
        XCTAssertEqual(ids(app, ["milo", "luna"]), ["milo", "luna"])
        XCTAssertEqual(app.descendants(matching: .any).matching(identifier: "favorite.milo").count, 1)

        // remove then re-save appends at the end
        el(app, "favorite.remove.milo").tap()
        XCTAssertFalse(el(app, "favorite.milo").exists)

        el(app, "nav.discovery").tap()
        // discovery preserved: still luna, no new request
        XCTAssertEqual(el(app, "cat.name").value as? String, "luna")
        XCTAssertFalse(el(app, "cat.loading").exists)
        el(app, "cat.next").tap()
        waitForName(app, "leo")
        el(app, "cat.next").tap()
        waitForName(app, "milo")
        el(app, "cat.favorite").tap()

        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorite.milo").waitForExistence(timeout: 3))
        XCTAssertEqual(ids(app, ["milo", "luna"]), ["luna", "milo"])

        el(app, "favorite.remove.luna").tap()
        el(app, "favorite.remove.milo").tap()
        XCTAssertTrue(el(app, "favorites.empty").waitForExistence(timeout: 3))
    }
}
