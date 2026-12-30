import XCTest

/// Nimmt die Bilder für die Website auf. Läuft nur in der Testkopie, siehe testkopie.py.
final class SiteShots: XCTestCase {
    let app = XCUIApplication()
    let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    let work = "__ARBEIT__"
    let lang = Locale.preferredLanguages[0].hasPrefix("de") ? "de" : "en"
    lazy var texts = (try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: work + "/texte.json"))) as! [String: [String: String]])[lang]!

    func shot(_ name: String) {
        try! XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(work)/shots/\(lang)-\(name).png"))
    }
    func launch(minutes: Int, _ more: [String] = []) {
        app.terminate()
        app.launchArguments = ["-hasSeenOnboarding", "YES", "-TimerManager.timeoutMinutes", "\(minutes)", "-senderName", "Tim"] + more
        app.launch()
        sleep(1)
    }
    /// Nach Mitteilungen fragt iOS beim ersten Start des Timers oder beim ersten Beobachten. Hier genügt test1, die Freigabe gilt danach weiter.
    func allowAlerts() {
        let alert = sb.alerts.firstMatch
        guard alert.waitForExistence(timeout: 6) else { return XCTFail("keine Abfrage") }
        alert.buttons.element(boundBy: 1).tap()
        sleep(2)
    }
    func tap(_ key: String) { app.buttons[texts[key]!].firstMatch.tap() }
    func tab(_ index: Int) { app.tabBars.buttons.element(boundBy: index).tap(); sleep(1) }
    func point(_ x: Double, _ y: Double) -> XCUICoordinate { app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)) }
    func stopTimer() {
        let y = app.staticTexts[texts["slide_to_stop_text"]!].frame.midY, origin = app.coordinate(withNormalizedOffset: .zero)
        origin.withOffset(CGVector(dx: 41, dy: y)).press(forDuration: 0.2, thenDragTo: origin.withOffset(CGVector(dx: app.frame.width - 5, dy: y)))
        sleep(2)
        XCTAssertTrue(app.buttons[texts["button_start"]!].exists, "gestoppt")
    }
    func lockButton() { XCUIDevice.shared.perform(NSSelectorFromString("pressLockButton")); sleep(2) }

    func test1Screens() {
        app.launch(); sleep(3); shot("intro"); tap("onboarding_continue"); sleep(1)
        launch(minutes: 30); shot("ready")
        launch(minutes: 30, ["-demo"]); app.tabBars.buttons.element(boundBy: 1).tap(); allowAlerts(); shot("alarm")
        sleep(7); shot("list")
        app.staticTexts["Lena"].firstMatch.tap(); sleep(6); shot("map"); tap("button_close"); sleep(1)
        point(0.92, 0.105).tap(); sleep(2); shot("join"); tap("button_close"); sleep(1)
        tab(2); shot("settings"); tap("settings_button_unsubscribe_all"); sleep(2); shot("leave")
        // Beobachtung wirklich beenden, sonst liegen die Wiederholungen des Alarms über späteren Bildern
        // Nur im Dialog suchen, die gleichnamige Schaltfläche darunter ist verdeckt
        app.sheets.firstMatch.buttons[texts["settings_button_unsubscribe_all"]!].tap(); sleep(2)
        tab(1); XCTAssertFalse(app.staticTexts["Lena"].exists, "Beobachtung beendet")
        launch(minutes: 30); tab(0); tap("button_start"); sleep(3)
        tap("button_share_link"); sleep(2); shot("share"); tap("button_close"); sleep(2); shot("timer")
        app.buttons["watcherCount"].tap(); sleep(2); shot("watchers"); tap("button_close"); sleep(1); stopTimer()
    }

    func test2LiveActivityAndWidgets() {
        launch(minutes: 30); tap("button_start"); sleep(3)
        XCUIDevice.shared.press(.home); sleep(2)
        sb.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.035)).press(forDuration: 1.2); sleep(1); shot("island")
        XCUIDevice.shared.press(.home); sleep(1)
        lockButton(); lockButton()
        let allow = sb.buttons[lang == "de" ? "Erlauben" : "Allow"].firstMatch
        if allow.waitForExistence(timeout: 2) { allow.tap(); sleep(1) }
        shot("lock")
        app.activate(); sleep(1); XCUIDevice.shared.press(.home); sleep(1)
        let add = lang == "de" ? "Widget hinzufügen" : "Add Widget"
        for size in 0..<2 {
            sb.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72)).press(forDuration: 2); sleep(1)
            sb.buttons[lang == "de" ? "Bearbeiten" : "Edit"].firstMatch.tap(); sleep(1)
            sb.buttons[add].firstMatch.tap(); sleep(2)
            let search = sb.searchFields.matching(NSPredicate(format: "placeholderValue CONTAINS 'idget'")).firstMatch
            _ = search.waitForExistence(timeout: 4); search.tap(); search.typeText("Guardian"); sleep(2)
            sb.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Guardian Timer' AND elementType IN {9, 75, 48}")).allElementsBoundByIndex.last?.tap(); sleep(2)
            for _ in 0..<size { sb.swipeLeft(); sleep(1) }
            sb.buttons.matching(NSPredicate(format: "label CONTAINS %@", add)).allElementsBoundByIndex.last?.tap(); sleep(2)
            XCUIDevice.shared.press(.home); sleep(1)
        }
        sleep(2); shot("widgets"); app.activate(); sleep(1); stopTimer()
    }

    func test3Overdue() {
        launch(minutes: 30, ["-slow"]); tap("button_start"); sleep(33); shot("delayed"); stopTimer()
        launch(minutes: 1); tap("button_start"); sleep(68); shot("overdue"); stopTimer()
    }
}
