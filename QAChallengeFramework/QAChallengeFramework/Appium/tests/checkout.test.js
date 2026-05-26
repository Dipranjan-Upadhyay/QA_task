// tests/checkout.test.js
const LoginPage = require("../pages/LoginPage");
const { TestData } = require("../config/constants");

describe("Checkout", () => {
  let cartPage;
  const { productA } = TestData.products;

  beforeEach(async () => {
    await driver.reset();
    const inventoryPage = await new LoginPage().loginWithValidCredentials();
    await inventoryPage.addProductToCart(productA);
    cartPage = await inventoryPage.goToCart();
  });

  // ── Happy Path ─────────────────────────────────────────────────────────────

  it("valid form → shows confirmation and empties cart", async () => {
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({ name: "Jane Doe", email: "jane@example.com", zip: "90210" });
    const confirmationPage = await checkoutPage.placeOrder();
    await confirmationPage.assertOrderConfirmed();
    await confirmationPage.assertCartIsEmpty();
  });

  // ── Validation ─────────────────────────────────────────────────────────────

  it("missing name → blocks order", async () => {
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({ name: "", email: "jane@example.com", zip: "90210" });
    await checkoutPage.attemptPlaceOrder();
    await checkoutPage.assertErrorVisible();
    await checkoutPage.assertOnCheckoutScreen();
  });

  it("missing email → blocks order", async () => {
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({ name: "Jane Doe", email: "", zip: "90210" });
    await checkoutPage.attemptPlaceOrder();
    await checkoutPage.assertErrorVisible();
  });

  it("invalid email format → shows email error", async () => {
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({ name: "Jane Doe", email: "not-an-email", zip: "90210" });
    await checkoutPage.attemptPlaceOrder();
    await checkoutPage.assertErrorVisible("email");
  });

  it("4-digit ZIP → shows ZIP error", async () => {
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({ name: "Jane Doe", email: "jane@example.com", zip: "1234" });
    await checkoutPage.attemptPlaceOrder();
    await checkoutPage.assertErrorVisible("zip");
  });

  it("terms not accepted → blocks order", async () => {
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({
      name: "Jane Doe", email: "jane@example.com", zip: "90210", acceptTerms: false
    });
    await checkoutPage.attemptPlaceOrder();
    await checkoutPage.assertErrorVisible();
  });

  it("empty cart → blocks checkout", async () => {
    await cartPage.decrementItem(productA); // removes only item
    const checkoutPage = await cartPage.goToCheckout();
    await checkoutPage.fillForm({ name: "Jane Doe", email: "jane@example.com", zip: "90210" });
    await checkoutPage.attemptPlaceOrder();
    await checkoutPage.assertErrorVisible("cart");
  });
});
