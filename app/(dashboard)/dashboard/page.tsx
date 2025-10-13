"use client"

import { Button } from "@/components/ui/button"
import { Bot, Activity, CheckCircle, AlertCircle } from "lucide-react"
import Link from "next/link"

/**
 * Dashboard Home - Overview Stats
 * Enterprise-minimal dashboard with key metrics
 */
export default function DashboardPage() {
  return (
    <div className="min-h-full bg-[var(--background)] p-8">
      <div>
        <h1 className="text-2xl font-semibold">Dashboard</h1>
        <p className="mt-1 text-sm text-[var(--primary)]">
          Welcome back! Here&apos;s what&apos;s happening with your agents.
        </p>
      </div>

      {/* Stats Grid */}
      <div className="mt-8 grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard
          title="Total Agents"
          value="4"
          icon={<Bot size={20} />}
          trend="+2 this month"
        />
        <StatCard
          title="Executions Today"
          value="90"
          icon={<Activity size={20} />}
          trend="+12% vs yesterday"
        />
        <StatCard
          title="Success Rate"
          value="95%"
          icon={<CheckCircle size={20} />}
          trend="↑ 3% this week"
          trendPositive
        />
        <StatCard
          title="Active Agents"
          value="3"
          icon={<AlertCircle size={20} />}
          trend="1 paused"
        />
      </div>

      {/* Quick Actions */}
      <div className="mt-8">
        <h2 className="text-lg font-semibold">Quick Actions</h2>
        <div className="mt-4 flex gap-4">
          <Link href="/agents">
            <Button>View All Agents</Button>
          </Link>
          <Button variant="outline">Create New Agent</Button>
          <Link href="/executions">
            <Button variant="outline">View Executions</Button>
          </Link>
        </div>
      </div>

      {/* Recent Activity - Placeholder */}
      <div className="mt-8">
        <h2 className="text-lg font-semibold">Recent Activity</h2>
        <div className="mt-4 rounded-lg border border-[var(--border)] bg-[var(--background)] p-8 text-center text-sm text-[var(--primary)]">
          Recent execution logs will appear here
        </div>
      </div>
    </div>
  )
}

function StatCard({
  title,
  value,
  icon,
  trend,
  trendPositive,
}: {
  title: string
  value: string
  icon: React.ReactNode
  trend?: string
  trendPositive?: boolean
}) {
  return (
    <div className="rounded-lg border border-[var(--border)] bg-[var(--background)] p-6">
      <div className="flex items-center justify-between">
        <div className="text-sm font-medium text-[var(--primary)]">{title}</div>
        <div className="text-[var(--primary)]">{icon}</div>
      </div>
      <div className="mt-2 text-3xl font-semibold">{value}</div>
      {trend && (
        <div
          className={`mt-2 text-xs ${
            trendPositive ? "text-[var(--success)]" : "text-[var(--primary)]"
          }`}
        >
          {trend}
        </div>
      )}
    </div>
  )
}
