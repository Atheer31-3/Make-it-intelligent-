import XCTest

final class WiqaUITests: XCTestCase {
    @MainActor func testLabelFlow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-wiqaDemo"]
        app.launch()
        func capture(_ name: String) {
            let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            picture.name = name
            picture.lifetime = .keepAlways
            add(picture)
        }
        XCTAssertTrue(app.buttons["Skip"].waitForExistence(timeout: 10))
        capture("Wiqa")
        app.buttons["Skip"].tap()
        app.buttons["My ingredients"].tap()
        let milk = app.buttons["Milk"]
        XCTAssertTrue(milk.waitForExistence(timeout: 5))
        if milk.value as? String != "Selected" { milk.tap() }
        capture("Wiqa-Selection")
        app.buttons["Save"].tap()
        app.buttons["Try an example"].tap()
        XCTAssertTrue(app.buttons["Check words"].isEnabled)
        capture("Wiqa-Label")
        app.buttons["Check words"].tap()
        XCTAssertTrue(app.staticTexts["Words found"].waitForExistence(timeout: 5))
        capture("Wiqa-Result")
        app.buttons["Review label"].tap()
        app.buttons["Clear"].tap()
        XCTAssertFalse(app.buttons["Check words"].isEnabled)
        #if targetEnvironment(simulator)
        app.buttons["Scan with camera"].tap()
        XCTAssertTrue(app.alerts["Camera unavailable"].waitForExistence(timeout: 5))
        app.buttons["OK"].tap()
        #endif
        app.terminate()
        app.launchArguments = []
        app.launch()
        XCTAssertTrue(app.buttons["Milk"].waitForExistence(timeout: 8))
    }
}
