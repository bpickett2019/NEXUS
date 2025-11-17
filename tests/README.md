# AI CEO - Test Suite Documentation

Production-ready test framework using **Playwright** for E2E, API, and multi-browser testing.

---

## Setup Instructions

### 1. Install Dependencies

```bash
npm install
```

This installs:
- `@playwright/test` - Playwright test framework
- `@faker-js/faker` - Test data generation
- TypeScript and Node types

### 2. Install Playwright Browsers

```bash
npx playwright install
```

Downloads Chromium, Firefox, and WebKit browsers for testing.

### 3. Configure Environment

```bash
cp .env.example .env
```

Edit `.env` and set:
- `BASE_URL` - Frontend URL (default: `http://localhost:3000`)
- `API_URL` - Backend API URL (default: `http://localhost:8000/api/v1`)
- `TEST_USER_EMAIL` / `TEST_USER_PASSWORD` - Test credentials
- Database connection string for integration tests (optional)

---

## Running Tests

### Local Execution

```bash
# Run all E2E tests (headless)
npm run test:e2e

# Run with UI mode (interactive debugging)
npm run test:e2e:ui

# Run in headed mode (see browser)
npm run test:e2e:headed

# Run in debug mode (step through tests)
npm run test:e2e:debug

# Run API tests only
npm run test:api

# Run all tests (E2E + API, all browsers)
npm run test:all

# Show HTML test report
npm run test:report
```

### CI/CD Execution

Tests run automatically in GitHub Actions on:
- Every pull request
- Merge to `main`
- Manual dispatch

CI configuration: [.github/workflows/integration-tests.yml](.github/workflows/integration-tests.yml)

**CI-specific behavior:**
- Retries: 2 attempts on failure
- Workers: 1 (sequential execution to avoid flakiness)
- Artifacts: Screenshots, videos, traces retained on failure

---

## Architecture Overview

### Directory Structure

```
tests/
├── e2e/                      # End-to-end browser tests
│   └── example.spec.ts       # Dashboard, agent provisioning, VNC viewer
├── api/                      # API endpoint tests (no browser)
│   └── agents.spec.ts        # FastAPI backend endpoints
├── support/                  # Test infrastructure
│   ├── fixtures/             # Test fixtures (auto-cleanup)
│   │   ├── index.ts          # Fixture registration (mergeTests pattern)
│   │   └── factories/        # Data factories (tenant, agent, user)
│   │       ├── tenant-factory.ts
│   │       ├── agent-factory.ts
│   │       └── user-factory.ts
│   └── helpers/              # Utility functions
│       ├── auth.ts           # Authentication helpers
│       └── vnc.ts            # VNC viewer helpers
└── README.md                 # This file
```

### Fixture Architecture

Tests use **fixture pattern** for clean, isolated test data:

```typescript
import { test, expect } from '../support/fixtures';

test('should provision agent', async ({ tenantFactory, agentFactory }) => {
  // Create test data
  const tenant = await tenantFactory.createTenant();
  const agent = await agentFactory.createCollectionsAgent(tenant.id);

  // Test assertions
  expect(agent.status).toBe('active');

  // Auto-cleanup happens after test (no manual deletion needed)
});
```

**Benefits:**
- **Auto-cleanup:** Factories automatically delete created resources after test
- **Isolation:** Each test gets fresh data (no shared state)
- **Realistic:** Uses actual API calls (not mocks)

### Data Factories

Factories generate realistic test data using **@faker-js/faker**:

```typescript
// TenantFactory
await tenantFactory.createTenant(); // Standard tenant
await tenantFactory.createHIPAATenant(); // HIPAA-compliant tenant

// AgentFactory
await agentFactory.createAgent(tenantId); // Generic agent
await agentFactory.createCollectionsAgent(tenantId); // Collections agent
await agentFactory.createHIPAAAgent(tenantId); // AWS-backed agent

// UserFactory
await userFactory.createUser(tenantId); // Regular user
await userFactory.createOwner(tenantId); // Tenant owner
```

**Overrides:**
```typescript
await tenantFactory.createTenant({
  company_name: 'Acme Corp',
  compliance_tier: 'hipaa',
});
```

---

## Best Practices

### Selector Strategy

**ALWAYS use `data-testid` attributes:**

```typescript
// ✅ CORRECT - Stable, semantic selector
await page.click('[data-testid="login-button"]');

// ❌ WRONG - Brittle, breaks on styling changes
await page.click('button.bg-blue-500.px-4.py-2');
```

**Recommended `data-testid` naming:**
- Actions: `{action}-button` (e.g., `login-button`, `deploy-agent-button`)
- Inputs: `{field}-input` (e.g., `email-input`, `password-input`)
- Cards: `{resource}-card-{id}` (e.g., `agent-card-123`)
- Status: `{resource}-status-{id}` (e.g., `agent-status-123`)

### Test Isolation

**Every test should be independent:**

```typescript
// ✅ CORRECT - Self-contained test
test('should display agent', async ({ tenantFactory, agentFactory }) => {
  const tenant = await tenantFactory.createTenant();
  const agent = await agentFactory.createAgent(tenant.id);
  // Test logic
});

// ❌ WRONG - Depends on previous test state
test('should display agent', async ({ page }) => {
  // Assumes agent already exists (flaky!)
  await page.goto('/dashboard/agents');
});
```

### Explicit Assertions

**Be explicit about what you're testing:**

```typescript
// ✅ CORRECT - Clear assertion
await expect(page.locator('[data-testid="agent-status"]')).toHaveText('Active');

// ❌ WRONG - Implicit (what are we checking?)
await expect(page.locator('[data-testid="agent-status"]')).toBeVisible();
```

### Network-First Testing

**Wait for network responses, not arbitrary timeouts:**

```typescript
// ✅ CORRECT - Wait for API response
await page.waitForResponse(response =>
  response.url().includes('/api/v1/agents') && response.status() === 200
);

// ❌ WRONG - Arbitrary timeout (flaky!)
await page.waitForTimeout(3000);
```

### Test Length Limits

- **E2E tests:** < 60s (enforced by `timeout: 60000` in config)
- **API tests:** < 15s
- **Action timeout:** 15s (individual clicks, fills)
- **Navigation timeout:** 30s (page loads)

---

## Debugging Tests

### 1. UI Mode (Recommended)

```bash
npm run test:e2e:ui
```

**Features:**
- Time-travel debugging (step through test execution)
- Screenshot/video replay
- DOM snapshots at each step
- Network traffic inspection

### 2. Headed Mode

```bash
npm run test:e2e:headed
```

See browser window during test execution.

### 3. Debug Mode

```bash
npm run test:e2e:debug
```

Opens Playwright Inspector for step-by-step debugging.

### 4. Traces

On test failure, traces are automatically saved to `test-results/`.

**View trace:**
```bash
npx playwright show-trace test-results/traces/{test-name}-retry1-chromium.zip
```

---

## CI Integration

### GitHub Actions Workflow

Tests run on every PR and push to `main`. See [.github/workflows/integration-tests.yml](.github/workflows/integration-tests.yml).

**Artifacts retained on failure:**
- Screenshots (PNG)
- Videos (WebM)
- Traces (ZIP)
- HTML report

**Download artifacts:**
GitHub Actions → Workflow run → Artifacts section

### Quality Gates

**Minimum requirements for merge:**
- ✅ All E2E tests pass (Chromium, Firefox, WebKit)
- ✅ All API tests pass
- ✅ No flaky tests (retries disabled on PR)

---

## VNC Viewer Testing

Tests include helpers for VNC viewer validation (AI CEO OS desktop streaming):

```typescript
import { waitForVNCConnection, isVNCStreaming, captureVNCFrame } from '../support/helpers/vnc';

test('should display VNC stream', async ({ page, agentFactory, tenantFactory }) => {
  const tenant = await tenantFactory.createTenant();
  const agent = await agentFactory.createAgent(tenant.id);

  // Navigate to agent detail page
  await page.goto(`/dashboard/agents/${agent.id}`);

  // Wait for VNC connection
  await waitForVNCConnection(page);

  // Verify streaming
  expect(await isVNCStreaming(page)).toBe(true);

  // Capture frame for visual regression (optional)
  const frame = await captureVNCFrame(page);
  expect(frame.length).toBeGreaterThan(0);
});
```

---

## Knowledge Base References

This framework implements patterns from **TEA Knowledge Base**:

- **Fixture Architecture** (`testarch/knowledge/fixture-architecture.md`)
  - Pure function → fixture → `mergeTests` composition
  - Auto-cleanup after test completion
  - Prevents resource leaks

- **Data Factories** (`testarch/knowledge/data-factories.md`)
  - Faker-based realistic test data
  - Overrides for specific test cases
  - Nested factories for complex relationships

- **Network-First Testing** (`testarch/knowledge/network-first.md`)
  - Wait for API responses (not arbitrary timeouts)
  - Deterministic test execution
  - Reduces flakiness

- **Playwright Config** (`testarch/knowledge/playwright-config.md`)
  - Timeout standards (action: 15s, navigation: 30s, test: 60s)
  - Failure-only artifacts (screenshots, videos, traces)
  - Multi-browser support (Chromium, Firefox, WebKit)

- **Test Quality** (`testarch/knowledge/test-quality.md`)
  - Deterministic tests (no random failures)
  - Isolated with auto-cleanup
  - Explicit assertions
  - Length/time limits enforced

---

## Troubleshooting

### Common Issues

**1. "baseURL is not set"**
```bash
# Solution: Set BASE_URL in .env
echo "BASE_URL=http://localhost:3000" >> .env
```

**2. "Cannot connect to API"**
```bash
# Solution: Ensure backend is running
cd backend
uvicorn app.main:app --reload --port 8000
```

**3. "Test timeout"**
```bash
# Solution: Increase timeout or check network latency
# Edit playwright.config.ts:
timeout: 120 * 1000, // 2 minutes
```

**4. "Browser not found"**
```bash
# Solution: Reinstall browsers
npx playwright install
```

### Getting Help

- **Playwright Docs:** https://playwright.dev
- **Faker.js Docs:** https://fakerjs.dev
- **TEA Knowledge Base:** `.bmad/bmm/testarch/knowledge/`

---

## Next Steps

1. **Copy `.env.example` → `.env`** and configure environment variables
2. **Run `npm install`** to install dependencies
3. **Run `npx playwright install`** to download browsers
4. **Run `npm run test:e2e:ui`** to verify setup
5. **Write tests** for your user stories (see `tests/e2e/example.spec.ts` for patterns)

**Happy Testing!** 🧪
