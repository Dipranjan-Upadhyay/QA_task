import XCTest

/// Page Object for the Checkout screen.
class CheckoutPage {

    private let app: XCUIApplication

    // MARK: - Elements

    var screen:          XCUIElement { app.otherElements[A11y.Checkout.screen] }
    var fullNameField:   XCUIElement { app.textFields[A11y.Checkout.fullNameField] }
    var emailField:      XCUIElement { app.textFields[A11y.Checkout.emailField] }
    var zipField:        XCUIElement { app.textFields[A11y.Checkout.zipField] }
    var termsToggle:     XCUIElement { app.switches[A11y.Checkout.termsToggle] }
    var placeOrderBtn:   XCUIElement { app.buttons[A11y.Checkout.placeOrderButton] }
    var errorLabel:      XCUIElement { app.staticTexts[A11y.Checkout.errorLabel] }

    init(app: XCUIApplication) {
        self.app = app
    }

    // MARK: - Actions

    @discardableResult
    func fillForm(name: String, email: String, zip: String, acceptTerms: Bool = true) -> CheckoutPage {
        fullNameField.tap()
        fullNameField.typeText(name)
        emailField.tap()
        emailField.typeText(email)
        zipField.tap()
        zipField.typeText(zip)
        if acceptTerms {
            let isOn = (termsToggle.value as? String) == "1"
            if !isOn { termsToggle.tap() }
        }
        return self
    }

    @discardableResult
    func placeOrder() -> ConfirmationPage {
        placeOrderBtn.tap()
        return ConfirmationPage(app: app)
    }

    @discardableResult
    func attemptPlaceOrder() -> CheckoutPage {
        placeOrderBtn.tap()
        return self
    }

    // MARK: - Assertions

    func assertOnCheckoutScreen() {
        XCTAssertTrue(screen.waitForExistence(timeout: 5), "Expected to be on Checkout screen")
    }

    func assertErrorVisible(containing text: String? = nil) {
        XCTAssertTrue(errorLabel.waitForExistence(timeout: 3), "Checkout error label not visible")
        if let text = text {
            XCTAssertTrue(errorLabel.label.contains(text), "Error '\(errorLabel.label)' doesn't contain '\(text)'")
        }
    }
}

// MARK: -

/// Page Object for the Order Confirmation screen.
class ConfirmationPage {

    private let app: XCUIApplication

    var screen:         XCUIElement { app.otherElements[A11y.Confirmation.screen] }
    var successMessage: XCUIElement { app.staticTexts[A11y.Confirmation.successMessage] }

    init(app: XCUIApplication) {
        self.app = app
    }

    // MARK: - Assertions

    func assertOrderConfirmed() {
        XCTAssertTrue(screen.waitForExistence(timeout: 5), "Confirmation screen not shown")
        XCTAssertTrue(successMessage.exists, "Success message not shown on confirmation screen")
    }

    /// After a successful order, the cart should be emptied.
    /// Navigate back to cart and verify it's empty.
    func assertCartIsEmpty(app: XCUIApplication) {
        app.buttons[A11y.Cart.cartButton].tap()
        let cartScreen = app.otherElements[A11y.Cart.screen]
        XCTAssertTrue(cartScreen.waitForExistence(timeout: 3))
        let items = app.cells.matching(NSPredicate(format: "identifier BEGINSWITH 'cart_item_row'"))
        XCTAssertEqual(items.count, 0, "Cart should be empty after successful checkout")
    }
}
