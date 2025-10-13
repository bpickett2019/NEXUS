# Technology Decisions

**Project:** Nexus AI
**Last Updated:** 2025-10-13

## Authentication

### Decision: Use Clerk for Authentication

**Date:** 2025-10-13
**Status:** Active

**Rationale:**
- Enterprise-grade authentication with minimal setup
- Built-in user management UI
- Support for email/password, magic links, OAuth (Google, Microsoft)
- Session management and JWT handling
- Organizations and multi-tenancy support
- Better DX than building custom auth

**Implementation Notes:**
- Will integrate Clerk after UI is built
- Login/signup pages are placeholders for now
- Clerk will handle: authentication, session management, user profiles

**Alternative Considered:**
- Supabase Auth (mentioned in architecture.md)
- Custom auth with NextAuth.js

**Why Clerk over Supabase Auth:**
- Better enterprise features (organizations, SSO)
- Cleaner integration with Next.js App Router
- Built-in user management dashboard
- Better support for B2B SaaS use cases

---

## Design System

### Enterprise Minimalism

**Philosophy:** Clean, functional, fast—no bloat

**Color Palette:**
- Primary: `#64748b` (Slate) - main UI color
- Accent: `#3b82f6` (Blue) - CTAs only
- Success: `#10b981` (Green)
- Warning: `#f59e0b` (Amber)
- Error: `#ef4444` (Red)
- Muted: `#f1f5f9` (Light gray backgrounds)
- Border: `#e2e8f0`

**Typography:**
- System fonts (not custom fonts)
- 14px base font size
- Compact line height (1.5)

**UI Principles:**
- Information density over whitespace
- Tables for data (not cards)
- Minimal animation (subtle transitions only)
- Keyboard shortcuts and power-user features
- High contrast, clear hierarchy

---

## Testing Strategy

### Playwright E2E Testing

**Approach:** Test-driven UI development

**Workflow:**
1. Build UI component
2. Write Playwright test
3. Run tests in UI mode (`npm run test:e2e:ui`)
4. Get real-time visual feedback

**Test Coverage:**
- Authentication flows (login/signup)
- Agent CRUD operations
- Workflow builder interactions
- Execution log streaming
- Responsive design

---

## Component Library

### Shadcn/ui

**Rationale:**
- Copy-paste components (not npm package)
- Full control over styling
- Built on Radix UI primitives (accessible)
- Tailwind CSS based
- Matches enterprise-minimal aesthetic

**Installed Components:**
- Button
- Input
- Label

**To Add:**
- Table (for agent library)
- Dialog/Modal (for create agent)
- Badge (for status indicators)
- Tabs (for navigation)

---

## Future Integrations

### To Be Implemented After UI

1. **Clerk Authentication**
   - Sign up / Sign in
   - Session management
   - User profiles

2. **Supabase Database**
   - Agent storage
   - Execution history
   - Workspace data

3. **LangGraph**
   - Agent execution engine
   - Workflow orchestration

4. **Supabase Realtime**
   - Live execution logs
   - Real-time status updates

5. **Inngest**
   - Background job processing
   - Agent execution queue
