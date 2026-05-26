# QA Challenge — Automation Framework

Two parallel automation frameworks for QAChallengeApp (iOS SwiftUI).

```
QAChallengeFramework/
├── XCUITest/               # Native Swift — runs inside Xcode
│   ├── Config/
│   │   └── Constants.swift         # Accessibility IDs + test data
│   ├── Helpers/
│   │   └── BaseTest.swift          # setUp/tearDown + shared assertions
│   ├── Pages/                      # Page Object Model
│   │   ├── LoginPage.swift
│   │   ├── InventoryPage.swift
│   │   ├── CartPage.swift
│   │   └── CheckoutPage.swift      # also contains ConfirmationPage
│   └── Tests/
│       ├── LoginTests.swift
│       ├── InventoryTests.swift
│       ├── CartTests.swift
│       └── CheckoutTests.swift
│
├── Appium/                 # JavaScript (WebdriverIO) — runs via Appium server
│   ├── config/
│   │   ├── wdio.conf.js            # WebdriverIO + Appium capabilities
│   │   └── constants.js            # Mirrors Swift Constants.swift
│   ├── pages/
│   │   ├── BasePage.js
│   │   ├── LoginPage.js
│   │   ├── InventoryPage.js
│   │   ├── CartPage.js
│   │   └── CheckoutPage.js         # also contains ConfirmationPage
│   └── tests/
│       ├── login.test.js
│       ├── inventory.test.js
│       ├── cart.test.js
│       └── checkout.test.js
│
└── TEST_NOTES.md           # Coverage, defects, flake risks, improvements
```

---

## XCUITest Setup

1. Copy the `XCUITest/` folder contents into the `QAChallengeAppUITests` target in Xcode.
2. Open `QAChallengeApp.xcodeproj`.
3. Select an iPhone simulator.
4. Run the `QAChallengeAppUITests` scheme (`Cmd+U`).

> **Before running**: update product IDs in `Constants.swift` (`productA`, `productB`, `outOfStock`) and category names in `InventoryTests.swift` to match the app's actual seed data.

---

## Appium Setup

### Prerequisites
- Node.js ≥ 18
- Xcode + iOS Simulator
- Appium 2 + XCUITest driver

```bash
# Install Appium globally
npm install -g appium
appium driver install xcuitest

# Install project dependencies
cd Appium
npm install
```

### Run all tests
```bash
npm test
```

### Run a single suite
```bash
npm run test:login
npm run test:cart
npm run test:checkout
```

### Environment Variables
| Variable | Default | Description |
|---|---|---|
| `DEVICE_NAME` | `iPhone 15` | Simulator name |
| `PLATFORM_VERSION` | `17.0` | iOS version |
| `APP_PATH` | `../QAChallengeApp.app` | Path to built `.app` bundle |

```bash
DEVICE_NAME="iPhone 14" PLATFORM_VERSION="16.4" APP_PATH="/path/to/app" npm test
```

---

## Design Principles

- **Page Object Model** — all element queries are in page classes, not tests.
- **Accessibility identifiers only** — no positional or label-based queries.
- **No fixed sleeps** — explicit waits everywhere.
- **Deterministic launch args** — `--ui-testing --fast-delays` on every run.
- **Single source of truth** — `Constants.swift` / `constants.js` mirror each other.
