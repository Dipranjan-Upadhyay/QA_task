import XCTest

/// Page Object for the Inventory screen.
class InventoryPage {

    private let app: XCUIApplication

    // MARK: - Elements

    var screen:        XCUIElement { app.otherElements[A11y.Inventory.screen] }
    var searchField:   XCUIElement { app.textFields[A11y.Inventory.searchField] }
    var categoryPicker:XCUIElement { app.pickers[A11y.Inventory.categoryPicker] }
    var cartButton:    XCUIElement { app.buttons[A11y.Cart.cartButton] }

    func productCell(_ id: String) -> XCUIElement {
        app.cells[A11y.Inventory.productCell + id]
    }

    func addToCartButton(_ id: String) -> XCUIElement {
        app.buttons[A11y.Inventory.addToCartButton + id]
    }

    func outOfStockBadge(_ id: String) -> XCUIElement {
        app.staticTexts[A11y.Inventory.outOfStockBadge + id]
    }

    /// All currently visible product cells.
    var visibleProducts: XCUIElementQuery {
        app.cells.matching(NSPredicate(format: "identifier BEGINSWITH 'inventory_product_cell'"))
    }

    init(app: XCUIApplication) {
        self.app = app
    }

    // MARK: - Actions

    @discardableResult
    func search(_ query: String) -> InventoryPage {
        searchField.tap()
        searchField.typeText(query)
        return self
    }

    @discardableResult
    func clearSearch() -> InventoryPage {
        searchField.tap()
        searchField.clearAndTypeText("")
        return self
    }

    @discardableResult
    func selectCategory(_ category: String) -> InventoryPage {
        categoryPicker.tap()
        app.pickerWheels.firstMatch.adjust(toPickerWheelValue: category)
        return self
    }

    @discardableResult
    func addProductToCart(_ id: String) -> InventoryPage {
        let btn = addToCartButton(id)
        XCTAssertTrue(btn.waitForExistence(timeout: 5), "Add to cart button for '\(id)' not found")
        btn.tap()
        return self
    }

    @discardableResult
    func goToCart() -> CartPage {
        cartButton.tap()
        return CartPage(app: app)
    }

    // MARK: - Assertions

    func assertOnInventoryScreen() {
        XCTAssertTrue(screen.waitForExistence(timeout: 5), "Expected to be on the Inventory screen")
    }

    func assertProductVisible(_ id: String) {
        XCTAssertTrue(productCell(id).waitForExistence(timeout: 3), "Product '\(id)' not visible")
    }

    func assertProductNotVisible(_ id: String) {
        XCTAssertFalse(productCell(id).exists, "Product '\(id)' should not be visible")
    }

    func assertOutOfStockNotAddable(_ id: String) {
        XCTAssertFalse(addToCartButton(id).isEnabled, "Out-of-stock product '\(id)' should not be addable")
    }

    func assertVisibleProductCount(_ count: Int) {
        XCTAssertEqual(visibleProducts.count, count, "Expected \(count) products, found \(visibleProducts.count)")
    }
}

// MARK: - XCUIElement helper
extension XCUIElement {
    func clearAndTypeText(_ text: String) {
        guard let stringValue = self.value as? String else { return }
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        if !text.isEmpty { self.typeText(text) }
    }
}
