import { APIRequestContext } from '@playwright/test';
import { faker } from '@faker-js/faker';

export interface Agent {
  id: string;
  tenant_id: string;
  type: 'collections' | 'ar' | 'customer_support' | 'sdr';
  status: 'provisioning' | 'active' | 'paused' | 'error';
  vm_ip_address?: string;
  vm_provider?: 'hetzner' | 'aws';
  created_at: string;
}

export class AgentFactory {
  private createdAgents: string[] = [];

  constructor(private request: APIRequestContext) {}

  async createAgent(tenantId: string, overrides: Partial<Agent> = {}): Promise<Agent> {
    const agent = {
      tenant_id: tenantId,
      type: 'collections' as const,
      status: 'active' as const,
      vm_ip_address: faker.internet.ip(),
      vm_provider: 'hetzner' as const,
      ...overrides,
    };

    const response = await this.request.post(`${process.env.API_URL}/agents`, {
      data: agent,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok()) {
      throw new Error(`Failed to create agent: ${response.status()} ${await response.text()}`);
    }

    const created = await response.json();
    this.createdAgents.push(created.data.id);
    return created.data;
  }

  async createHIPAAAgent(tenantId: string, overrides: Partial<Agent> = {}): Promise<Agent> {
    return this.createAgent(tenantId, {
      vm_provider: 'aws',
      ...overrides,
    });
  }

  async createCollectionsAgent(tenantId: string, overrides: Partial<Agent> = {}): Promise<Agent> {
    return this.createAgent(tenantId, {
      type: 'collections',
      ...overrides,
    });
  }

  async cleanup(): Promise<void> {
    // Delete all created agents in reverse order
    for (const agentId of this.createdAgents.reverse()) {
      await this.request.delete(`${process.env.API_URL}/agents/${agentId}`);
    }
    this.createdAgents = [];
  }
}
