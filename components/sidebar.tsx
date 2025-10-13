'use client'

import { useState, useEffect } from 'react'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { Home, Bot, Activity, Settings, ChevronLeft, ChevronRight } from 'lucide-react'

/**
 * Collapsible Sidebar Component
 * Enterprise-style sidebar with icon-only collapsed state
 * State persists via localStorage
 */
export function Sidebar() {
  const [isCollapsed, setIsCollapsed] = useState(false)
  const pathname = usePathname()

  // Load sidebar state from localStorage on mount
  useEffect(() => {
    const savedState = localStorage.getItem('sidebar-collapsed')
    if (savedState !== null) {
      setIsCollapsed(savedState === 'true')
    }
  }, [])

  // Save sidebar state to localStorage when it changes
  const toggleSidebar = () => {
    const newState = !isCollapsed
    setIsCollapsed(newState)
    localStorage.setItem('sidebar-collapsed', String(newState))
  }

  const navItems = [
    { href: '/dashboard', icon: Home, label: 'Dashboard' },
    { href: '/agents', icon: Bot, label: 'Agents' },
    { href: '/executions', icon: Activity, label: 'Executions' },
    { href: '/settings', icon: Settings, label: 'Settings' },
  ]

  return (
    <aside
      className={`
        border-r border-[var(--sidebar-bg)] bg-[var(--sidebar-bg)]
        transition-all duration-200 ease-in-out
        ${isCollapsed ? 'w-16' : 'w-64'}
      `}
    >
      <div className="flex h-full flex-col">
        {/* Logo/Brand Section */}
        <div className="flex h-16 items-center justify-between border-b border-[rgba(255,255,255,0.1)] px-4">
          <h1
            className={`
              text-lg font-semibold text-white transition-opacity duration-200
              ${isCollapsed ? 'opacity-0 w-0' : 'opacity-100'}
            `}
          >
            Nexus AI
          </h1>
          {isCollapsed && (
            <span className="text-lg font-bold text-white">N</span>
          )}
        </div>

        {/* Navigation Links */}
        <nav className="flex-1 space-y-1 p-2">
          {navItems.map((item) => {
            const Icon = item.icon
            const isActive = pathname === item.href

            return (
              <Link
                key={item.href}
                href={item.href}
                className={`
                  flex items-center gap-3 rounded-md px-3 py-2.5
                  text-sm font-medium transition-colors
                  ${isActive
                    ? 'bg-[rgba(255,255,255,0.2)] text-white'
                    : 'text-[rgba(255,255,255,0.9)] hover:bg-[rgba(255,255,255,0.15)] hover:text-white'
                  }
                  ${isCollapsed ? 'justify-center' : ''}
                  group relative
                `}
                title={isCollapsed ? item.label : ''}
              >
                <Icon size={20} className="flex-shrink-0" />
                <span
                  className={`
                    transition-all duration-200
                    ${isCollapsed ? 'opacity-0 w-0 overflow-hidden' : 'opacity-100'}
                  `}
                >
                  {item.label}
                </span>

                {/* Tooltip for collapsed state */}
                {isCollapsed && (
                  <div
                    className="
                      absolute left-full ml-2 px-2 py-1 rounded
                      bg-gray-900 text-white text-xs whitespace-nowrap
                      opacity-0 group-hover:opacity-100 transition-opacity
                      pointer-events-none z-50
                    "
                  >
                    {item.label}
                  </div>
                )}
              </Link>
            )
          })}
        </nav>

        {/* Collapse Toggle Button */}
        <div className="border-t border-[rgba(255,255,255,0.1)] p-2">
          <button
            onClick={toggleSidebar}
            className="
              flex w-full items-center justify-center gap-3 rounded-md
              px-3 py-2.5 text-sm font-medium
              text-[rgba(255,255,255,0.9)]
              transition-colors hover:bg-[rgba(255,255,255,0.15)]
              hover:text-white
            "
            aria-label={isCollapsed ? 'Expand sidebar' : 'Collapse sidebar'}
            title={isCollapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          >
            {isCollapsed ? (
              <ChevronRight size={20} />
            ) : (
              <>
                <ChevronLeft size={20} />
                <span className="transition-opacity duration-200">
                  Collapse
                </span>
              </>
            )}
          </button>
        </div>

        {/* User Section */}
        <div className="border-t border-[rgba(255,255,255,0.1)] p-2">
          <div
            className={`
              flex items-center gap-3 rounded-md p-2
              hover:bg-[rgba(255,255,255,0.1)] transition-colors
              ${isCollapsed ? 'justify-center' : ''}
            `}
          >
            <div className="flex h-8 w-8 flex-shrink-0 items-center justify-center rounded-full bg-[var(--accent)] text-white text-sm font-medium">
              U
            </div>
            {!isCollapsed && (
              <div className="flex-1 text-sm overflow-hidden">
                <div className="font-medium text-white truncate">User Name</div>
                <div className="text-xs text-[rgba(255,255,255,0.7)] truncate">
                  user@company.com
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    </aside>
  )
}
