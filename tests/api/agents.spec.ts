import { test, expect } from '@playwright/test';

test.describe('API: Agent Management', () => {
  let authToken: string;
  let tenantId: string;

  test.beforeAll(async ({ request }) => {
    // Login and get auth token
    const loginResponse = await request.post(`${process.env.API_URL}/auth/login`, {
      data: {
        email: process.env.TEST_USER_EMAIL,
        password: process.env.TEST_USER_PASSWORD,
      },
    });

    const loginData = await loginResponse.json();
    authToken = loginData.data.access_token;
    tenantId = loginData.data.user.tenant_id;
  });

  test('POST /agents - should create agent', async ({ request }) => {
    const response = await request.post(`${process.env.API_URL}/agents`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
      data: {
        tenant_id: tenantId,
        type: 'collections',
        status: 'provisioning',
      },
    });

    expect(response.ok()).toBeTruthy();
    const data = await response.json();
    expect(data.success).toBe(true);
    expect(data.data.type).toBe('collections');
    expect(data.data.tenant_id).toBe(tenantId);
  });

  test('GET /agents - should list agents', async ({ request }) => {
    const response = await request.get(`${process.env.API_URL}/agents`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
    });

    expect(response.ok()).toBeTruthy();
    const data = await response.json();
    expect(data.success).toBe(true);
    expect(Array.isArray(data.data)).toBe(true);
  });

  test('GET /agents/:id - should get agent by ID', async ({ request }) => {
    // Create agent first
    const createResponse = await request.post(`${process.env.API_URL}/agents`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
      data: {
        tenant_id: tenantId,
        type: 'ar',
      },
    });

    const createData = await createResponse.json();
    const agentId = createData.data.id;

    // Fetch agent
    const response = await request.get(`${process.env.API_URL}/agents/${agentId}`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
    });

    expect(response.ok()).toBeTruthy();
    const data = await response.json();
    expect(data.success).toBe(true);
    expect(data.data.id).toBe(agentId);
    expect(data.data.type).toBe('ar');
  });

  test('DELETE /agents/:id - should delete agent', async ({ request }) => {
    // Create agent first
    const createResponse = await request.post(`${process.env.API_URL}/agents`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
      data: {
        tenant_id: tenantId,
        type: 'sdr',
      },
    });

    const createData = await createResponse.json();
    const agentId = createData.data.id;

    // Delete agent
    const response = await request.delete(`${process.env.API_URL}/agents/${agentId}`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
    });

    expect(response.ok()).toBeTruthy();

    // Verify deletion
    const getResponse = await request.get(`${process.env.API_URL}/agents/${agentId}`, {
      headers: {
        'Authorization': `Bearer ${authToken}`,
      },
    });

    expect(getResponse.status()).toBe(404);
  });
});
