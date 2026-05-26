import XCTest

/// Tests covering Checkout: form validation and successful order flow.
/// Risk level: CRITICAL — this is the conversion point.
final class CheckoutTests: BaseTest {

    private var cartPage: CartPage!
    private let productA = "product_1"

    override func setUp() {
        super.setUp()
        // Pre-condition: logged in with one item in cart.
        let inventoryPage = LoginPage(app: app).loginWithValidCredentials()
        inventoryPage.addProductToCart(productA)
        cartPage = inventoryPage.goToCart()
        cartPage.assertOnCartScreen()
    }

    // MARK: - Happy Path

    func test_validCheckout_showsConfirmationAndEmptiesCart() {
        let confirmationPage = cartPage
            .goToCheckout()
            .fillForm(name: "Jane Doe", email: "jane@example.com", zip: "90210")
            .placeOrder()
        confirmationPage.assertOrderConfirmed()
        confirmationPage.assertCartIsEmpty(app: app)
    }

    // MARK: - Validation: Required Fields

    func test_missingName_blocksOrder() {
        let checkoutPage = cartPage.goToCheckout()
        checkoutPage.fillForm(name: "", email: "jane@example.com", zip: "90210")
        checkoutPage.attemptPlaceOrder()
        checkoutPage.assertErrorVisible()
        checkoutPage.assertOnCheckoutScreen()
    }

    func test_missingEmail_blocksOrder() {
        let checkoutPage = cartPage.goToCheckout()
        checkoutPage.fillForm(name: "Jane Doe", email: "", zip: "90210")
        checkoutPage.attemptPlaceOrder()
        checkoutPage.assertErrorVisible()
    }

    func test_invalidEmail_blocksOrder() {
        let checkoutPage = cartPage.goToCheckout()
        checkoutPage.fillForm(name: "Jane Doe", email: "not-an-email", zip: "90210")
        checkoutPage.attemptPlaceOrder()
        checkoutPage.assertErrorVisible(containing: "email")
    }

    func test_missingZip_blocksOrder() {
        let checkoutPage = cartPage.goToCheckout()
        checkoutPage.fillForm(name: "Jane Doe", email: "jane@example.com", zip: "")
        checkoutPage.attemptPlaceOrder()
        checkoutPage.assertErrorVisible()
    }

    func test_shortZip_blocksOrder() {
        // ZIP must be exactly 5 digits.
        let checkoutPage = cartPage.goToCheckout()
        checkoutPage.fillForm(name: "Jane Doe", email: "jane@example.com", zip: "1234")
        checkoutPage.attemptPlaceOrder()
        checkoutPage.assertErrorVisible(containing: "ZIP")
    }

    func test_termsNotAccepted_blocksOrder() {
        let checkoutPage = cartPage.goToCheckout()
        checkoutPage.fillForm(name: "Jane Doe", email: "jane@example.com", zip: "90210", acceptTerms: false)
        checkoutPage.attemptPlaceOrder()
        checkoutPage.assertErrorVisible()
    }

    // MARK: - Edge Cases

    func test_checkoutWithEmptyCart_isBlocked() {
        // Remove item before going to checkout.
        cartPage.decrementItem(productA) // removes the only item
        cartPage.goToCheckout()
            .fillForm(name: "Jane Doe", email: "jane@example.com", zip: "90210")
            .attemptPlaceOrder()
            .assertErrorVisible(containing: "cart")
    }
}
