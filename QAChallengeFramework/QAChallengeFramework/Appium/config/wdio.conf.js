// config/wdio.conf.js
// WebdriverIO configuration for Appium iOS testing.
// Adjust DEVICE_NAME and APP_PATH to match your local setup.

const path = require("path");

exports.config = {
  runner: "local",

  // ─── Appium / iOS ────────────────────────────────────────────────────────
  port: 4723,
  services: [
    [
      "appium",
      {
        command: "appium",
        args: { relaxedSecurity: true },
      },
    ],
  ],

  capabilities: [
    {
      platformName: "iOS",
      "appium:automationName": "XCUITest",
      "appium:deviceName": process.env.DEVICE_NAME || "iPhone 15",
      "appium:platformVersion": process.env.PLATFORM_VERSION || "17.0",
      "appium:app": process.env.APP_PATH || path.resolve(__dirname, "../QAChallengeApp.app"),
      // Deterministic test flags (mirrors XCUITest launchArguments)
      "appium:processArguments": {
        args: ["--ui-testing", "--fast-delays"],
      },
      "appium:noReset": false,
      "appium:fullReset": false,
    },
  ],

  // ─── Test Framework ───────────────────────────────────────────────────────
  framework: "mocha",
  specs: ["./tests/**/*.test.js"],
  exclude: [],
  mochaOpts: {
    ui: "bdd",
    timeout: 60000,
  },

  // ─── Reporters ───────────────────────────────────────────────────────────
  reporters: [
    "spec",
    [
      "junit",
      {
        outputDir: "./reports",
        outputFileFormat: (options) => `results-${options.cid}.xml`,
      },
    ],
  ],

  // ─── Hooks ───────────────────────────────────────────────────────────────
  beforeTest(test) {
    console.log(`▶  ${test.parent} — ${test.title}`);
  },
  afterTest(test, _ctx, { error }) {
    if (error) {
      // Save a screenshot on failure.
      const ts = new Date().toISOString().replace(/[:.]/g, "-");
      const name = `${test.title.replace(/\s+/g, "_")}_${ts}.png`;
      browser.saveScreenshot(`./reports/screenshots/${name}`);
    }
  },

  // Appium implicit wait — prefer explicit waits in page objects.
  waitforTimeout: 10000,
  connectionRetryTimeout: 120000,
  connectionRetryCount: 3,
};
