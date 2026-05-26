// pages/LoginPage.js
const BasePage = require("./BasePage");
const { A11y, TestData } = require("../config/constants");

class LoginPage extends BasePage {
  async login(email, password) {
    await this.clearAndType(A11y.Login.emailField, email);
    await this.clearAndType(A11y.Login.passwordField, password);
    const btn = await this.waitForElement(A11y.Login.signInButton);
    await btn.click();
  }

  async loginWithValidCredentials() {
    await this.login(TestData.validEmail, TestData.validPassword);
    return new (require("./InventoryPage"))();
  }

  async assertOnLoginScreen() {
    await this.assertVisible(A11y.Login.emailField, "Expected Login screen");
  }

  async assertErrorVisible(containingText) {
    const el = await this.waitForVisible(A11y.Login.errorLabel);
    if (containingText) {
      const label = await el.getText();
      expect(label).toContain(containingText);
    }
  }
}

module.exports = LoginPage;
