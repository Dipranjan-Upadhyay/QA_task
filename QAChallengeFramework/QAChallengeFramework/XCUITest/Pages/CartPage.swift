import XCTest

/// Page Object for the Cart screen.
class CartPage {

    private let app: XCUIApplication

    // MARK: - Elements

    var screen:         XCUIElement { app.otherElements[A11y.Cart.screen] }
    var promoField:     XCUIElement { app.textFields[A11y.Cart.promoField] }
    var applyPromoBtn:  XCUIElement { app.buttons[A11y.Cart.applyPromoButton] }
    var promoSuccess:   XCUIElement { app.staticTexts[A11y.Cart.promoSuccessMsg] }
    var subtotalLabel:  XCUIElement { app.staticTexts[A11y.Cart.subtotalLabel] }
    var checkoutButton: XCUIElement { app.buttons[A11y.Cart.checkoutButton] }

    func itemRow(_ id: String)        -> XCUIElement { app.cells[A11y.Cart.itemRow + id] }
    func incrementButton(_ id: String)-> XCUIElement { app.buttons[A11y.Cart.incrementButton + id] }
    func decrementButton(_ id: String)-> XCUIElement { app.buttons[A11y.Cart.decrementButton + id] }
    func quantityLabel(_ id: String)  -> XCUIElement { app.staticTexts[A11y.Cart.quantityLabel + id] }

    init(app: XCUIApplication) {
        self.app = app
    }

    // MARK: - Actions

    @discardableResult
    func applyPromoCode(_ code: String) -> CartPage {
        promoField.tap()
        promoField.typeText(code)
        applyPromoBtn.tap()
        return self
    }

    @discardableResult
    func incrementItem(_ id: String) -> CartPage {
        incrementButton(id).tap()
        return self
    }

    @discardableResult
    func decrementItem(_ id: String) -> CartPage {
        decrementButton(id).tap()
        return self
    }

    @discardableResult
    func goToCheckout() -> CheckoutPage {
        checkoutButton.tap()
        return CheckoutPage(app: app)
    }

    // MARK: - Helpers

    /// Parses the subtotal label text into a Double. Returns nil if parsing fails.
    func subtotalValue() -> Double? {
        guard let text = subtotalLabel.value as? String ?? (subtotalLabel.exists ? subtotalLabel.label : nil) else { return nil }
        let digits = text.filter { $0.isNumber || $0 == "." }
        return Double(digits)
    }

    func quantityValue(_ id: String) -> Int? {
        let label = quantityLabel(id).label
        return Int(label)
    }

    // MARK: - Assertions

    func assertOnCartScreen() {
        XCTAssertTrue(screen.waitForExistence(timeout: 5), "Expected to be on the Cart screen")
    }

    func assertItemPresent(_ id: String) {
        XCTAssertTrue(itemRow(id).waitForExistence(timeout: 3), "Cart item '\(id)' not found")
    }

    func assertItemAbsent(_ id: String) {
        XCTAssertFalse(itemRow(id).exists, "Cart item '\(id)' should have been removed")
    }

    func assertQuantity(_ id: String, equals expected: Int) {
        let actual = quantityValue(id)
        XCTAssertEqual(actual, expected, "Expected quantity \(expected) for '\(id)', got \(String(describing: actual))")
    }

    func assertPromoApplied() {
        XCTAssertTrue(promoSuccess.waitForExistence(timeout: 3), "Promo success message not shown")
    }

    func assertSubtotalReduced(from original: Double, byPercent percent: Double) {
        guard let discounted = subtotalValue() else {
            XCTFail("Could not parse subtotal label")
            return
        }
        let expected = original * (1 - percent)
        XCTAssertEqual(discounted, expected, accuracy: 0.01, "Subtotal \(discounted) doesn't match expected \(expected)")
    }
}
