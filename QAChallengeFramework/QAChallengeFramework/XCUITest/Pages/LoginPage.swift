import XCTest

/// Page Object for the Login screen.
/// All login interactions go through here — tests never query elements directly.
class LoginPage {

    private let app: XCUIApplication

    // MARK: - Elements

    var emailField:    XCUIElement { app.textFields[A11y.Login.emailField] }
    var passwordField: XCUIElement { app.secureTextFields[A11y.Login.passwordField] }
    var signInButton:  XCUIElement { app.buttons[A11y.Login.signInButton] }
    var errorLabel:    XCUIElement { app.staticTexts[A11y.Login.errorLabel] }

    init(app: XCUIApplication) {
        self.app = app
    }

    // MARK: - Actions

    /// Types email and password, then taps Sign In.
    @discardableResult
    func login(email: String, password: String) -> LoginPage {
        emailField.tap()
        emailField.typeText(email)
        passwordField.tap()
        passwordField.typeText(password)
        signInButton.tap()
        return self
    }

    /// Convenience: login with valid test credentials.
    @discardableResult
    func loginWithValidCredentials() -> InventoryPage {
        login(email: TestData.validEmail, password: TestData.validPassword)
        return InventoryPage(app: app)
    }

    // MARK: - Assertions

    func assertOnLoginScreen() {
        XCTAssertTrue(emailField.waitForExistence(timeout: 5), "Expected to be on the Login screen")
    }

    func assertErrorVisible(containing text: String? = nil) {
        XCTAssertTrue(errorLabel.waitForExistence(timeout: 3), "Error label not visible after invalid login")
        if let text = text {
            XCTAssertTrue(errorLabel.label.contains(text), "Error label '\(errorLabel.label)' doesn't contain '\(text)'")
        }
    }
}
