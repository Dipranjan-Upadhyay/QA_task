import XCTest

final class QAChallengeUITests: XCTestCase {
    var app: XCUIApplication!

    // Accessibility identifiers used by the app (without the WebDriverIO '~' prefix)
    enum A11y {
        enum Login {
            static let email = "login_email_field"
            static let password = "login_password_field"
            static let signIn = "login_sign_in_button"
            static let error = "login_error_label"
        }

        enum Inventory {
            static let screen = "inventory_screen"
            static let search = "inventory_search_field"
            static let category = "inventory_category_picker"
            static let addPrefix = "inventory_add_to_cart_" // append product id
            static let outOfStockPrefix = "inventory_out_of_stock_badge_"
        }

        enum Cart {
            static let cartButton = "nav_cart_button"
            static let subtotal = "cart_subtotal_label"
            static let promo = "cart_promo_code_field"
            static let apply = "cart_apply_promo_button"
            static let promoSuccess = "cart_promo_success_message"
            static let checkout = "cart_checkout_button"
        }

        enum Checkout {
            static let screen = "checkout_screen"
            static let name = "checkout_full_name_field"
            static let email = "checkout_email_field"
            static let zip = "checkout_zip_field"
            static let terms = "checkout_terms_toggle"
            static let place = "checkout_place_order_button"
            static let error = "checkout_error_label"
        }

        enum Confirmation {
            static let screen = "confirmation_screen"
            static let success = "confirmation_success_message"
        }
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["--ui-testing", "--fast-delays"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    // Helper: wait for element to exist and be hittable
    func waitFor(_ element: XCUIElement, timeout: TimeInterval = 5) {
        let exists = NSPredicate(format: "exists == true")
        expectation(for: exists, evaluatedWith: element, handler: nil)
        waitForExpectations(timeout: timeout)
    }

    // MARK: - Login

    func testValidLoginNavigatesToInventory() throws {
        let email = app.textFields[A11y.Login.email]
        waitFor(email)
        email.tap()
        email.typeText("qa@example.com")

        let password = app.secureTextFields[A11y.Login.password]
        waitFor(password)
        password.tap()
        password.typeText("Password123")

        let signIn = app.buttons[A11y.Login.signIn]
        waitFor(signIn)
        signIn.tap()

        let inventory = app.otherElements[A11y.Inventory.screen]
        waitFor(inventory, timeout: 10)
        XCTAssertTrue(inventory.exists)
    }

    func testInvalidLoginShowsError() throws {
        let email = app.textFields[A11y.Login.email]
        waitFor(email)
        email.tap(); email.typeText("wrong@example.com")

        let password = app.secureTextFields[A11y.Login.password]
        waitFor(password)
        password.tap(); password.typeText("WrongPass")

        let signIn = app.buttons[A11y.Login.signIn]
        waitFor(signIn)
        signIn.tap()

        let err = app.staticTexts[A11y.Login.error]
        waitFor(err, timeout: 5)
        XCTAssertTrue(err.exists)
        // Ensure still on login screen (email field present)
        XCTAssertTrue(email.exists)
    }

    // MARK: - Inventory / Cart / Promo

    func testAddProductAndApplyPromoThenCheckoutHappyPath() throws {
        // Login first
        try testValidLoginNavigatesToInventory()

        // Add a product (uses product_1 as sample id)
        let addButton = app.buttons["inventory_add_to_cart_product_1"]
        waitFor(addButton)
        addButton.tap()

        // Open cart
        let cartBtn = app.buttons[A11y.Cart.cartButton]
        waitFor(cartBtn)
        cartBtn.tap()

        // Apply promo
        let promoField = app.textFields[A11y.Cart.promo]
        waitFor(promoField)
        promoField.tap(); promoField.typeText("SAVE10")
        let apply = app.buttons[A11y.Cart.apply]
        waitFor(apply); apply.tap()

        // Assert promo success message
        let promoSuccess = app.staticTexts[A11y.Cart.promoSuccess]
        waitFor(promoSuccess, timeout: 5)
        XCTAssertTrue(promoSuccess.exists)

        // Go to checkout
        let checkout = app.buttons[A11y.Cart.checkout]
        waitFor(checkout); checkout.tap()

        // Fill form and place order
        let name = app.textFields[A11y.Checkout.name]
        waitFor(name); name.tap(); name.typeText("Jane Doe")
        let emailField = app.textFields[A11y.Checkout.email]
        waitFor(emailField); emailField.tap(); emailField.typeText("jane@example.com")
        let zip = app.textFields[A11y.Checkout.zip]
        waitFor(zip); zip.tap(); zip.typeText("90210")
        let terms = app.switches[A11y.Checkout.terms]
        if terms.exists && terms.isHittable {
            if terms.value as? String != "1" { terms.tap() }
        }
        let place = app.buttons[A11y.Checkout.place]
        waitFor(place); place.tap()

        // Confirmation
        let conf = app.otherElements[A11y.Confirmation.screen]
        waitFor(conf, timeout: 10)
        XCTAssertTrue(conf.exists)
        let success = app.staticTexts[A11y.Confirmation.success]
        XCTAssertTrue(success.exists)
    }

    func testCheckoutValidationBlocksMissingName() throws {
        try testValidLoginNavigatesToInventory()
        let addButton = app.buttons["inventory_add_to_cart_product_1"]
        waitFor(addButton); addButton.tap()
        let cartBtn = app.buttons[A11y.Cart.cartButton]
        waitFor(cartBtn); cartBtn.tap()
        let checkout = app.buttons[A11y.Cart.checkout]
        waitFor(checkout); checkout.tap()

        let place = app.buttons[A11y.Checkout.place]
        waitFor(place)
        // Leave name empty
        let emailField = app.textFields[A11y.Checkout.email]
        waitFor(emailField); emailField.tap(); emailField.typeText("jane@example.com")
        let zip = app.textFields[A11y.Checkout.zip]
        waitFor(zip); zip.tap(); zip.typeText("90210")
        let terms = app.switches[A11y.Checkout.terms]
        if terms.exists && terms.isHittable {
            if terms.value as? String != "1" { terms.tap() }
        }
        place.tap()

        let err = app.staticTexts[A11y.Checkout.error]
        waitFor(err, timeout: 5)
        XCTAssertTrue(err.exists)
    }
}
