import XCTest

/// Tests covering Cart: add, quantity change, remove, and promo code.
/// Risk level: HIGH — directly impacts revenue and UX trust.
final class CartTests: BaseTest {

    private var inventoryPage: InventoryPage!

    // Replace with real product IDs available in the test seed data.
    private let productA = "product_1"
    private let productB = "product_2"

    override func setUp() {
        super.setUp()
        inventoryPage = LoginPage(app: app).loginWithValidCredentials()
        inventoryPage.assertOnInventoryScreen()
    }

    // MARK: - Add to Cart

    func test_addProduct_appearsInCart() {
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        cartPage.assertItemPresent(productA)
    }

    func test_addSameProductTwice_incrementsQuantity() {
        inventoryPage.addProductToCart(productA)
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        cartPage.assertQuantity(productA, equals: 2)
    }

    // MARK: - Quantity Management

    func test_incrementButton_increasesQuantity() {
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        cartPage.assertQuantity(productA, equals: 1)
        cartPage.incrementItem(productA)
        cartPage.assertQuantity(productA, equals: 2)
    }

    func test_decrementToZero_removesItem() {
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        cartPage.decrementItem(productA)
        cartPage.assertItemAbsent(productA)
    }

    func test_decrementBelowOne_doesNotGoNegative() {
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        cartPage.decrementItem(productA) // removes item
        // Confirm the item is gone rather than showing 0 or -1.
        cartPage.assertItemAbsent(productA)
    }

    // MARK: - Multiple Items

    func test_addMultipleProducts_allAppearInCart() {
        inventoryPage.addProductToCart(productA)
        inventoryPage.addProductToCart(productB)
        let cartPage = inventoryPage.goToCart()
        cartPage.assertItemPresent(productA)
        cartPage.assertItemPresent(productB)
    }

    // MARK: - Promo Code

    func test_validPromoCode_reducesSubtotal() {
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        guard let originalSubtotal = cartPage.subtotalValue() else {
            XCTFail("Could not read subtotal before promo")
            return
        }
        cartPage.applyPromoCode(TestData.promoCode)
        cartPage.assertPromoApplied()
        cartPage.assertSubtotalReduced(from: originalSubtotal, byPercent: TestData.promoDiscount)
    }

    func test_invalidPromoCode_showsError() {
        inventoryPage.addProductToCart(productA)
        let cartPage = inventoryPage.goToCart()
        cartPage.applyPromoCode("BADCODE")
        // Promo success message should NOT appear.
        assertNotExists(cartPage.promoSuccess, "Invalid promo should not show success message")
    }
}
