// tests/cart.test.js
const LoginPage = require("../pages/LoginPage");
const { TestData } = require("../config/constants");

describe("Cart", () => {
  let inventoryPage;
  const { productA, productB } = TestData.products;

  beforeEach(async () => {
    await driver.reset();
    inventoryPage = await new LoginPage().loginWithValidCredentials();
  });

  it("add product → appears in cart", async () => {
    await inventoryPage.addProductToCart(productA);
    const cartPage = await inventoryPage.goToCart();
    await cartPage.assertItemPresent(productA);
  });

  it("add same product twice → quantity = 2", async () => {
    await inventoryPage.addProductToCart(productA);
    await inventoryPage.addProductToCart(productA);
    const cartPage = await inventoryPage.goToCart();
    await cartPage.assertQuantity(productA, 2);
  });

  it("increment button → increases quantity", async () => {
    await inventoryPage.addProductToCart(productA);
    const cartPage = await inventoryPage.goToCart();
    await cartPage.incrementItem(productA);
    await cartPage.assertQuantity(productA, 2);
  });

  it("decrement to zero → removes item", async () => {
    await inventoryPage.addProductToCart(productA);
    const cartPage = await inventoryPage.goToCart();
    await cartPage.decrementItem(productA);
    await cartPage.assertItemAbsent(productA);
  });

  it("add multiple products → all appear in cart", async () => {
    await inventoryPage.addProductToCart(productA);
    await inventoryPage.addProductToCart(productB);
    const cartPage = await inventoryPage.goToCart();
    await cartPage.assertItemPresent(productA);
    await cartPage.assertItemPresent(productB);
  });

  it("valid promo code → reduces subtotal by 10%", async () => {
    await inventoryPage.addProductToCart(productA);
    const cartPage = await inventoryPage.goToCart();
    const original = await cartPage.getSubtotal();
    await cartPage.applyPromoCode(TestData.promoCode);
    await cartPage.assertPromoApplied();
    await cartPage.assertSubtotalReduced(original, TestData.promoDiscount);
  });

  it("invalid promo code → no success message", async () => {
    await inventoryPage.addProductToCart(productA);
    const cartPage = await inventoryPage.goToCart();
    await cartPage.applyPromoCode("BADCODE");
    await cartPage.assertNotVisible("~cart_promo_success_message");
  });
});
