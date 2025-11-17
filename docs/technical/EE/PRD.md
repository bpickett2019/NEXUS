# AI CEO - Product Requirements Document

**Author:** Bailey
**Date:** 2025-11-12
**Version:** 3.0 - LangGraph + Pinecone + PostgreSQL Architecture

---

## Executive Summary

**AI CEO** is an autonomous AI agent platform that transforms how businesses operate by deploying intelligent agents that analyze, strategize, and execute business operations without human intervention. Unlike traditional automation tools that require configuration and monitoring, AI CEO operates as a true business consultant - it audits your business in the first 24 hours, identifies revenue-impacting problems, proposes solutions, and autonomously deploys specialized agents to fix them.

The platform targets non-technical business owners who care about two things: **making more money** and **saving time**. AI CEO delivers both by replacing routine employee positions (SDR, AR, customer support, collections) with AI agents that work 24/7 at a fraction of the cost - transforming a $50k/year employee into a $99/month agent.

Built on **Ubuntu 22.04 LTS foundation** (AI CEO OS), each agent runs in a dedicated Wayland desktop environment with full application access. This OS-first approach provides total control—no browser limitations, no CAPTCHAs, no rate limits. Agents can use Firefox, Chromium, desktop apps (QuickBooks, Excel, Outlook), communication tools (Slack, Zoom, Teams), and even legacy systems (AS400, mainframes). If a human can do it on a desktop, AI CEO agents can do it - making the platform universally compatible and impossible to block.

### What Makes This Special

**The Strategic AI CEO Brain:** Unlike competitors like Warmwind that show you VM views of agents executing tasks, AI CEO provides the *intelligence layer* - a proactive business consultant that predicts problems, identifies opportunities, orchestrates agents, and reports business outcomes. It's the difference between showing someone driving a car versus having a chauffeur who knows where to go.

**Collective Intelligence Network:** AI CEO creates a compounding moat through cross-platform learning. While competitors test with n=1 (single company data), AI CEO learns from n=thousands across the entire platform. An agent learns "Tuesday 9am emails get 45% better response rates" from analyzing 10,000 businesses, making every user's agents smarter from day one. More users = smarter agents = more value = network effects that cannot be replicated.

**Trust Through Phased Autonomy:** Starting with Request → Approve → Execute (Months 1-6), evolving to Selective Auto-Execute (Months 6-12), and scaling to Execute → Report → Override (Year 2+). Trust is earned, not assumed - the AI learns user preferences and risk tolerance over time.

**Self-Learning Agents with Reinforcement Learning:** Agents don't just execute - they experiment, learn, and improve autonomously. Using 80/20 proven/experimental balance, agents discover tactics humans would never think of, continuously optimizing for revenue and efficiency without manual intervention.

---

## Project Classification

**Technical Type:** SaaS B2B Platform with AI Agent Orchestration
**Domain:** AI/Business Automation (General)
**Complexity:** High

This is a sophisticated **SaaS B2B platform** that combines multiple technical dimensions:

- **Custom Linux OS (AI CEO OS):** Ultra-minimal Arch-based distribution with KWin + Wayland + Flatpak for application delivery
- **AI Agent Platform:** Orchestrates intelligent agents using multi-model vision system (Qwen2.5-VL-72B + ScreenAI-5B), planning LLM (Llama 3.3 70B), and reinforcement learning
- **Desktop Automation System:** Full OS-level control via Wayland protocols + ydotool input + grim screenshots, enabling automation of ANY application
- **Web Dashboard with VNC Streaming:** Users access agent desktops via browser through wayvnc + noVNC web client
- **Orchestration Engine:** LangGraph coordinates multi-agent workflows and task execution across vision, planning, and action layers
- **Machine Learning Infrastructure:** Collective intelligence network with cross-platform learning and continuous improvement

**Market Position:** Targets non-technical business owners who need autonomous business operations, positioning as employee replacement rather than software tool ($50k/year → $99-999/month value proposition).

---

## Success Criteria

Success for AI CEO is measured by **demonstrable business impact** for users and **network effects** for the platform:

### User Success Metrics

**Primary (What Business Owners Care About):**
1. **Revenue Impact:** Users can quantify money made or saved by AI agents
   - "Agent recovered $3,200 in outstanding invoices"
   - "Lead follow-up agent added $15k to pipeline this week"
   - Target: Average user sees positive ROI within first week

2. **Time Savings:** Measurable hours freed up from routine operations
   - "Collections agent saved 8 hours this week"
   - Target: Average user saves 10+ hours/week by Month 3

3. **Employee Replacement ROI:** Clear cost comparison
   - "$50k/year SDR position → $99-999/month agent"
   - Target: 93-98% cost savings vs. human employee ($3,588-11,988/year vs. $50k/year)

**Secondary (Trust & Adoption):**
4. **Autonomous Execution Rate:** Percentage of tasks executed without approval (grows over time)
   - Month 1-6: 0% (all require approval)
   - Month 6-12: 40-60% (low-risk auto-execute)
   - Year 2+: 80%+ (full autonomy with oversight)

5. **Agent Success Rate:** Tasks completed successfully without human intervention
   - Target: 95%+ success rate by Month 3

### Platform Success Metrics

**Network Effects (The Moat):**
1. **Collective Intelligence Improvement:** Agents get smarter as platform grows
   - Measure: Agent performance improvement rate vs. number of platform users
   - Target: 10% performance improvement per 100 new users

2. **Learning Velocity:** Speed of pattern discovery across user base
   - "Tuesday 9am emails" discovered after 1,000 sends vs. 10,000 sends individually
   - Target: 10x faster learning than single-company testing

**Business Metrics**

1. **User Retention:** Monthly retention rate
   - Target: 95%+ retention (once agents prove ROI, users won't leave)

2. **Expansion Revenue:** Users deploying more agents over time
   - Target: Average user grows from 1 agent (Month 1) to 5+ agents (Month 12)

3. **Word-of-Mouth Growth:** Viral coefficient
   - Target: 30%+ of new users from referrals by Month 6

4. **Time to Value:** Speed from signup to first measurable business impact
   - Target: First agent deployed and showing results within 48 hours

**The Ultimate Success Metric:**
User wakes up to message: "Revenue up 12% this week. Fixed 3 issues proactively. Awaiting your input on 1 strategic decision." - Business runs autonomously with human providing only strategic direction.

---

## Product Scope

### Core Technical Architecture (Foundation for All Phases)

**AI CEO OS - Custom Linux Distribution:**
- **Base System:** Ubuntu 22.04 LTS with KWin window manager + Wayland display protocol
- **Desktop Environment:** Plasma Desktop (minimal config) for familiar user experience when viewing via VNC
- **Application Delivery:** Flatpak for on-demand installation of 18,000+ apps (Firefox, Chromium, Slack, Teams, Zoom, QuickBooks, LibreOffice, etc.)
- **Automation Stack:**
  - **wayvnc:** VNC server for Wayland (enables browser-based desktop viewing)
  - **ydotool:** Wayland-compatible input injection (keyboard + mouse automation)
  - **grim + slurp:** Wayland screenshot capture for vision model input
  - **KWin scripts:** Window management automation (positioning, focus, layouts)
- **Deployment:** Runs in tenant VMs (Hetzner CCX33) accessible via web dashboard with embedded noVNC client
- **Security:** Per-tenant isolation, encrypted storage, no GPU passthrough (models run on separate GPU servers)

**3-Layer Intelligence Architecture:**

**Layer 1: Strategic Brain (Claude Sonnet 4 API - Text Only)**
- **Purpose:** McKinsey-level business analysis, problem identification, strategic decision-making
- **Technology:** Anthropic Claude Sonnet 4 via API
- **Input:** Business data from QuickBooks, Gmail, CRM (text-only, no vision)
- **Output:** Strategic recommendations, automation priorities, business insights
- **Performance:** 500ms average latency, 40-80 tokens/sec
- **Cost:** $3.00/M input tokens, $15.00/M output tokens = ~$3.83/agent/month
- **Why Claude:** Best-in-class reasoning for business analysis, maintained by Anthropic, no GPU infrastructure needed
- **Example:** "Analyzed QuickBooks: $47K overdue invoices. Priority: Acme Corp ($15K, 67 days). Recommend: friendly email today, phone escalation in 3 days."

**Layer 2: Vision & Execution (Qwen2.5-VL-7B + OmniParser - Self-Hosted)**
- **OmniParser (Microsoft Research):** Screen parsing specialist
  - Fast UI element detection with bounding boxes
  - Labels buttons, inputs, dropdowns, etc.
  - Runs on CPU (no GPU needed)
  - Creates structured screen representation
  - ~10ms per parse
- **Qwen2.5-VL-7B (Alibaba):** Vision-language model for action prediction & verification
  - Tactical execution: "Given this screen state and goal, click the Post button"
  - Action verification: "Did the form submit successfully?"
  - Workflow planning: Break high-level goals into UI action sequences
  - Deployment: vLLM on Hetzner L40S GPUs (self-hosted)
  - Performance: 200ms latency with vLLM batching (40-60 agents per GPU)
  - Cost: $190/month per GPU server, supports 50 agents = $3.80/agent/month
- **Data Flow:** OmniParser parses screen → Qwen2.5-VL predicts action → Execute → OmniParser + Qwen verify success
- **Why This Stack:**
  - Self-hosted = full privacy control (screenshots never leave infrastructure)
  - Qwen2.5-VL handles both vision AND planning (no separate planning LLM needed)
  - vLLM batching makes self-hosting economical at scale
  - Total cost: $3.80/agent vs $24/agent with API approach (84% savings)

**Orchestration Engine (LangGraph):**
- **Strategic → Tactical Loop:** Claude Sonnet 4 analyzes business state → Identifies priorities → Qwen2.5-VL executes actions → Reports outcomes
- **Multi-Agent Coordination:** Resource locking, collision prevention, context sharing across agents
- **Error Recovery:** OmniParser + Qwen2.5-VL detects failures, Qwen adjusts strategy, Claude escalates if needed
- **Continuous Learning:** Action success/failure stored in Pinecone, collective intelligence improves all agents

**Intelligence Architecture (The AI CEO Brain):**

The system operates across **3 streamlined layers** that transform business strategy into UI execution:

**Layer 1: Strategic Brain (Claude Sonnet 4)**
- **Purpose:** McKinsey-level business analysis - identify problems, prioritize actions, suggest automations
- **Technology:** Claude Sonnet 4 API (text-only, no vision) + MCP data connectors (QuickBooks, Gmail, CRM)
- **Input:** Business state (invoices, emails, customer data, metrics)
- **Output:** Strategic recommendations with business justification
- **Example:** "Analyzed your QuickBooks: $47K in overdue invoices detected. Top priority: Acme Corp ($15K, 67 days overdue, high lifetime value). Recommended action: Send friendly payment reminder today. If no response in 3 days, escalate to phone call. Success probability: 85% based on similar customer patterns."
- **Conversation Mode:** Users can chat with AI CEO for strategic insights ("What should I focus on today?" / "Why did you suggest that automation?")
- **Cost:** ~$3.83/agent/month for strategic analysis + conversations

**Layer 2: Tactical Execution (Qwen2.5-VL-7B + OmniParser)**
- **Purpose:** Execute strategic plans through vision-guided automation
- **Technology:**
  - OmniParser: Fast screen parsing (CPU, ~10ms)
  - Qwen2.5-VL-7B: Vision-language model for action prediction (GPU via vLLM, ~200ms)
  - LangGraph: Workflow orchestration
  - Pinecone: Collective intelligence - successful patterns from 1000+ businesses
- **Input:** Strategic goal from Claude ("collect payment from Acme Corp")
- **Process:**
  1. Query Pinecone: "How do other agents collect payments successfully?" (RAG retrieval)
  2. Retrieve proven workflow: [query_invoice → draft_email → send → log_activity]
  3. For each step, execute with vision guidance:
     - OmniParser: Parse current screen state
     - Qwen2.5-VL: "Given this screen, what's the next action to query invoice?"
     - Execute action (ydotool click/type)
     - Verify success (OmniParser + Qwen2.5-VL)
- **Output:** Completed workflow + results reported back to Claude
- **Learning:** Successful actions embedded in Pinecone, improving all future agents
- **Cost:** ~$3.80/agent/month for vision inference

**Layer 3: Application Knowledge (Pinecone Collective Intelligence)**
- **Purpose:** Store learned patterns: "How to navigate QuickBooks", "Best time to send emails", "Successful collection workflows"
- **Technology:** Pinecone vector database with semantic search
- **Storage:**
  - Action patterns: "Click Customers → Customer Center → Search → Select Invoice" (UI navigation)
  - Workflow templates: "Friendly collections email → 45% response rate for high-value customers" (proven tactics)
  - Timing insights: "Tuesday 9am emails get 23% better open rates" (collective learning from 10,000+ sends)
- **RAG Integration:** Before executing any task, Qwen2.5-VL queries Pinecone for similar successful patterns
- **Network Effects:** More users = more patterns = smarter agents = compounding moat
- **Privacy:** Patterns are anonymized (no customer PII), only tactical knowledge shared

**Complete Flow Example:**

```
USER GOAL: "Help me collect overdue payments"

↓ Layer 1: Business Intelligence
→ Analyzes overdue invoices, customer history, payment patterns
→ Output: "Acme Corp: $15K overdue 45 days, high-value customer, friendly reminder recommended"

↓ Layer 2: Task Decomposition (LangGraph + Pinecone)
→ Queries Pinecone: "successful collections workflows for high-value customers"
→ RAG retrieves proven template from collective intelligence
→ Output: [query_invoice, draft_email, send_email, log_crm]

↓ Layer 3: Application Knowledge (Pinecone + PostgreSQL)
→ Queries Pinecone: "QuickBooks invoice retrieval navigation"
→ Retrieves: "Customers → Customer Center → Search → Invoices"
→ Queries Pinecone: "Gmail compose with attachment"
→ Retrieves: "Click Compose → Fill fields → Attach PDF → Send"

↓ Layer 4: Vision + Execution
→ Screenshot QuickBooks → Find "Customers" button → Click (x,y) → Verify menu opened
→ Screenshot Gmail → Find "Compose" → Click → Type email → Attach invoice PDF → Send
```

**Why This Layered Architecture:**
- **User doesn't specify steps** - System figures out HOW from high-level WHAT
- **Learns from all users** - Workflow at Acme Corp improves agent for XYZ Industries via Pinecone embeddings
- **Adapts to changes** - If QuickBooks UI updates, Layer 4 vision handles it without retraining
- **Handles novel scenarios** - No workflow template? Layer 2 uses LLM reasoning to improvise

**Agent Coordination & Memory Infrastructure:**
- **LangGraph Orchestration:** Multi-agent workflows, state machines, handoff coordination, error recovery
- **Pinecone Agent Memory:** Action history embeddings, learned patterns, collective intelligence, RAG-powered context retrieval
- **PostgreSQL Structured Data:** Tenants, agents, tasks, business problems, metrics, audit logs
- **Redis Real-Time State (Optional):** Coordination locks, active handoffs, live dashboard updates
- **Data Flow:** Task created → LangGraph workflow triggered → Agent queries Pinecone for context → Executes with full history → Writes action to Pinecone + updates PostgreSQL
- **CEO Dashboard:** Reads metrics from PostgreSQL, enriched with Pinecone insights via RAG queries
- **Collective Intelligence:** Anonymized action embeddings shared across tenants in Pinecone, vector similarity discovers patterns (e.g., "Tuesday 9am emails")
- **Why This Stack:** Purpose-built for agent coordination with semantic memory, no forcing business concepts into developer tools

**Three Automation Paths (Universal Coverage):**

AI CEO uses intelligent routing across three automation methods to achieve 100% application coverage:

**Path 1: Web Automation (Fast Path)**
- **Technology:** Playwright + Browser-Use
- **Target:** Modern web applications (Gmail, Salesforce, Google Sheets, LinkedIn)
- **Method:** Semantic DOM control via DevTools Protocol
- **Performance:** 100-300ms per action, 99.5% success rate
- **Advantage:** Fast, reliable, no vision model needed for most actions

**Path 2: Desktop Automation (Universal Path)**
- **Technology:** ydotool + grim + Qwen2.5-VL + AT-SPI
- **Target:** Desktop applications (QuickBooks, LibreOffice, Slack, Teams, 18,000+ Flatpak apps)
- **Method:** Vision-guided automation with accessibility fallback
- **Performance:** 500-1500ms per action, 90-95% success rate (with verification)
- **Advantage:** Works with ANY desktop software, no API required

**Path 3: Legacy System Automation (Specialized Path)**
- **Technology:** Terminal + OCR + Qwen2.5-VL
- **Target:** Mainframes (IBM 3270, AS/400), green screens, SSH systems
- **Method:** OCR + vision-based terminal automation
- **Performance:** 1000-3000ms per action, 85-90% success rate (human-in-loop for MVP)
- **Advantage:** Automates "unautomatable" legacy systems

**Intelligent Routing Logic:**
```
Application Type → Automation Path Selection:
├─ Web app with DevTools? → Playwright (Path 1)
├─ Desktop app with AT-SPI? → Vision + Accessibility (Path 2)
├─ Terminal/SSH system? → OCR + Vision (Path 3)
└─ Unknown/proprietary? → Vision-guided + fallbacks (Path 2)
```

**Why This Matters:** While competitors like Browser-Use are limited to web apps (30% of business software), AI CEO automates EVERYTHING - web, desktop, and legacy systems. This is the key differentiator that makes AI CEO a true employee replacement.

**Desktop-First Automation Architecture:**
- **AI CEO OS Environment:** Each agent runs in dedicated Wayland desktop with full application access
  - **Web Applications:** Firefox ESR (primary), Chromium (backup) with automation via Playwright (Path 1)
  - **Desktop Applications:** QuickBooks, Excel, Outlook, LibreOffice - all accessible via Flatpak (Path 2)
  - **Communication Tools:** Slack, Discord, Teams, Zoom - installed on-demand per agent needs (Path 2)
  - **Legacy Systems:** Terminal emulators (Alacritty, Konsole) for mainframe/SSH access (Path 3)
- **Wayland Automation Stack:**
  - **Vision Input:** grim captures screenshots → ScreenAI/Qwen2.5-VL analyzes UI state
  - **Action Execution:** ydotool injects keyboard/mouse events (Wayland-compatible)
  - **Window Management:** KWin scripts handle window positioning, focus, virtual desktops
  - **Verification:** Multi-layer (pre-action, semantic anchoring, post-action) for 99.5% reliability
- **Application Management:**
  - **Flatpak Repository:** 18,000+ applications available for instant installation
  - **On-Demand Installation:** Agent requests app → Flatpak installs → agent uses immediately
  - **Isolation:** Each app runs in sandbox with controlled permissions
- **Legacy System Support:**
  - **Terminal Emulators:** Alacritty + SSH for mainframe/AS400 access
  - **OCR for Green-Screens:** Qwen2.5-VL reads text from terminal interfaces
  - **Coordinate-Based Control:** Molmo provides pixel-perfect clicking for non-accessible UIs

**Model Context Protocol (MCP) for Data Operations:**
- **Primary Use:** Backend data operations where UI automation is inefficient
  - Large dataset queries (CRM exports, analytics data, bulk operations)
  - API-based integrations when available (email via IMAP, file storage, databases)
  - Privacy-preserving data flows between systems
- **Deployment in AI CEO OS:** MCP servers run as systemd services within agent VM
  - Each agent has isolated MCP server instance
  - File system access controlled via AppArmor profiles
  - Network access limited to approved API endpoints
- **Privacy-Preserving Data Flow:** Sensitive data tokenized, never exposed to models while flowing between systems
  - Customer PII, financial data, credentials handled via MCP without model exposure
  - Data transformations at edge (filter 10k rows → 5 before model sees it)
  - Compliance-friendly architecture (GDPR, HIPAA compatible)
- **Progressive Enhancement:** Vision models detect when MCP is more efficient than UI
  - Desktop automation works everywhere (100% coverage via vision + input injection)
  - MCP added opportunistically for 98% token efficiency on data operations
  - Hybrid approach: Desktop UI for visual tasks, MCP for data (best of both worlds)
- **Code-Based Interactions:** Agents write MCP code for data operations enabling:
  - 98%+ token efficiency (150k → 2k tokens like Anthropic's example)
  - Reusable data transformation skills
  - State persistence across operations
- **Secure Execution Environment:** Sandboxed code execution with resource limits, monitoring, and audit logging

**Data Architecture (PostgreSQL + Pinecone + Redis):**

**PostgreSQL Schema (Structured Data):**

**Week 1 MVP Tables (Core 4):**
```sql
-- Tenants: User accounts and subscription management
CREATE TABLE tenants (
  id UUID PRIMARY KEY,
  name TEXT NOT NULL,
  tier TEXT CHECK (tier IN ('starter', 'professional', 'enterprise')),
  agents_count INT DEFAULT 0,
  subscription_status TEXT CHECK (subscription_status IN ('active', 'trial', 'cancelled')),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Agents: AI workforce registry
CREATE TABLE agents (
  id UUID PRIMARY KEY,
  tenant_id UUID REFERENCES tenants(id),
  type TEXT NOT NULL, -- 'customer_support', 'lead_followup', 'collections', etc.
  status TEXT CHECK (status IN ('active', 'paused', 'failed')),
  platform TEXT, -- 'GHL', 'Salesforce', 'QuickBooks', etc.
  success_rate FLOAT,
  revenue_impact FLOAT,
  last_execution TIMESTAMP,
  vm_id TEXT, -- AI CEO OS VM identifier
  config JSONB, -- Agent-specific configuration
  created_at TIMESTAMP DEFAULT NOW()
);

-- Tasks: Work queue and execution tracking
CREATE TABLE tasks (
  id UUID PRIMARY KEY,
  tenant_id UUID REFERENCES tenants(id),
  agent_id UUID REFERENCES agents(id),
  status TEXT CHECK (status IN ('pending', 'in_progress', 'completed', 'failed')),
  milestone TEXT,
  target_resource TEXT, -- Customer ID, invoice number, etc.
  execution_time INT, -- seconds
  context JSONB, -- Task-specific data
  created_at TIMESTAMP DEFAULT NOW(),
  completed_at TIMESTAMP
);

-- Business Problems: Issues AI CEO detects and fixes
CREATE TABLE business_problems (
  id UUID PRIMARY KEY,
  tenant_id UUID REFERENCES tenants(id),
  severity TEXT CHECK (severity IN ('critical', 'high', 'medium', 'low')),
  financial_impact FLOAT, -- $/month
  status TEXT CHECK (status IN ('detected', 'fixing', 'resolved')),
  detection_method TEXT,
  description TEXT,
  detected_at TIMESTAMP DEFAULT NOW(),
  resolved_at TIMESTAMP
);
```

**Week 2-3 Tables (Coordination & Metrics):**
```sql
-- Agent Coordination: Handoffs and collision prevention
CREATE TABLE agent_coordination (
  id UUID PRIMARY KEY,
  task_id UUID REFERENCES tasks(id),
  from_agent_id UUID REFERENCES agents(id),
  to_agent_id UUID REFERENCES agents(id),
  handoff_reason TEXT,
  pinecone_query TEXT, -- Query used to retrieve context
  status TEXT CHECK (status IN ('initiated', 'in_progress', 'completed')),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Business Metrics: Money tracking with agent attribution
CREATE TABLE business_metrics (
  id UUID PRIMARY KEY,
  tenant_id UUID REFERENCES tenants(id),
  agent_id UUID REFERENCES agents(id),
  metric_type TEXT NOT NULL, -- 'revenue_made', 'time_saved', 'cost_spent'
  amount FLOAT,
  recorded_at TIMESTAMP DEFAULT NOW()
);

-- Team Members: Role-based access control
CREATE TABLE team_members (
  id UUID PRIMARY KEY,
  tenant_id UUID REFERENCES tenants(id),
  email TEXT NOT NULL,
  role TEXT CHECK (role IN ('owner', 'admin', 'manager', 'viewer')),
  approval_authority JSONB, -- Which action types they can approve
  created_at TIMESTAMP DEFAULT NOW()
);
```

**Pinecone Vector Storage (Agent Memory & Patterns):**

**Action History Embeddings:**
- Every agent action embedded as vector: "Sent follow-up email to lead John about pricing at 9am Tuesday, lead responded positively within 2 hours"
- Metadata: `{agent_id, tenant_id, action_type, timestamp, success, platform, outcome}`
- Namespace: `action-history` (filtered by tenant_id for isolation)

**Learned Pattern Embeddings:**
- Successful workflows: "Collections email friendly tone → 45% response rate for high-value customers"
- Application navigation: "QuickBooks invoice export: File → Export → Choose format → Save location"
- Timing patterns: "Tuesday 9am emails get 45% better open rates than Friday afternoon"
- Metadata: `{pattern_type, success_rate, usage_count, platforms, anonymized: true}`
- Namespace: `collective-intelligence` (cross-tenant learning)

**Customer Interaction Context:**
- Customer history: "Previous interactions with Acme Corp: 3 emails, 1 payment collected, friendly relationship"
- Metadata: `{tenant_id, customer_id, interaction_type, sentiment, outcome}`
- Namespace: `customer-context` (tenant-isolated)

**Redis Cache (Real-Time Coordination - Optional Week 3+):**
- Coordination locks: `lock:task:{task_id}` → `{agent_id, expires_at}`
- Active handoffs: `handoff:{task_id}` → `{from_agent, to_agent, context_keys}`
- Live agent status: `agent:{agent_id}:status` → `{current_task, last_heartbeat}`

**Data Flow Architecture:**
1. **Problem Detection:** AI CEO analyzes business data → Creates `business_problem` in PostgreSQL
2. **Agent Deployment:** LangGraph reads problem → Provisions VM → Deploys agent → Updates `agents` table
3. **Context Retrieval:** Agent queries Pinecone for relevant history → RAG returns similar past actions + learned patterns
4. **Task Execution:**
   - Agent receives task from PostgreSQL queue
   - Queries Pinecone: "How to handle this scenario?"
   - grim captures screenshot → Vision model analyzes → Llama plans action
   - ydotool executes → Verify via screenshot
   - Writes action embedding to Pinecone + updates `tasks` table status
5. **Pattern Learning:** Successful action → Embedded in Pinecone `collective-intelligence` namespace → Available to all users
6. **Handoff Coordination:**
   - Agent A completes work → Creates `agent_coordination` record in PostgreSQL
   - Agent B queries Pinecone with context from handoff reason → Retrieves full customer history
   - LangGraph orchestrates state transition
7. **Dashboard Updates:** CEO Dashboard queries PostgreSQL for metrics + Pinecone for insights → Real-time display
8. **Collective Intelligence:** New agent queries Pinecone → Vector similarity returns proven tactics from 1000+ businesses

### MVP - Minimum Viable Product

**Core Concept:** One-button deployment of intelligent agents running in AI CEO OS (custom Linux) that demonstrate immediate business value using desktop + web automation, with MCP for data operations.

**Phase 1 - Tonight's Demo (Week 1):**

1. **Dual Agent Demo - Web + Desktop Automation**

   **Part A: GHL Lead Follow-Up (Web Automation in AI CEO OS)**
   - Ultra-simple interface: "START" button in web dashboard
   - Agent runs in dedicated VM with AI CEO OS
   - **Vision Models:** ScreenAI/Qwen2.5-VL for UI analysis, reading screens, verifying actions
   - **Planning LLM:** Llama 3.3 70B breaks down "follow up with leads" into executable steps
   - **Web Automation:** Firefox + Playwright running IN the OS to control GHL
   - **Data Integration:** Agent registered in PostgreSQL, task milestones tracked in real-time, actions embedded in Pinecone for learning
   - Agent workflow:
     - Opens Firefox via Flatpak
     - grim captures screenshot → ScreenAI reads GHL interface and identifies lead list
     - Agent queries Pinecone: "successful lead follow-up tactics" → RAG retrieves proven patterns
     - Llama 3.3 determines follow-up strategy per lead using retrieved context
     - Playwright executes browser actions (login, navigate, compose, send)
     - ydotool handles any non-browser UI elements
     - Task status updated in PostgreSQL: "started", "email_sent", "completed"
     - Action embedded in Pinecone: "Sent follow-up email to lead X with subject Y, result: opened"
     - grim captures verification screenshot → ScreenAI verifies success
     - User watches live via VNC in dashboard
     - If bulk data needed: MCP for efficient data queries

   **Part B: Desktop Application Automation (Competitive Differentiator)**
   - **Demo Target:** LibreOffice Calc OR QuickBooks Desktop OR legacy terminal (AS400)
   - **Automation Task Examples:**
     - **LibreOffice Calc:** "Export lead data from GHL → Open Calc via Flatpak → Create pivot table → Save report"
     - **QuickBooks Desktop:** "Export invoice data → Update accounts receivable → Generate aging report"
     - **Terminal Emulator (AS400/Green Screen):** "Open Alacritty → SSH to legacy ERP → Query inventory → Export to CSV"
   - **Technology Stack:**
     - Flatpak installs app on-demand (LibreOffice, QuickBooks if available)
     - grim captures desktop UI screenshot
     - ScreenAI/Qwen2.5-VL reads UI visually (no accessibility APIs needed)
     - Llama 3.3 determines click coordinates, keyboard inputs
     - ydotool executes actions (Wayland-compatible input injection)
     - KWin manages windows (positioning, focus, virtual desktops)
     - grim verifies success via screenshot comparison
   - **Why This Matters:**
     - Proves "automate ANYTHING with a screen" value prop
     - Shows Pinecone pattern learning and PostgreSQL task tracking in action
     - Competitive moat: Browser-only platforms can't do this
     - Enterprise appeal: "You can automate our LibreOffice workflows AND 1980s mainframe? No one else can."
   - **Data Integration:**
     - Pattern embedded in Pinecone: "LibreOffice Calc pivot table creation via File → Insert → Pivot Table"
     - Metadata includes: app_name, wayland_coordinates, kwin_window_rules, success_rate
     - Task milestones in PostgreSQL: "desktop_app_opened", "data_entered", "export_completed"
     - Pattern available for reuse: Next agent queries Pinecone for "LibreOffice automation" → retrieves learned workflow

   - **Visual Demo Flow:**
     1. User watches live via VNC: Firefox (GHL) on left, LibreOffice on right in KWin layout
     2. Agent switches between both: "Exporting 10 leads from GHL... Opening LibreOffice Calc... Creating report... Done!"
     3. grim + ScreenAI shows visual verification for both (web screenshots + desktop screenshots)
     4. Dashboard updates: "Web task: 10 emails sent | Desktop task: Report generated"
   - Simple dashboard: Revenue Impact, Today's Task, Agent Status, VNC Viewer, GO LIVE button (data from PostgreSQL metrics + Pinecone insights)

2. **Wayland Desktop Automation Infrastructure**
   - Core automation stack running in AI CEO OS:
     - Firefox ESR + Playwright for web automation
     - Flatpak for on-demand app installation (18,000+ apps)
     - grim for Wayland screenshot capture
     - ydotool for Wayland-compatible input injection
     - KWin scripts for window management
     - wayvnc for VNC streaming to users
   - ScreenAI for fast UI verification (<200ms)
   - Qwen2.5-VL for complex reasoning (documents, charts)
   - Llama 3.3 70B for strategic planning and error recovery
   - Works with ANY application (web, desktop, terminal) - 100% coverage

3. **Multi-Model Workflow Validation**
   - ScreenAI + Qwen2.5-VL + Llama 3.3 collaboration working smoothly
   - Task decomposition: Llama 3.3 breaks complex goals into steps
   - Visual verification: ScreenAI confirms each step succeeded in <200ms
   - Error recovery: Qwen2.5-VL detects failures, Llama 3.3 adjusts strategy
   - Efficiency: Desktop automation + selective MCP for data operations
   - VNC transparency: Users watch agents work in real-time

4. **Privacy-Preserving Architecture**
   - **Sensitive Data Tokenization:** PII, credentials, financial data never exposed to models
     - Vision models see masked versions: "Email sent to [CUSTOMER_ID_123]" not actual customer email
     - Llama 3.3 reasons with tokens, not raw sensitive data
   - **MCP for Secure Data Handling:** When bulk data operations needed:
     - MCP code filters/transforms data at edge before model sees it
     - "10,000 customer records" → "5 high-value leads matching criteria"
     - Models never see full sensitive datasets
   - **VM Isolation:** Each tenant runs in dedicated Hetzner VM with AI CEO OS
     - No cloud transmission of sensitive UI screenshots (processed within VM)
     - Agent actions stay within tenant's VM boundary
     - Wayland provides better security than X11's shared memory model
   - **Compliance-Ready:** Architecture supports GDPR, HIPAA, SOC 2 requirements
     - Audit logs of all data access
     - Data retention policies
     - Right-to-deletion support

5. **Secure Execution Environment**
   - Each agent VM runs AI CEO OS with AppArmor profiles
   - Sandboxed Python/Node.js runtime for MCP code execution
   - Resource limits (CPU, memory, network) enforced by VM
   - Monitoring and audit logging of all code execution
   - Kill switch for runaway processes
   - Per-tenant isolation: Each user gets dedicated VM with encrypted storage

6. **Data Infrastructure MVP Setup (Week 1)**
   - Set up PostgreSQL database with schema (tenants, agents, tasks, business_problems, metrics)
   - Configure Pinecone index with namespaces (action-history, collective-intelligence, customer-context)
   - Build Python SDK wrappers for PostgreSQL queries and Pinecone embedding/retrieval
   - Implement LangGraph orchestration for agent workflows and handoffs
   - Test end-to-end: Create tenant → Deploy agent → Track task → Embed action → Query patterns → Update dashboard
   - Validate data flow: LangGraph triggers agent deployment, agents write to PostgreSQL + Pinecone, dashboard displays insights

**Phase 2 - First Production Release (Weeks 2-4):**

1. **CEO Dashboard (Killer Differentiator)**
   - **Money Metrics:** Spent Today, Made Today, Net Profit (with trend indicators) - sourced from PostgreSQL business_metrics table
   - **Today's Focus:** Current bottleneck + AI CEO's plan + expected impact - sourced from PostgreSQL business_problems table
   - **AI Workforce Summary:** 5-7 active agents with performance snapshots - sourced from PostgreSQL agents table
   - **Strategic Decisions Queue:** Items requiring owner approval with visual previews (vLLM screenshots of what agent will do)
   - **Pinecone Insights Widget:** "Learned patterns this week: Tuesday emails +45% opens, friendly collection tone +30% response"
   - Push notifications (Slack/SMS/Email) for critical updates - triggered by PostgreSQL + LangGraph events
   - Privacy-safe: All displayed data tokenized, no raw PII shown
   - **Architecture:** Dashboard queries PostgreSQL for metrics + Pinecone for collective intelligence insights

2. **Universal Platform Support via Desktop OS + Selective MCP**
   - **Desktop-First Strategy:** AI CEO OS with Firefox + Flatpak apps works with 100% of platforms immediately
   - **MCP for Data Operations:** When efficient for bulk data queries, analytics, large dataset operations
   - **Supported Platforms (All via desktop automation, MCP where beneficial):**
     - Email: Firefox for Gmail/Outlook web, Thunderbird desktop, MCP for IMAP bulk operations
     - CRM: Firefox for Salesforce/HubSpot/Pipedrive/GoHighLevel/Zoho web access + MCP hybrid
     - Communication: Slack (Flatpak), Discord (Flatpak), Firefox for Teams web + MCP for history
     - File storage: Firefox for Drive/Dropbox/OneDrive + MCP for bulk queries
     - Legacy web systems: Firefox for custom internal tools + vision model for old interfaces
   - **Desktop Application Support:**
     - Flatpak delivers 18,000+ apps (LibreOffice, QuickBooks, VS Code, etc.)
     - ScreenAI/Qwen2.5-VL reads desktop app UIs (even non-accessible interfaces)
     - ydotool provides Wayland input injection (keyboard + mouse automation)
     - KWin handles app launching, window management, virtual desktops
     - grim captures screenshots for vision model verification
     - Privacy-preserved: Screenshots processed within tenant VM, never leave unless user opts in

3. **Essential Agent Types** (Auto-deployed by AI CEO based on business audit):
   - **Lead Follow-Up Agent:** Email outreach via Firefox, CRM updates, personalization
   - **Collections Agent:** Invoice tracking via desktop apps/Firefox, payment reminder automation
   - **Customer Support Agent:** Ticket triage via web/desktop apps, common issue resolution
   - **Competitive Intelligence Agent:** Monitor competitor sites (Firefox + vision model analysis)
   - **Data Entry Agent:** Legacy system data migration (vision reads old UI, desktop writes to new system)

4. **Approval Workflow (Trust Building - Months 1-6)**
   - Request → Approve → Execute flow for ALL actions
   - **Visual Action Preview:** ScreenAI/Qwen2.5-VL shows screenshot of what agent will do
   - Browser automation preview: "Agent will navigate to CRM, update 47 leads, send emails..."
   - Batch approval: "Approve all similar actions for next 7 days"
   - Complete audit log with privacy-safe action history (tokenized sensitive data)

5. **Business Audit via Browser + Selective MCP**
   - AI CEO connects to tools via browser automation (read-only mode initially):
     - Email (browser login) - analyze patterns, response times
     - CRM (browser access) - lead conversion rates, sales pipeline health
     - Calendar (browser) - time allocation analysis
     - Banking/accounting (browser if available) - cash flow, revenue patterns
   - vLLM reads dashboards visually and extracts insights
   - MCP used for bulk data queries when needed (privacy-preserving aggregations)
   - Identifies top 3-5 problems costing money/time
   - Presents prioritized recommendations with ROI estimates

### Growth Features (Post-MVP)

**Phase 3 - Collective Intelligence + Self-Learning (Months 2-3):**

1. **Pinecone Pattern Catalog (Collective Intelligence Foundation)**
   - **Action Embeddings:** Successful automation sequences embedded in Pinecone `collective-intelligence` namespace
   - **MCP-Powered Skill Library:** Successful MCP code embedded with descriptions for RAG retrieval
   - "Send personalized email in GHL" → Pinecone vector with metadata: action_sequence, success_rate, usage_count
   - Skills improve over time with collective learning from all platform users via vector similarity
   - **Cross-Tenant Learning:** Anonymized patterns shared (embeddings + metadata only, never raw tenant data)
   - **Pattern Discovery:** Agent discovers "Tuesday 9am emails get 45% better opens" → Embedded in Pinecone → Vector similarity surfaces to all agents
   - Skill marketplace: Agents query Pinecone via RAG before executing tasks, retrieve top-k similar successful actions
   - vLLM validates skill execution visually
   - **Network Effects:** More users = more embeddings = better RAG retrieval = smarter agents for everyone

2. **Single-Company A/B Testing with RL**
   - **Experiment tracking in PostgreSQL:** Track variants, results, winner selection per tenant
   - Agents experiment with 80/20 proven/experimental balance
   - Test variations via MCP: subject lines, timing, personalization
   - vLLM measures visual outcomes (email opened, response received)
   - Reward/penalty system: Lead responds +10, unsubscribes -5
   - AZR self-play reasoning for strategy optimization
   - **Results embedded in Pinecone:** Winning experiment embedded as proven pattern, available to all tenants via RAG
   - Autonomous improvement without human intervention

3. **Cross-Platform Learning Foundation**
   - Anonymized MCP skill performance data embedded in Pinecone `collective-intelligence` namespace
   - **Vector Clustering:** Pattern detection across all platform users via semantic similarity
   - "Tuesday 9am emails get 45% better opens" discovered from 10k businesses → Cluster emerges in vector space
   - Privacy-first: Only action descriptions and outcomes embedded, never user data or PII
   - **New users benefit immediately:** Agents query Pinecone on Day 1, RAG retrieves 10,000 businesses worth of proven tactics
   - **Usage tracking:** Vector metadata tracks usage_count, success_rate updated with each retrieval

4. **Desktop App Intelligence**
   - vLLM builds visual understanding of common desktop apps
   - **Desktop Pattern Embeddings:** App-specific automation patterns in Pinecone
   - "Export from QuickBooks" → Pinecone vector with metadata: OS_controls, visual_recognition, wayland_coordinates
   - Works with apps that lack APIs or web interfaces
   - **Legacy System Patterns:** AS400, mainframe, green-screen terminal automation embedded with OCR patterns
   - vLLM visual OCR + coordinate mapping embedded as reusable, searchable patterns
   - **Competitive Moat:** "We automate ANYTHING with a screen - 2024 SaaS to 1974 mainframes"

**Phase 4 - Proactive AI CEO (Months 3-6):**

1. **Autonomous Problem Detection via Real-Time Monitoring**
   - Continuous data collection from all connected MCP servers
   - **PostgreSQL performance tracking:** Agent success_rate thresholds monitored via queries
   - Multi-model analysis: Planning LLM finds patterns, vLLM validates visually
   - "Lead conversion dropped 15%" detected from CRM MCP server → business_problem record created in PostgreSQL
   - AI CEO writes MCP code to test 3 solutions automatically → Experiment records created in PostgreSQL
   - **LangGraph triggers RL training:** Performance drop event → auto-remediation workflow
   - Reports: "Fixed. Conversion restored. Used winning variant." → business_problem status updated to 'resolved'

2. **Predictive Goal Achievement**
   - Owner sets target: "$100k next month"
   - AI CEO queries all MCP servers for current trajectory data
   - Planning LLM analyzes: "Current pace = $65k, $35k shortfall"
   - Autonomously writes and executes MCP code for gap-closing agents:
     - Outreach agent (email MCP server + CRM)
     - Conversion optimization (A/B testing via MCP)
     - Cold lead reactivation (CRM query + email execution)
   - Daily progress reports with strategy adjustments

3. **Opportunity Identification**
   - vLLM monitors competitor websites visually (screenshots + analysis)
   - Planning LLM identifies market changes: "Competitor raised prices 20%"
   - AI CEO writes MCP code to extract competitor customers (if data available)
   - Spawns opportunistic email campaign via MCP
   - Proactive revenue generation, not just efficiency

4. **Multi-Platform Workflow Creation**
   - AI CEO writes complex MCP code spanning multiple systems
   - Example workflow (all via MCP):
     - LinkedIn scrape → Apollo enrichment → Gmail outreach →
     - Notion logging → Slack notification → CRM update
   - vLLM verifies each step visually
   - One agent, 6 platforms, zero manual switching
   - 98% token efficiency vs. traditional multi-step tool calls

**Phase 5 - Selective Autonomy (Months 6-12):**

1. **Risk-Based Auto-Execution with MCP**
   - Low-risk MCP operations: Auto-execute + notify
     - Send email, update CRM, create calendar event
   - Medium-risk: Auto-execute with same-day review
     - Spend <$100, contact new leads, schedule meetings
   - High-risk: Pre-approval required
     - Spend >$100, delete data, major system changes
   - AI learns user approval patterns from audit log
   - vLLM provides visual audit trail for all executions

2. **Self-Healing Dashboard**
   - Every metric linked to AI CEO's MCP-powered response plan
   - Not passive: "Conversion dropped 15%"
   - Active: "Dropped 15% + Deployed 3 MCP fixes + Recovery ETA: 72hrs"
   - Click to see: MCP code executed, vLLM visual verification, results

3. **Advanced Desktop Integration**
   - Full desktop environment automation via MCP + vLLM
   - Download, install, configure apps autonomously
   - Legacy mainframe/terminal automation:
     - vLLM reads green-screen terminals
     - Planning LLM interprets arcane commands
     - MCP executes terminal interactions
   - Screen scraping for inaccessible UIs with error recovery

### Vision (Future)

**Phase 6 - Full Autonomy (Year 2+):**

1. **Execute → Report → Override Model**
   - AI CEO executes all trusted operations autonomously
   - MCP code runs continuously, vLLM monitors visually
   - Daily executive summary with visual highlights
   - Owner can override/undo any action retroactively
   - Full business autopilot mode

2. **Strategy-Inventing Agents**
   - Agents write novel MCP code combining tools in creative ways
   - Planning LLM generates hypotheses, vLLM validates outcomes
   - Evolution example:
     - Start: "Send follow-up email" (basic MCP code)
     - Evolve: "Send Tuesday 9am email with personalized video thumbnail after prospect views pricing page 2x, detected via website analytics MCP + Gmail MCP integration"
   - Human sees: "Conversion up 40%" without understanding the innovation
   - MCP skill library accumulates increasingly sophisticated patterns

3. **Universal Platform Mastery**
   - vLLM + MCP handle ANY software:
     - Modern SaaS (MCP APIs)
     - Legacy desktop apps (vLLM vision + OS MCP)
     - Terminal systems (vLLM text recognition)
     - Custom internal tools (browser automation + MCP hybrid)
   - No platform left behind - if humans can use it, agents can master it

4. **Trillion-Dollar Enterprise Orchestration**
   - Multi-agent MCP workflows managing entire departments
   - Sales agents → Operations agents → Finance agents
   - Complex cross-system transactions executed flawlessly
   - vLLM provides visual oversight across all operations
   - Owner role: Strategic vision only, zero tactical involvement

5. **MCP Ecosystem Leadership**
   - AI CEO becomes the reference platform for MCP integration
   - Contribute popular MCP servers back to community
   - Agent-discovered MCP patterns shared as best practices
   - Industry standard for AI agent automation

**Out of Scope for MVP:**
- Agent marketplace for end-users (focus on AI CEO auto-deployment)
- White-label/agency reseller program
- Mobile apps (web-first, responsive sufficient)
- Third-party developer API (MCP is the extensibility layer)
- On-premise deployment (cloud-only for network effects)
- Real-time voice interaction with agents

---

## Innovation & Novel Patterns

AI CEO introduces several breakthrough innovations that create defensible competitive advantages:

### 1. Pinecone Agent Memory System (The Intelligence Moat)

**Innovation:** Agent memory and collective intelligence powered by Pinecone vector embeddings, enabling semantic context retrieval and cross-platform learning impossible with traditional databases.

**Breakthrough:**
- **Semantic Agent Memory:** Every agent action embedded as vector, enabling "what did agents do?" queries that understand intent, not just keywords
  - Traditional: "SELECT * FROM actions WHERE customer_id = 123" (limited to exact matches)
  - Pinecone: "Similar interactions with high-value customers who were 45 days overdue" (semantic understanding)
- **Agent Handoff with Full Context:** Agent B queries Pinecone for Agent A's work via RAG, retrieves semantically relevant history
  - Handoffs include WHY decisions were made, not just WHAT was done
  - Context-aware collaboration impossible with structured databases alone
- **Cross-Tenant Pattern Discovery:** Vector similarity automatically clusters successful strategies across all users
  - "Tuesday 9am emails" pattern emerges organically from embedding space, not manual rule definition
  - New users inherit 10,000 businesses worth of tactics from day one via RAG retrieval
- **Adaptive Learning:** As platform grows, embedding space becomes richer → better RAG retrieval → smarter agents
  - Network effects compound: More users = denser vector space = better pattern matching

**Market Impact:** Competitors using traditional databases can only share structured rules ("if X then Y"). AI CEO shares semantic understanding, creating exponential learning curves impossible to replicate. The embedding space itself becomes the moat - cannot be copied without equivalent user base.

### 2. Custom Linux OS - Full-Stack Control (The Unblockable Moat)

**Innovation:** AI CEO OS - Ubuntu 22.04 LTS foundation with KWin + Wayland - provides total OS-level control that browser-only competitors cannot match. Each agent runs in a dedicated desktop environment accessible via VNC streaming.

**Breakthrough:**
- **No Browser Limitations:** Bypasses CAPTCHAs, rate limits, bot detection - agents control entire desktop, not just browser sandbox
- **Universal Application Access:** 18,000+ Flatpak apps installable on-demand (Firefox, QuickBooks, Slack, Teams, Excel, VS Code, etc.)
- **Wayland Automation Stack:** Modern, secure desktop automation via ydotool (input) + grim (screenshots) + KWin (window management)
- **Desktop + Web Hybrid:** Agents use Firefox for web tasks AND QuickBooks/Excel/Outlook for desktop tasks in same workflow
- **Legacy System Support:** Terminal emulators + SSH for mainframe/AS400 access, Qwen2.5-VL OCR reads green-screen terminals
- **VNC Streaming:** Users watch agents work in real-time via browser-embedded noVNC client
- **Progressive MCP Enhancement:** Vision models detect when MCP is more efficient, automatically optimize for 98% token savings on data operations

**Market Impact:**
- Competitors locked into browser-only (Chrome extensions, Playwright) hit walls with CAPTCHAs, desktop apps, legacy systems
- **Enterprise wins:** "You can automate our QuickBooks Desktop, AS400 mainframe, AND Salesforce web app? No one else can."
- **SMB wins:** "Finally full business automation - not just web tools, but the desktop apps I actually use"
- **Competitive Moat:** Warmwind also uses OS approach, but we add Strategic AI CEO Brain intelligence layer they lack
- AI CEO automates 2024 SaaS + 2010 desktop apps + 1974 mainframes = total addressable market expansion

### 3. Multi-Model Vision Orchestrator - Hybrid Intelligence System

**Innovation:** Intelligent routing system that selects optimal vision model based on task complexity, achieving superior accuracy at 73% lower cost:
- **ScreenAI-5B (Primary):** Fast UI specialist (200ms, 95% accuracy, $0.01/call) - handles 80% of tasks
- **Qwen2.5-VL-72B (Fallback):** Powerful reasoning (800ms, 95% accuracy, $0.08/call) - handles complex tasks
- **Molmo-7B (Experimental):** Pointing specialist (300ms, 89% accuracy, $0.02/call) - generates pixel-perfect coordinates
- **Llama 3.3 70B (Planning):** Strategic reasoning, task decomposition, error recovery, multi-agent coordination
- **AZR + Unsloth (Learning):** Self-play reasoning and reinforcement learning for continuous improvement

**Breakthrough:**
- **Intelligent Routing:** Orchestrator auto-detects task complexity and routes to optimal model
  - Simple UI tasks (buttons, forms) → ScreenAI (fast + cheap)
  - Complex reasoning (documents, charts) → Qwen2.5-VL (powerful + accurate)
  - Coordinate-based actions → Molmo (direct pixel mapping)
- **Cost Efficiency:** 73% cheaper than using Qwen2.5-VL for everything while maintaining 95%+ success rate
- **Model Superiority:** Qwen2.5-VL beats Llava-1.6 by 37% on MMMU benchmark (70.2 vs 51.1)
- **Vision → Planning → Action Loop:** Screenshot → ScreenAI/Qwen → Llama plans → ydotool executes → verify

**Competitive Moat:**
- Single-model competitors (Llava-only, GPT-4V-only) lack specialized intelligence and cost efficiency
- Browser-only competitors can't leverage pointing models (no OS-level pixel control)
- Multi-model orchestration + custom OS = compound advantage impossible to replicate

### 4. Privacy-Preserving Agent Architecture

**Innovation:** Sensitive data tokenization combined with local-first processing and MCP-based edge transformations.

**Breakthrough:**
- Models never see raw PII, credentials, or financial data
- Vision models work with masked tokens: "[CUSTOMER_ID_123]" not "john@email.com" visible in screenshots
- MCP transforms data at edge: "10k records" → "5 high-value leads" before reaching models
- **OS-Level Isolation:** Each agent VM has encrypted storage, no data leaves VM except via approved MCP endpoints
- **Wayland Security:** Modern display protocol with inherent security vs X11's attack surface
- Desktop automation stays local - no cloud transmission unless explicitly required

**Market Differentiation:** Compliance-ready architecture (GDPR, HIPAA, SOC 2) from day one. Competitors sending raw screenshots/data through cloud models face regulatory barriers and enterprise resistance. AI CEO's VM isolation + local processing = enterprise-ready security model.

### 5. LangGraph Multi-Agent Orchestration with RAG

**Innovation:** LangGraph state machines orchestrate complex multi-agent workflows while Pinecone RAG injects semantic context at every decision point, creating adaptive agent collaboration.

**Breakthrough:**
- **State-Aware Handoffs:** LangGraph manages agent lifecycle (idle → working → handing-off → completed) with explicit state transitions
  - Agent A completes → LangGraph triggers Agent B → Pinecone query retrieves full context → Agent B starts with complete history
  - Handoff state persisted in PostgreSQL, context retrieved dynamically via RAG
- **Conditional Routing:** LangGraph routes tasks to optimal agent based on:
  - Agent capabilities (from PostgreSQL registry)
  - Historical success patterns (RAG query to Pinecone: "which agent type succeeded for similar tasks?")
  - Current agent load (Redis coordination state)
- **Error Recovery with Learning:** Agent fails → LangGraph detects → Queries Pinecone: "how did other agents recover from similar failures?"
  - RAG retrieves proven recovery strategies from collective intelligence
  - Agent retries with context-informed approach, not blind retry
- **Parallel Workflows:** Multiple agents work simultaneously, LangGraph prevents collisions via coordination state
  - Agent A working on Customer X → Lock in Redis → Agent B queries different customer
  - Pinecone tracks which customers have pending interactions across all agents

**Network Effects Moat:** Competitors using simple task queues lack semantic routing. AI CEO's LangGraph + Pinecone combo creates intelligent orchestration that learns from every execution. The more agents run, the smarter routing becomes - compounding advantage impossible to replicate without equivalent orchestration sophistication.

### 6. Visual Verification Loop - Wayland Screenshot-Based Closed-Loop Control

**Innovation:** Every agent action validated visually via Wayland screenshots → ScreenAI analysis, creating self-correcting autonomous systems.

**Breakthrough:**
- Agent executes action via ydotool (click/type) or opens app via Flatpak
- grim captures Wayland screenshot immediately after action
- ScreenAI analyzes screenshot in <200ms → verifies success or detects failure
- If verification fails, Llama 3.3 Planning LLM adjusts strategy automatically
- **VNC Transparency:** Users watch live via browser-embedded VNC viewer
- Creates reliability impossible with blind API calls or unverified automation

**Trust Building:** Users see visual proof of agent success (Warmwind-style transparency via VNC) while maintaining strategic intelligence layer (AI CEO Brain). Competitors relying on API responses alone cannot provide same confidence. Users can literally watch their agent working in real-time through web dashboard.

### 7. Phased Autonomy with AI-Learned Risk Tolerance

**Innovation:** System learns user risk tolerance over time, automatically increasing autonomy as trust builds.

**Breakthrough:**
- Months 1-6: Request → Approve → Execute (system analyzes approval patterns)
- AI detects: "User always approves email sends to existing leads"
- Months 6-12: Auto-execute low-risk, selective approval for medium-risk
- AI continues learning: "User approves <$100 marketing spends but not ops"
- Year 2+: Full autonomy with Execute → Report → Override

**Market Differentiation:** Competitors offer binary choice (manual vs. autonomous). AI CEO offers intelligent progression earning trust systematically through behavioral learning.

### Validation Approach

**MVP Validation (Week 1):**
- Technical proof: vLLM + Planning LLM + Browser automation working together
- Business proof: GHL agent sends 3 emails autonomously via browser
- Visual proof: vLLM successfully verifies all browser actions
- Privacy proof: No sensitive data exposed to models

**Phase 2 Validation (Weeks 2-4):**
- User testing: 5-10 beta users deploy agents in real businesses
- ROI proof: 3+ users report measurable time/money savings
- Reliability proof: 90%+ agent success rate via browser automation
- Trust proof: Users approve majority of agent proposals
- Platform proof: Works with 5+ different platforms via browser (universal coverage validated)

**Collective Intelligence Validation (Months 2-3):**
- Learning proof: Agent performance improves with more users
- Pattern proof: Cross-user browser workflow patterns discovered
- Network effects proof: New users outperform solo learning from day one
- Privacy proof: Only anonymized patterns shared, zero user data leakage

**Long-Term Validation (6-12 months):**
- Autonomy proof: Users transition from 100% approval to selective approval
- Revenue proof: Agents generate/save measurable money autonomously
- Retention proof: 90%+ user retention (agents become indispensable)
- Moat proof: Collective intelligence gap vs. competitors widens measurably

---

## SaaS B2B Platform Specific Requirements

### Multi-Tenancy Architecture

**Tenant Isolation:**
- Each business gets isolated agent environment (browser contexts, data storage, credentials)
- Privacy-first: No cross-tenant data visibility
- Agents cannot access other tenants' platforms, data, or configurations
- Browser automation runs in isolated contexts per tenant
- MCP servers scoped to tenant credentials only

**Resource Allocation:**
- Fair usage quotas per tenant tier (agent hours, browser sessions, MCP operations)
- Premium tiers: Higher limits, priority agent execution, faster visual verification
- Usage tracking: Agent execution time, browser actions, MCP calls, data processed
- Autoscaling: Spin up additional browser/agent capacity as needed per tenant

**Data Segregation:**
- Tenant databases physically separated or logically partitioned
- Browser automation credentials encrypted per tenant
- Agent logs and audit trails scoped to tenant only
- Collective intelligence: Anonymized patterns shared, zero cross-tenant data exposure

### Permissions & Roles

**User Roles (Per Tenant):**
1. **Owner:** Full control, billing, agent approval authority, all permissions
2. **Admin:** Manage agents, approve actions, view all data, configure integrations
3. **Manager:** View agent performance, approve low/medium-risk actions, read-only access to configurations
4. **Viewer:** Read-only dashboard access, see agent activity and outcomes only

**Permission Matrix:**
- **Agent Deployment:** Owner, Admin (create, delete, configure agents)
- **Action Approval:** Owner, Admin, Manager (approve agent-proposed actions)
- **Integration Management:** Owner, Admin (connect platforms, configure credentials)
- **Billing & Subscription:** Owner only
- **Audit Log Access:** Owner, Admin (full logs), Manager (own-approved actions only)
- **Collective Intelligence Opt-In:** Owner only (share anonymized patterns with platform)

**Approval Workflows:**
- Configurable approval chains: "All high-risk actions require Owner approval"
- Delegation: Owner delegates approval authority to Admins/Managers for specific action types
- Emergency override: Owner can pause all agents, revoke permissions instantly
- Approval history: Complete audit trail of who approved what, when

### Subscription Tiers & Pricing Model

**Infrastructure Costs (Transparent Economics):**
- **Per Agent Cost:** $12.19/month
  - VM hosting (Hetzner): $4.36/month
  - Vision inference (Qwen2.5-VL-7B via vLLM): $3.80/month
  - Strategic brain (Claude Sonnet 4 API): $3.83/month (includes ~100 conversations)
  - DevOps overhead: $0.20/month
- **Margins:** 88-97% gross profit across all tiers

**Starter ($99/month) - 88% margin:**
- 1 active agent in dedicated VM
- Unlimited automations (24/7 operation)
- **100 AI CEO conversations/month** - Chat with strategic brain for insights
- Basic CEO dashboard + VNC viewer access
- Email support (24-hour response)
- 7-day audit log retention
- 10 Flatpak apps per agent
- **Actual Cost:** $12.96/month (agent + base conversations)
- **Value:** Replace $50k/year employee → Save $46,412/year (93% cost reduction)

**Professional ($199/month) - 92% margin:**
- 3 active agents in dedicated VMs
- Unlimited automations (24/7 operation)
- **500 AI CEO conversations/month** - Enhanced strategic insights
- Advanced CEO dashboard with push notifications + live VNC monitoring
- Priority support + Slack channel (4-hour response)
- 30-day audit log retention
- Unlimited Flatpak apps
- Collective intelligence benefits (learn from 1000+ businesses)
- Custom agent configurations
- **Actual Cost:** $16.08/month per agent = $48.24 total
- **Value:** Replace $150k/year team → Save $146,412/year (98% cost reduction)

**Enterprise ($399/month) - 93% margin:**
- 10 active agents
- Unlimited automations (24/7 operation)
- **2,000 AI CEO conversations/month** - Full strategic partnership
- Dedicated VM infrastructure + priority GPU access
- White-glove onboarding + dedicated success manager
- 90-day audit log retention
- Custom SLAs (99.9% uptime guarantee)
- Advanced compliance features (HIPAA, SOC 2)
- API access to AI CEO strategic brain (custom rate limits)
- Custom Flatpak repository integration
- **Actual Cost:** $27.78/month per agent = $277.80 total
- **Value:** Replace $500k+/year operations team → Save $495,412/year (99% cost reduction)

**Conversation Overage Pricing:**
- If users exceed conversation limits on Starter/Professional, soft caps apply:
  - **Starter:** At 200 messages, prompt to upgrade to Professional
  - **Professional:** At 1,000 messages, prompt to upgrade to Enterprise
  - **Enterprise:** Unlimited (soft cap at 10,000/month = $78 cost, still 80% margin)
- **No surprise bills** - Users see warnings and upgrade prompts, never automatic charges

**Usage Tracking & Transparency:**
- Dashboard shows conversation usage: "87 / 100 messages used this month"
- Email notifications at 80% usage: "Upgrade for unlimited strategic insights"
- Rate limit: 10 messages per minute (prevents script abuse)

### Integration Requirements

**Critical Applications (MVP via Flatpak):**
- **Web Browsers:** Firefox ESR (primary), Chromium (backup) for web automation
- **Email:** Thunderbird (desktop), Firefox for Gmail/Outlook web, optional MCP for IMAP
- **CRM Systems:** Firefox for Salesforce/HubSpot/Pipedrive/GoHighLevel web access
- **Desktop Apps:** LibreOffice (Excel alternative), OnlyOffice, Thunderbird
- **Communication:** Slack (Flatpak), Discord (Flatpak), Firefox for Teams/Zoom web
- **Accounting:** Custom QuickBooks Desktop support via advanced Wayland automation
- **File Storage:** Firefox for Google Drive/Dropbox + optional MCP for bulk queries
- **Development:** VS Code (Flatpak), terminals (Alacritty) for technical agents

**Authentication Methods:**
- OAuth 2.0 for modern platforms (automated Firefox OAuth flow via Playwright)
- Username/password for legacy systems (encrypted credential storage in VM)
- API keys for MCP data operations (when available)
- Desktop app credentials stored securely in VM keyring
- SSO for enterprise (future): SAML, Okta, Azure AD

**Credential Security:**
- All credentials encrypted at rest (AES-256) within VM storage
- Per-tenant VM isolation ensures credential separation
- MCP API keys scoped to minimum necessary permissions
- Automatic credential rotation for long-lived tokens
- Never log or expose credentials in agent activity logs or VNC streams
- Wayland prevents screenshot-based credential theft (vs X11)

---

## User Experience Principles

**Core Philosophy:** Non-technical business owners should feel like they hired an AI CEO, not bought software.

### Design Principles

1. **Outcome-Focused, Not Feature-Focused**
   - Show business impact: "$3,200 recovered" not "Invoice agent ran 47 tasks"
   - Money metrics always visible: Spent, Made, Profit
   - Strategic decisions only: "Should I attack competitor's pricing?" not "Configure email template #7"

2. **Extreme Simplicity with Hidden Complexity**
   - One button to start: "DEPLOY AI CEO"
   - AI figures out what to do (business audit → recommendations → agent deployment)
   - No settings pages unless user explicitly asks "How does this work?"
   - Progressive disclosure: Simple by default, detail available on demand

3. **Visual Transparency with Strategic Abstraction**
   - Show agents working (Warmwind-style VM view) for trust building
   - But default view is CEO Dashboard: business outcomes, not technical tasks
   - Click to zoom: Summary → Agent details → Visual playback → Technical logs
   - vLLM screenshots as visual proof: "Here's what your agent did"

4. **Conversational, Not Configurational**
   - AI CEO asks questions: "I noticed lead response time is slow. Should I fix it?"
   - User responds naturally: "Yes" or "Not right now"
   - No forms, no wizards, no complex setup flows
   - Feels like messaging with a consultant, not configuring software

5. **Privacy-Visible**
   - Always show data tokenization: "[CUSTOMER_ID_123]" in UI
   - Visual indicators when data stays local vs. cloud-processed
   - Compliance badges visible: "GDPR Compliant" "SOC 2 Type II"
   - User controls privacy settings with clear explanations

### Key Interactions

**Initial Onboarding (First 24 Hours):**
1. User clicks "DEPLOY AI CEO"
2. AI CEO asks: "Let me audit your business. Connect your email and CRM?"
3. User approves (OAuth via automated browser, credentials never stored without encryption)
4. AI CEO analyzes for 1-24 hours (shows progress: "Analyzing 2,341 emails...")
5. Presents report: "Found 5 problems costing you money. Should I fix them?"
6. User reviews, approves top 3
7. AI CEO deploys agents, shows visual progress
8. Dashboard updates with first results within hours

**Daily Interaction (Steady State):**
1. User opens dashboard → sees Money Metrics immediately
2. Reviews "Today's Focus": Current bottleneck + AI CEO's plan
3. Checks "Needs Your Input": 0-3 strategic decisions requiring approval
4. Optionally reviews agent activity (visual playbacks available)
5. Receives push notifications for critical updates only
6. Interaction time: 2-5 minutes/day (vs. hours managing employees)

**Approval Flow:**
1. AI CEO proposes action with visual preview
2. vLLM shows screenshot: "Agent will click here, type this, send to 47 leads"
3. User sees tokenized data: "Send to [LEAD_001], [LEAD_002]..." not raw emails
4. One-click approve or request changes
5. Batch approval option: "Approve all email sends to existing leads for next 7 days"
6. Visual confirmation after execution: vLLM screenshot of success

**Visual Verification:**
- Every agent action has vLLM screenshot attached in audit log
- Click any dashboard metric → see visual proof
- Privacy-safe: Screenshots show UI elements, tokenized data only
- Debugging: If agent fails, user sees exactly where it got stuck (visual)

---

## Functional Requirements

### FR1: Business Audit & Analysis

**FR1.1 - Automated Business Discovery**
- AI CEO connects to user's business tools via browser automation (email, CRM, calendar, accounting)
- vLLM reads dashboards and extracts business metrics visually
- Planning LLM analyzes patterns: lead response times, conversion rates, cash flow, time allocation
- MCP used for bulk data queries when efficient (e.g., 10k email history → summarized insights)
- Acceptance: AI CEO identifies top 3-5 revenue/time problems within 24 hours of connection

**FR1.2 - Problem Prioritization & ROI Estimation**
- Planning LLM ranks problems by financial impact (money lost/time wasted)
- Presents clear recommendations: "Fixing slow lead response could recover $43k/month"
- Shows evidence: vLLM screenshots of problem indicators in user's tools
- Acceptance: User can approve/reject recommendations with one click

**FR1.3 - Opportunity Detection**
- vLLM monitors competitor websites for pricing/feature changes
- Planning LLM identifies market opportunities: "Competitor raised prices 20%"
- Proactive suggestions: "Email their customers with undercut offer?"
- Acceptance: AI CEO surfaces 1+ opportunities per week for growing businesses

### FR2: Agent Deployment & Management

**FR2.1 - Autonomous Agent Creation**
- AI CEO determines which agents needed based on approved problems
- Automatically deploys agents: Lead Follow-Up, Collections, Support, Competitive Intel, Data Entry
- No user configuration required - AI CEO handles all setup
- Acceptance: User clicks "Fix this problem" → agent deployed and working within 5 minutes

**FR2.2 - Multi-Model Agent Execution**
- ScreenAI-5B: Fast UI understanding, screen reading, action verification (<200ms)
- Qwen2.5-VL-72B: Complex visual reasoning for documents, charts, analysis
- Llama 3.3 70B: Task decomposition, strategic decisions, error recovery
- Desktop automation: Universal platform access (Firefox + Playwright + Flatpak apps + ydotool)
- MCP: Efficient data operations when beneficial
- Acceptance: Agents successfully complete 95% of tasks without human intervention

**FR2.3 - Visual Verification & Error Recovery**
- grim captures Wayland screenshots after every action
- ScreenAI verifies success visually in <200ms
- If verification fails, Llama 3.3 adjusts strategy automatically
- Retry logic: 3 attempts with different approaches before escalating to user
- Acceptance: Failed actions automatically recovered 80%+ of time, clear visual explanation when escalation needed

**FR2.4 - Agent Performance Monitoring**
- Real-time tracking: Tasks completed, success rate, business impact
- CEO Dashboard shows agent workforce summary with key metrics
- Alerts when agent performance degrades below thresholds
- Acceptance: User can see at-a-glance which agents are performing well vs. struggling

### FR3: Desktop & Web Automation

**FR3.1 - Universal Platform Support via AI CEO OS**
- Works with ANY application via desktop automation (web, desktop, terminal)
- Firefox + Playwright for web automation, Flatpak for desktop apps, terminals for legacy
- Handles dynamic web UIs, SPAs, legacy web apps, desktop applications, green-screen terminals
- OAuth automation for modern platforms via Firefox, credential handling for legacy systems
- Acceptance: Successfully automates 95%+ of all platforms (web + desktop + legacy) within 3 attempts

**FR3.2 - Desktop Application Automation**
- Flatpak delivers 18,000+ apps on-demand (LibreOffice, QuickBooks, Slack, VS Code, etc.)
- ScreenAI/Qwen2.5-VL reads desktop app UIs (even non-accessible interfaces)
- ydotool provides Wayland keyboard/mouse automation
- KWin manages windows (positioning, focus, virtual desktops)
- grim + ScreenAI verification for visual confirmation
- Acceptance: Automates common desktop apps (QuickBooks, LibreOffice, Thunderbird) successfully

**FR3.3 - Legacy System Support**
- Terminal emulators (Alacritty) + SSH for mainframe/AS400 access
- Qwen2.5-VL reads green-screen terminals, old interfaces via OCR
- Llama 3.3 interprets arcane legacy system logic
- Screen scraping for truly inaccessible UIs
- Acceptance: Can automate data entry/export from legacy systems business users depend on

### FR4: Privacy & Security

**FR4.1 - Sensitive Data Tokenization**
- All PII, credentials, financial data tokenized before model exposure
- vLLM sees masked versions: "[CUSTOMER_ID_123]" not "john@email.com"
- Planning LLM reasons with tokens, never raw sensitive data
- Acceptance: Zero raw sensitive data in model logs, API calls, or debugging outputs

**FR4.2 - Local-First Processing**
- Desktop/browser automation runs locally where possible
- Screenshots never leave local system unless user opts in for cloud features
- Agent actions stay on user's infrastructure
- Acceptance: User can run agents fully local mode with zero cloud transmission

**FR4.3 - MCP Privacy-Preserving Data Flow**
- MCP code transforms data at edge before model sees it
- "10,000 customer records" → "5 high-value leads matching criteria"
- Models never see full sensitive datasets
- Acceptance: Bulk data operations process locally, only filtered results sent to models

**FR4.4 - Compliance Support**
- Audit logs of all data access (who, what, when, why)
- Data retention policies (configurable: 7/30/90 days)
- Right-to-deletion: User can purge all data on demand
- GDPR, HIPAA, SOC 2 architecture support
- Acceptance: Passes third-party compliance audit for Starter/Professional/Enterprise tiers

### FR5: Approval & Autonomy

**FR5.1 - Request → Approve → Execute Flow**
- All actions require approval initially (Months 1-6)
- Visual action preview: vLLM shows screenshot of what agent will do
- Browser automation preview: "Agent will navigate to CRM, update 47 leads..."
- One-click approve/reject, batch approval for recurring actions
- Acceptance: User can review and approve agent proposals in <30 seconds each

**FR5.2 - AI-Learned Risk Tolerance**
- System analyzes approval patterns over time
- Detects: "User always approves email sends to existing leads"
- Months 6-12: Auto-execute low-risk, selective approval for medium-risk
- Learns continuously: "User approves <$100 marketing spends but not ops"
- Acceptance: Autonomy increases measurably as user approves more actions (correlation >0.8)

**FR5.3 - Risk-Based Auto-Execution**
- Low-risk: Auto-execute + notify (send email, update CRM)
- Medium-risk: Auto-execute with same-day review (spend <$100, contact new leads)
- High-risk: Pre-approval required (spend >$100, delete data, major changes)
- User configures risk thresholds per action type
- Acceptance: 60%+ of actions auto-executed by Month 12 for engaged users

**FR5.4 - Emergency Controls**
- Owner can pause all agents instantly (emergency stop)
- Revoke permissions, kill running processes
- Override/undo any action retroactively
- Complete audit trail of all agent actions
- Acceptance: Emergency stop halts all agents within 5 seconds, undo works for 90%+ of actions

### FR6: Collective Intelligence

**FR6.1 - Browser Workflow Pattern Sharing**
- Agents save successful browser automation workflows
- Anonymized patterns shared across platform (never raw user data)
- Pattern validation: "Tuesday 9am emails get 45% better opens" from 10k businesses
- New users' agents inherit proven patterns immediately
- Acceptance: New user agents outperform solo learning by 10%+ from day one

**FR6.2 - MCP Skill Library**
- Successful MCP code saved as reusable skills
- "Send personalized email" becomes callable function
- Skills improve over time with collective learning
- Privacy-first: Only code patterns shared, never data
- Acceptance: Platform skill library grows to 100+ proven patterns by Month 6

**FR6.3 - A/B Testing & Reinforcement Learning**
- Agents experiment with 80/20 proven/experimental balance
- vLLM measures visual outcomes (email opened, response received)
- Reward/penalty system: Lead responds +10, unsubscribes -5
- AZR self-play reasoning for strategy optimization
- Acceptance: Agent performance improves 10%+ over 30 days of A/B testing

### FR7: CEO Dashboard & Reporting

**FR7.1 - Money Metrics Front & Center**
- Spent Today, Made Today, Net Profit (with trend indicators)
- All metrics tied to agent actions: "$3,200 recovered by Collections Agent"
- Real-time updates as agents execute
- Privacy-safe: Tokenized data in all displays
- Acceptance: User can quantify ROI within first week of deployment

**FR7.2 - Strategic Decisions Queue**
- AI CEO surfaces 0-3 strategic decisions requiring approval daily
- Visual previews (vLLM screenshots) for each decision
- Clear framing: "Should I attack competitor's pricing change?"
- Acceptance: User spends <5 minutes/day reviewing strategic decisions

**FR7.3 - Push Notifications**
- Slack/SMS/Email for critical updates only
- "Revenue up 12% this week. Fixed 3 issues. Need decision on 1 item."
- User configures notification preferences (frequency, channels)
- Acceptance: <5 push notifications per week, all high-value

**FR7.4 - Visual Audit Trail**
- Every agent action has vLLM screenshot in audit log
- Click any metric → see visual proof
- Privacy-safe screenshots (tokenized data only)
- Debugging: Visual trace shows exactly where agent succeeded/failed
- Acceptance: User can investigate any agent action with full visual context

---

## Non-Functional Requirements

### Performance

**NFR-P1: Agent Response Time**
- Agent actions initiated within 30 seconds of user approval
- vLLM visual verification completes within 5 seconds per action
- Planning LLM task decomposition completes within 10 seconds
- Target: 95% of actions complete within 2 minutes end-to-end

**NFR-P2: Dashboard Loading**
- CEO Dashboard loads within 2 seconds on modern browsers
- Money metrics update in real-time (< 1 second latency)
- Visual playback loads within 3 seconds per agent action
- Target: P95 page load < 2 seconds globally

**NFR-P3: Browser Automation Efficiency**
- Browser actions execute at near-human speed (not noticeably slower)
- Parallel execution: Multiple agents working simultaneously (up to 5 concurrent)
- Resource usage: <2GB RAM per active agent, <50% CPU average
- Target: Users perceive agents as "instant" for common tasks

**NFR-P4: MCP Data Operations**
- Bulk data queries via MCP: 10k records processed in <30 seconds
- 98% token efficiency vs. traditional tool calls (proven via benchmarks)
- Data transformations at edge: <5 seconds for common aggregations
- Target: MCP operations 50x faster than equivalent browser automation

### Security

**NFR-S1: Data Encryption**
- All credentials encrypted at rest (AES-256)
- All data in transit encrypted (TLS 1.3+)
- Browser automation credentials stored in isolated tenant vaults (HSM-backed for Enterprise)
- MCP API keys scoped to minimum necessary permissions

**NFR-S2: Authentication & Authorization**
- OAuth 2.0 for modern platforms (automated browser flow)
- Username/password for legacy (encrypted, never logged)
- Multi-factor authentication required for Owner role
- Session management: 24-hour timeout, refresh tokens rotated every 7 days

**NFR-S3: Audit & Compliance**
- Complete audit trail of all agent actions (who, what, when, privacy-safe data)
- Tamper-proof logs (write-once, cryptographically signed)
- Data retention: 7/30/90 days configurable per tier
- Right-to-deletion: Full data purge within 24 hours of request

**NFR-S4: Vulnerability Management**
- Regular security audits (quarterly for platform, monthly for critical components)
- Dependency scanning: All npm/Python packages scanned for CVEs
- Browser automation sandboxing: Isolated contexts per tenant
- MCP code execution: Sandboxed with resource limits

### Scalability

**NFR-SC1: User Growth**
- Platform supports 10k concurrent users by Month 6
- 100k users by Year 2
- Horizontal scaling: Add compute nodes as user base grows
- Target: <1% degradation in performance at 10x user growth

**NFR-SC2: Agent Scaling**
- Support 50k+ concurrent agents across platform
- Auto-scaling: Spin up browser/agent capacity within 60 seconds
- Fair resource allocation: No single tenant monopolizes resources
- Target: Linear cost scaling with user growth

**NFR-SC3: Collective Intelligence Data**
- Pattern database scales to millions of workflow patterns
- Query performance: <100ms for pattern matching
- Storage: Distributed database, replicated across regions
- Target: Pattern discovery speed constant regardless of database size

**NFR-SC4: Multi-Region Deployment**
- Primary regions: US-West, US-East, EU-West (MVP)
- Asia-Pacific, additional EU regions (Year 2)
- Data residency compliance (GDPR: EU data stays in EU)
- <100ms latency for 95% of users globally

### Reliability

**NFR-R1: Uptime & Availability**
- Platform uptime: 99.9% (8.7 hours downtime/year max)
- Graceful degradation: If vLLM unavailable, agents continue with Planning LLM only
- Automatic failover: <30 second recovery from node failures
- Target: Zero data loss during outages

**NFR-R2: Agent Error Recovery**
- Auto-retry: 3 attempts with different strategies before escalation
- Visual verification failures trigger automatic Planning LLM adjustment
- Stuck agent detection: Timeout after 5 minutes, alert user
- Target: 80%+ automatic error recovery

**NFR-R3: Data Backup & Recovery**
- Automated daily backups (retained 30 days)
- Point-in-time recovery: Restore to any point in last 7 days
- Disaster recovery: <4 hour RTO, <15 minute RPO
- Target: Zero tenant data loss in disaster scenarios

### Usability

**NFR-U1: Onboarding Time**
- First agent deployed within 30 minutes of signup
- Business audit completes within 24 hours
- First measurable result within 48 hours
- Target: 80% of users see ROI in first week

**NFR-U2: Mobile Responsiveness**
- CEO Dashboard fully responsive (works on mobile/tablet)
- Critical approvals possible from mobile
- Visual playback works on mobile browsers
- Target: 50%+ of daily check-ins happen on mobile

**NFR-U3: Accessibility**
- WCAG 2.1 Level AA compliance for dashboard
- Keyboard navigation for all critical functions
- Screen reader support for visually impaired users
- Target: Accessible to users with disabilities

### Maintainability

**NFR-M1: Code Quality**
- 80%+ test coverage for critical paths
- Automated CI/CD pipeline (deploy to prod within 30 minutes)
- Code reviews required for all changes
- Target: <1 critical bug per release

**NFR-M2: Monitoring & Observability**
- Real-time metrics: Agent success rates, latency, errors
- Distributed tracing: Track agent actions across systems
- Alerting: On-call team notified within 1 minute of critical issues
- Target: <5 minute mean time to detection (MTTD)

**NFR-M3: Deployment Frequency**
- Weekly releases for features
- Daily releases for bug fixes
- Hotfix deployment within 2 hours for critical issues
- Target: Zero-downtime deployments

---

## Implementation Planning

### Epic Breakdown Required

This comprehensive PRD contains requirements spanning multiple phases (MVP → Year 2+). Requirements must be decomposed into epics and bite-sized stories optimized for 200k context limit development sessions.

**CRITICAL FOUNDATION - Epic-001 (Days 1-5):**
**Epic-001: AI CEO OS Foundation** - Ubuntu 22.04 LTS with Wayland automation stack
- **Story 001:** Minimal Ubuntu 22.04 base (bootable system, SSH, networking, cloud-init)
- **Story 002:** KWin + Wayland desktop environment (compositor, auto-login, Plasma)
- **Story 003:** Automation toolchain (ydotool input injection, grim screenshots, wayvnc VNC server)
- **Story 004:** VNC streaming infrastructure (wayvnc server, SSH tunnel, browser access)
- **Story 005:** Flatpak application platform (18,000+ apps, Flathub repository)
- **Story 006:** VM image packaging (Hetzner snapshot + AWS AMI for multi-cloud deployment)

**All other work depends on Epic-001 completion.** No agents can run without the custom Linux OS foundation.

**Recommended Approach:**
1. **Phase 1 (Days 1-5)** - Epic-001: AI CEO OS Foundation (BLOCKING - must complete first)
2. **Phase 2 (Week 2)** - Tonight's Demo epic + Data Infrastructure MVP Setup
3. **Phase 3 (Weeks 3-4)** - First Production Release epic + Full LangGraph + Pinecone Integration
4. **Phase 4-6** - Growth features broken into monthly epics + Collective Intelligence via Pinecone
5. **Phase 7-12** - Advanced Features (Predictive AI CEO, Full Autonomy, RL Training)
6. **Year 2+** - Scale to 10k+ users, Enterprise features, API for third-party integrations

### Data Infrastructure Design Tasks (Week 1 Priority)

**Immediate Tasks for Week 1 MVP:**

1. **PostgreSQL Database Setup**
   - Deploy PostgreSQL instance (Supabase or self-hosted)
   - Run schema creation scripts for core tables:
     - `tenants`, `agents`, `tasks`, `business_problems`, `business_metrics`, `team_members`
     - `agent_coordination` (for handoffs)
   - Set up connection pooling and read replicas for dashboard queries
   - Configure backups and point-in-time recovery

2. **Pinecone Vector Database Setup**
   - Create Pinecone account and get API key
   - Create index with namespaces:
     - `action-history` (tenant-isolated agent actions)
     - `collective-intelligence` (cross-tenant patterns)
     - `customer-context` (customer interaction history)
   - Configure embedding model: OpenAI `text-embedding-3-small` (1536 dimensions)
   - Test vector upsert and query performance (<100ms p95)

3. **Python SDK Development**
   - Create `data_layer.py` with methods:
     - PostgreSQL: `create_agent()`, `create_task()`, `update_metrics()`, `query_agents()`
     - Pinecone: `embed_action()`, `query_context()`, `retrieve_patterns()`
   - Create `embedding_service.py`:
     - `embed_text(text) → vector`
     - `embed_action(action_description, metadata) → pinecone_upsert`
   - Implement retry logic, connection pooling, error handling

4. **LangGraph Orchestration Setup**
   - Install LangGraph and create basic agent workflow:
     - States: `idle`, `retrieving_context`, `executing_task`, `handing_off`, `completed`
     - Transitions: Define when agent moves between states
   - Implement handoff logic:
     - Agent A completes → Create `agent_coordination` record in PostgreSQL
     - LangGraph triggers Agent B → Agent B queries Pinecone for context → Starts execution
   - Test state persistence (in-memory Redis or PostgreSQL)

5. **End-to-End Testing**
   - Test flow: Create tenant in PostgreSQL → Deploy agent → Agent queries Pinecone for patterns → Executes task → Embeds action in Pinecone → Updates PostgreSQL status → Dashboard displays metrics
   - Validate RAG retrieval: Query "successful email tactics" → Retrieve top-5 similar embeddings
   - Test handoff: Agent A completes → Agent B receives context from Pinecone → Continues work
   - Verify dashboard reads from PostgreSQL + enriched with Pinecone insights

**Next Step:** Run `/bmad:bmm:workflows:create-epics-and-stories` to create the complete implementation breakdown with LangGraph + Pinecone + PostgreSQL architecture.

---

## References

**Source Documents:**
- Original AI CEO Vision Brainstorming: [/Users/bp/AI CEO/docs/brainstorming-session-results-2025-11-05.md](brainstorming-session-results-2025-11-05.md)
- Port.io Integration Architecture Brainstorming: [/Users/bp/AI CEO/docs/brainstorming-session-results-2025-11-09.md](brainstorming-session-results-2025-11-09.md)

**Technical References:**
- Port.io Platform: https://www.getport.io/
- Port.io API Documentation: https://docs.getport.io/
- Model Context Protocol (MCP): https://www.anthropic.com/engineering/code-execution-with-mcp
- LangGraph (orchestration): https://github.com/langchain-ai/langgraph
- vLLM (model serving): https://github.com/vllm-project/vllm
- Qwen2.5-VL (vision model): https://huggingface.co/Qwen/Qwen2.5-VL-72B-Instruct
- ScreenAI (UI specialist): https://huggingface.co/google/screenai-1.5
- Playwright (web automation): https://playwright.dev/
- Flatpak (app delivery): https://flatpak.org/
- KWin (window manager): https://kde.org/plasma-desktop/
- wayvnc (VNC server): https://github.com/any1/wayvnc

**Competitive Analysis:**
- Warmwind: Visual VM agent platform (competitor analysis: differentiation via intelligence layer)

---

## Next Steps

**Immediate (Next 7 Days):**
1. **Data Infrastructure Setup (Priority #1 - Day 1)**
   - Set up PostgreSQL database with core schema (tenants, agents, tasks, business_problems, metrics)
   - Create Pinecone account and configure index with namespaces (action-history, collective-intelligence, customer-context)
   - Build Python SDK wrappers (`data_layer.py`, `embedding_service.py`)
   - Configure LangGraph orchestration for agent workflows and handoffs
   - Test end-to-end data flow: Create tenant → Deploy agent → Query Pinecone for context → Execute task → Embed action → Update dashboard

2. **Epic & Story Breakdown** - Run: `/bmad:bmm:workflows:create-epics-and-stories`
   - Decompose PRD into implementable epics with LangGraph + Pinecone + PostgreSQL architecture
   - Create bite-sized stories for Phase 1 (Tonight's Demo + Data Infrastructure MVP)
   - Define acceptance criteria per story with specific database operations and RAG queries

3. **Architecture Documentation** - Run: `/bmad:bmm:workflows:architecture`
   - Technical architecture for multi-model orchestration
   - **LangGraph orchestration layer** (state machines, handoff protocols, error recovery)
   - **Pinecone vector memory layer** (embedding strategy, RAG retrieval, collective intelligence)
   - **PostgreSQL structured data layer** (schema design, query patterns, indexing strategy)
   - AI CEO OS automation stack (Wayland + KWin + Flatpak + Playwright)
   - MCP integration architecture for data operations
   - Privacy-preserving data flow design
   - Tenant isolation and security architecture

4. **UX Design** - Run: `/bmad:bmm:workflows:create-ux-design`
   - CEO Dashboard wireframes and mockups (reading from PostgreSQL + Pinecone insights)
   - Approval flow UX design
   - Visual verification playback interface
   - Mobile-responsive layouts
   - Real-time updates via PostgreSQL changes → WebSocket → Dashboard

**Short-Term (Weeks 2-4):**
4. **Development Kickoff** - Run: `/bmad:bmm:workflows:dev-story`
   - Begin Phase 1 implementation (Tonight's Demo)
   - Set up development environment (AI CEO OS, vLLM inference, Wayland automation)
   - Integrate vision orchestrator (ScreenAI/Qwen2.5-VL) + Playwright
   - Build GHL lead follow-up agent POC

5. **User Testing Plan**
   - Recruit 5-10 beta users for Phase 2
   - Define success metrics tracking
   - Prepare feedback collection process

**Long-Term (Months 3-12):**
6. **Sprint Planning** - Run: `/bmad:bmm:workflows:sprint-planning`
   - Organize epics into sprints
   - Track collective intelligence development
   - Plan phased autonomy rollout

7. **Continuous Validation**
   - Track success metrics vs. targets
   - Measure network effects as user base grows
   - Validate privacy-preserving architecture
   - Monitor agent success rates and ROI

---

## Product Magic Summary

**AI CEO** is not automation - it's **intelligent employee replacement**. The platform combines **Ubuntu 22.04 LTS foundation** (AI CEO OS with KWin + Wayland + Flatpak - total desktop control, no browser limitations) with **multi-model vision** (ScreenAI-5B + Qwen2.5-VL-72B intelligent routing for 73% cost savings), **MCP efficiency** (98% token savings on data operations), **planning intelligence** (Llama 3.3 70B for strategic reasoning), and **privacy-preserving architecture** (VM isolation + Wayland security + tokenization).

The magic lies in the **Pinecone-powered collective intelligence network**: while competitors learn with n=1, AI CEO learns with n=thousands through semantic vector embeddings, creating a compounding moat where new users inherit 10,000 businesses worth of proven tactics from day one via RAG retrieval. **LangGraph orchestration** enables intelligent multi-agent handoffs with full context injection from Pinecone. **PostgreSQL structured data** tracks agents, tasks, and metrics for dashboard visibility. The embedding space itself becomes the moat - richer with every user, impossible to replicate without equivalent scale.

Agents don't just execute - they experiment, learn, and invent strategies autonomously, transforming a $50k/year employee into a $99-999/month agent that works 24/7 and gets smarter every day. **Phased autonomy** earns trust systematically: Request → Approve → Execute (Months 1-6) evolves to Execute → Report → Override (Year 2+) as AI learns user preferences. Combined with **visual verification** (ScreenAI/Qwen2.5-VL screenshots every Wayland action via grim) and **live VNC streaming** (users watch agents work in real-time through browser) and the **CEO Dashboard** (money metrics from PostgreSQL, Pinecone insights, strategic decisions only), users feel like they hired an AI CEO consultant running in its own office, not bought software.

**Strategic Architecture:** LangGraph + Pinecone + PostgreSQL provides purpose-built agent coordination from day one - no forcing business automation into developer tools. The vector embedding space compounds with every user, creating a defensible moat impossible to replicate without equivalent scale.

The ultimate vision: **"Revenue up 12% this week. Fixed 3 issues proactively. Awaiting your input on 1 strategic decision."** - Business runs autonomously with human providing only strategic direction.

---

_This PRD was created through collaborative discovery between Bailey and the AI CEO agent team, synthesizing insights from comprehensive brainstorming sessions (2025-11-05 AI CEO Vision, 2025-11-09 Architecture Analysis) and technical innovation analysis._

_Version 3.0 - Complete architectural rewrite replacing Port.io (developer portal tool) with purpose-built agent coordination stack: LangGraph for multi-agent orchestration, Pinecone for semantic memory and collective intelligence, PostgreSQL for structured data. Ready for Epic Breakdown and Architecture Design._
