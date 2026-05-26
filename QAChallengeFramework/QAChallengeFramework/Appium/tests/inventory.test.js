// tests/inventory.test.js
const LoginPage = require("../pages/LoginPage");
const { TestData } = require("../config/constants");

describe("Inventory", () => {
  let inventoryPage;

  beforeEach(async () => {
    await driver.reset();
    inventoryPage = await new LoginPage().loginWithValidCredentials();
    await inventoryPage.assertOnInventoryScreen();
  });

  it("category filter → shows only matching products", async () => {
    await inventoryPage.selectCategory("Electronics");
    const count = await inventoryPage.getVisibleProductCount();
    expect(count).toBeGreaterThan(0);
    // Deeper assertion: each cell label should reference the category.
    // Add product-level assertions here once real category labels are known.
  });

  it("search by name → filters results", async () => {
    await inventoryPage.search("Widget");
    const count = await inventoryPage.getVisibleProductCount();
    expect(count).toBeGreaterThan(0);
  });

  it("no-match search → empty state", async () => {
    await inventoryPage.search("ZZZNOMATCH999");
    const count = await inventoryPage.getVisibleProductCount();
    expect(count).toBe(0);
  });

  it("clear search → restores all products", async () => {
    await inventoryPage.search("Widget");
    const filtered = await inventoryPage.getVisibleProductCount();
    await inventoryPage.clearSearch();
    const all = await inventoryPage.getVisibleProductCount();
    expect(all).toBeGreaterThan(filtered);
  });

  it("out-of-stock product → Add button disabled", async () => {
    await inventoryPage.assertOutOfStockNotAddable(TestData.products.outOfStock);
  });
});
