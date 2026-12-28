import XCTest

/// Runs against the demo library, so no Apple Music account is needed.
@MainActor
final class MiniMusicUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testPlayingSongOpensFromDockAndCloses() {
        let app = launch()
        app.buttons["song-A Pear for Otis"].tap()
        openPlayer(in: app, showing: "A Pear for Otis")

        app.buttons["closePlayer"].tap()
        XCTAssertTrue(app.buttons["dock"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["playerTitle"].waitForNonExistence(timeout: 5))
    }

    func testPlayPauseNextAndBack() {
        let app = launch()
        app.buttons["Albums"].tap()
        app.buttons["collection-Bath Time Sea"].tap()
        app.buttons["Play album"].tap()
        openPlayer(in: app, showing: "Rubber Duck Bay")

        let playPause = app.buttons["playPause"]
        XCTAssertEqual(playPause.label, "Pause")
        playPause.tap()
        XCTAssertTrue(playPause.wait(for: \.label, toEqual: "Play", timeout: 5))
        app.buttons["Next"].tap()
        assertPlayer(in: app, shows: "Sail Away Sam")
        app.buttons["Back"].firstMatch.tap()
        assertPlayer(in: app, shows: "Rubber Duck Bay")
    }

    func testScrubbingMovesSongPosition() {
        let app = launch()
        app.buttons["song-A Pear for Otis"].tap()
        openPlayer(in: app, showing: "A Pear for Otis")

        let scrubber = app.descendants(matching: .any)["scrubber"].firstMatch
        let start = scrubber.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.3))
        start.press(forDuration: 0.1, thenDragTo: scrubber.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.3)))
        let position = scrubber.value as? String ?? ""
        XCTAssertTrue(position.hasPrefix("2:"), "Expected about 2:15, got \(position)")
    }

    func testRepeatCyclesThroughModes() {
        let app = launch()
        app.buttons["song-A Pear for Otis"].tap()
        openPlayer(in: app, showing: "A Pear for Otis")

        let button = app.buttons["repeat"]
        for expected in ["Repeat off", "Repeat all", "Repeat song"] {
            XCTAssertEqual(button.label, expected)
            button.tap()
        }
        XCTAssertEqual(button.label, "Repeat off")
    }

    func testArtistShowsTheirSongs() {
        let app = launch()
        app.buttons["Artists"].tap()
        app.buttons["collection-Nora Finch"].tap()
        XCTAssertTrue(app.buttons["song-Goodnight Hill"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["song-Crusts"].exists)
    }

    func testWelcomeConnectsToLibrary() {
        let app = launch("--demo-welcome")
        app.buttons["Connect Apple Music"].tap()
        XCTAssertTrue(app.buttons["song-A Pear for Otis"].waitForExistence(timeout: 5))
    }

    func testScreensPassAccessibilityAudit() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["song-A Pear for Otis"].waitForExistence(timeout: 5))
        try audit(app)

        // A short album, because the audit also measures rows that are hidden behind the dock.
        app.buttons["Albums"].tap()
        app.buttons["collection-Little Red Bird"].tap()
        app.buttons["Play album"].tap()
        XCTAssertTrue(app.buttons["dock"].waitForExistence(timeout: 5))
        try audit(app)

        openPlayer(in: app, showing: "The Red Bird Song")
        try audit(app)
    }

    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            launch()
        }
    }

    // MARK: - Helpers

    private func audit(_ app: XCUIApplication) throws {
        try app.performAccessibilityAudit(for: [.contrast, .hitRegion, .sufficientElementDescription, .trait])
    }

    @discardableResult
    private func launch(_ extraArguments: String...) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--demo-library"] + extraArguments
        app.launch()
        return app
    }

    private func openPlayer(in app: XCUIApplication, showing title: String) {
        let dock = app.buttons["dock"]
        XCTAssertTrue(dock.waitForExistence(timeout: 5))
        dock.tap()
        assertPlayer(in: app, shows: title)
    }

    private func assertPlayer(in app: XCUIApplication, shows title: String) {
        let heading = app.staticTexts.matching(identifier: "playerTitle").matching(NSPredicate(format: "label == %@", title))
        XCTAssertTrue(heading.firstMatch.waitForExistence(timeout: 5), "Player should show \(title)")
    }
}
