// config/constants.js
// Mirrors XCUITest Constants.swift — single source of truth for IDs and data.

const A11y = {
  Login: {
    emailField: "~login_email_field",
    passwordField: "~login_password_field",
    signInButton: "~login_sign_in_button",
    errorLabel: "~login_error_label",
  },
  Inventory: {
    screen: "~inventory_screen",
    searchField: "~inventory_search_field",
    categoryPicker: "~inventory_category_picker",
    productCellPrefix: "~inventory_product_cell_",
    addToCartPrefix: "~inventory_add_to_cart_",
    outOfStockPrefix: "~inventory_out_of_stock_badge_",
  },
  Cart: {
    cartButton: "~nav_cart_button",
    screen: "~cart_screen",
    itemRowPrefix: "~cart_item_row_",
    incrementPrefix: "~cart_increment_",
    decrementPrefix: "~cart_decrement_",
    quantityPrefix: "~cart_quantity_label_",
    promoField: "~cart_promo_code_field",
    applyPromoButton: "~cart_apply_promo_button",
    promoSuccess: "~cart_promo_success_message",
    subtotalLabel: "~cart_subtotal_label",
    checkoutButton: "~cart_checkout_button",
  },
  Checkout: {
    screen: "~checkout_screen",
    fullNameField: "~checkout_full_name_field",
    emailField: "~checkout_email_field",
    zipField: "~checkout_zip_field",
    termsToggle: "~checkout_terms_toggle",
    placeOrderButton: "~checkout_place_order_button",
    errorLabel: "~checkout_error_label",
  },
  Confirmation: {
    screen: "~confirmation_screen",
    successMessage: "~confirmation_success_message",
  },
};

const TestData = {
  validEmail: "qa@example.com",
  validPassword: "Password123",
  invalidEmail: "wrong@example.com",
  invalidPassword: "WrongPass",
  promoCode: "SAVE10",
  promoDiscount: 0.1,
  products: {
    productA: "product_1",
    productB: "product_2",
    outOfStock: "oos_product_1",
  },
};

module.exports = { A11y, TestData };
