//
//  OpenParliamentUITests.swift
//  OpenParliamentUITests
//
//  Drives the app end to end on the bundled data: the server-unavailable
//  screen, every tab, and every detail screen reachable from them. Each step
//  attaches a screenshot to the test result, so a run doubles as a fresh set
//  of screenshots for the docs.
//

import XCTest

final class OpenParliamentUITests: XCTestCase {

    // MARK: - Helpers

    /// Launches against an address nothing listens on, so the app shows its
    /// "Server unavailable" screen, then continues on the bundled data.
    @MainActor
    private func launchOffline() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-hasSeenWelcome", "YES", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchEnvironment["OPENPARLIAMENT_API_URL"] = "http://127.0.0.1:9"
        app.launch()

        let offline = app.buttons["unavailable.offline"]
        XCTAssertTrue(offline.waitForExistence(timeout: 20), "Server-unavailable screen did not appear")
        snapshot(app, "00-server-unavailable")
        offline.tap()

        let start = app.buttons["welcome.start"]
        if start.waitForExistence(timeout: 2) {
            snapshot(app, "00-welcome")
            start.tap()
        }
        XCTAssertTrue(app.tabBars.buttons["Overview"].waitForExistence(timeout: 10))
        return app
    }

    @MainActor
    private func snapshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func tab(_ app: XCUIApplication, _ title: String) {
        let button = app.tabBars.buttons[title]
        XCTAssertTrue(button.waitForExistence(timeout: 5), "Missing tab \(title)")
        button.tap()
    }

    /// Any element whose label contains the text — SwiftUI folds a row's
    /// texts into one button label, so exact static-text queries miss them.
    @MainActor
    private func element(_ app: XCUIApplication, containing text: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[c] %@", text))
            .firstMatch
    }

    /// Scrolls in short steps until a row whose label contains the text sits
    /// fully clear of the navigation bar and the floating tab bar, then taps
    /// it. A row half under the tab bar reports itself hittable, but the tap
    /// lands on the bar.
    @MainActor
    private func tapCell(_ app: XCUIApplication, containing text: String, file: StaticString = #filePath, line: UInt = #line) {
        let row = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", text)).firstMatch
        let screen = app.windows.firstMatch.frame
        let top = screen.minY + 150
        let bottom = screen.maxY - 110

        func isClear() -> Bool {
            row.exists && row.isHittable && row.frame.minY >= top && row.frame.maxY <= bottom
        }

        _ = row.waitForExistence(timeout: 2)
        for _ in 0..<12 where !isClear() {
            let scrollDown = row.exists && row.frame.minY < top
            scroll(app, by: scrollDown ? -0.22 : 0.22)
        }
        XCTAssertTrue(isClear(), "No row containing “\(text)” could be brought on screen", file: file, line: line)
        row.tap()
    }

    /// Drags the content by a fraction of the screen height: positive moves
    /// further down the list.
    @MainActor
    private func scroll(_ app: XCUIApplication, by fraction: CGFloat) {
        let window = app.windows.firstMatch
        let start = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        let end = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6 - fraction))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    @MainActor
    private func back(_ app: XCUIApplication) {
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }

    // MARK: - Tests

    @MainActor
    func testOverviewAndBrowseScreens() throws {
        let app = launchOffline()
        XCTAssertTrue(element(app, containing: "showing data bundled with the app").exists)
        snapshot(app, "01-overview")

        app.swipeUp()
        snapshot(app, "02-overview-budget-browse")

        tapCell(app, containing: "Parties")
        XCTAssertTrue(app.navigationBars["Parties"].waitForExistence(timeout: 5))
        snapshot(app, "03-parties")
        tapCell(app, containing: "National Progressive Party")
        XCTAssertTrue(app.navigationBars["NPP"].waitForExistence(timeout: 5))
        snapshot(app, "04-party-detail")
        back(app)
        back(app)

        tapCell(app, containing: "Committees")
        XCTAssertTrue(app.navigationBars["Committees"].waitForExistence(timeout: 5))
        snapshot(app, "05-committees")
        tapCell(app, containing: "Standing Committee on Water Resources")
        XCTAssertTrue(element(app, containing: "BILLS EXAMINED").waitForExistence(timeout: 5))
        snapshot(app, "06-committee-detail")
        back(app)
        back(app)

        tapCell(app, containing: "Speeches")
        XCTAssertTrue(app.navigationBars["Speeches"].waitForExistence(timeout: 5))
        snapshot(app, "07-speeches")
        tapCell(app, containing: "Pension delays")
        snapshot(app, "08-speech-detail")
        back(app)
        back(app)

        tapCell(app, containing: "Glossary")
        XCTAssertTrue(app.navigationBars["Glossary"].waitForExistence(timeout: 5))
        snapshot(app, "09-glossary")
        back(app)

        app.swipeDown()
        app.swipeDown()
        tapCell(app, containing: "All legislative activity")
        XCTAssertTrue(app.navigationBars["Legislative activity"].waitForExistence(timeout: 5))
        snapshot(app, "10-activity")
    }

    @MainActor
    func testGlobalSearch() throws {
        let app = launchOffline()
        let search = app.searchFields.firstMatch
        if !search.waitForExistence(timeout: 3) || !search.isHittable {
            app.swipeDown()   // the search field hides until the list is pulled down
        }
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("water")
        if app.keyboards.buttons["search"].exists {
            app.keyboards.buttons["search"].tap()   // submit, so the keyboard closes
        }
        XCTAssertTrue(element(app, containing: "National Water Security and River Rejuvenation Bill").waitForExistence(timeout: 5))
        snapshot(app, "11-search")
    }

    @MainActor
    func testMembersProfileAndCompare() throws {
        let app = launchOffline()
        tab(app, "MPs")
        XCTAssertTrue(app.navigationBars["MPs"].waitForExistence(timeout: 5))
        snapshot(app, "12-mps")

        tapCell(app, containing: "Ananya Raghavan")
        XCTAssertTrue(app.navigationBars["Ananya Raghavan"].waitForExistence(timeout: 5))
        snapshot(app, "13-mp-profile")
        app.swipeUp()
        snapshot(app, "14-mp-profile-membership")

        app.buttons["profile.compare"].tap()
        XCTAssertTrue(app.navigationBars["Compare"].waitForExistence(timeout: 5))
        app.buttons["compare.second"].tap()
        tapCell(app, containing: "Iqbal Siddiqui")
        XCTAssertTrue(element(app, containing: "ATTENDANCE BY SESSION").waitForExistence(timeout: 5))
        snapshot(app, "15-compare")
        app.swipeUp()
        XCTAssertTrue(element(app, containing: "Bills authored").waitForExistence(timeout: 5))
        snapshot(app, "15b-compare-table")
    }

    @MainActor
    func testBillsFollowAndFollowingTab() throws {
        let app = launchOffline()
        tab(app, "Bills")
        XCTAssertTrue(app.navigationBars["Bills"].waitForExistence(timeout: 5))
        snapshot(app, "16-bills")

        tapCell(app, containing: "Platform Workers Social Security Bill")
        // Inside a List row the button may surface as a cell, so match any
        // element type by identifier.
        let follow = app.descendants(matching: .any)["bill.follow"]
        XCTAssertTrue(follow.waitForExistence(timeout: 5))
        snapshot(app, "17-bill-detail")
        if !element(app, containing: "Following this bill").exists {
            follow.tap()
        }
        XCTAssertTrue(element(app, containing: "Following this bill").waitForExistence(timeout: 5))
        app.swipeUp()
        snapshot(app, "18-bill-sponsors-debate")
        app.swipeUp()
        snapshot(app, "19-bill-linked-budget")

        tab(app, "Following")
        XCTAssertTrue(element(app, containing: "Platform Workers Social Security Bill").waitForExistence(timeout: 5))
        snapshot(app, "20-following")

        app.buttons["following.settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        snapshot(app, "21-settings")
        app.buttons["Preview a stage alert"].tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(element(app, containing: "STAGE CHANGES").waitForExistence(timeout: 5))
        snapshot(app, "22-following-stage-change")
    }

    @MainActor
    func testBudgetAndSchemeDetail() throws {
        let app = launchOffline()
        tab(app, "Budget")
        XCTAssertTrue(app.navigationBars["Budget"].waitForExistence(timeout: 5))
        snapshot(app, "23-budget")

        tapCell(app, containing: "District Mineral Welfare Fund")
        XCTAssertTrue(app.navigationBars["Scheme"].waitForExistence(timeout: 5))
        snapshot(app, "24-scheme-detail")
        app.swipeUp()
        snapshot(app, "25-scheme-audit")
    }
}
