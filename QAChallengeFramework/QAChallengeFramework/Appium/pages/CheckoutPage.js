// pages/CheckoutPage.js
const BasePage = require("./BasePage");
const { A11y } = require("../config/constants");

class CheckoutPage extends BasePage {
  async assertOnCheckoutScreen() {
    await this.assertVisible(A11y.Checkout.screen, "Expected Checkout screen");
  }

  async fillForm({ name = "", email = "", zip = "", acceptTerms = true } = {}) {
    if (name)  await this.clearAndType(A11y.Checkout.fullNameField, name);
    if (email) await this.clearAndType(A11y.Checkout.emailField, email);
    if (zip)   await this.clearAndType(A11y.Checkout.zipField, zip);

    if (acceptTerms) {
      const toggle = await $(A11y.Checkout.termsToggle);
      const isOn = (await toggle.getValue()) === "1";
      if (!isOn) await toggle.click();
    }
  }

  async placeOrder() {
    const btn = await this.waitForElement(A11y.Checkout.placeOrderButton);
    await btn.click();
    return new (require("./ConfirmationPage"))();
  }

  async attemptPlaceOrder() {
    const btn = await this.waitForElement(A11y.Checkout.placeOrderButton);
    await btn.click();
    return this;
  }

  async assertErrorVisible(containingText) {
    const el = await this.waitForVisible(A11y.Checkout.errorLabel);
    if (containingText) {
      const text = await el.getText();
      expect(text.toLowerCase()).toContain(containingText.toLowerCase());
    }
  }
}

module.exports = CheckoutPage;

