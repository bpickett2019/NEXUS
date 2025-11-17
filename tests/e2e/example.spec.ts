import { test, expect } from '../support/fixtures';
import { loginViaUI } from '../support/helpers/auth';

test.describe('AI CEO Dashboard - Example Tests', () => {
  test('should load homepage', async ({ page }) => {
    await page.goto('/');
    await expect(page).toHaveTitle(/AI CEO/i);
  });

  test('should create tenant, user, and login', async ({ page, tenantFactory, userFactory }) => {
    // Create test tenant
    const tenant = await tenantFactory.createTenant({
      company_name: 'Test Corp',
    });

    // Create test user
    const user = await userFactory.createOwner(tenant.id, {
      email: 'test@example.com',
    });

    // Login via UI
    await loginViaUI(page, {
      email: user.email,
      password: user.password,
    });

    // Assert dashboard loaded
    await expect(page.locator('[data-testid="dashboard-header"]')).toBeVisible();
  });

  test('should provision agent and display in dashboard', async ({
    page,
    tenantFactory,
    userFactory,
    agentFactory
  }) => {
    // Setup: Create tenant, user, and agent
    const tenant = await tenantFactory.createTenant();
    const user = await userFactory.createOwner(tenant.id);
    const agent = await agentFactory.createCollectionsAgent(tenant.id);

    // Login
    await loginViaUI(page, {
      email: user.email,
      password: user.password,
    });

    // Navigate to agents page
    await page.goto('/dashboard/agents');

    // Assert agent card is visible
    await expect(page.locator(`[data-testid="agent-card-${agent.id}"]`)).toBeVisible();
    await expect(page.locator(`[data-testid="agent-card-${agent.id}"]`)).toContainText('Collections');
    await expect(page.locator(`[data-testid="agent-status-${agent.id}"]`)).toContainText('Active');
  });
});
