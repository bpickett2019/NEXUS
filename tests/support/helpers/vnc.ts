import { Page } from '@playwright/test';

/**
 * Wait for VNC viewer to initialize and connect
 */
export async function waitForVNCConnection(page: Page, timeout = 30000): Promise<void> {
  // Wait for noVNC canvas to be visible
  await page.waitForSelector('canvas.noVNC_canvas', { timeout });

  // Wait for WebSocket connection state indicator
  await page.waitForSelector('[data-testid="vnc-status"][data-state="connected"]', { timeout });
}

/**
 * Check if VNC viewer is displaying frames
 */
export async function isVNCStreaming(page: Page): Promise<boolean> {
  // Check if canvas has non-zero dimensions
  const canvas = await page.locator('canvas.noVNC_canvas');
  const boundingBox = await canvas.boundingBox();

  return boundingBox !== null && boundingBox.width > 0 && boundingBox.height > 0;
}

/**
 * Capture screenshot of VNC viewer content
 */
export async function captureVNCFrame(page: Page): Promise<Buffer> {
  const canvas = await page.locator('canvas.noVNC_canvas');
  return await canvas.screenshot();
}

/**
 * Send keyboard input to VNC session
 */
export async function sendVNCKeyboard(page: Page, text: string): Promise<void> {
  // Click canvas to focus
  await page.click('canvas.noVNC_canvas');

  // Send keyboard input
  await page.keyboard.type(text);
}

/**
 * Send mouse click to VNC session
 */
export async function sendVNCClick(page: Page, x: number, y: number): Promise<void> {
  const canvas = await page.locator('canvas.noVNC_canvas');
  const boundingBox = await canvas.boundingBox();

  if (!boundingBox) {
    throw new Error('VNC canvas not found');
  }

  // Click at coordinates relative to canvas
  await page.mouse.click(boundingBox.x + x, boundingBox.y + y);
}
