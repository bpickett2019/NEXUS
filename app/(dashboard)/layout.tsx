import { Sidebar } from '@/components/sidebar'

/**
 * Main App Layout - Enterprise Minimal Design
 * Collapsible sidebar navigation + content area
 */
export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <div className="flex h-screen bg-[var(--background)]">
      <Sidebar />

      {/* Main Content */}
      <main className="flex-1 overflow-auto">
        {children}
      </main>
    </div>
  )
}
