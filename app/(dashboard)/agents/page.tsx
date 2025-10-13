"use client"

import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Plus, Search, Play, Edit, Trash2, MoreVertical } from "lucide-react"
import { useState } from "react"

/**
 * Agent Library - Enterprise Table View
 * Main dashboard for managing AI agents
 */

// Mock data - will be replaced with real data later
const mockAgents = [
  {
    id: "1",
    name: "Customer Support Bot",
    description: "Handles tier 1 customer inquiries automatically",
    status: "active",
    lastRun: "2 mins ago",
    successRate: 98,
    runsToday: 47,
  },
  {
    id: "2",
    name: "Sales Lead Qualifier",
    description: "Qualifies inbound leads and schedules demos",
    status: "active",
    lastRun: "15 mins ago",
    successRate: 95,
    runsToday: 23,
  },
  {
    id: "3",
    name: "Invoice Processor",
    description: "Extracts data from invoices and updates accounting system",
    status: "paused",
    lastRun: "2 hours ago",
    successRate: 100,
    runsToday: 8,
  },
  {
    id: "4",
    name: "Data Enrichment Agent",
    description: "Enriches CRM contacts with LinkedIn and company data",
    status: "error",
    lastRun: "5 mins ago",
    successRate: 87,
    runsToday: 12,
  },
]

export default function AgentsPage() {
  const [searchQuery, setSearchQuery] = useState("")

  const filteredAgents = mockAgents.filter((agent) =>
    agent.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
    agent.description.toLowerCase().includes(searchQuery.toLowerCase())
  )

  return (
    <div className="flex h-full flex-col bg-[var(--background)]">
      {/* Header */}
      <div className="border-b border-[var(--border)] bg-[var(--card-bg)] px-8 py-6">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-semibold">Agents</h1>
            <p className="mt-1 text-sm text-[var(--primary)]">
              Manage your AI agents and workflows
            </p>
          </div>
          <Button data-testid="create-agent-button">
            <Plus size={16} />
            Create Agent
          </Button>
        </div>

        {/* Search Bar */}
        <div className="mt-6 flex items-center gap-4">
          <div className="relative flex-1 max-w-md">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-[var(--primary)]" size={16} />
            <Input
              type="search"
              placeholder="Search agents..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="pl-10"
              data-testid="agent-search"
            />
          </div>
        </div>
      </div>

      {/* Table */}
      <div className="flex-1 overflow-auto p-8">
        <div className="rounded-lg border border-[var(--border)] bg-[var(--card-bg)] shadow-sm">
          <table className="w-full text-sm" data-testid="agents-table">
            <thead className="border-b border-[var(--border)] bg-[var(--table-header)]">
              <tr>
                <th className="px-6 py-3 text-left font-medium">Name</th>
                <th className="px-6 py-3 text-left font-medium">Status</th>
                <th className="px-6 py-3 text-left font-medium">Last Run</th>
                <th className="px-6 py-3 text-left font-medium">Success Rate</th>
                <th className="px-6 py-3 text-left font-medium">Runs Today</th>
                <th className="px-6 py-3 text-right font-medium">Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredAgents.map((agent) => (
                <tr
                  key={agent.id}
                  className="border-b border-[var(--border)] hover:bg-[var(--hover-bg)] cursor-pointer transition-colors"
                  data-testid={`agent-row-${agent.id}`}
                >
                  <td className="px-6 py-4">
                    <div>
                      <div className="font-medium">{agent.name}</div>
                      <div className="text-xs text-[var(--primary)] mt-1">
                        {agent.description}
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4">
                    <StatusBadge status={agent.status} />
                  </td>
                  <td className="px-6 py-4 text-[var(--primary)]">
                    {agent.lastRun}
                  </td>
                  <td className="px-6 py-4">
                    <div className="flex items-center gap-2">
                      <div className="text-[var(--success)] font-medium">
                        {agent.successRate}%
                      </div>
                      <div className="h-1.5 w-20 bg-[var(--muted)] rounded-full overflow-hidden">
                        <div
                          className="h-full bg-[var(--success)]"
                          style={{ width: `${agent.successRate}%` }}
                        />
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4 text-[var(--primary)]">
                    {agent.runsToday}
                  </td>
                  <td className="px-6 py-4">
                    <div className="flex items-center justify-end gap-2">
                      <Button size="sm" variant="ghost" title="Run now">
                        <Play size={14} />
                      </Button>
                      <Button size="sm" variant="ghost" title="Edit">
                        <Edit size={14} />
                      </Button>
                      <Button size="sm" variant="ghost" title="Delete">
                        <Trash2 size={14} />
                      </Button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {/* Empty State */}
          {filteredAgents.length === 0 && (
            <div className="py-16 text-center">
              <div className="text-[var(--primary)]">
                {searchQuery ? "No agents found" : "No agents yet"}
              </div>
              {!searchQuery && (
                <Button className="mt-4" variant="outline">
                  <Plus size={16} />
                  Create your first agent
                </Button>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

function StatusBadge({ status }: { status: string }) {
  const styles = {
    active: "bg-[var(--success)] text-white",
    paused: "bg-[var(--warning)] text-white",
    error: "bg-[var(--error)] text-white",
  }

  return (
    <span
      className={`inline-flex items-center rounded-full px-2 py-1 text-xs font-medium ${
        styles[status as keyof typeof styles]
      }`}
      data-testid={`status-${status}`}
    >
      {status.charAt(0).toUpperCase() + status.slice(1)}
    </span>
  )
}
