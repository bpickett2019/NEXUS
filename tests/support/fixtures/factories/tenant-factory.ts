import { APIRequestContext } from '@playwright/test';
import { faker } from '@faker-js/faker';

export interface Tenant {
  id: string;
  company_name: string;
  compliance_tier: 'standard' | 'hipaa';
  port_io_entity_id?: string;
  created_at: string;
}

export class TenantFactory {
  private createdTenants: string[] = [];

  constructor(private request: APIRequestContext) {}

  async createTenant(overrides: Partial<Tenant> = {}): Promise<Tenant> {
    const tenant = {
      company_name: faker.company.name(),
      compliance_tier: 'standard' as const,
      ...overrides,
    };

    const response = await this.request.post(`${process.env.API_URL}/tenants`, {
      data: tenant,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok()) {
      throw new Error(`Failed to create tenant: ${response.status()} ${await response.text()}`);
    }

    const created = await response.json();
    this.createdTenants.push(created.data.id);
    return created.data;
  }

  async createHIPAATenant(overrides: Partial<Tenant> = {}): Promise<Tenant> {
    return this.createTenant({
      company_name: `${faker.company.name()} Healthcare`,
      compliance_tier: 'hipaa',
      ...overrides,
    });
  }

  async cleanup(): Promise<void> {
    // Delete all created tenants in reverse order
    for (const tenantId of this.createdTenants.reverse()) {
      await this.request.delete(`${process.env.API_URL}/tenants/${tenantId}`);
    }
    this.createdTenants = [];
  }
}
