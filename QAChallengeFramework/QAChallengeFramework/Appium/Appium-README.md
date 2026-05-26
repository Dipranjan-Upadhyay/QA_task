# Appium test runner

This folder contains WebdriverIO + Appium tests for the QAChallenge iOS app and helper scripts to run them.

Two primary run modes are supported:

1) Local macOS (recommended)
   - You need a Mac with Xcode and iOS Simulator.
   - Build the app for simulator (Xcode) to produce `QAChallengeApp.app`.
   - From this folder run:
     ```powershell
     # start Appium yourself or let the script start it
     npm run run:ios:appium - when on mac (or run without -StartAppium if Appium already running)
     # or supply an explicit app path
     powershell -ExecutionPolicy Bypass -File .\scripts\run-ios-tests.ps1 -AppPath ".\build\QAChallengeApp.app"
     ```

2) BrowserStack (Windows or Mac)
   - Upload your app to BrowserStack App Automate and get the returned app_id, or set BROWSERSTACK_APP_ID to a pre-uploaded id.
   - Set your BrowserStack credentials in env vars: BROWSERSTACK_USERNAME, BROWSERSTACK_ACCESS_KEY
   - Run from this folder:
     ```powershell
     npm run run:ios:browserstack
     ```

Notes:
- iOS simulator execution requires macOS/Xcode. Windows cannot run the iOS simulator.
- The WebdriverIO config uses processArguments `--ui-testing --fast-delays` to mirror the XCUITest deterministic flags.
- If you want an SSH-based runner to execute tests on your Mac remotely, I can add that script.
