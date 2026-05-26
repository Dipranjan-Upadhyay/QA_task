TEST_NOTES
==========

Overview
--------
This repository contains a WebdriverIO + Appium test suite that exercises the QAChallenge iOS app. The suite was written to match the functional and automation requirements in the project README (login, inventory, cart, promo code, checkout).

Tested scenarios
----------------
- Login
  - Valid credentials navigate to Inventory (happy path).
  - Wrong email / wrong password / empty fields / empty password show an error and remain on Login (negative paths).

- Inventory
  - Category filter shows results (smoke check that filter returns > 0 items).
  - Search filters by name; no-match search produces an empty state.
  - Clearing search restores product list.
  - Out-of-stock items cannot be added to the cart.

- Cart
  - Adding a product places it in the cart.
  - Adding the same product twice increases quantity.
  - Increment and decrement buttons change quantity; decrementing to zero removes the item.
  - Multiple products may be added and shown together.
  - Promo code `SAVE10` reduces subtotal by ~10% (asserts discount applied).
  - Invalid promo codes show no success message.

- Checkout
  - Valid form (name, valid email, 5-digit ZIP, accept terms, non-empty cart) shows confirmation and empties cart (happy path).
  - Missing name/email/zip/terms or invalid inputs block order and surface appropriate errors (negative paths).
  - Attempting checkout with an empty cart is blocked.

Files that implement tests
-------------------------
- `tests/login.test.js`
- `tests/inventory.test.js`
- `tests/cart.test.js`
- `tests/checkout.test.js`

Defects and testability gaps (observed or possible)
--------------------------------------------------
- App bundle (.app) is not included in this repository — you must build the app in Xcode and provide a simulator .app for local Appium runs.
- Some inventory assertions are high-level (e.g., filter returns >0 items) because product-level category labels were not available in the UI to assert against reliably — if the app exposes category text in each product cell that should be asserted.
- Tests currently rely on accessibility identifiers defined in `config/constants.js`. If any identifier changes in the app, tests will fail; keep constant identifiers stable.

Flake risks
-----------
- Async loading: inventory refresh may be simulated and could be a source of flakiness if timing is not deterministic. The project uses `--fast-delays` launch argument to shorten simulated delays; prefer server-side/network stubbing where possible.
- Animations/transitions: UI animations can cause clicks to miss or elements to be not interactable; prefer the app to disable animations during `--ui-testing` launch argument or use explicit waits for interactability.
- Test ordering: tests reset state via `driver.reset()` in beforeEach; still, shared state across tests (external services, intermittent network) could introduce flakiness.

Suggestions to improve testability
-------------------------------
- Keep rich accessibility identifiers on interactive elements and product cells (unique per product) — this repo already maps many ids in `config/constants.js` and the app should maintain them.
- Expose deterministic test hooks (launch arguments) for network stubbing, seed data, and fast timers. The existing `--ui-testing --fast-delays` flags are a good start.
- Provide server-side fixtures or a test mode to avoid flaky network calls. If not possible, provide a toggle to return canned data quickly for UI tests.
- Reduce/remove animations when running in UI test mode.
- Add a small dedicated test API endpoint or launch argument to clear and seed user/cart state so tests run faster and deterministically.

What I didn't test and why
-------------------------
- I did not add visual snapshot tests — they are valuable but out of scope for this timeboxed challenge.
- I did not assert product-level category labels for every filtered product because the UI in the sample app did not expose those labels reliably; a small app change exposing category text or product metadata would make these stronger.

How to run the existing Appium tests
-----------------------------------
1. Build the app for iOS Simulator in Xcode to produce `QAChallengeApp.app`.
2. From the `Appium` folder install dependencies and run tests (example on mac):

   npm install
   npm run run:ios:appium

Or to run via BrowserStack (Windows or Mac):

1. Upload the app with `scripts/upload-to-browserstack.ps1` and set `BROWSERSTACK_APP_ID`.
2. Set `BROWSERSTACK_USERNAME` and `BROWSERSTACK_ACCESS_KEY`.
3. Run:

   npm run run:ios:browserstack

Contact / Notes
---------------
If you'd like, I can also:
- Convert these tests into XCTest/XCUITest (Swift) as requested in the challenge README.
- Add more granular assertions for inventory categories if you provide updated accessibility labels or an updated app bundle.
