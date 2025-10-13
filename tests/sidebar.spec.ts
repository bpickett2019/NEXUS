import { test, expect } from '@playwright/test'

test.describe('Collapsible Sidebar', () => {
  test.beforeEach(async ({ page }) => {
    // Clear localStorage before each test
    await page.goto('/dashboard')
    await page.evaluate(() => localStorage.clear())
    await page.reload()
  })

  test('should display sidebar in expanded state by default', async ({ page }) => {
    await page.goto('/dashboard')

    // Check sidebar width (should be w-64 = 256px)
    const sidebar = page.locator('aside')
    await expect(sidebar).toBeVisible()

    // Check that full text labels are visible in sidebar nav
    await expect(sidebar.getByRole('link', { name: /Dashboard/ })).toBeVisible()
    await expect(sidebar.getByRole('link', { name: /Agents/ })).toBeVisible()
    await expect(sidebar.getByRole('link', { name: /Executions/ })).toBeVisible()
    await expect(sidebar.getByRole('link', { name: /Settings/ })).toBeVisible()
    await expect(sidebar.getByRole('button', { name: /Collapse/ })).toBeVisible()

    // Check logo is visible
    await expect(sidebar.getByText('Nexus AI')).toBeVisible()
  })

  test('should collapse sidebar when collapse button is clicked', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Click collapse button
    await page.getByRole('button', { name: /collapse sidebar/i }).click()

    // Wait for transition
    await page.waitForTimeout(250)

    // Check that sidebar is now narrower
    const box = await sidebar.boundingBox()
    expect(box?.width).toBeLessThan(100) // Should be ~64px (w-16)

    // Check that collapse button text is hidden
    await expect(sidebar.getByRole('button', { name: /collapse/i })).not.toBeVisible()

    // Check that "N" logo is visible instead
    const nLogo = sidebar.locator('span', { hasText: /^N$/ })
    await expect(nLogo).toBeVisible()
  })

  test('should expand sidebar when expand button is clicked', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // First collapse
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Then expand
    await page.getByRole('button', { name: /expand sidebar/i }).click()
    await page.waitForTimeout(250)

    // Check that text labels are visible again
    await expect(sidebar.getByRole('link', { name: /Dashboard/ })).toBeVisible()
    await expect(sidebar.getByRole('link', { name: /Agents/ })).toBeVisible()
    await expect(sidebar.getByRole('button', { name: /Collapse/ })).toBeVisible()

    // Check that full logo is visible
    await expect(sidebar.getByText('Nexus AI')).toBeVisible()
  })

  test('should persist collapsed state in localStorage', async ({ page }) => {
    await page.goto('/dashboard')

    // Collapse sidebar
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Check localStorage
    const collapsedState = await page.evaluate(() =>
      localStorage.getItem('sidebar-collapsed')
    )
    expect(collapsedState).toBe('true')

    // Reload page
    await page.reload()
    await page.waitForTimeout(250)

    // Sidebar should still be collapsed
    const box = await page.locator('aside').boundingBox()
    expect(box?.width).toBeLessThan(100)
  })

  test('should persist expanded state in localStorage', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Collapse first
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Then expand
    await page.getByRole('button', { name: /expand sidebar/i }).click()
    await page.waitForTimeout(250)

    // Check localStorage
    const collapsedState = await page.evaluate(() =>
      localStorage.getItem('sidebar-collapsed')
    )
    expect(collapsedState).toBe('false')

    // Reload page
    await page.reload()
    await page.waitForTimeout(250)

    // Sidebar should still be expanded
    await expect(sidebar.getByRole('link', { name: /Dashboard/ })).toBeVisible()
    await expect(sidebar.getByText('Nexus AI')).toBeVisible()
  })

  test('should show tooltips on hover in collapsed state', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Collapse sidebar
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Hover over an icon (using the sidebar link element)
    const agentsLink = sidebar.locator('a[href="/agents"]')
    await agentsLink.hover()

    // Tooltip should appear (wait a moment for transition)
    await page.waitForTimeout(200)

    // Check tooltip is visible - look for the tooltip div inside the link
    const tooltip = agentsLink.locator('div.absolute')
    await expect(tooltip).toBeVisible()
  })

  test('should navigate correctly when sidebar is collapsed', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Collapse sidebar
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Click on Agents icon in sidebar
    await sidebar.locator('a[href="/agents"]').click()

    // Should navigate to agents page
    await expect(page).toHaveURL('/agents')

    // Sidebar should remain collapsed
    const box = await sidebar.boundingBox()
    expect(box?.width).toBeLessThan(100)
  })

  test('should highlight active page in collapsed state', async ({ page }) => {
    await page.goto('/agents')

    // Collapse sidebar
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Check that agents link has active styling
    const agentsLink = page.locator('a[href="/agents"]')
    const classes = await agentsLink.getAttribute('class')
    expect(classes).toContain('bg-[rgba(255,255,255,0.2)]')
  })

  test('should transition smoothly between states', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Get initial width
    const initialBox = await sidebar.boundingBox()
    const initialWidth = initialBox?.width || 0

    // Click collapse
    await page.getByRole('button', { name: /collapse sidebar/i }).click()

    // Check width during transition (after 100ms)
    await page.waitForTimeout(100)
    const midBox = await sidebar.boundingBox()
    const midWidth = midBox?.width || 0

    // Width should be changing (not equal to initial or final)
    expect(midWidth).toBeLessThan(initialWidth)
    expect(midWidth).toBeGreaterThan(50)

    // Wait for transition to complete
    await page.waitForTimeout(200)
    const finalBox = await sidebar.boundingBox()
    const finalWidth = finalBox?.width || 0

    // Final width should be collapsed size (~64px)
    expect(finalWidth).toBeLessThan(100)
  })

  test('should work across different pages', async ({ page }) => {
    // Start on dashboard
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Collapse sidebar
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Navigate to agents using sidebar
    await sidebar.locator('a[href="/agents"]').click()
    await page.waitForTimeout(100)

    // Sidebar should still be collapsed
    let box = await sidebar.boundingBox()
    expect(box?.width).toBeLessThan(100)

    // Navigate to executions using sidebar
    await sidebar.locator('a[href="/executions"]').click()
    await page.waitForTimeout(100)

    // Sidebar should still be collapsed
    box = await sidebar.boundingBox()
    expect(box?.width).toBeLessThan(100)
  })

  test('should show user section in both states', async ({ page }) => {
    await page.goto('/dashboard')

    const sidebar = page.locator('aside')

    // Expanded state - check full user info is visible in sidebar
    await expect(sidebar.getByText('User Name')).toBeVisible()
    await expect(sidebar.getByText('user@company.com')).toBeVisible()

    // Collapse sidebar
    await page.getByRole('button', { name: /collapse sidebar/i }).click()
    await page.waitForTimeout(250)

    // Collapsed state - check avatar is still visible
    const avatar = sidebar.locator('div').filter({ hasText: /^U$/ }).first()
    await expect(avatar).toBeVisible()

    // But text should not be visible
    await expect(sidebar.getByText('User Name')).not.toBeVisible()
    await expect(sidebar.getByText('user@company.com')).not.toBeVisible()
  })
})
