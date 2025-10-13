"use client"

import { Input } from "@/components/ui/input"
import { Search, ExternalLink } from "lucide-react"
import { useState } from "react"

/**
 * Executions Page - Enterprise Table View
 * View execution history and logs
 */

// Mock data
const mockExecutions = [
  {
    id: "exec-001",
    agentName: "Customer Support Bot",
    status: "success",
    startTime: "2025-10-13 14:32:15",
    duration: "2.3s",
    trigger: "Manual",
    output: "Processed 3 customer inquiries",
  },
  {
    id: "exec-002",
    agentName: "Sales Lead Qualifier",
    status: "success",
    startTime: "2025-10-13 14:28:42",
    duration: "4.1s",
    trigger: "Webhook",
    output: "Qualified 2 leads, scheduled 1 demo",
  },
  {
    id: "exec-003",
    agentName: "Data Enrichment Agent",
    status: "error",
    startTime: "2025-10-13 14:25:10",
    duration: "1.8s",
    trigger: "Schedule",
    output: "API rate limit exceeded",
  },
  {
    id: "exec-004",
    agentName: "Invoice Processor",
    status: "success",
    startTime: "2025-10-13 14:20:33",
    duration: "5.7s",
    trigger: "Manual",
    output: "Processed 5 invoices",
  },
  {
    id: "exec-005",
    agentName: "Customer Support Bot",
    status: "success",
    startTime: "2025-10-13 14:15:22",
    duration: "3.2s",
    trigger: "Webhook",
    output: "Processed 1 customer inquiry",
  },
]

export default function ExecutionsPage() {
  const [searchQuery, setSearchQuery] = useState("")

  const filteredExecutions = mockExecutions.filter(
    (exec) =>
      exec.agentName.toLowerCase().includes(searchQuery.toLowerCase()) ||
      exec.id.toLowerCase().includes(searchQuery.toLowerCase())
  )

  return (
    <div className="flex h-full flex-col bg-[var(--background)]">
      {/* Header */}
      <div className="border-b border-[var(--border)] bg-[var(--card-bg)] px-8 py-6">
        <div>
          <h1 className="text-2xl font-semibold">Executions</h1>
          <p className="mt-1 text-sm text-[var(--primary)]">
            View execution history and logs for all agents
          </p>
        </div>

        {/* Search Bar */}
        <div className="mt-6 flex items-center gap-4">
          <div className="relative flex-1 max-w-md">
            <Search
              className="absolute left-3 top-1/2 -translate-y-1/2 text-[var(--primary)]"
              size={16}
            />
            <Input
              type="search"
              placeholder="Search executions..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="pl-10"
              data-testid="execution-search"
            />
          </div>
        </div>
      </div>

      {/* Table */}
      <div className="flex-1 overflow-auto p-8">
        <div className="rounded-lg border border-[var(--border)] bg-[var(--background)]">
          <table className="w-full text-sm" data-testid="executions-table">
            <thead className="border-b border-[var(--border)] bg-[var(--muted)]">
              <tr>
                <th className="px-6 py-3 text-left font-medium">Execution ID</th>
                <th className="px-6 py-3 text-left font-medium">Agent</th>
                <th className="px-6 py-3 text-left font-medium">Status</th>
                <th className="px-6 py-3 text-left font-medium">Start Time</th>
                <th className="px-6 py-3 text-left font-medium">Duration</th>
                <th className="px-6 py-3 text-left font-medium">Trigger</th>
                <th className="px-6 py-3 text-left font-medium">Output</th>
                <th className="px-6 py-3 text-right font-medium">Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredExecutions.map((execution) => (
                <tr
                  key={execution.id}
                  className="border-b border-[var(--border)] hover:bg-[var(--muted)] cursor-pointer transition-colors"
                  data-testid={`execution-row-${execution.id}`}
                >
                  <td className="px-6 py-4 font-mono text-xs text-[var(--primary)]">
                    {execution.id}
                  </td>
                  <td className="px-6 py-4 font-medium">{execution.agentName}</td>
                  <td className="px-6 py-4">
                    <StatusBadge status={execution.status} />
                  </td>
                  <td className="px-6 py-4 text-[var(--primary)]">
                    {execution.startTime}
                  </td>
                  <td className="px-6 py-4 text-[var(--primary)]">
                    {execution.duration}
                  </td>
                  <td className="px-6 py-4">
                    <span className="inline-flex items-center rounded-md bg-[var(--muted)] px-2 py-1 text-xs font-medium">
                      {execution.trigger}
                    </span>
                  </td>
                  <td className="px-6 py-4 text-[var(--primary)]">
                    {execution.output}
                  </td>
                  <td className="px-6 py-4 text-right">
                    <button
                      className="inline-flex items-center gap-1 text-[var(--accent)] hover:underline text-xs"
                      title="View logs"
                    >
                      View Logs
                      <ExternalLink size={12} />
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>

          {/* Empty State */}
          {filteredExecutions.length === 0 && (
            <div className="py-16 text-center text-[var(--primary)]">
              No executions found
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

function StatusBadge({ status }: { status: string }) {
  const styles = {
    success: "bg-[var(--success)] text-white",
    error: "bg-[var(--error)] text-white",
    running: "bg-[var(--accent)] text-white",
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
