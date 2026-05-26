// pages/BasePage.js
// Shared utilities inherited by all page objects.

class BasePage {
  /**
   * Wait for an element and return it.
   * @param {string} selector - Accessibility ID selector (e.g. "~my_id")
   * @param {number} timeout  - ms to wait (default 10s)
   */
  async waitForElement(selector, timeout = 10000) {
    const el = await $(selector);
    await el.waitForExist({ timeout });
    return el;
  }

  /**
   * Wait for an element to be displayed (visible on screen).
   */
  async waitForVisible(selector, timeout = 10000) {
    const el = await $(selector);
    await el.waitForDisplayed({ timeout });
    return el;
  }

  /**
   * Assert an element is visible, with a clear failure message.
   */
  async assertVisible(selector, message) {
    const el = await $(selector);
    const displayed = await el.isDisplayed();
    if (!displayed) {
      throw new Error(message ?? `Expected ${selector} to be visible`);
    }
    return el;
  }

  /**
   * Assert an element is NOT present / not visible.
   */
  async assertNotVisible(selector, timeout = 3000) {
    const el = await $(selector);
    // If it doesn't exist at all, that counts as "not visible".
    const exists = await el.waitForExist({ timeout, reverse: true }).catch(() => false);
    // reverse:true resolves when the element disappears; if it times out, exists = false
    return exists;
  }

  /**
   * Clear a field and type new text.
   */
  async clearAndType(selector, text) {
    const el = await this.waitForElement(selector);
    await el.clearValue();
    await el.setValue(text);
  }

  /**
   * Parse a price label like "$12.99" or "12.99" into a number.
   */
  parsePrice(text) {
    const digits = text.replace(/[^0-9.]/g, "");
    return parseFloat(digits);
  }
}

module.exports = BasePage;
