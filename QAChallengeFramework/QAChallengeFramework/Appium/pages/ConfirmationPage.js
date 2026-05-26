// pages/ConfirmationPage.js
const BasePage = require("./BasePage");
const { A11y } = require("../config/constants");

class ConfirmationPage extends BasePage {
  async assertOrderConfirmed() {
    await this.assertVisible(A11y.Confirmation.screen, "Confirmation screen not shown");
    await this.assertVisible(A11y.Confirmation.successMessage, "Success message not shown");
  }

  async assertCartIsEmpty() {
    const cartBtn = await this.waitForElement(A11y.Cart.cartButton);
    await cartBtn.click();
    const items = await $$(`*[starts-with(@name,'cart_item_row')]`);
    if (items.length !== 0) {
      throw new Error("Cart should be empty after successful checkout");
    }
  }
}

module.exports = ConfirmationPage;
