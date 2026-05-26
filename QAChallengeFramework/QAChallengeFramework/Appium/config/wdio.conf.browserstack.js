// config/wdio.conf.browserstack.js
// Minimal WebdriverIO config to run the same Appium tests on BrowserStack.
// Set BROWSERSTACK_USERNAME and BROWSERSTACK_ACCESS_KEY in your environment.

const path = require('path');

exports.config = {
  user: process.env.BROWSERSTACK_USERNAME,
  key: process.env.BROWSERSTACK_ACCESS_KEY,

  services: ['browserstack'],

  // BrowserStack-specific Capabilities
  capabilities: [
    {
      platformName: 'iOS',
      'bstack:options': {
        deviceName: process.env.DEVICE_NAME || 'iPhone 15',
        osVersion: process.env.PLATFORM_VERSION || '17.0',
        projectName: 'QAChallengeAppium',
        buildName: 'Appium-WDIO-BrowserStack',
        sessionName: 'iOS QAChallenge Tests',
      },
      'appium:automationName': 'XCUITest',
      'appium:app': process.env.BROWSERSTACK_APP_ID || path.resolve(__dirname, '../QAChallengeApp.app'),
      'appium:processArguments': { args: ['--ui-testing', '--fast-delays'] },
    },
  ],

  framework: 'mocha',
  specs: ['./tests/**/*.test.js'],
  mochaOpts: { ui: 'bdd', timeout: 60000 },

  reporters: ['spec'],
};
