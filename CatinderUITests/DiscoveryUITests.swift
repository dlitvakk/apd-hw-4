import XCTest

final class DiscoveryUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch(_ scenario: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launchEnvironment["CATINDER_RESET"] = "1"
        app.launch()
        return app
    }

    private func el(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any)[id].firstMatch
    }

    func testLoadingStateHidesCatAndControls() {
        let app = launch("loading")
        XCTAssertTrue(el(app, "cat.loading").waitForExistence(timeout: 5))
        XCTAssertFalse(el(app, "cat.image").exists)
        XCTAssertFalse(el(app, "cat.name").exists)
        XCTAssertFalse(el(app, "cat.next").isHittable)
        XCTAssertFalse(el(app, "cat.favorite").isHittable)
    }

    func testSuccessShowsMilo() {
        let app = launch("success")
        XCTAssertTrue(el(app, "cat.image").waitForExistence(timeout: 5))
        XCTAssertEqual(el(app, "cat.name").value as? String, "milo")
        XCTAssertFalse(el(app, "cat.loading").exists)
        XCTAssertTrue(el(app, "cat.next").isHittable)
        XCTAssertTrue(el(app, "cat.favorite").isHittable)
    }

    func testFailFirstThenRetryShowsMilo() {
        let app = launch("fail-first")
        XCTAssertTrue(el(app, "cat.error").waitForExistence(timeout: 5))
        XCTAssertTrue(el(app, "cat.retry").isHittable)
        el(app, "cat.retry").tap()
        XCTAssertTrue(el(app, "cat.name").waitForExistence(timeout: 5))
        XCTAssertEqual(el(app, "cat.name").value as? String, "milo")
    }

    func testNextCyclesLunaLeoMilo() {
        let app = launch("success")
        XCTAssertTrue(el(app, "cat.name").waitForExistence(timeout: 5))
        for expected in ["luna", "leo", "milo"] {
            el(app, "cat.next").tap()
            let name = el(app, "cat.name")
            XCTAssertTrue(name.waitForExistence(timeout: 5))
            let predicate = NSPredicate(format: "value == %@", expected)
            expectation(for: predicate, evaluatedWith: name)
            waitForExpectations(timeout: 5)
        }
    }
}
