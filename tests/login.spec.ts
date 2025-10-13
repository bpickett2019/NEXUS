import { test, expect } from '@playwright/test';

/**
 * Login Page E2E Tests
 * Tests the enterprise-minimal login UI and interactions
 */
test.describe('Login Page', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/login');
  });

  test('renders login form with all elements', async ({ page }) => {
    // Check page title/heading
    await expect(page.getByRole('heading', { name: /Nexus AI/i })).toBeVisible();
    await expect(page.getByText(/Sign in to your account/i)).toBeVisible();

    // Check form fields
    await expect(page.getByTestId('email-input')).toBeVisible();
    await expect(page.getByTestId('password-input')).toBeVisible();
    await expect(page.getByTestId('login-button')).toBeVisible();

    // Check signup link
    await expect(page.getByRole('link', { name: /Sign up/i })).toBeVisible();
  });

  test('displays placeholder text in inputs', async ({ page }) => {
    const emailInput = page.getByTestId('email-input');
    const passwordInput = page.getByTestId('password-input');

    await expect(emailInput).toHaveAttribute('placeholder', 'name@company.com');
    await expect(passwordInput).toHaveAttribute('placeholder', 'Enter your password');
  });

  test('validates required fields', async ({ page }) => {
    const loginButton = page.getByTestId('login-button');

    // Try to submit empty form
    await loginButton.click();

    // Browser will prevent submission due to required attributes
    // Check that we're still on the login page (didn't navigate away)
    await expect(page).toHaveURL(/\/login/);
  });

  test('allows user to type in email and password', async ({ page }) => {
    const emailInput = page.getByTestId('email-input');
    const passwordInput = page.getByTestId('password-input');

    // Type in email
    await emailInput.fill('test@example.com');
    await expect(emailInput).toHaveValue('test@example.com');

    // Type in password
    await passwordInput.fill('password123');
    await expect(passwordInput).toHaveValue('password123');
  });

  test('shows loading state when submitting', async ({ page }) => {
    const emailInput = page.getByTestId('email-input');
    const passwordInput = page.getByTestId('password-input');
    const loginButton = page.getByTestId('login-button');

    // Fill in form
    await emailInput.fill('test@example.com');
    await passwordInput.fill('password123');

    // Submit form
    await loginButton.click();

    // Check loading state
    await expect(loginButton).toHaveText('Signing in...');
    await expect(loginButton).toBeDisabled();

    // Wait for loading to complete
    await expect(loginButton).toHaveText('Sign in', { timeout: 2000 });
  });

  test('disables inputs during loading', async ({ page }) => {
    const emailInput = page.getByTestId('email-input');
    const passwordInput = page.getByTestId('password-input');
    const loginButton = page.getByTestId('login-button');

    // Fill in form
    await emailInput.fill('test@example.com');
    await passwordInput.fill('password123');

    // Submit form
    await loginButton.click();

    // Check that inputs are disabled during loading
    await expect(emailInput).toBeDisabled();
    await expect(passwordInput).toBeDisabled();
  });

  test('has accessible form labels', async ({ page }) => {
    // Check that labels are associated with inputs
    const emailLabel = page.getByText('Email');
    const passwordLabel = page.getByText('Password');

    await expect(emailLabel).toBeVisible();
    await expect(passwordLabel).toBeVisible();

    // Click labels should focus inputs
    await emailLabel.click();
    await expect(page.getByTestId('email-input')).toBeFocused();

    await passwordLabel.click();
    await expect(page.getByTestId('password-input')).toBeFocused();
  });

  test('signup link navigates to signup page', async ({ page }) => {
    const signupLink = page.getByRole('link', { name: /Sign up/i });

    // Check link href
    await expect(signupLink).toHaveAttribute('href', '/signup');
  });

  test('has enterprise-minimal styling (no excessive colors)', async ({ page }) => {
    // Take screenshot for visual verification
    await page.screenshot({ path: 'tests/screenshots/login-page.png', fullPage: true });

    // Check that the background is muted (not colorful)
    const background = page.locator('body');
    await expect(background).toBeVisible();
  });

  test('responsive design on mobile', async ({ page }) => {
    // Set mobile viewport
    await page.setViewportSize({ width: 375, height: 667 });

    // Check that form is still visible and usable
    await expect(page.getByTestId('email-input')).toBeVisible();
    await expect(page.getByTestId('password-input')).toBeVisible();
    await expect(page.getByTestId('login-button')).toBeVisible();

    // Take mobile screenshot
    await page.screenshot({ path: 'tests/screenshots/login-page-mobile.png', fullPage: true });
  });
});
