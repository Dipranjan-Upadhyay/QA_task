// pages/InventoryPage.js
const BasePage = require("./BasePage");
const { A11y } = require("../config/constants");

class InventoryPage extends BasePage {
  async assertOnInventoryScreen() {
    await this.assertVisible(A11y.Inventory.screen, "Expected Inventory screen");
  }

  async search(query) {
    await this.clearAndType(A11y.Inventory.searchField, query);
  }

  async clearSearch() {
    await this.clearAndType(A11y.Inventory.searchField, "");
  }

  async selectCategory(category) {
    const picker = await this.waitForElement(A11y.Inventory.categoryPicker);
    await picker.click();
    // For iOS picker wheel — adjust if using a segmented control instead.
    const wheel = await $("~" + category);
    await wheel.click();
  }

  async addProductToCart(productId) {
    const btn = await this.waitForElement(A11y.Inventory.addToCartPrefix + productId);
    await btn.click();
  }

  async goToCart() {
    const btn = await this.waitForElement(A11y.Cart.cartButton);
    await btn.click();
    return new (require("./CartPage"))();
  }

  async getVisibleProductCount() {
    const cells = await $$(`*[starts-with(@name,'inventory_product_cell')]`);
    return cells.length;
  }

  async assertProductVisible(productId) {
    await this.assertVisible(A11y.Inventory.productCellPrefix + productId);
  }

  async assertProductNotVisible(productId) {
    await this.assertNotVisible(A11y.Inventory.productCellPrefix + productId);
  }

  async assertOutOfStockNotAddable(productId) {
    const btn = await $(A11y.Inventory.addToCartPrefix + productId);
    const enabled = await btn.isEnabled();
    if (enabled) {
      throw new Error(`Out-of-stock product ${productId} should not be addable`);
    }
  }
}

module.exports = InventoryPage;
