# CI/CD Pipeline Documentation

Production-ready CI/CD pipeline using **GitHub Actions** with parallel sharding, burn-in loops, and artifact collection.

---

## Pipeline Overview

### Pipeline Stages

```
┌──────────────────────────────────────────────────────────────┐
│ 1. Lint & Type Check                    (<2 min)            │
│    • ESLint code quality                                     │
│    • TypeScript type checking                                │
└──────────────────────────────────────────────────────────────┘
                            ↓
┌──────────────────────────────────────────────────────────────┐
│ 2. Parallel Test Execution               (~10 min per shard)│
│    • 4 parallel shards (Chromium, Firefox, WebKit)          │
│    • E2E tests with Playwright                               │
│    • Failure-only artifact collection                        │
└──────────────────────────────────────────────────────────────┘
                            ↓
┌──────────────────────────────────────────────────────────────┐
│ 3. API Tests                             (<10 min)           │
│    • Backend endpoint testing                                │
│    • Contract validation                                     │
└──────────────────────────────────────────────────────────────┘
                            ↓
┌──────────────────────────────────────────────────────────────┐
│ 4. Burn-In Loop (PRs to main only)      (<60 min)           │
│    • 10 iterations for flaky detection                       │
│    • Must pass ALL iterations                                │
└──────────────────────────────────────────────────────────────┘
                            ↓
┌──────────────────────────────────────────────────────────────┐
│ 5. Test Report                           (<1 min)            │
│    • Aggregate results from all stages                       │
│    • Post summary to PR                                      │
└──────────────────────────────────────────────────────────────┘
```

### Triggers

| Trigger | When | Purpose |
|---------|------|---------|
| **Push to main/develop** | Every commit | Validate main branches |
| **Pull Request** | Every PR | Pre-merge validation |
| **Schedule (Weekly)** | Sundays 3 AM UTC | Burn-in stability check |
| **Manual** | Workflow dispatch | On-demand testing |

---

## Running Locally

### Mirror Full CI Pipeline

```bash
./scripts/ci-local.sh
```

Runs all CI stages locally:
- ✅ Lint & type check
- ✅ E2E tests
- ✅ API tests
- ✅ Burn-in (3 iterations)

**Typical runtime:** 10-15 minutes

### Burn-In Loop Only

```bash
# Default: 10 iterations
./scripts/burn-in.sh

# Custom iterations
./scripts/burn-in.sh 100
```

**Purpose:** Detect flaky tests by running suite multiple times.

**Failure criteria:** Even ONE failure means tests are flaky.

### Selective Testing

```bash
./scripts/test-changed.sh
```

Runs only tests affected by changed files:
- Frontend changes → E2E tests
- Backend changes → API tests
- Test changes → Full suite
- Other changes → Skip

**Speedup:** 50-80% faster for focused changes

---

## Debugging Failed CI Runs

### 1. View Failure Artifacts

**GitHub Actions:**
1. Navigate to failed workflow run
2. Scroll to "Artifacts" section
3. Download relevant artifact:
   - `test-results-shard-N` - Test results from shard N
   - `burn-in-failures` - Burn-in loop failures
   - `api-test-results` - API test failures

**Artifact contents:**
- **Traces** - Playwright execution traces (view with `npx playwright show-trace`)
- **Screenshots** - Visual evidence of failures
- **Videos** - Interaction playback
- **HTML Reports** - Detailed test results

### 2. View Playwright Trace

```bash
# Download artifact from GitHub Actions
unzip test-results-shard-1.zip

# Open trace viewer
npx playwright show-trace test-results/traces/test-name-retry1-chromium.zip
```

**Trace viewer shows:**
- Every action taken (clicks, fills, navigations)
- Network requests/responses
- Console logs
- DOM snapshots at each step
- Screenshots

### 3. Reproduce Locally

```bash
# Run specific failing test
npm run test:e2e:debug -- test-file.spec.ts

# Run in headed mode (see browser)
npm run test:e2e:headed -- test-file.spec.ts

# Open UI mode for time-travel debugging
npm run test:e2e:ui
```

---

## Performance Optimization

### Parallel Sharding

Tests split into 4 parallel jobs:

```yaml
strategy:
  matrix:
    shard: [1, 2, 3, 4]
```

**Command:**
```bash
npm run test:e2e -- --shard=1/4
```

**Speedup:** 4× faster than sequential execution

**Adjust shards:**
- More shards = faster execution (up to available runners)
- Recommended: 1 shard per 50-100 tests

### Caching Strategy

**Node modules cache:**
```yaml
- uses: actions/setup-node@v4
  with:
    node-version: 20
    cache: 'npm'
```

**Playwright browsers cache:**
```yaml
- uses: actions/cache@v4
  with:
    path: ~/.cache/ms-playwright
    key: ${{ runner.os }}-playwright-${{ hashFiles('**/package-lock.json') }}
```

**Speedup:** 2-5 minutes per run

### Artifact Collection (Failure-Only)

```yaml
- uses: actions/upload-artifact@v4
  if: failure()
  with:
    name: test-results
    path: test-results/
    retention-days: 30
```

**Benefits:**
- Saves storage costs (no artifacts for passing runs)
- Maintains debugging capability
- 30-day retention default

---

## Burn-In Loop Strategy

### What is Burn-In?

Runs test suite multiple times to detect **non-deterministic failures** (flaky tests).

**Example flaky test:**
```typescript
// BAD: Sometimes passes, sometimes fails
test('should load data', async ({ page }) => {
  await page.goto('/dashboard');
  await page.waitForTimeout(1000); // ❌ Race condition!
  await expect(page.locator('[data-testid="data"]')).toBeVisible();
});
```

**Why it's flaky:**
- Data might load in <1000ms → Test passes
- Data might load in >1000ms → Test fails

**Fixed version:**
```typescript
// GOOD: Deterministic
test('should load data', async ({ page }) => {
  await page.goto('/dashboard');
  // Wait for network response (deterministic)
  await page.waitForResponse(response =>
    response.url().includes('/api/data') && response.status() === 200
  );
  await expect(page.locator('[data-testid="data"]')).toBeVisible();
});
```

### When Burn-In Runs

- ✅ **PRs to main branch** - Protect production stability
- ✅ **Weekly schedule** - Catch regressions
- ✅ **After test infrastructure changes** - Validate changes
- ❌ **Every commit** - Too slow for fast feedback

### Burn-In Iterations

| Iterations | Confidence | Use Case |
|------------|------------|----------|
| 3 | Low | Quick local verification |
| 10 | Medium | CI default (good balance) |
| 100 | High | Pre-release validation |

**Failure threshold:** Even ONE failure means tests are flaky (must fix before merge)

---

## CI Environment Variables

### Required Secrets

Configure these in **GitHub Settings → Secrets and variables → Actions**:

| Secret | Description | Example |
|--------|-------------|---------|
| (None yet) | CI runs with default config | - |

### Optional Secrets

| Secret | Description | When Needed |
|--------|-------------|-------------|
| `SLACK_WEBHOOK` | Slack notification webhook | If notifications enabled |
| `TEST_API_KEY` | External API key | If testing external integrations |
| `DATABASE_URL` | Test database connection | If integration tests need DB |

### Environment Variables (Auto-Set)

```yaml
env:
  CI: true
  BASE_URL: http://localhost:3000
  API_URL: http://localhost:8000/api/v1
```

**Note:** These are set automatically in CI. For local testing, copy `.env.example` to `.env`.

---

## Notifications (Optional)

### Slack Integration

Add to `.github/workflows/test.yml`:

```yaml
- name: Notify on failure
  if: failure()
  uses: 8398a7/action-slack@v3
  with:
    status: ${{ job.status }}
    text: 'Test failures in PR #${{ github.event.pull_request.number }}'
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```

**Setup:**
1. Create Slack webhook: https://api.slack.com/messaging/webhooks
2. Add `SLACK_WEBHOOK` secret in GitHub
3. Notifications sent on test failures

---

## Quality Gates

Tests must pass before merging to `main`:

- ✅ **Lint & type check** - Code quality standards
- ✅ **All E2E shards** - Full browser coverage
- ✅ **API tests** - Backend contract validation
- ✅ **Burn-in loop** - Flaky test detection (PRs to main only)

**Enforcement:** Configure branch protection in GitHub Settings → Branches → Branch protection rules for `main`.

---

## Troubleshooting

### "Playwright browsers not found"

**Solution:**
```bash
npx playwright install --with-deps
```

CI automatically installs browsers, but run this locally.

### "Tests timeout in CI but pass locally"

**Possible causes:**
- CI has slower resources
- Tests have hard-coded waits instead of deterministic waiting
- Network latency differences

**Solution:**
- Use network-first approach (wait for API responses)
- Increase timeout in `playwright.config.ts` for CI:
  ```typescript
  timeout: process.env.CI ? 60000 : 30000
  ```

### "Burn-in fails at random iterations"

**This means tests are FLAKY** - investigate:

1. Download burn-in failure artifacts
2. View traces: `npx playwright show-trace`
3. Look for:
   - Hard-coded waits (`waitForTimeout`)
   - Race conditions (navigation before route interception)
   - Dynamic test data collisions
4. Fix using TEA knowledge base patterns

### "CI cache not working"

**Check:**
- Cache key includes `package-lock.json` hash
- Dependencies changed → new cache needed
- Verify `actions/cache@v4` version

---

## Badge for README

Add CI status badge to your README:

```markdown
[![Test Suite](https://github.com/YOUR_ORG/ai-ceo/actions/workflows/test.yml/badge.svg)](https://github.com/YOUR_ORG/ai-ceo/actions/workflows/test.yml)
```

Replace `YOUR_ORG` with your GitHub organization/username.

---

## Next Steps

1. ✅ **Initialize Git** (if not done):
   ```bash
   git init
   git add .
   git commit -m "ci: add test pipeline"
   ```

2. ✅ **Push to GitHub**:
   ```bash
   git remote add origin https://github.com/YOUR_ORG/ai-ceo.git
   git push -u origin main
   ```

3. ✅ **Configure branch protection** (GitHub Settings → Branches):
   - Require status checks to pass before merging
   - Require branches to be up to date before merging

4. ✅ **Open first PR** - Trigger CI pipeline

5. ✅ **Monitor execution** - Adjust parallelism if needed

---

**Questions?** See [tests/README.md](../tests/README.md) for test framework documentation.
