import { APIRequestContext } from '@playwright/test';
import { faker } from '@faker-js/faker';

export interface User {
  id: string;
  email: string;
  name: string;
  tenant_id: string;
  role: 'owner' | 'admin' | 'member';
  created_at: string;
}

export class UserFactory {
  private createdUsers: string[] = [];

  constructor(private request: APIRequestContext) {}

  async createUser(tenantId: string, overrides: Partial<User> = {}): Promise<User & { password: string }> {
    const password = faker.internet.password({ length: 12 });
    const user = {
      email: faker.internet.email(),
      name: faker.person.fullName(),
      password,
      tenant_id: tenantId,
      role: 'member' as const,
      ...overrides,
    };

    const response = await this.request.post(`${process.env.API_URL}/users`, {
      data: user,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok()) {
      throw new Error(`Failed to create user: ${response.status()} ${await response.text()}`);
    }

    const created = await response.json();
    this.createdUsers.push(created.data.id);

    return {
      ...created.data,
      password, // Return password for login tests
    };
  }

  async createOwner(tenantId: string, overrides: Partial<User> = {}): Promise<User & { password: string }> {
    return this.createUser(tenantId, {
      role: 'owner',
      ...overrides,
    });
  }

  async cleanup(): Promise<void> {
    // Delete all created users in reverse order
    for (const userId of this.createdUsers.reverse()) {
      await this.request.delete(`${process.env.API_URL}/users/${userId}`);
    }
    this.createdUsers = [];
  }
}
