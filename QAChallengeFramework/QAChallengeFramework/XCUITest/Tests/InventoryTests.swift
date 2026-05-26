import XCTest

/// Tests covering Inventory: filtering, search, out-of-stock behaviour.
/// Risk level: HIGH — core browsing surface used before every purchase.
final class InventoryTests: BaseTest {

    private var inventoryPage: InventoryPage!

    override func setUp() {
        super.setUp()
        let loginPage = LoginPage(app: app)
        inventoryPage = loginPage.loginWithValidCredentials()
        inventoryPage.assertOnInventoryScreen()
    }

    // MARK: - Category Filtering

    func test_selectCategory_showsOnlyMatchingProducts() {
        // NOTE: Replace "Electronics" with a real category name from the app.
        inventoryPage.selectCategory("Electronics")
        // All visible cells should belong to Electronics.
        // This assertion relies on product cell identifiers encoding their category,
        // or a label scan. Adjust to match the actual app structure.
        let products = inventoryPage.visibleProducts
        XCTAssertGreaterThan(products.count, 0, "Expected at least one product in Electronics")
        for i in 0..<products.count {
            let cell = products.element(boundBy: i)
            XCTAssertFalse(cell.staticTexts.matching(NSPredicate(format: "label == 'Electronics'")).isEmpty,
                           "Cell \(i) doesn't show 'Electronics' category label")
        }
    }

    func test_selectAllCategory_showsAllProducts() {
        inventoryPage.selectCategory("Electronics")
        inventoryPage.selectCategory("All")
        XCTAssertGreaterThan(inventoryPage.visibleProducts.count, 0, "All-category should show products")
    }

    // MARK: - Search

    func test_searchByName_filtersResults() {
        // Replace "Widget" with a real product name substring from the app.
        inventoryPage.search("Widget")
        let results = inventoryPage.visibleProducts
        XCTAssertGreaterThan(results.count, 0, "Search for 'Widget' returned no results")
        for i in 0..<results.count {
            let cell = results.element(boundBy: i)
            let hasMatch = cell.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Widget'")).count > 0
            XCTAssertTrue(hasMatch, "Product at index \(i) doesn't match search term 'Widget'")
        }
    }

    func test_searchWithNoMatch_showsEmptyState() {
        inventoryPage.search("ZZZNOMATCH999")
        XCTAssertEqual(inventoryPage.visibleProducts.count, 0, "Expected empty results for unmatched search")
    }

    func test_clearSearch_restoresAllProducts() {
        inventoryPage.search("Widget")
        let filteredCount = inventoryPage.visibleProducts.count
        inventoryPage.clearSearch()
        XCTAssertGreaterThan(inventoryPage.visibleProducts.count, filteredCount,
                             "Clearing search should restore more products")
    }

    // MARK: - Out of Stock

    func test_outOfStockProduct_cannotBeAddedToCart() {
        // Replace "oos_product_1" with a real out-of-stock product id.
        inventoryPage.assertOutOfStockNotAddable("oos_product_1")
    }
}
