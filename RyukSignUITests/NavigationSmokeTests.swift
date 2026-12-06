import XCTest

final class NavigationSmokeTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(en)", "-AppleLocale", "en_US",
            "-SofuTest.defaultLaunchTab", "home", "-SofuTest.appLockEnabled", "NO",
            "-Feather.userInterfaceStyle", "0", "-Feather.selfUpdateAutoCheck", "NO", "-RyukSign.checkUpdatesOnLaunch", "NO"
        ]
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20))
    }

    override func tearDownWithError() throws {
        if let app, app.state == .runningForeground { capture("final") }
        app?.terminate()
        app = nil
    }

    func testTabsAndSettings() throws {
        for title in ["Home", "Store", "Library", "Certificates"] {
            let tab = tabButton(title)
            XCTAssertTrue(tab.waitForExistence(timeout: 15), "Missing \(title)")
            XCTAssertTrue(tab.isHittable, "Unreachable \(title)")
            assertInsideWindow(tab)
            tab.tap()
            XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout: 15))
            capture(title.lowercased())
            let settings = settingsButton()
            waitUntilHittable(settings, context: title)
            assertInsideWindow(settings)
            settings.tap()
            XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
            XCTAssertFalse(app.otherElements["SufoStore.tabBar"].isHittable)
            capture(title.lowercased() + "-settings")
            let done = app.navigationBars["Settings"].buttons["Done"].firstMatch
            XCTAssertTrue(done.isHittable)
            done.tap()
            XCTAssertTrue(app.buttons["Settings"].waitForExistence(timeout: 10))
            XCTAssertEqual(app.state, .runningForeground)
            if title == "Search" { closeSearch() }
        }
    }

    func testVisualWalkthrough() throws {
        for title in ["Home", "Store", "Library", "Certificates"] {
            let tab = tabButton(title)
            XCTAssertTrue(tab.waitForExistence(timeout: 15))
            tab.tap()
        }
        tabButton("Store").tap()
        let search = tabButton("Search")
        XCTAssertTrue(search.waitForExistence(timeout: 10))
        search.tap()
        let settings = settingsButton()
        waitUntilHittable(settings, context: "Search walkthrough")
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
        app.navigationBars["Settings"].buttons["Done"].firstMatch.tap()
        closeSearch()
        tabButton("Home").tap()
        capture("walkthrough-home")
    }

    func testSettingsRowsAreUnique() throws {
        let avatar = settingsButton()
        waitUntilHittable(avatar, context: "Home")
        avatar.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10))
        let titles = ["Appearance", "App Icon", "App Lock", "Backup & Restore", "Revoked App Policy"]
        var seen = Set<String>()
        for _ in 0..<24 {
            for title in titles {
                let matches = app.staticTexts.matching(NSPredicate(format: "label == %@", title))
                XCTAssertLessThanOrEqual(matches.count, 1, "Duplicate settings row: \(title)")
                let element = title == "Revoked App Policy"
                    ? app.descendants(matching: .any)["Settings.revocationPolicy"].firstMatch
                    : matches.firstMatch
                if element.exists && element.isHittable { seen.insert(title) }
            }
            if seen == Set(titles) || app.staticTexts["Reset"].isHittable { break }
            app.swipeUp(velocity: .slow)
        }
        capture("settings-bottom")
        XCTAssertEqual(seen, Set(titles), "Settings rows are missing or unreachable")
        XCTAssertFalse(app.staticTexts["Appearance & Storage"].exists)
        XCTAssertFalse(app.staticTexts["Auto-Update Controls"].exists)
    }

    func testStoreSearchAndLibraryHeader() throws {
        tabButton("Store").tap()
        let search = tabButton("Search")
        XCTAssertTrue(search.waitForExistence(timeout: 10))
        search.tap()
        XCTAssertTrue(app.textFields["Search Store"].waitForExistence(timeout: 5) || app.searchFields.firstMatch.waitForExistence(timeout: 5))
        capture("store-scoped-search")
        closeSearch()
        tabButton("Library").tap()
        XCTAssertTrue(app.segmentedControls["Library section"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Select"].exists)
        XCTAssertTrue(app.buttons["Sort & Files"].exists)
        XCTAssertFalse(app.buttons["Open Diagnostic Console"].exists)
        capture("library-header")
    }

    private func settingsButton() -> XCUIElement {
        let buttons = app.buttons.matching(identifier: "Settings")
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            buttons.allElementsBoundByIndex.contains { $0.exists && $0.isHittable }
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 15), .completed)
        return buttons.allElementsBoundByIndex.first { $0.exists && $0.isHittable } ?? buttons.firstMatch
    }

    private func waitUntilHittable(_ element: XCUIElement, context: String) {
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            element.exists && element.isHittable
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 15), .completed, "Unreachable Settings on \(context)")
    }

    private func closeSearch() {
        let done = app.navigationBars["Search"].buttons["Done"].firstMatch
        if done.waitForExistence(timeout: 3) { done.tap() }
        else {
            app.swipeDown()
            let home = tabButton("Home")
            XCTAssertTrue(home.waitForExistence(timeout: 10))
            home.tap()
        }
        XCTAssertTrue(tabButton("Home").waitForExistence(timeout: 10))
    }

    private func tabButton(_ title: String) -> XCUIElement {
        let tab = app.tabBars.buttons[title].firstMatch
        return tab.exists ? tab : app.buttons[title].firstMatch
    }

    private func assertInsideWindow(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let bounds = app.windows.firstMatch.frame.insetBy(dx: -1, dy: -1)
        XCTAssertGreaterThan(element.frame.width, 0, file: file, line: line)
        XCTAssertGreaterThan(element.frame.height, 0, file: file, line: line)
        XCTAssertTrue(bounds.contains(element.frame), "Clipped navigation control: \(element.label)", file: file, line: line)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        let hierarchy = XCTAttachment(string: app.debugDescription)
        hierarchy.name = name + "-hierarchy"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
    }
}
