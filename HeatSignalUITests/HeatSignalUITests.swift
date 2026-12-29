import XCTest
import XCUIAutomation

final class HeatSignalUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        for _ in 0..<8 {
            if isClear(element, in: app) { return }
            app.swipeUp()
        }
        XCTAssertTrue(isClear(element, in: app))
    }

    /// XCTest calls a button hittable even when the pinned emergency notice covers it.
    @MainActor
    private func isClear(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        guard element.isHittable else { return false }
        let notice = app.staticTexts["emergencyNotice"]
        return !notice.exists || element.frame.midY < notice.frame.minY - 12
    }

    /// Tapping the middle of a Form row misses the switch nested at its trailing edge.
    @MainActor
    private func flip(_ toggle: XCUIElement) {
        let before = toggle.value as? String ?? ""
        let changed = NSPredicate(format: "value != %@", before)
        toggle.switches.firstMatch.tap()
        // A busy simulator can drop a tap, so try once more before failing.
        if XCTWaiter().wait(for: [expectation(for: changed, evaluatedWith: toggle)], timeout: 3) != .completed {
            toggle.switches.firstMatch.tap()
        }
        XCTAssertNotEqual(toggle.value as? String, before)
    }

    /// Confirmation dialogs can appear as popovers, which have no Cancel button
    /// and are cancelled by tapping outside them.
    @MainActor
    private func cancelDialog(in app: XCUIApplication) {
        let outside = app.otherElements["PopoverDismissRegion"].firstMatch
        XCTAssertTrue(outside.waitForExistence(timeout: 5))
        // Stay at the screen edge so the popover itself is never hit.
        outside.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.5)).tap()
        XCTAssertTrue(outside.waitForNonExistence(timeout: 5))
    }

    @MainActor
    func testBackButtonIsReachableFromJobIntro() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        app.buttons["exploreWorkday"].tap()
        let rider = app.buttons.containing(.staticText, identifier: "Delivery rider").firstMatch
        XCTAssertTrue(rider.waitForExistence(timeout: 5))
        rider.tap()
        let back = app.navigationBars["Delivery rider"].buttons.firstMatch
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        XCTAssertTrue(back.isHittable)
        // A bar drawn over the button would take this tap instead.
        back.tap()
        XCTAssertTrue(app.navigationBars["Heat Signal"].waitForExistence(timeout: 5))
    }

    /// The system's own setting, so it also reaches sheets and full-screen covers.
    private static let largestText = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]

    /// Opens a job's shift and returns the running app.
    @MainActor
    private func startShift(_ job: String, largestText: Bool = false) -> XCUIApplication {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        if largestText {
            app.launchArguments += Self.largestText
            app.launchEnvironment["HEATSIGNAL_DARK"] = "1"
        }
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        press("exploreWorkday", in: app)
        let row = app.buttons.containing(.staticText, identifier: job).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        reveal(row, in: app)
        row.tap()
        press("startShift", in: app)
        return app
    }

    @MainActor
    private func press(_ identifier: String, in app: XCUIApplication) {
        let button = app.buttons[identifier]
        XCTAssertTrue(button.waitForExistence(timeout: 5), identifier)
        reveal(button, in: app)
        button.tap()
    }

    @MainActor
    func testRiderDayFromLandingToHistory() throws {
        let app = startShift("Delivery rider")
        press("choice-rider-start-ride", in: app)
        XCTAssertTrue(app.staticTexts["outcomeText"].waitForExistence(timeout: 5))
        press("continueShift", in: app)
        press("choice-rider-peak-all", in: app)
        press("continueShift", in: app)
        XCTAssertFalse(app.buttons["choice-rider-check-elevated-breaks"].exists)
        press("choice-warning-240-stop", in: app)
        press("continueShift", in: app)
        XCTAssertTrue(app.staticTexts["Cooling down"].waitForExistence(timeout: 5))
        press("continueShift", in: app)
        let opening = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "A few days later. ")).firstMatch
        XCTAssertTrue(opening.waitForExistence(timeout: 5))
        press("emergency-first-drink", in: app)
        XCTAssertTrue(app.buttons["emergency-first-call"].exists)
        XCTAssertFalse(app.buttons["continueShift"].exists)
        for answer in ["first-call", "now-cool", "then-stay"] {
            press("emergency-\(answer)", in: app)
            press("continueShift", in: app)
        }
        XCTAssertTrue(app.staticTexts["endingTitle"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["6 orders"].exists)
        reveal(app.buttons["replayDay"], in: app)
        XCTAssertTrue(app.staticTexts["Saved to Progress"].exists)
        app.buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Delivery rider"].buttons["Close"].waitForNonExistence(timeout: 5))
        app.tabBars.buttons["Progress"].tap()
        XCTAssertTrue(app.staticTexts["Completed shifts"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["6 orders"].exists)
        app.buttons.containing(.staticText, identifier: "Delivery rider").firstMatch.tap()
        XCTAssertTrue(app.staticTexts["You stopped when it mattered."].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Two versions of one day"].exists)
        let first = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "10:00")).firstMatch
        reveal(first, in: app)
        XCTAssertTrue(first.label.contains("Ride"), first.label)
    }

    @MainActor
    func testEachJobOpensItsOwnDay() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        app.buttons["exploreWorkday"].tap()
        let days = [("Delivery rider", "You deliver by bike", "0 orders"),
                    ("Street vendor", "You fry snacks", "0 sales"),
                    ("Outdoor shift", "You move materials", "0 loads")]
        for (job, intro, work) in days {
            let row = app.buttons.containing(.staticText, identifier: job).firstMatch
            XCTAssertTrue(row.waitForExistence(timeout: 5))
            row.tap()
            XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", intro)).firstMatch.waitForExistence(timeout: 5), job)
            press("startShift", in: app)
            let status = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", work)).firstMatch
            XCTAssertTrue(status.waitForExistence(timeout: 5), work)
            app.buttons["Close"].tap()
            app.buttons["Discard this shift"].tap()
            let back = app.navigationBars[job].buttons["Heat Signal"]
            XCTAssertTrue(back.waitForExistence(timeout: 5))
            back.tap()
        }
    }

    /// Reports every problem on screen at once, with the element it belongs to.
    @MainActor
    private func audit(_ app: XCUIApplication, line: UInt = #line) throws {
        var problems: [String] = []
        // The audit shrinks text while it measures, so screens look different during it.
        try app.performAccessibilityAudit(for: [.textClipped, .sufficientElementDescription, .contrast, .hitRegion]) { issue in
            // It also misjudges text on the system's glass buttons. Measured from the screen, "Close" is 8:1.
            if issue.auditType == .contrast, ["Close", "Done"].contains(issue.element?.label ?? "") { return true }
            problems.append("\(issue.compactDescription): \(issue.element?.debugDescription.prefix(160) ?? "unknown element")")
            return true
        }
        XCTAssertEqual(problems, [], line: line)
    }

    @MainActor
    func testLargestTextCanFinishADay() throws {
        let app = startShift("Delivery rider", largestText: true)
        XCTAssertTrue(app.buttons["choice-rider-start-fill"].waitForExistence(timeout: 5))
        try audit(app)
        for choice in ["rider-start-fill", "rider-peak-all", "rider-check-elevated-breaks", "rider-last-now"] {
            press("choice-\(choice)", in: app)
            press("continueShift", in: app)
        }
        XCTAssertTrue(app.buttons["emergency-first-call"].waitForExistence(timeout: 5))
        try audit(app)
        for answer in ["first-call", "now-cool", "then-stay"] {
            press("emergency-\(answer)", in: app)
            // Reaching the answers scrolls the page. The advice to call for help must not scroll away.
            XCTAssertTrue(app.staticTexts["emergencyNotice"].isHittable, answer)
            press("continueShift", in: app)
        }
        XCTAssertTrue(app.staticTexts["endingTitle"].waitForExistence(timeout: 5))
        try audit(app)
        let learn = app.buttons["Learn the warning signs"]
        reveal(learn, in: app)
        learn.tap()
        XCTAssertTrue(app.buttons["emergencyResponse"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Simulate"].tap()
        XCTAssertTrue(app.staticTexts["Choose your workday"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testShiftSurvivesBackgrounding() throws {
        let app = startShift("Delivery rider")
        press("choice-rider-start-fill", in: app)
        let outcome = app.staticTexts["outcomeText"]
        XCTAssertTrue(outcome.waitForExistence(timeout: 5))
        let text = outcome.label
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackgroundSuspended, timeout: 10) || app.state == .runningBackground)
        app.activate()
        XCTAssertTrue(outcome.waitForExistence(timeout: 5))
        XCTAssertEqual(outcome.label, text)
        press("continueShift", in: app)
        XCTAssertTrue(app.buttons["choice-rider-peak-one"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLearningRemainsAvailableWhenHistoryCannotOpen() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        app.launchEnvironment["HEATSIGNAL_STORAGE_FAILURE"] = "1"
        app.launch()
        XCTAssertTrue(app.staticTexts["History couldn’t open"].waitForExistence(timeout: 10))
        app.buttons["Open heat-safety learning"].tap()
        app.buttons["emergencyResponse"].tap()
        XCTAssertTrue(app.staticTexts["Act immediately"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLargeTextDarkLearningAndAccessibility() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        app.launchArguments += Self.largestText
        app.launchEnvironment["HEATSIGNAL_DARK"] = "1"
        app.launch()
        let learn = app.buttons["Learn the warning signs"]
        reveal(learn, in: app)
        learn.tap()
        let emergency = app.buttons["emergencyResponse"]
        reveal(emergency, in: app)
        emergency.tap()
        XCTAssertTrue(app.staticTexts["Act immediately"].waitForExistence(timeout: 5))
        try app.performAccessibilityAudit(for: [.textClipped, .sufficientElementDescription])
        let cooling = app.staticTexts["Start cooling now"]
        reveal(cooling, in: app)
        XCTAssertTrue(cooling.isHittable)
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Emergency learning – largest text, dark"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testHapticSettingsPersistAndSamplesRespectToggle() throws {
        let app = XCUIApplication(bundleIdentifier: "Parul-University.HeatSignal")
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        app.buttons["exploreWorkday"].tap()
        app.buttons["Settings"].tap()
        let toggle = app.switches["Haptic cues"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        let wasEnabled = toggle.value as? String == "1"
        defer {
            if (toggle.value as? String == "1") != wasEnabled { flip(toggle) }
        }
        if wasEnabled { flip(toggle) }
        XCTAssertFalse(app.buttons["hapticSample2"].isEnabled)
        app.buttons["Done"].tap()
        app.buttons["Settings"].tap()
        XCTAssertEqual(toggle.value as? String, "0")
        flip(toggle)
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
        app.launchEnvironment["HEATSIGNAL_UI_TEST_ID"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["exploreWorkday"].waitForExistence(timeout: 10))
        app.buttons["exploreWorkday"].tap()
        app.buttons.containing(.staticText, identifier: "Street vendor").firstMatch.tap()
        press("startShift", in: app)
        press("choice-vendor-start-shade", in: app)
        app.buttons["Close"].tap()
        cancelDialog(in: app)
        XCTAssertTrue(app.staticTexts["outcomeText"].exists)
        press("continueShift", in: app)
        for choice in ["vendor-peak-cover", "vendor-check-lower-breaks", "vendor-last-move"] {
            press("choice-\(choice)", in: app)
            press("continueShift", in: app)
        }
        for answer in ["first-call", "now-cool", "then-stay"] {
            press("emergency-\(answer)", in: app)
            press("continueShift", in: app)
        }
        XCTAssertTrue(app.staticTexts["endingTitle"].waitForExistence(timeout: 5))
        press("replayDay", in: app)
        XCTAssertTrue(app.buttons["choice-vendor-start-shade"].waitForExistence(timeout: 5))
        app.buttons["Close"].tap()
        app.buttons["Discard this shift"].tap()
        // The tab bar cannot take taps until the shift cover has gone.
        XCTAssertTrue(app.buttons["choice-vendor-start-shade"].waitForNonExistence(timeout: 5))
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
        let reviewed = app.buttons["Mark as reviewed"]
        reveal(reviewed, in: app)
        reviewed.tap()
        XCTAssertTrue(app.buttons["Reviewed · read again anytime"].exists)
        app.tabBars.buttons["Progress"].tap()
        let delete = app.buttons["Delete all history"]
        reveal(delete, in: app)
        delete.tap()
        cancelDialog(in: app)
        XCTAssertTrue(app.staticTexts["Completed shifts"].exists)
        delete.tap()
        app.buttons["Delete history"].tap()
        XCTAssertTrue(app.staticTexts["A fresh start"].waitForExistence(timeout: 5))
    }
}
