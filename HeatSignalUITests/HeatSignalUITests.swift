import XCTest
import XCUIAutomation

final class HeatSignalUITests: XCTestCase {
    @MainActor
    func testHapticSettingsPersistAndSamplesRespectToggle() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        app.buttons["exploreWorkday"].tap()
        app.buttons["Settings"].tap()
        let toggle = app.switches["Haptic cues"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        let wasEnabled = toggle.value as? String == "1"
        defer {
            if (toggle.value as? String == "1") != wasEnabled { toggle.tap() }
        }
        if wasEnabled { toggle.tap() }
        XCTAssertFalse(app.buttons["hapticSample2"].isEnabled)
        app.buttons["Done"].tap()
        app.buttons["Settings"].tap()
        XCTAssertEqual(toggle.value as? String, "0")
        toggle.tap()
        for index in 1...4 {
            let sample = app.buttons["hapticSample\(index)"]
            if !sample.isHittable { app.swipeUp() }
            XCTAssertTrue(sample.isEnabled)
            sample.tap()
        }
        app.buttons["Stop feedback"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].exists)
    }

    @MainActor
    func testLandingSimulationHistoryAndLearning() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        app.buttons["exploreWorkday"].tap()
        let rider = app.buttons.containing(.staticText, identifier: "Delivery rider").firstMatch
        if !rider.isHittable { app.swipeUp() }
        XCTAssertTrue(rider.waitForExistence(timeout: 5))
        rider.tap()
        let start = app.buttons["Start practice shift"]
        if !start.isHittable { app.swipeUp() }
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()
        let work = app.buttons["Continue working"]
        XCTAssertTrue(work.waitForExistence(timeout: 5))
        for _ in 0..<4 { work.tap() }
        XCTAssertTrue(app.staticTexts["Saved to Progress"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        app.tabBars.buttons["Progress"].tap()
        XCTAssertTrue(app.staticTexts["Completed shifts"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        app.buttons["exploreWorkday"].tap()
        app.tabBars.buttons["Progress"].tap()
        XCTAssertTrue(app.staticTexts["Completed shifts"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Learn"].tap()
        app.buttons["emergencyResponse"].tap()
        XCTAssertTrue(app.staticTexts["Act immediately"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Call for emergency help"].exists)
    }
}
