# CI/CD Secrets Checklist

This document lists all secrets and environment variables needed for the CI/CD pipeline.

---

## Required Secrets

**Current Status:** ✅ No secrets required yet

The CI pipeline runs with default configuration. As you add integrations, you'll need to configure secrets.

---

## Optional Secrets (Add When Needed)

### Notifications

| Secret Name | Purpose | How to Get |
|-------------|---------|------------|
| `SLACK_WEBHOOK` | Post test failure notifications to Slack | 1. Go to https://api.slack.com/messaging/webhooks<br>2. Create incoming webhook<br>3. Copy webhook URL |

**Configure in:** GitHub Settings → Secrets and variables → Actions → New repository secret

### External Services

| Secret Name | Purpose | When Needed |
|-------------|---------|-------------|
| `TEST_HETZNER_API_TOKEN` | Test Hetzner Cloud provisioning | When testing VM orchestration |
| `TEST_AWS_ACCESS_KEY_ID` | Test AWS EC2 provisioning | When testing HIPAA-compliant VMs |
| `TEST_AWS_SECRET_ACCESS_KEY` | AWS secret key | When testing HIPAA-compliant VMs |
| `TEST_PINECONE_API_KEY` | Test Pinecone vector database | When testing collective intelligence |

**Security Note:** Use dedicated test accounts with minimal permissions, separate from production.

### Database

| Secret Name | Purpose | When Needed |
|-------------|---------|-------------|
| `DATABASE_URL` | PostgreSQL test database | When integration tests need real DB |

**Example:**
```
postgresql://test_user:test_password@localhost:5432/ai_ceo_test
```

---

## Environment Variables (Auto-Set by CI)

These are configured in `.github/workflows/test.yml` and **do not** need to be added as secrets:

```yaml
env:
  CI: true
  BASE_URL: http://localhost:3000
  API_URL: http://localhost:8000/api/v1
  NODE_VERSION: 20
```

---

## How to Add Secrets in GitHub

### 1. Navigate to Repository Settings

GitHub.com → Your Repository → Settings → Secrets and variables → Actions

### 2. Click "New repository secret"

### 3. Add Secret

- **Name:** `SECRET_NAME` (e.g., `SLACK_WEBHOOK`)
- **Value:** Paste secret value
- Click "Add secret"

### 4. Use in Workflow

Reference in `.github/workflows/test.yml`:

```yaml
- name: Notify on failure
  env:
    SLACK_WEBHOOK: ${{ secrets.SLACK_WEBHOOK }}
  run: |
    # Use secret in script
```

---

## Security Best Practices

### ✅ DO

- ✅ Use test-only accounts with minimal permissions
- ✅ Rotate secrets periodically (every 90 days)
- ✅ Use different secrets for CI vs production
- ✅ Review secret access logs regularly
- ✅ Delete secrets when no longer needed

### ❌ DON'T

- ❌ Commit secrets to version control
- ❌ Use production credentials in CI
- ❌ Share secrets in Slack/email
- ❌ Log secret values (even in debug mode)
- ❌ Grant excessive permissions to test accounts

---

## Secret Rotation Checklist

When rotating secrets:

1. ☐ Generate new secret value
2. ☐ Update secret in GitHub Settings
3. ☐ Trigger test run to verify
4. ☐ Revoke old secret value
5. ☐ Update secret rotation date in this document

**Last Rotation:** N/A (no secrets configured yet)

---

## Troubleshooting

### "Secret not found" Error

**Solution:**
- Verify secret name matches exactly (case-sensitive)
- Check secret is configured in repository settings
- Ensure workflow has access to secrets (fork PRs have limited access)

### "Invalid credentials" Error

**Solution:**
- Verify secret value is correct (no extra whitespace)
- Check credentials haven't expired
- Test credentials locally first

---

## Future Secrets Needed

As AI CEO development progresses, these secrets may be needed:

| Secret | Epic | Priority |
|--------|------|----------|
| `TEST_MODAL_API_KEY` | Epic 2: Dual Agent Demo | Medium |
| `TEST_PINECONE_API_KEY` | Epic 2: Pinecone Setup | High |
| `TEST_HETZNER_API_TOKEN` | Epic 1: VM Provisioning | High |
| `TEST_AWS_ACCESS_KEY_ID` | Epic 1: AWS HIPAA Setup | Medium |

**Update this document when adding new secrets.**
