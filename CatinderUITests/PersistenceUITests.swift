import XCTest

final class PersistenceUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch(reset: Bool, scenario: String = "success") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        if reset { app.launchEnvironment["CATINDER_RESET"] = "1" }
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

    func testFavoritesSurviveRelaunchAndRemovalSticks() {
        var app = launch(reset: true)
        waitForName(app, "milo")
        el(app, "cat.favorite").tap()
        el(app, "cat.next").tap()
        waitForName(app, "luna")
        el(app, "cat.favorite").tap()
        app.terminate()

        // Relaunch without reset: both retained, in order.
        app = launch(reset: false)
        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorite.milo").waitForExistence(timeout: 3))
        XCTAssertEqual(el(app, "favorite.milo").value as? String, "milo")
        XCTAssertEqual(el(app, "favorite.luna").value as? String, "luna")
        XCTAssertLessThan(el(app, "favorite.milo").frame.minY, el(app, "favorite.luna").frame.minY)

        el(app, "favorite.remove.milo").tap()
        XCTAssertFalse(el(app, "favorite.milo").exists)
        app.terminate()

        // Another relaunch: milo stays removed, luna stays.
        app = launch(reset: false)
        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorite.luna").waitForExistence(timeout: 3))
        XCTAssertFalse(el(app, "favorite.milo").exists)
        app.terminate()
    }

    func testResetClearsFavorites() {
        var app = launch(reset: true)
        waitForName(app, "milo")
        el(app, "cat.favorite").tap()
        app.terminate()

        app = launch(reset: true)
        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorites.empty").waitForExistence(timeout: 3))
    }

    func testRelaunchStartsFixtureFromFirstCat() {
        var app = launch(reset: true)
        waitForName(app, "milo")
        el(app, "cat.next").tap()
        waitForName(app, "luna")
        app.terminate()

        app = launch(reset: false)
        waitForName(app, "milo")   // new service instance starts over
    }
}
