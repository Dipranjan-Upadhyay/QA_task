// pages/CartPage.js
const BasePage = require("./BasePage");
const { A11y } = require("../config/constants");

class CartPage extends BasePage {
  async assertOnCartScreen() {
    await this.assertVisible(A11y.Cart.screen, "Expected Cart screen");
  }

  async applyPromoCode(code) {
    await this.clearAndType(A11y.Cart.promoField, code);
    const btn = await this.waitForElement(A11y.Cart.applyPromoButton);
    await btn.click();
  }

  async incrementItem(productId) {
    const btn = await this.waitForElement(A11y.Cart.incrementPrefix + productId);
    await btn.click();
  }

  async decrementItem(productId) {
    const btn = await this.waitForElement(A11y.Cart.decrementPrefix + productId);
    await btn.click();
  }

  async getQuantity(productId) {
    const el = await this.waitForElement(A11y.Cart.quantityPrefix + productId);
    return parseInt(await el.getText(), 10);
  }

  async getSubtotal() {
    const el = await this.waitForElement(A11y.Cart.subtotalLabel);
    const text = await el.getText();
    return this.parsePrice(text);
  }

  async goToCheckout() {
    const btn = await this.waitForElement(A11y.Cart.checkoutButton);
    await btn.click();
    return new (require("./CheckoutPage"))();
  }

  async assertItemPresent(productId) {
    await this.assertVisible(A11y.Cart.itemRowPrefix + productId, `Cart item ${productId} not found`);
  }

  async assertItemAbsent(productId) {
    await this.assertNotVisible(A11y.Cart.itemRowPrefix + productId);
  }

  async assertQuantity(productId, expected) {
    const actual = await this.getQuantity(productId);
    if (actual !== expected) {
      throw new Error(`Expected quantity ${expected} for ${productId}, got ${actual}`);
    }
  }

  async assertPromoApplied() {
    await this.assertVisible(A11y.Cart.promoSuccess, "Promo success message not shown");
  }

  async assertSubtotalReduced(originalSubtotal, byPercent) {
    const discounted = await this.getSubtotal();
    const expected = parseFloat((originalSubtotal * (1 - byPercent)).toFixed(2));
    const diff = Math.abs(discounted - expected);
    // Allow small rounding differences (0.05)
    if (diff > 0.05) {
      throw new Error(`Subtotal ${discounted} doesn't match expected ${expected}`);
    }
  }
}

module.exports = CartPage;
