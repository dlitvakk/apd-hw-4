import XCTest

final class BreedFilterUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch(reset: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = "success"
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

    private func select(_ app: XCUIApplication, _ filter: String, shows cat: String) {
        el(app, "breed.\(filter)").tap()
        XCTAssertEqual(el(app, "breed.selection").value as? String, filter)
        waitForName(app, cat)
    }

    func testSelectionValues() {
        let app = launch(reset: true)
        waitForName(app, "milo")
        XCTAssertEqual(el(app, "breed.selection").value as? String, "all")
        select(app, "tabby", shows: "milo")
        select(app, "siamese", shows: "luna")
        select(app, "all", shows: "luna")  // "all" sequence continues after launch milo
    }

    func testFilteredNextCycles() {
        let app = launch(reset: true)
        waitForName(app, "milo")
        select(app, "tabby", shows: "milo")
        for expected in ["leo", "milo"] {
            el(app, "cat.next").tap()
            waitForName(app, expected)
        }
        select(app, "siamese", shows: "luna")
        el(app, "cat.next").tap()
        waitForName(app, "luna")
    }

    func testFilterPersistsAndResetRestoresAll() {
        var app = launch(reset: true)
        waitForName(app, "milo")
        select(app, "tabby", shows: "milo")
        app.terminate()

        app = launch(reset: false)
        XCTAssertEqual(el(app, "breed.selection").value as? String, "tabby")
        waitForName(app, "milo")
        app.terminate()

        app = launch(reset: true)
        XCTAssertEqual(el(app, "breed.selection").value as? String, "all")
    }

    func testFavoritesUnaffectedByFilter() {
        let app = launch(reset: true)
        waitForName(app, "milo")
        el(app, "cat.favorite").tap()
        select(app, "siamese", shows: "luna")
        el(app, "cat.favorite").tap()
        el(app, "nav.favorites").tap()
        XCTAssertTrue(el(app, "favorite.milo").waitForExistence(timeout: 3))
        XCTAssertTrue(el(app, "favorite.luna").exists)
        el(app, "favorite.remove.luna").tap()
        XCTAssertFalse(el(app, "favorite.luna").exists)
        XCTAssertTrue(el(app, "favorite.milo").exists)
    }

    func testSelectDuringFirstLoadIsAccepted() {
        let app = launch(reset: true)
        XCTAssertTrue(el(app, "breed.tabby").waitForExistence(timeout: 5))
        el(app, "breed.tabby").tap()           // while first request may be pending
        XCTAssertEqual(el(app, "breed.selection").value as? String, "tabby")
        let name = el(app, "cat.name")
        XCTAssertTrue(name.waitForExistence(timeout: 8))
        waitForName(app, "milo")
        XCTAssertEqual(el(app, "breed.selection").value as? String, "tabby")
    }
}
