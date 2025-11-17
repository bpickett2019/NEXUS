import { test as base } from '@playwright/test';
import { TenantFactory } from './factories/tenant-factory';
import { AgentFactory } from './factories/agent-factory';
import { UserFactory } from './factories/user-factory';

type TestFixtures = {
  tenantFactory: TenantFactory;
  agentFactory: AgentFactory;
  userFactory: UserFactory;
};

export const test = base.extend<TestFixtures>({
  tenantFactory: async ({ request }, use) => {
    const factory = new TenantFactory(request);
    await use(factory);
    await factory.cleanup(); // Auto-cleanup after test
  },

  agentFactory: async ({ request }, use) => {
    const factory = new AgentFactory(request);
    await use(factory);
    await factory.cleanup();
  },

  userFactory: async ({ request }, use) => {
    const factory = new UserFactory(request);
    await use(factory);
    await factory.cleanup();
  },
});

export { expect } from '@playwright/test';
