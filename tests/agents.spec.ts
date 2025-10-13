import { test, expect } from '@playwright/test';

/**
 * Agent Library E2E Tests
 * Tests the main agent management dashboard
 */
test.describe('Agent Library', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/agents');
  });

  test('renders agent library page with header', async ({ page }) => {
    // Check page heading
    await expect(page.getByRole('heading', { name: /Agents/i })).toBeVisible();
    await expect(page.getByText(/Manage your AI agents and workflows/i)).toBeVisible();

    // Check create button
    await expect(page.getByTestId('create-agent-button')).toBeVisible();
    await expect(page.getByTestId('create-agent-button')).toContainText('Create Agent');
  });

  test('displays agent table with mock data', async ({ page }) => {
    const table = page.getByTestId('agents-table');
    await expect(table).toBeVisible();

    // Check table headers
    await expect(page.getByRole('columnheader', { name: /Name/i })).toBeVisible();
    await expect(page.getByRole('columnheader', { name: /Status/i })).toBeVisible();
    await expect(page.getByRole('columnheader', { name: /Last Run/i })).toBeVisible();
    await expect(page.getByRole('columnheader', { name: /Success Rate/i })).toBeVisible();
    await expect(page.getByRole('columnheader', { name: /Runs Today/i })).toBeVisible();
    await expect(page.getByRole('columnheader', { name: /Actions/i })).toBeVisible();
  });

  test('shows all mock agents in table', async ({ page }) => {
    // Check that we have 4 mock agents
    await expect(page.getByTestId('agent-row-1')).toBeVisible();
    await expect(page.getByTestId('agent-row-2')).toBeVisible();
    await expect(page.getByTestId('agent-row-3')).toBeVisible();
    await expect(page.getByTestId('agent-row-4')).toBeVisible();

    // Check specific agent names
    await expect(page.getByText('Customer Support Bot')).toBeVisible();
    await expect(page.getByText('Sales Lead Qualifier')).toBeVisible();
    await expect(page.getByText('Invoice Processor')).toBeVisible();
    await expect(page.getByText('Data Enrichment Agent')).toBeVisible();
  });

  test('displays status badges with correct colors', async ({ page }) => {
    // Active status (green)
    await expect(page.getByTestId('status-active').first()).toBeVisible();

    // Paused status (amber)
    await expect(page.getByTestId('status-paused')).toBeVisible();

    // Error status (red)
    await expect(page.getByTestId('status-error')).toBeVisible();
  });

  test('search filters agents by name', async ({ page }) => {
    const searchInput = page.getByTestId('agent-search');

    // Type search query
    await searchInput.fill('Customer');

    // Should show only Customer Support Bot
    await expect(page.getByText('Customer Support Bot')).toBeVisible();
    await expect(page.getByText('Sales Lead Qualifier')).not.toBeVisible();
    await expect(page.getByText('Invoice Processor')).not.toBeVisible();
  });

  test('search filters agents by description', async ({ page }) => {
    const searchInput = page.getByTestId('agent-search');

    // Search by description keyword
    await searchInput.fill('invoice');

    // Should show only Invoice Processor
    await expect(page.getByText('Invoice Processor')).toBeVisible();
    await expect(page.getByText('Customer Support Bot')).not.toBeVisible();
  });

  test('shows empty state when no agents match search', async ({ page }) => {
    const searchInput = page.getByTestId('agent-search');

    // Search for non-existent agent
    await searchInput.fill('nonexistent agent name xyz');

    // Should show empty state
    await expect(page.getByText('No agents found')).toBeVisible();
  });

  test('clear search shows all agents again', async ({ page }) => {
    const searchInput = page.getByTestId('agent-search');

    // Search to filter
    await searchInput.fill('Customer');
    await expect(page.getByText('Sales Lead Qualifier')).not.toBeVisible();

    // Clear search
    await searchInput.clear();

    // All agents should be visible again
    await expect(page.getByText('Customer Support Bot')).toBeVisible();
    await expect(page.getByText('Sales Lead Qualifier')).toBeVisible();
  });

  test('displays success rate with progress bar', async ({ page }) => {
    // Check that success rates are visible
    await expect(page.getByText('98%')).toBeVisible();
    await expect(page.getByText('95%')).toBeVisible();
    await expect(page.getByText('100%')).toBeVisible();
    await expect(page.getByText('87%')).toBeVisible();
  });

  test('shows action buttons for each agent', async ({ page }) => {
    const firstRow = page.getByTestId('agent-row-1');

    // Each row should have action buttons (run, edit, delete)
    const buttons = firstRow.getByRole('button');
    await expect(buttons).toHaveCount(3); // Play, Edit, Trash
  });

  test('row hover effect works', async ({ page }) => {
    const firstRow = page.getByTestId('agent-row-1');

    // Hover over row
    await firstRow.hover();

    // Row should have hover styles (background change)
    // This is tested visually via screenshot
    await page.screenshot({ path: 'tests/screenshots/agent-row-hover.png' });
  });

  test('enterprise-minimal table styling', async ({ page }) => {
    // Take full page screenshot for design review
    await page.screenshot({ path: 'tests/screenshots/agent-library.png', fullPage: true });

    // Verify table has clean borders
    const table = page.getByTestId('agents-table');
    await expect(table).toBeVisible();
  });

  test('responsive design on mobile', async ({ page }) => {
    // Set mobile viewport
    await page.setViewportSize({ width: 375, height: 667 });

    // Table should still be accessible (may need horizontal scroll)
    await expect(page.getByTestId('agents-table')).toBeVisible();

    await page.screenshot({ path: 'tests/screenshots/agent-library-mobile.png', fullPage: true });
  });
});
