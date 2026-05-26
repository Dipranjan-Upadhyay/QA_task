import Foundation

/// Central registry of all accessibility identifiers used in the app.
/// If the app renames an identifier, update it here — tests stay untouched.
enum A11y {

    enum Login {
        static let emailField       = "login_email_field"
        static let passwordField    = "login_password_field"
        static let signInButton     = "login_sign_in_button"
        static let errorLabel       = "login_error_label"
    }

    enum Inventory {
        static let screen           = "inventory_screen"
        static let searchField      = "inventory_search_field"
        static let categoryPicker   = "inventory_category_picker"
        static let productCell      = "inventory_product_cell"        // prefix; append product id
        static let addToCartButton  = "inventory_add_to_cart_"        // suffix with product id
        static let outOfStockBadge  = "inventory_out_of_stock_badge_" // suffix with product id
    }

    enum Cart {
        static let cartButton       = "nav_cart_button"
        static let screen           = "cart_screen"
        static let itemRow          = "cart_item_row_"                // suffix with product id
        static let incrementButton  = "cart_increment_"               // suffix with product id
        static let decrementButton  = "cart_decrement_"               // suffix with product id
        static let quantityLabel    = "cart_quantity_label_"          // suffix with product id
        static let promoField       = "cart_promo_code_field"
        static let applyPromoButton = "cart_apply_promo_button"
        static let promoSuccessMsg  = "cart_promo_success_message"
        static let subtotalLabel    = "cart_subtotal_label"
        static let checkoutButton   = "cart_checkout_button"
    }

    enum Checkout {
        static let screen           = "checkout_screen"
        static let fullNameField    = "checkout_full_name_field"
        static let emailField       = "checkout_email_field"
        static let zipField         = "checkout_zip_field"
        static let termsToggle      = "checkout_terms_toggle"
        static let placeOrderButton = "checkout_place_order_button"
        static let errorLabel       = "checkout_error_label"
    }

    enum Confirmation {
        static let screen           = "confirmation_screen"
        static let successMessage   = "confirmation_success_message"
    }
}

/// Test credentials and promo codes — single source of truth.
enum TestData {
    static let validEmail    = "qa@example.com"
    static let validPassword = "Password123"
    static let invalidEmail  = "wrong@example.com"
    static let invalidPass   = "WrongPass"
    static let promoCode     = "SAVE10"
    static let promoDiscount = 0.10
}
