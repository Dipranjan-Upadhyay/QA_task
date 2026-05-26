// tests/login.test.js
const LoginPage = require("../pages/LoginPage");
const { TestData } = require("../config/constants");

describe("Login", () => {
  let loginPage;

  beforeEach(async () => {
    await driver.reset();
    loginPage = new LoginPage();
  });

  // ── Happy Path ─────────────────────────────────────────────────────────────

  it("valid credentials → navigates to Inventory", async () => {
    const inventoryPage = await loginPage.loginWithValidCredentials();
    await inventoryPage.assertOnInventoryScreen();
  });

  // ── Negative Paths ─────────────────────────────────────────────────────────

  it("wrong password → shows error, stays on Login", async () => {
    await loginPage.login(TestData.validEmail, TestData.invalidPassword);
    await loginPage.assertErrorVisible();
    await loginPage.assertOnLoginScreen();
  });

  it("wrong email → shows error, stays on Login", async () => {
    await loginPage.login(TestData.invalidEmail, TestData.validPassword);
    await loginPage.assertErrorVisible();
    await loginPage.assertOnLoginScreen();
  });

  it("empty fields → shows error", async () => {
    const btn = await $("~login_sign_in_button");
    await btn.click();
    await loginPage.assertErrorVisible();
  });

  it("empty password → shows error", async () => {
    await loginPage.login(TestData.validEmail, "");
    await loginPage.assertErrorVisible();
  });
});
