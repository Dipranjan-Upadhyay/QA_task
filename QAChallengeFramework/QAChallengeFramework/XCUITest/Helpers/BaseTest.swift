import XCTest

/// Base class for all UI tests.
/// Handles app launch with deterministic flags and shared teardown.
class BaseTest: XCTestCase {

    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--fast-delays"]
        app.launch()
    }

    override func tearDown() {
        app.terminate()
        super.tearDown()
    }

    // MARK: - Shared Helpers

    /// Waits for an element to exist within a timeout (default 5s).
    @discardableResult
    func waitFor(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        element.waitForExistence(timeout: timeout)
    }

    /// Asserts an element exists, with a descriptive failure message.
    func assertExists(_ element: XCUIElement, _ message: String = "") {
        XCTAssertTrue(waitFor(element), message.isEmpty ? "\(element) not found" : message)
    }

    /// Asserts an element does NOT exist within a timeout.
    func assertNotExists(_ element: XCUIElement, timeout: TimeInterval = 3, _ message: String = "") {
        let absent = !element.waitForExistence(timeout: timeout)
        XCTAssertTrue(absent, message.isEmpty ? "\(element) unexpectedly found" : message)
    }
}
