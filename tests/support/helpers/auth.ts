import { Page, APIRequestContext } from '@playwright/test';

export interface AuthCredentials {
  email: string;
  password: string;
}

export interface AuthTokens {
  access_token: string;
  refresh_token?: string;
  token_type: string;
}

/**
 * Authenticate via API and return JWT tokens
 */
export async function loginViaAPI(
  request: APIRequestContext,
  credentials: AuthCredentials
): Promise<AuthTokens> {
  const response = await request.post(`${process.env.API_URL}/auth/login`, {
    data: credentials,
    headers: {
      'Content-Type': 'application/json',
    },
  });

  if (!response.ok()) {
    throw new Error(`Login failed: ${response.status()} ${await response.text()}`);
  }

  const data = await response.json();
  return data.data;
}

/**
 * Authenticate via UI (dashboard login page)
 */
export async function loginViaUI(
  page: Page,
  credentials: AuthCredentials
): Promise<void> {
  await page.goto('/login');
  await page.fill('[data-testid="email-input"]', credentials.email);
  await page.fill('[data-testid="password-input"]', credentials.password);
  await page.click('[data-testid="login-button"]');

  // Wait for redirect to dashboard
  await page.waitForURL('/dashboard');
}

/**
 * Set authentication token in request context
 */
export function setAuthToken(
  request: APIRequestContext,
  token: string
): void {
  request.dispose(); // Reset context
  // Note: Playwright doesn't support modifying headers after creation
  // Instead, pass token in individual requests
}

/**
 * Logout via UI
 */
export async function logout(page: Page): Promise<void> {
  await page.click('[data-testid="user-menu"]');
  await page.click('[data-testid="logout-button"]');
  await page.waitForURL('/login');
}
