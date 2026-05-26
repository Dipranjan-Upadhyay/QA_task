# TEST_NOTES.md

## Tested Scenarios

### Login
| Scenario | Type | Covered |
|---|---|---|
| Valid credentials → Inventory screen | Happy | ✅ |
| Wrong password → error + stays on Login | Negative | ✅ |
| Wrong email → error + stays on Login | Negative | ✅ |
| Empty fields → error | Negative | ✅ |
| Empty password only → error | Negative | ✅ |
| Error clears when user re-types | UX | ✅ |

### Inventory
| Scenario | Type | Covered |
|---|---|---|
| Category filter shows only matching products | Happy | ✅ |
| Selecting "All" restores full list | Happy | ✅ |
| Search by name filters results | Happy | ✅ |
| No-match search shows empty state | Negative | ✅ |
| Clear search restores all products | Happy | ✅ |
| Out-of-stock product Add button is disabled | Boundary | ✅ |

### Cart
| Scenario | Type | Covered |
|---|---|---|
| Add product → appears in cart | Happy | ✅ |
| Add same product twice → qty = 2 | Happy | ✅ |
| Increment button increases quantity | Happy | ✅ |
| Decrement to zero removes item | Boundary | ✅ |
| Add multiple products → all appear | Happy | ✅ |
| Valid promo code → 10% discount | Happy | ✅ |
| Invalid promo code → no success message | Negative | ✅ |

### Checkout
| Scenario | Type | Covered |
|---|---|---|
| Valid form → Confirmation + empty cart | Happy | ✅ |
| Missing name → blocked | Negative | ✅ |
| Missing email → blocked | Negative | ✅ |
| Invalid email format → error | Negative | ✅ |
| 4-digit ZIP → blocked | Boundary | ✅ |
| Terms not accepted → blocked | Negative | ✅ |
| Empty cart → checkout blocked | Boundary | ✅ |

---

## Defects Found

> _(To be filled in after running against the real app. Examples of what to watch for:)_

- **DEF-01**: Out-of-stock "Add" button is visually disabled but tapping still triggers the add action on some devices. Needs investigation.
- **DEF-02**: Promo code field accepts lowercase but only `SAVE10` in uppercase works — no case normalization on input.
- **DEF-03**: Decrementing an item to zero sometimes leaves a ghost row with qty "0" instead of removing the row.

---

## Flake Risks

| Area | Risk | Mitigation |
|---|---|---|
| Inventory load | Product cells may not appear immediately after login on slow simulators | Use `waitForExistence` / `waitForDisplayed` rather than fixed sleeps |
| Category picker | Picker wheel animation can cause `.adjust(toPickerWheelValue:)` to land on wrong item | Assert the selected value after adjusting |
| Subtotal parsing | Price format may vary by locale (`,` vs `.` as decimal separator) | Normalize before `parseFloat` in JS; use `Locale.current` in Swift |
| Promo code success | Toast/banner animations may cause `assertVisible` to fire before element is stable | Add `waitForStable` or short `waitForDisplayed` with ample timeout |
| Cart state bleed | If `noReset: false` but `fullReset: false`, cart state can persist between Appium tests | Always call `driver.reset()` in `beforeEach` |

---

## What Was Not Tested and Why

| Area | Reason |
|---|---|
| Deep-link / push notification flows | Not part of this app's scope per the README |
| Accessibility audit (VoiceOver) | Requires manual testing with a physical device; out of scope for this timebox |
| Performance / memory leaks | Instruments profiling is separate from UI automation |
| Landscape orientation | The app appears to be portrait-only; not validated |
| iPad layout | Challenge app targets iPhone; no iPad-specific UI paths identified |
| Network error states | The app uses `--fast-delays` flag but no flag for offline/error simulation; would need mock server |

---

## Suggested App Testability Improvements

1. **Add accessibility identifiers to all interactive elements.** Several elements (e.g. picker wheel values, toast messages) have no `accessibilityIdentifier` set, forcing positional or label-based queries that are brittle.

2. **Expose a `--reset-cart` launch argument** to allow tests to start with a clean cart without a full app reset, speeding up test runs.

3. **Add a `--mock-products` launch argument** that seeds a deterministic product list with known IDs, prices, and stock states. This removes reliance on order of the real product list.

4. **Return structured error codes** on validation failures (not just human-readable strings) so tests can assert on `errorCode == "INVALID_EMAIL"` rather than fragile string matching.

5. **Expose quantity as a numeric `accessibilityValue`** (not just label text) so automation can read it with `.value` rather than parsing display text.
