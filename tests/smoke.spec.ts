import { test, expect } from '@playwright/test';

/**
 * Smoke Test - Validates Playwright Setup
 * This test ensures the Next.js dev server is running and accessible
 */
test.describe('Smoke Tests', () => {
  test('homepage loads successfully', async ({ page }) => {
    // Navigate to the homepage
    await page.goto('/');

    // Wait for the page to be fully loaded
    await page.waitForLoadState('networkidle');

    // Verify the page loaded (Next.js default page has "Create Next App" in title)
    await expect(page).toHaveTitle(/Create Next App/);

    // Take a screenshot for visual verification
    await page.screenshot({ path: 'tests/screenshots/homepage.png', fullPage: true });
  });

  test('page has no console errors', async ({ page }) => {
    const consoleErrors: string[] = [];

    // Listen for console errors
    page.on('console', (message) => {
      if (message.type() === 'error') {
        consoleErrors.push(message.text());
      }
    });

    await page.goto('/');
    await page.waitForLoadState('networkidle');

    // Assert no console errors
    expect(consoleErrors).toHaveLength(0);
  });
});
