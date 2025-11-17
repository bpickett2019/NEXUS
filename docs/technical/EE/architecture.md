# AI CEO - Decision Architecture Document

## Executive Summary

AI CEO is an autonomous AI agent platform built on a **custom Linux OS architecture** with **multi-cloud infrastructure** strategy. The architecture is designed for **HIPAA compliance** (healthcare customers) while maintaining **cost efficiency** (regular customers) through intelligent tenant segmentation.

**Key Architectural Decisions:**
- **Multi-cloud Strategy:** Hetzner Cloud (90% margins, regular customers) + AWS (HIPAA-compliant, healthcare customers)
- **LangGraph + Pinecone + PostgreSQL Stack:** Multi-agent orchestration with semantic memory and structured data storage
- **Hybrid LangGraph:** Centralized orchestration coordinator + lightweight VM execution agents
- **Collective Intelligence:** Pinecone vector database for cross-platform agent learning and semantic pattern matching
- **Full-stack TypeScript/Python:** Next.js 15 + React 19.2 frontend, FastAPI 0.121.1 backend, PostgreSQL 18 database

**Architecture Philosophy:** Build for trust, scale, and collective intelligence. Each tenant runs isolated agents in dedicated VMs (AI CEO OS), streaming live via VNC to web dashboard. Pinecone semantic memory enables collective intelligence from day one, learning from thousands of businesses to make every agent smarter.

## Project Initialization

**Starter Template Approach:** Hybrid - cherry-pick patterns from FastAPI + LangGraph production templates while maintaining custom structure for AI CEO OS integration, Pinecone semantic memory, and multi-model orchestration.

**Reference Templates:**
- `fastapi-langgraph-agent-production-ready-template` - FastAPI structure, async patterns, database models, Docker setup
- Custom additions: AI CEO OS layer, Pinecone integration, planning-time vision model assignment

**Setup Sequence (Dependency-Driven Order):**

**🔴 EPIC-001: AI CEO OS Foundation (Days 1-5) - BLOCKING FOR ALL OTHER WORK**

This is the CRITICAL FOUNDATION that all other development depends on. Cannot proceed with VM Agent, LangGraph, Backend, or Frontend until AI CEO OS is complete and packaged.

1. **Story 001: Minimal Ubuntu 22.04 Base** (Day 1 afternoon - Day 2 morning, 1.5 days)
   - Bootable Ubuntu system with SSH, networking, sudo user 'aiceo'
   - UEFI boot, partitioned disk, systemd services, cloud-init
   - Prerequisites: Ubuntu 22.04 Server ISO OR Hetzner/AWS cloud instance

2. **Story 002: KWin + Wayland Stack** (Day 2 afternoon - Day 3 morning, 1 day)
   - Plasma Desktop minimal, SDDM auto-login, Wayland compositor
   - XWayland support for legacy apps
   - Depends on: Story 001 (needs base system)

3. **Story 003: Automation Toolchain** (Day 3 afternoon, 0.5 days)
   - ydotool (keyboard/mouse injection), grim (screenshots), slurp (region capture)
   - wl-clipboard (copy/paste), systemd services for automation daemons
   - Depends on: Story 002 (needs Wayland session)

4. **Story 004: VNC Streaming** (Day 4 morning, 0.5 days)
   - wayvnc server (Wayland VNC), SSH tunnel helper scripts
   - Browser-based desktop viewing for trust building
   - Depends on: Story 002 (needs Wayland compositor)

5. **Story 005: Flatpak Application Platform** (Day 4 afternoon, 0.5 days)
   - Flathub repository (18,000+ apps), test apps (Firefox, LibreOffice, GIMP)
   - Permission overrides for automation compatibility
   - Depends on: Story 003 (automation needs apps to control)

6. **Story 006: VM Image Packaging** (Day 5, 1 day)
   - Hetzner Cloud snapshot (regular customers, 90% margins)
   - AWS AMI (HIPAA customers, BAA-compliant)
   - Cloud-init for multi-cloud deployment automation
   - Depends on: Stories 001-005 (needs complete OS stack)

**Total Time: 5 days (critical path)**

**Post-Epic-001 Setup (Week 2+):**
7. **VM Agent: Deploy lightweight execution agent on AI CEO OS**
   - Depends on: Epic-001 complete (Story 006 - VM images ready)
8. **Infrastructure: Hetzner + AWS accounts, test VM deployment**
   - Depends on: Epic-001 complete (AI CEO OS image available)
9. **LangGraph: Deploy coordination service (orchestrates VM agents)**
   - Depends on: VM Agent responding to RPC calls
10. **Backend: FastAPI + PostgreSQL + SQLAlchemy async**
    - Depends on: LangGraph service operational
11. **Pinecone: Create indexes for action history and collective intelligence**
    - Can be done in parallel with Backend
12. **Frontend: Next.js 15 with App Router + NextAuth.js**
    - Depends on: Backend API available

**Critical Path:** Epic-001 (AI CEO OS) → VM Agent → LangGraph → Backend → Frontend
**Parallel Track:** Pinecone setup can happen anytime after Day 1
**BLOCKER:** Nothing can proceed past VM Agent until Epic-001 is complete

## Decision Summary

| Category | Decision | Version | Affects Epics | Rationale |
| -------- | -------- | ------- | ------------- | --------- |
| Runtime (Backend) | Python | 3.11.7 | All backend epics | Latest stable (3.12 too new, 3.10 nearing EOL), async/await maturity, type hints, excellent ecosystem |
| Runtime (Frontend) | Node.js | 20.11.0 LTS | All frontend epics | Active LTS until 2026-04-30, stability over bleeding-edge, broad package compatibility |
| Backend Framework | FastAPI (Python) | 0.121.1 | All backend epics | High-performance async, Python ecosystem integration (LangGraph, vision models), excellent WebSocket support |
| Frontend Framework | Next.js + React | 15.1.0 / 19.2 | All dashboard epics | Modern UI/UX, TypeScript, server components, flexible routing, beautiful interfaces |
| Database | PostgreSQL | 18 | All data storage epics | ACID transactions for financial data (MoneyMetrics), complex relationships, proven at scale, async support |
| Real-time Communication | WebSockets | Native | Dashboard, VNC streaming | Required for VNC streaming (noVNC), real-time agent status updates, bidirectional communication |
| VNC Infrastructure | noVNC + wayvnc | 1.1.6 / 0.9.1 | Agent visibility epics | Browser-based VNC client (noVNC) + Wayland VNC server (wayvnc) for streaming agent desktops |
| VM Infrastructure | Multi-cloud (Hetzner + AWS) | hcloud 2.11.0 / boto3 1.40.70 | All infrastructure epics | Hetzner (€3-11/month, 90% margins) for regular customers, AWS (HIPAA BAA, $35-45/month) for healthcare |
| VM Orchestration SDKs | hcloud + boto3 | 2.11.0 / 1.40.70 | VM provisioning epics | Official Python SDKs for Hetzner Cloud and AWS EC2 automation |
| LangGraph Architecture | Hybrid (Central + Local) | langgraph 0.2.65 | Agent orchestration epics | Centralized coordinator (task decomposition, Pinecone RAG) + lightweight VM agents (execution) for efficiency |
| Pinecone Integration | Vector Database + SDK | pinecone-client 3.0.3 | Collective intelligence, agent memory | Semantic search for agent patterns, cross-platform learning, action history embeddings |
| Authentication | NextAuth.js | 5.0.0-beta.25 | Auth, API security | Seamless Next.js integration, OAuth + email/password, JWT tokens for API, 2FA for healthcare |
| File Storage | AWS S3 | boto3 1.40.70 | Screenshots, logs, audit trails | Works for both Hetzner and AWS VMs, cheap ($0.023/GB/month), lifecycle policies, HIPAA audit trails |
| Frontend State | React Query + WebSocket | @tanstack/react-query 5.62.8 | Dashboard real-time updates | Perfect for real-time data, automatic caching/refetching, WebSocket integration, less boilerplate than Redux |

## Version Verification

**Last Verified:** 2025-01-11
**Verification Method:** Official documentation, PyPI, npmjs.com, GitHub releases

All technology versions were verified to be current and production-ready as of January 2025.

| Technology | Version | Verified Source | Status | Notes |
|------------|---------|-----------------|--------|-------|
| Python | 3.11.7 | python.org | Latest stable | 3.12 too new for production ecosystem, 3.10 nearing EOL |
| Node.js | 20.11.0 LTS | nodejs.org | Active LTS | Support until 2026-04-30, stability over bleeding-edge |
| FastAPI | 0.121.1 | PyPI | Latest stable | Released 2024-12, production-ready |
| Next.js | 15.1.0 | npmjs.com | Latest stable | Released 2024-12, includes App Router improvements |
| React | 19.2 | npmjs.com | Latest stable | Released 2024-12, concurrent features stable |
| PostgreSQL | 18 | postgresql.org | Latest major | Released 2024-09, performance improvements needed |
| LangGraph | 0.2.65 | PyPI | Latest stable | Released 2025-01, graph orchestration mature |
| Modal | 0.69.0 | PyPI/modal.com | Latest stable | Released 2025-01, serverless GPU platform |
| NextAuth.js | 5.0.0-beta.25 | npmjs.com | Beta for Next.js 15 | v5 required for Next.js 15 App Router |
| React Query | @tanstack/react-query 5.62.8 | npmjs.com | Latest stable | Released 2024-12, v5 stable |
| hcloud | 2.11.0 | PyPI | Latest stable | Official Hetzner Cloud SDK |
| boto3 | 1.40.70 | PyPI | Latest stable | AWS SDK for Python, actively maintained |
| SQLAlchemy | 2.0.44 | PyPI | Latest 2.x | Async support required |
| noVNC | 1.1.6 | GitHub | Latest stable | Browser VNC client, mature project |
| wayvnc | 0.9.1 | GitHub | Latest stable | Wayland VNC server, actively developed |
| Pinecone Client | 3.0.3 | PyPI | Latest | Official Pinecone SDK for Python, serverless indexes |

**LTS vs Latest Rationale:**
- **Python 3.11.7:** Latest stable. 3.12 too new (limited library support), 3.10 approaching EOL (Oct 2026)
- **Node.js 20.x LTS:** Active LTS until April 2026. Node.js 21/22 are current releases but not LTS
- **PostgreSQL 18:** Latest major version. New performance features needed (parallel queries, SIMD)
- **NextAuth.js v5 beta:** Required for Next.js 15 App Router. v4 incompatible with server components

**Version Pinning Strategy:**
- **Exact versions** for Python packages (requirements.txt): `fastapi==0.121.1`
- **Caret ranges** for npm packages (package.json): `"next": "^15.1.0"` (allows patch updates)
- **Major version lock** for databases: PostgreSQL 18.x (auto-updates to 18.1, 18.2, etc.)

## Project Structure

```
ai-ceo/
├── backend/                          # FastAPI Backend (Python 3.11.7)
│   ├── app/
│   │   ├── api/                      # API routes
│   │   │   ├── v1/
│   │   │   │   ├── agents.py         # Agent management endpoints
│   │   │   │   ├── tenants.py        # Tenant CRUD
│   │   │   │   ├── tasks.py          # Agent task endpoints
│   │   │   │   ├── metrics.py        # Money metrics API
│   │   │   │   └── vnc.py            # VNC streaming proxy
│   │   │   └── websockets.py         # WebSocket handlers
│   │   ├── core/                     # Core business logic
│   │   │   ├── config.py             # App configuration
│   │   │   ├── security.py           # Auth/JWT utilities
│   │   │   └── database.py           # PostgreSQL async connection
│   │   ├── models/                   # SQLAlchemy models
│   │   │   ├── tenant.py             # Tenant with compliance_tier flag
│   │   │   ├── agent.py              # Agent instances
│   │   │   ├── task.py               # AgentTask execution logs
│   │   │   └── metrics.py            # MoneyMetrics (spent/made/profit)
│   │   ├── schemas/                  # Pydantic schemas (API contracts)
│   │   │   ├── tenant.py
│   │   │   ├── agent.py
│   │   │   └── responses.py          # Standardized response format
│   │   ├── services/                 # Business logic layer
│   │   │   ├── vm_orchestrator.py    # Multi-cloud VM management (Hetzner/AWS)
│   │   │   ├── langgraph_coordinator.py  # LangGraph RPC client
│   │   │   ├── pinecone_client.py    # Pinecone vector database client (CRITICAL)
│   │   │   ├── inference_orchestrator.py  # **INTERNAL**: Planning-time vision model assignment
│   │   │   └── vnc_proxy.py          # Authenticated VNC relay
│   │   ├── workers/                  # Background tasks (Celery/ARQ)
│   │   │   ├── agent_monitor.py      # Monitor agent health
│   │   │   └── metrics_aggregator.py # Calculate money metrics
│   │   └── main.py                   # FastAPI app entry point
│   ├── alembic/                      # Database migrations
│   ├── tests/                        # pytest tests (80% coverage goal)
│   ├── requirements.txt              # Python dependencies
│   └── Dockerfile                    # Backend container
│
├── frontend/                         # Next.js 15 Dashboard (TypeScript)
│   ├── app/                          # Next.js App Router
│   │   ├── (auth)/                   # Auth routes (public)
│   │   │   ├── login/page.tsx
│   │   │   └── signup/page.tsx
│   │   ├── (dashboard)/              # Protected dashboard routes
│   │   │   ├── layout.tsx            # Dashboard layout + sidebar
│   │   │   ├── page.tsx              # Main CEO dashboard (money metrics)
│   │   │   ├── agents/               # Agent management pages
│   │   │   │   └── [id]/page.tsx     # Agent detail + VNC viewer
│   │   │   ├── metrics/page.tsx      # Detailed money metrics
│   │   │   └── approvals/page.tsx    # Approval queue (Months 1-6)
│   │   ├── api/                      # Next.js API routes
│   │   │   └── auth/[...nextauth]/route.ts  # NextAuth handlers
│   │   └── layout.tsx                # Root layout
│   ├── components/                   # React components
│   │   ├── ui/                       # Reusable UI (buttons, cards, modals)
│   │   ├── dashboard/
│   │   │   ├── MoneyMetrics.tsx      # Revenue/profit display
│   │   │   ├── AgentCard.tsx         # Agent status card
│   │   │   └── VNCViewer.tsx         # Embedded noVNC client
│   │   └── charts/                   # Data visualization (Recharts)
│   ├── lib/                          # Utilities
│   │   ├── api-client.ts             # FastAPI client with JWT
│   │   ├── websocket.ts              # WebSocket connection manager
│   │   └── auth.ts                   # NextAuth configuration
│   ├── hooks/                        # React hooks
│   │   ├── useAgents.ts              # React Query for agents
│   │   ├── useMetrics.ts             # Real-time metrics hook
│   │   └── useWebSocket.ts           # WebSocket connection hook
│   ├── public/                       # Static assets
│   ├── package.json
│   ├── next.config.js
│   └── tsconfig.json
│
├── langgraph/                        # LangGraph Orchestration Service (Python)
│   ├── graphs/                       # Agent workflow graphs
│   │   ├── agent_coordinator.py      # Main orchestration graph with Pinecone RAG
│   │   ├── task_decomposer.py        # Break high-level tasks into steps
│   │   └── pattern_matcher.py        # Query Pinecone for semantic pattern matching
│   ├── nodes/                        # LangGraph nodes (graph functions)
│   │   ├── planning_node.py          # **INTERNAL**: Strategic planning + upfront vision model assignment
│   │   ├── pinecone_rag_node.py      # Retrieve relevant patterns from Pinecone
│   │   └── execution_node.py         # Send commands to VM agents via RPC
│   ├── state/                        # State management
│   │   └── agent_state.py            # Shared agent state across graph
│   └── main.py                       # LangGraph service entry (FastAPI server)
│
├── vm-agent/                         # Lightweight VM Execution Agent (Python)
│   ├── agent/
│   │   ├── executor.py               # Execute ydotool actions (keyboard/mouse)
│   │   ├── screenshot.py             # grim screenshot capture (Wayland)
│   │   ├── verifier.py               # Verify actions with vision model
│   │   └── vnc_server.py             # wayvnc lifecycle management
│   ├── config.py                     # Agent configuration (from env vars)
│   └── main.py                       # Agent service entry (runs in VM)
│
├── ai-ceo-os/                        # Custom Linux OS Build Scripts
│   ├── base/                         # Ubuntu 22.04 base configuration
│   │   ├── packages.txt              # Required packages list
│   │   └── systemd/                  # Systemd service files
│   ├── wayland/                      # KWin + Wayland setup
│   │   ├── kwin.conf                 # KWin window manager config
│   │   └── wayland-session.sh        # Wayland session startup
│   ├── automation/                   # Automation stack installation
│   │   ├── ydotool.sh                # ydotool setup (input injection)
│   │   ├── grim.sh                   # grim setup (screenshots)
│   │   └── wayvnc.sh                 # wayvnc setup (VNC server)
│   ├── flatpak/                      # Flatpak repository setup
│   │   └── flathub.sh                # Configure Flathub repo (18,000+ apps)
│   └── build.sh                      # OS image build script (packer/cloud-init)
│
├── infrastructure/                   # Infrastructure as Code (IaC)
│   ├── terraform/                    # Terraform configs
│   │   ├── hetzner/                  # Hetzner Cloud resources
│   │   │   ├── main.tf               # VM definitions, networking
│   │   │   └── variables.tf          # Hetzner-specific vars
│   │   ├── aws/                      # AWS resources (HIPAA)
│   │   │   ├── main.tf               # EC2, VPC, security groups
│   │   │   ├── baa.tf                # BAA configuration
│   │   │   └── variables.tf          # AWS-specific vars
│   │   └── shared/                   # Shared resources
│   │       ├── s3.tf                 # S3 buckets for storage
│   │       └── cloudwatch.tf         # Logging/monitoring
│   └── docker-compose.yml            # Local development stack
│
├── docs/                             # Documentation
│   ├── architecture.md               # This document!
│   ├── PRD.md                        # Product requirements
│   ├── api/                          # API documentation (OpenAPI)
│   └── pinecone-integration.md       # Pinecone vector database integration guide
│
├── scripts/                          # Utility scripts
│   ├── deploy.sh                     # Deployment automation
│   ├── seed_db.py                    # Database seeding (dev/test)
│   └── pinecone_setup.py             # Pinecone index initialization script
│
├── .github/workflows/                # CI/CD pipelines
│   ├── backend-ci.yml                # Backend tests + deploy
│   ├── frontend-ci.yml               # Frontend tests + deploy
│   └── integration-tests.yml         # E2E testing
│
└── README.md                         # Project overview
```

## Epic to Architecture Mapping

| Epic | Phase | Architecture Components | Key Files |
|------|-------|------------------------|-----------|
| Dual Agent Demo | Week 1 | LangGraph coordinator, VM agent, **INTERNAL**: Planning-time model assignment | `langgraph/`, `vm-agent/`, `backend/services/inference_orchestrator.py` |
| Wayland Automation Infrastructure | Week 1 | AI CEO OS, ydotool, grim, wayvnc | `ai-ceo-os/`, `vm-agent/agent/` |
| Planning-Time Vision Model Assignment | Week 1 | **INTERNAL**: Strategic planning with upfront model selection | `langgraph/nodes/planning_node.py` |
| Pinecone MVP Setup | Week 1 | Pinecone client, vector embeddings, semantic search | `backend/services/pinecone_client.py` |
| CEO Dashboard | Weeks 2-4 | Next.js frontend, WebSocket, VNC viewer | `frontend/app/(dashboard)/`, `frontend/components/dashboard/` |
| Universal Platform Support | Weeks 2-4 | Flatpak integration, Firefox automation | `ai-ceo-os/flatpak/`, `vm-agent/` |
| Essential Agent Types | Weeks 2-4 | Agent graphs, Pinecone pattern matcher | `langgraph/graphs/`, `langgraph/graphs/pattern_matcher.py` |
| Approval Workflow | Weeks 2-4 | Approval UI, visual previews | `frontend/app/(dashboard)/approvals/`, `backend/api/v1/approvals.py` |
| Business Audit | Weeks 2-4 | Audit orchestration, Pinecone RAG integration | `langgraph/graphs/`, `backend/services/pinecone_client.py` |
| Pinecone Pattern Catalog | Months 2-3 | Collective intelligence via semantic embeddings | `backend/services/pinecone_client.py` (save/query patterns) |
| Desktop App Intelligence | Months 2-3 | Semantic pattern matching, coordinate learning | `langgraph/graphs/pattern_matcher.py` |
| Autonomous Problem Detection | Months 3-6 | Agent monitoring, Pinecone-based alerts | `backend/workers/agent_monitor.py` |
| Multi-Platform Workflow Creation | Months 3-6 | Cross-platform orchestration | `langgraph/graphs/agent_coordinator.py` |
| Risk-Based Auto-Execution | Months 6-12 | Approval pattern learning via embeddings | `backend/services/approval_engine.py` |
| Advanced Desktop Integration | Months 6-12 | Legacy system automation | `vm-agent/agent/legacy_terminal.py` |

## Technology Stack Details

### Core Technologies

**Backend Stack:**
- **FastAPI 0.121.1:** High-performance async Python web framework
  - Native WebSocket support for real-time communication
  - Automatic OpenAPI documentation generation
  - Pydantic v2 for request/response validation
  - CORS middleware for Next.js frontend communication
- **PostgreSQL 18:** Primary operational database
  - Stores: Tenants, Agents, AgentTasks, MoneyMetrics, Users
  - ACID transactions for financial data integrity
  - JSON column support for flexible agent configurations
  - Async queries via asyncpg driver
- **SQLAlchemy 2.0.44 (async):** ORM with full async support
  - Alembic for database migrations
  - Relationship mapping (Tenant → Agents → Tasks)
- **NextAuth.js:** Authentication framework
  - OAuth providers: Google, GitHub
  - Email/password authentication
  - JWT token generation for API authentication
  - 2FA support for healthcare customers

**Frontend Stack:**
- **Next.js 15.x:** React framework with App Router
  - Server components for initial render performance
  - Client components for interactivity
  - API routes for NextAuth integration
  - Turbopack for fast development builds
- **React 19.2:** UI library
  - Concurrent features for smooth UX
  - Server actions for form handling
- **React Query:** Data fetching and state management
  - Automatic caching and refetching
  - WebSocket integration for real-time updates
  - Optimistic updates for instant UI feedback
- **TypeScript:** Type-safe frontend development
- **Tailwind CSS:** Utility-first styling
- **noVNC 1.1.6:** JavaScript VNC client library
  - Embedded in dashboard for live agent viewing
  - WebSocket-based VNC protocol

**Agent Orchestration Stack:**
- **LangGraph (langgraph 0.2.65):** Agent workflow orchestration
  - Graph-based state machines for agent logic
  - Multi-agent coordination
  - State persistence across workflow steps
- **vLLM (Self-hosted GPU inference):** High-performance model serving ([GitHub](https://github.com/vllm-project/vllm))
  - **OmniParser:** Screen parsing specialist (CPU-based, no GPU)
    - Fast UI element detection with bounding boxes (~10ms)
    - Labels buttons, inputs, dropdowns, text fields
    - Microsoft Research open-source model
  - **Qwen2.5-VL-7B:** Vision-language model (self-hosted on Hetzner L40S GPUs)
    - Action prediction: "Click Submit button at (x,y)"
    - Workflow planning: Break high-level goals into UI sequences
    - Verification: Confirm actions succeeded
    - Deployment: vLLM with continuous batching
    - Performance: 200ms latency, 50 agents per GPU
    - Cost: $190/month per GPU server (Hetzner CCX43)
  - **Claude Sonnet 4 API:** Strategic brain (text-only, no vision)
    - Business analysis and prioritization
    - McKinsey-level strategic insights
    - Conversation mode for user queries
    - Cost: $3/M input, $15/M output tokens (~$3.83/agent/month)
  - **vLLM Performance Benefits:**
    - PagedAttention: 2x memory efficiency
    - Continuous batching: 50 agents per GPU vs 5-8 without vLLM
    - 24x faster than HuggingFace Transformers
    - Total savings: 84% cost reduction for GPU infrastructure
- **Python 3.11.7:** Runtime for all Python services
  - asyncio for concurrent operations
  - Type hints throughout codebase
  - Latest stable (3.12 too new, 3.10 nearing EOL)

**Infrastructure Stack:**
- **Hetzner Cloud:** Primary VM provider (regular customers)
  - hcloud Python SDK 2.11.0
  - CX21 instances (€5.83/month): 2 vCPU, 4GB RAM, 20TB bandwidth
  - Image snapshots for AI CEO OS distribution
- **AWS EC2:** HIPAA-compliant VM provider (healthcare customers)
  - boto3 Python SDK 1.40.70
  - t3.medium instances ($30.37/month): 2 vCPU, 4GB RAM
  - BAA signed for HIPAA compliance
  - EBS encryption at rest
- **AWS S3:** Object storage
  - Screenshots, logs, session recordings
  - Lifecycle policies (auto-delete after 90 days)
  - Server-side encryption (SSE-S3)
- **Pinecone:** Vector database for semantic memory
  - Indexes: `action-history` (tenant-specific), `collective-intelligence` (cross-tenant)
  - Serverless architecture with auto-scaling
  - Python SDK for embedding and querying

**AI CEO OS Stack:**
- **Ubuntu 22.04 LTS:** Base operating system (stable, enterprise-grade)
- **KWin + Wayland:** Window manager and display protocol
  - Secure by design (vs X11)
  - Per-app screenshots via grim
  - Modern architecture
- **Plasma Desktop:** Minimal desktop environment configuration
- **Flatpak:** Application delivery platform
  - 18,000+ apps available (Firefox, LibreOffice, Slack, etc.)
  - Sandboxed app execution
  - On-demand installation
- **wayvnc 0.9+:** VNC server for Wayland
  - Streams desktop to noVNC web clients
  - WebSocket-based RFB protocol
- **ydotool:** Input injection for Wayland
  - Keyboard and mouse automation
  - Wayland-compatible (vs xdotool for X11)
- **grim + slurp:** Screenshot tools for Wayland
  - Capture screenshots for vision models
  - Select specific windows or regions

### Integration Points

**Dashboard ↔ Backend Communication:**
- **REST API:** Next.js → FastAPI for CRUD operations
  - JWT bearer tokens in Authorization header
  - JSON request/response payloads
  - Standard HTTP methods (GET, POST, PUT, DELETE)
- **WebSocket:** Real-time bidirectional communication
  - Agent status updates (FastAPI → Next.js)
  - Money metrics updates (FastAPI → Next.js)
  - VNC stream relay (VM → FastAPI → Next.js)

**Backend ↔ Pinecone Communication:**
- **Python SDK:** FastAPI/LangGraph → Pinecone
  - Embedding creation via `pinecone-client` Python SDK
  - Upsert action embeddings to `action-history` index (tenant-specific namespaces)
  - Upsert anonymized patterns to `collective-intelligence` index (global namespace)
  - Query for semantic pattern matching during task planning (RAG)
  - Metadata filtering for high-success patterns (success_rate >= 0.90)

**Backend ↔ LangGraph Communication:**
- **RPC/HTTP:** FastAPI → LangGraph service
  - Task submission for orchestration
  - Status polling for task completion
  - LangGraph runs as separate FastAPI service

**LangGraph ↔ VM Agent Communication:**
- **RPC/HTTP:** LangGraph → VM Agent (running in tenant VM)
  - Send action commands (click, type, screenshot)
  - Receive action results (success/failure, screenshot data)
  - VM Agent exposes simple HTTP API on localhost

**Backend ↔ Modal Communication:**
- **Python SDK:** FastAPI/LangGraph → Modal
  - Decorated functions deployed to Modal
  - Synchronous function calls trigger GPU inference
  - Modal handles auto-scaling and GPU allocation

**Backend ↔ Cloud Providers:**
- **Hetzner Cloud API:** VM provisioning for regular customers
  - hcloud Python SDK
  - Create/delete servers, manage images, configure networking
- **AWS EC2 API:** VM provisioning for healthcare customers
  - boto3 Python SDK
  - Launch/terminate instances, manage security groups, EBS volumes

**Backend ↔ S3:**
- **boto3 S3 client:** File uploads (screenshots, logs)
  - Pre-signed URLs for secure downloads
  - Lifecycle policies configured via Terraform

**VM Agent ↔ Vision Models:**
- **Modal API:** VM Agent → Modal GPU inference
  - Screenshot uploaded via HTTP
  - Vision model result returned (UI elements, coordinates, text)
  - Models: ScreenAI-5B (fast), Qwen2.5-VL-72B (complex), Molmo-7B (pointing)

## Novel Architectural Patterns

These are the breakthrough innovations in AI CEO that require special architectural attention to ensure AI agents implement them correctly.

### 1. Multi-Cloud VM Orchestration Pattern

**Pattern Name:** Compliance-Based Infrastructure Routing

**Problem:** Need HIPAA compliance for healthcare customers, cost efficiency for regular customers

**Solution:**
```python
# backend/app/services/vm_orchestrator.py
class VMOrchestrator:
    def provision_vm(self, tenant: Tenant) -> VM:
        """Route VM provisioning based on compliance requirements"""
        if tenant.compliance_tier == "hipaa":
            # AWS EC2 with BAA, encryption, HIPAA-compliant setup
            return self.aws_provider.create_instance(
                instance_type="t3.medium",
                ami_id=self.ai_ceo_os_ami_id,
                enable_encryption=True,
                tags={"compliance": "hipaa", "tenant_id": tenant.id}
            )
        else:
            # Hetzner Cloud for cost efficiency
            return self.hetzner_provider.create_server(
                server_type="cx21",
                image=self.ai_ceo_os_snapshot_id,
                location="nbg1"  # Nuremberg, Germany
            )
```

**Why This Matters:** Agents implementing VM provisioning must check `tenant.compliance_tier` and route accordingly. Abstraction through `VMOrchestrator` service prevents cloud-specific logic from leaking into agent code.

**Implementation Requirements:**
- ALL VM provisioning goes through `VMOrchestrator.provision_vm()`
- NEVER call Hetzner/AWS APIs directly from other services
- `Tenant` model MUST have `compliance_tier: Enum['standard', 'hipaa']` field
- VM metadata MUST include tenant_id for tracking

### 2. Hybrid LangGraph Orchestration Pattern

**Pattern Name:** Split Brain Agent Architecture

**Problem:** Need centralized intelligence (Pinecone semantic search, task decomposition) while keeping VM agents lightweight (cheaper infrastructure)

**Solution:**
```
┌─────────────────────────────────────────────────────────┐
│ LangGraph Coordinator (Centralized, runs on cloud)     │
│ - Task decomposition                                    │
│ - Pinecone RAG queries (collective intelligence)       │
│ - Multi-agent coordination                             │
│ - State management                                     │
└────────────────┬────────────────────────────────────────┘
                 │
                 ↓ (HTTP RPC: "Click QuickBooks Customers menu")
┌─────────────────────────────────────────────────────────┐
│ VM Agent (Local, runs in tenant VM)                    │
│ - Screenshot capture (grim)                            │
│ - Vision model calls (Modal API)                       │
│ - Action execution (ydotool)                           │
│ - Verification (screenshot + vision)                   │
└─────────────────────────────────────────────────────────┘
```

**Data Flow Example:**
```
1. User: "Collect payment from Acme Corp"
2. LangGraph Coordinator:
   - Queries Pinecone (RAG): "Collect overdue invoice QuickBooks Desktop"
   - Retrieves semantic patterns from collective intelligence
   - Decomposes: [open_quickbooks, find_invoice, export_pdf, send_email]
3. For each step, LangGraph → VM Agent:
   - "Click Customers menu at coordinates (120, 45)"
4. VM Agent:
   - grim screenshot
   - Modal vision inference (verify Customers menu visible)
   - ydotool click (120, 45)
   - grim screenshot
   - Modal vision inference (verify menu opened)
   - Return success to LangGraph
5. LangGraph continues to next step
```

**Why This Matters:**
- VM agents stay lightweight (~100MB RAM overhead)
- Pattern catalog queries happen once centrally (not per-VM)
- Collective intelligence updates happen at coordinator level
- VMs can be destroyed/recreated without losing coordination state

**Implementation Requirements:**
- LangGraph coordinator runs as separate FastAPI service (not in VMs)
- VM agents expose simple HTTP API: `POST /execute` endpoint
- All Pinecone queries happen in LangGraph (NEVER in VM agents)
- VM agents are stateless (state lives in LangGraph coordinator)

### 3. Planning-Time Vision Model Assignment Pattern (**INTERNAL IMPLEMENTATION**)

**Pattern Name:** Strategic Workflow Planning with Upfront Model Selection

**Problem:** Need intelligent cost/performance optimization while keeping implementation details private from users.

**User-Facing Behavior:**
- User requests a workflow (e.g., "Collect payment from Acme Corp")
- System shows: "Agent will: Open QuickBooks → Find invoice → Export PDF → Send email"
- User sees estimated time: "~2 minutes"
- User clicks "Deploy" → Agent executes workflow

**Internal Implementation:**
```python
# langgraph/nodes/planning_node.py (PRIVATE - NOT USER-FACING)
class PlanningNode:
    async def plan_workflow(self, user_request: str) -> WorkflowPlan:
        """LLM plans entire workflow upfront with vision model assignments"""

        # Step 1: Strategic planning with Llama 3.3 70B
        plan = await llama_planner.decompose_task(user_request)
        # Returns: [open_quickbooks, find_invoice, export_pdf, send_email]

        # Step 2: Assign vision models at planning time (NOT runtime)
        for step in plan.steps:
            if step.type in ["button_click", "form_fill", "menu_navigation"]:
                step.vision_model = "screenai-5b"  # Fast, cheap
            elif step.type in ["document_analysis", "invoice_reading"]:
                step.vision_model = "qwen2.5-vl-72b"  # Complex reasoning
            elif step.type == "coordinate_generation":
                step.vision_model = "molmo-7b"  # Pointing accuracy

        # Step 3: Return workflow plan (model assignments embedded, hidden from user)
        return WorkflowPlan(
            steps=plan.steps,  # Each step knows its assigned model
            estimated_duration=calculate_duration(plan.steps),
            user_preview="Open QuickBooks → Find invoice → Export PDF → Send email"
        )
```

**Data Flow:**
```
1. User: "Collect payment from Acme Corp"
2. Planning Node (LLM):
   - Decomposes into steps
   - Assigns vision models upfront based on step type
   - Calculates estimated time
3. User sees: "Agent will do X, Y, Z. Est: 2 min. Deploy?"
4. User clicks Deploy
5. VM Agent executes steps using pre-assigned models
   - Step 1: Uses ScreenAI (fast UI click)
   - Step 2: Uses Qwen (complex invoice reading)
   - Step 3: Uses ScreenAI (fast export button)
```

**Cost Optimization (73% savings):**
- **Without planning:** 1000 calls/day × $0.08 = $80/day = $2,400/month
- **With planning-time assignment:** (800 × $0.01) + (150 × $0.08) + (50 × $0.02) = $21/day = $630/month

**Privacy Requirements (CRITICAL):**
- NEVER show users which models are being used
- Dashboard shows: "Agent working..." (not "Using Qwen2.5-VL to analyze...")
- Logs visible to users: "Analyzed invoice" (not "Called Qwen2.5-VL-72B API")
- Implementation details are competitive advantage, must remain private

**Implementation Requirements:**
- ALL model assignments happen in `PlanningNode.plan_workflow()` (never at runtime)
- User-facing APIs NEVER expose model names or types
- Error messages show business outcomes (not technical details)
- Monitoring/admin dashboards can show model usage (internal only)

### 4. VNC Stream Relay Pattern

**Pattern Name:** Authenticated VNC Proxy with WebSocket Relay

**Problem:** Users need to see agents working (trust building), but direct VM access is security risk. Need authenticated relay.

**Solution:**
```
User Browser (noVNC client)
    ↓ WebSocket + JWT token
    ↓
FastAPI VNC Proxy (/api/v1/vnc/stream/{agent_id})
    ↓ 1. Validate JWT token
    ↓ 2. Verify user owns tenant that owns agent
    ↓ 3. Lookup agent VM IP address
    ↓ 4. Establish WebSocket connection to wayvnc
    ↓
wayvnc Server (running in tenant VM on port 5900)
    ↓ Streams Wayland desktop via RFB protocol
    ↓
FastAPI relays frames back to browser
```

**Implementation:**
```python
# backend/app/api/v1/vnc.py
@router.websocket("/vnc/stream/{agent_id}")
async def vnc_stream(websocket: WebSocket, agent_id: str, token: str):
    """Relay VNC stream from tenant VM to user browser"""

    # 1. Authenticate user
    user = await verify_jwt_token(token)

    # 2. Verify ownership
    agent = await db.get(Agent, agent_id)
    if agent.tenant.user_id != user.id:
        await websocket.close(code=403)
        return

    # 3. Connect to agent VM wayvnc
    vm_ip = agent.vm_ip_address
    vnc_client = await connect_vnc(vm_ip, port=5900)

    # 4. Relay frames bidirectionally
    await relay_vnc_stream(websocket, vnc_client)
```

**Why This Matters:**
- Users NEVER get direct VM access (security)
- FastAPI validates authentication and authorization
- WebSocket relay adds minimal latency (<50ms)
- Can log/record VNC sessions for audit trails
- Can terminate streams if suspicious activity detected

**Implementation Requirements:**
- wayvnc MUST listen only on localhost in VM (not exposed to internet)
- FastAPI MUST validate JWT token before relaying
- MUST verify user owns tenant that owns agent
- WebSocket connection MUST be encrypted (wss://)
- Rate limit VNC connections (prevent DoS)

### 5. Pinecone Semantic Memory Pattern

**Pattern Name:** Vector-Based Collective Intelligence with Semantic Pattern Matching

**Problem:** Need agents to learn from collective experience across thousands of businesses while maintaining semantic understanding of context.

**Architecture:**
```python
# backend/services/pinecone_client.py
from pinecone import Pinecone, ServerlessSpec

class PineconeClient:
    def __init__(self):
        self.pc = Pinecone(api_key=settings.PINECONE_API_KEY)

        # Index 1: Action History (per-tenant, real-time agent memory)
        self.action_history_index = self.pc.Index("action-history")

        # Index 2: Collective Intelligence (cross-tenant, anonymized patterns)
        self.collective_intel_index = self.pc.Index("collective-intelligence")

    async def save_action_embedding(self, action: AgentAction):
        """Save agent action as vector embedding"""
        embedding = await self.embedding_model.encode(
            f"{action.description} | {action.outcome} | {action.context}"
        )

        self.action_history_index.upsert([(
            action.id,
            embedding,
            {
                "tenant_id": action.tenant_id,
                "agent_id": action.agent_id,
                "action_type": action.type,
                "platform": action.platform,
                "success": action.success,
                "timestamp": action.timestamp.isoformat(),
                "revenue_impact": action.revenue_impact
            }
        )])

    async def query_similar_patterns(self, task_description: str, tenant_id: str):
        """Semantic search for similar successful patterns"""
        query_embedding = await self.embedding_model.encode(task_description)

        # Query collective intelligence first (cross-tenant learning)
        results = self.collective_intel_index.query(
            vector=query_embedding,
            top_k=5,
            filter={"success_rate": {"$gte": 0.90}},  # Only high-success patterns
            include_metadata=True
        )

        return [match.metadata for match in results.matches]
```

**Embedding Strategy:**
```python
# Action History Embeddings (tenant-specific)
"Sent follow-up email to lead John about pricing at 9am Tuesday, lead responded positively within 2 hours | Success | QuickBooks connected, 5 overdue invoices detected"

# Collective Intelligence Embeddings (anonymized, cross-tenant)
"Collections email friendly tone → 45% response rate for high-value customers | Success rate: 0.92 | Usage: 1247 tenants"
```

**Why This Matters:**
- **Semantic Understanding:** Vector search finds conceptually similar patterns, not just keyword matches
- **Cross-Platform Learning:** Agent learns from 1000+ businesses simultaneously
- **Privacy-Preserving:** Collective intelligence embeddings are anonymized (no PII)
- **Real-Time RAG:** LangGraph queries Pinecone during task decomposition for relevant patterns
- **Compounding Moat:** More users = more embeddings = smarter agents = network effects

**Implementation Requirements:**
- ALL Pinecone access goes through `PineconeClient` service (abstraction layer)
- Action embeddings MUST include outcome + context for semantic richness
- Collective intelligence embeddings MUST be anonymized (no tenant/customer PII)
- Query filters MUST isolate tenant data (action history) vs. shared data (collective intelligence)
- Namespace strategy: `action-history-{tenant_id}` vs. `collective-intelligence` (global)

### 6. Pinecone Data Flow (Complete Cycle)

**End-to-end example showing how Pinecone enables collective intelligence:**

```
1. User connects QuickBooks → AI CEO audits business
   ↓
2. AI CEO detects problem → Stores in PostgreSQL
   INSERT INTO business_problems (tenant_id, severity, financial_impact, description)
   VALUES ('acme-corp', 'high', 15000, '5 invoices overdue >45 days, $15k at risk');
   ↓
3. FastAPI triggers agent provisioning
   - Checks tenant.compliance_tier
   - If "hipaa": AWS EC2 (BAA, encrypted)
   - If "standard": Hetzner Cloud (cost-efficient)
   ↓
4. FastAPI creates Agent record in PostgreSQL
   INSERT INTO agents (tenant_id, type, status, platform)
   VALUES ('acme-corp', 'collections', 'active', 'QuickBooks Desktop');
   ↓
5. LangGraph coordinator receives task: "Collect payment from Acme Corp"
   ↓
6. LangGraph queries Pinecone for semantic patterns (RAG)
   query_embedding = embed("Collect overdue invoice from QuickBooks Desktop customer")

   Pinecone returns semantically similar patterns (from 1000+ tenants):
   {
     "matches": [
       {
         "score": 0.94,
         "metadata": {
           "pattern": "Collections email friendly tone → 45% response rate",
           "success_rate": 0.92,
           "usage_count": 1247,
           "platform": "QuickBooks Desktop",
           "action_sequence": ["open_qb", "find_customer", "export_statement", "send_email"]
         }
       }
     ]
   }
   ↓
7. Planning Node (Llama 3.3 70B) uses retrieved patterns
   - Decomposes task based on learned patterns
   - Assigns vision models at planning time (INTERNAL)
   - Creates workflow: [open_qb, find_invoice, export_pdf, send_email]
   ↓
8. VM agent executes using learned pattern
   - No need to discover workflow from scratch
   - Inherits knowledge from 1247 previous executions across platform
   ↓
9. Agent updates PostgreSQL + Pinecone
   - PostgreSQL: Update agent_tasks table with milestones
   - Pinecone: Save action embedding for future RAG queries
   ↓
10. Dashboard displays: "$15,000 recovered by Collections Agent"
    ↓
11. Agent saves successful workflow embedding to Pinecone
    - Anonymized embedding added to collective-intelligence index
    - Includes: action sequence, success rate, platform, outcome
    - Next tenant benefits from this learning via semantic search
```

**Collective Intelligence Loop:**
1. Agent executes task successfully
2. Action embedded as vector: `embed(f"{description} | {outcome} | {context}")`
3. Anonymized embedding saved to `collective-intelligence` index
4. Future semantic queries retrieve this pattern
5. Network effects: More users = richer embeddings = smarter agents

## Implementation Patterns

These patterns ensure consistent implementation across all AI agents:

### Pinecone Integration Requirements

**MUST DO:**
1. **ALL Pinecone communication goes through PineconeClient service** - never call Pinecone API directly
   ```python
   # ✅ CORRECT
   await pinecone_client.save_action_embedding(action_data)

   # ❌ WRONG
   from pinecone import Pinecone
   pc = Pinecone(api_key="...")
   pc.Index("action-history").upsert(...)
   ```

2. **Query Pinecone for semantic patterns BEFORE executing tasks** - use collective intelligence
   ```python
   # Always check for learned patterns first (RAG)
   patterns = await pinecone_client.query_similar_patterns(
       task_description="Collect overdue invoice QuickBooks",
       tenant_id=tenant.id
   )
   if patterns and patterns[0]["success_rate"] > 0.90:
       use_learned_pattern(patterns[0])
   else:
       discover_new_pattern()
   ```

3. **Save successful patterns back to Pinecone** - contribute to network effects
   ```python
   # After successful automation
   await pinecone_client.save_action_embedding(AgentAction(
       description="Opened QuickBooks, found invoice, exported PDF, sent email",
       outcome="Success - customer paid within 24 hours",
       context="QuickBooks Desktop, Collections workflow",
       success=True,
       revenue_impact=15000
   ))
   ```

4. **Anonymize collective intelligence embeddings** - privacy critical
   ```python
   # ✅ CORRECT - Anonymized
   await pinecone_client.save_collective_pattern({
       "pattern": "Collections email friendly tone → 45% response rate",
       "success_rate": 0.92,
       "platform": "QuickBooks Desktop"
       # NO tenant_id, customer names, or PII
   })

   # ❌ WRONG - Contains PII
   await pinecone_client.save_collective_pattern({
       "pattern": "Email to Acme Corp worked well",
       "tenant_id": "acme-corp"  # DON'T INCLUDE THIS
   })
   ```

5. **Use proper namespace isolation** - security critical
   ```python
   # Tenant-specific data (isolated)
   action_history_index.upsert(..., namespace=f"tenant-{tenant_id}")

   # Cross-tenant learning (shared, anonymized)
   collective_intel_index.upsert(..., namespace="collective-intelligence")
   ```

**MUST NOT DO:**
1. Never store tenant PII in collective-intelligence index (anonymize everything)
2. Never bypass PineconeClient abstraction (future optimizations require this)
3. Never assume Pinecone is always available (implement fallback/retry logic)
4. Never query across tenant namespaces (security violation)

### Error Handling Pattern

**Structured Error Handling:**
```python
from app.core.exceptions import (
    VMProvisionError,
    VNCConnectionError,
    InferenceError,
    PortIOError
)

try:
    vm = await vm_orchestrator.provision_vm(tenant)
except HetznerAPIError as e:
    # Retry with exponential backoff (3 attempts)
    logger.error("VM provision failed", extra={
        "tenant_id": tenant.id,
        "error": str(e),
        "attempt": attempt
    })
    raise VMProvisionError(f"Failed to provision VM: {e}")
except Exception as e:
    # Unexpected error - alert on-call
    logger.critical("Unexpected error in VM provisioning", extra={
        "tenant_id": tenant.id,
        "error": str(e),
        "traceback": traceback.format_exc()
    })
    raise
```

**Retry Logic:**
```python
from tenacity import retry, stop_after_attempt, wait_exponential

@retry(
    stop=stop_after_attempt(3),
    wait=wait_exponential(multiplier=1, min=2, max=10)
)
async def call_modal_inference(screenshot: bytes):
    """Retry vision model calls on transient failures"""
    return await modal_client.screenai.remote(screenshot)
```

**User-Facing Errors:**
```python
# Never expose stack traces to users
return {
    "success": False,
    "error": {
        "code": "VM_PROVISION_FAILED",
        "message": "Unable to start agent. Our team has been notified.",
        # No stack trace, no internal details
    }
}
```

### Logging Pattern

**Structured JSON Logging:**
```python
import structlog

logger = structlog.get_logger()

# Log with context
logger.info("agent_task_completed",
    tenant_id=tenant.id,
    agent_id=agent.id,
    task_id=task.id,
    duration_ms=1250,
    revenue_impact=15000
)
```

**Log Levels:**
- **DEBUG:** Development only (verbose details, not in production)
- **INFO:** Normal operations (agent started, task completed)
- **WARNING:** Degraded performance (high inference latency, retry attempts)
- **ERROR:** Operation failures (VM provision failed, vision model timeout)
- **CRITICAL:** System down (database unreachable, Pinecone index unavailable)

**Log Retention:**
- Standard: 7 days (AWS CloudWatch / Datadog)
- Healthcare (HIPAA): 90 days minimum

### API Response Format

**Success Response:**
```json
{
  "success": true,
  "data": {
    "agent_id": "agent-123",
    "status": "active",
    "vm_ip": "10.0.1.50"
  },
  "timestamp": "2025-01-11T10:30:00Z"
}
```

**Error Response:**
```json
{
  "success": false,
  "error": {
    "code": "VM_PROVISION_FAILED",
    "message": "Failed to provision VM for tenant",
    "details": "Hetzner API returned 503 Service Unavailable"
  },
  "timestamp": "2025-01-11T10:30:00Z"
}
```

### Database Model Pattern

**Tenant Model (with compliance tier):**
```python
from sqlalchemy import Column, String, Enum
from sqlalchemy.orm import relationship

class Tenant(Base):
    __tablename__ = "tenants"

    id = Column(String, primary_key=True)
    company_name = Column(String, nullable=False)
    compliance_tier = Column(Enum("standard", "hipaa"), default="standard")
    port_io_entity_id = Column(String, unique=True)

    # Relationships
    agents = relationship("Agent", back_populates="tenant")
    users = relationship("User", back_populates="tenant")
```

**Agent Model:**
```python
class Agent(Base):
    __tablename__ = "agents"

    id = Column(String, primary_key=True)
    tenant_id = Column(String, ForeignKey("tenants.id"))
    type = Column(Enum("collections", "ar", "customer_support", "sdr"))
    status = Column(Enum("provisioning", "active", "paused", "error"))
    vm_ip_address = Column(String)
    vm_provider = Column(Enum("hetzner", "aws"))
    port_io_entity_id = Column(String, unique=True)

    # Relationships
    tenant = relationship("Tenant", back_populates="agents")
    tasks = relationship("AgentTask", back_populates="agent")
```

## Consistency Rules

### Naming Conventions

**Python (Backend, LangGraph, VM Agent):**
- Files: `snake_case.py` (e.g., `vm_orchestrator.py`)
- Classes: `PascalCase` (e.g., `VMOrchestrator`)
- Functions/methods: `snake_case` (e.g., `provision_vm`)
- Constants: `UPPER_SNAKE_CASE` (e.g., `MAX_RETRY_ATTEMPTS`)
- Private methods: `_leading_underscore` (e.g., `_verify_ownership`)

**TypeScript (Frontend):**
- Files: `PascalCase.tsx` for components (e.g., `AgentCard.tsx`)
- Files: `camelCase.ts` for utilities (e.g., `apiClient.ts`)
- Components: `PascalCase` (e.g., `VNCViewer`)
- Functions: `camelCase` (e.g., `fetchAgents`)
- Constants: `UPPER_SNAKE_CASE` (e.g., `API_BASE_URL`)

**Database:**
- Tables: `snake_case` plural (e.g., `tenants`, `agents`, `agent_tasks`)
- Columns: `snake_case` (e.g., `compliance_tier`, `vm_ip_address`)
- Foreign keys: `{table}_id` (e.g., `tenant_id`, `agent_id`)

**API Endpoints:**
- REST: `/api/v1/{resource}` (e.g., `/api/v1/agents`)
- WebSocket: `/ws/{purpose}` (e.g., `/ws/vnc/stream/{agent_id}`)
- Webhooks: `/webhooks/{provider}` (e.g., `/webhooks/port`)

### Code Organization Rules

**Service Layer Pattern:**
- Business logic lives in `backend/app/services/` (NOT in API routes)
- API routes are thin controllers that call services
- Services can call other services but NEVER circular dependencies

**Example:**
```python
# ✅ CORRECT
# backend/app/api/v1/agents.py
@router.post("/agents")
async def create_agent(agent_data: AgentCreate):
    agent = await agent_service.create_agent(agent_data)
    return {"success": True, "data": agent}

# backend/app/services/agent_service.py
async def create_agent(agent_data: AgentCreate) -> Agent:
    vm = await vm_orchestrator.provision_vm(agent_data.tenant)
    port_entity = await port_client.create_agent(...)
    db_agent = await db.agents.create(...)
    return db_agent
```

**Never Put Business Logic in API Routes:**
```python
# ❌ WRONG
@router.post("/agents")
async def create_agent(agent_data: AgentCreate):
    # Don't do VM provisioning here
    if tenant.compliance_tier == "hipaa":
        vm = await boto3_client.create_instance(...)
    # This belongs in a service!
```

### Date/Time Handling

**Always UTC Internally:**
```python
from datetime import datetime, timezone

# ✅ Store in UTC
created_at = datetime.now(timezone.utc)

# ✅ Convert to user timezone only on frontend
# Backend always sends ISO 8601 UTC
return {"created_at": "2025-01-11T10:30:00Z"}
```

**Frontend Display:**
```typescript
// Convert to user's local timezone
const localTime = new Date(agent.created_at).toLocaleString()
```

### Testing Strategy

**Unit Tests (80% coverage goal):**
```python
# backend/tests/test_services/test_vm_orchestrator.py
@pytest.mark.asyncio
async def test_provision_vm_hipaa_tenant():
    tenant = Tenant(compliance_tier="hipaa")
    vm = await vm_orchestrator.provision_vm(tenant)
    assert vm.provider == "aws"
    assert vm.encrypted == True
```

**Integration Tests:**
```python
# Test FastAPI → PostgreSQL
async def test_create_agent_stores_in_db():
    response = await client.post("/api/v1/agents", json=agent_data)
    assert response.status_code == 200
    agent = await db.agents.get(response.json()["data"]["id"])
    assert agent is not None
```

**E2E Tests (Playwright):**
```typescript
// tests/e2e/agent-provisioning.spec.ts
test('user can provision agent and view VNC stream', async ({ page }) => {
  await page.goto('/dashboard')
  await page.click('button:text("Deploy Agent")')
  await page.waitForSelector('.agent-card')
  await page.click('.vnc-viewer-button')
  await expect(page.locator('canvas.noVNC')).toBeVisible()
})
```

## Security Architecture

**Authentication Flow:**
1. User logs in via NextAuth.js (OAuth or email/password)
2. NextAuth generates session cookie
3. Frontend calls `/api/auth/session` to get JWT token
4. JWT token included in Authorization header for FastAPI calls
5. FastAPI verifies JWT signature and expiration

**Authorization:**
- User can only access their own tenant's data
- FastAPI checks: `agent.tenant.user_id == current_user.id`
- Database queries filter by tenant_id automatically

**HIPAA Compliance (AWS tenants):**
- EBS volumes encrypted at rest (AES-256)
- BAA signed with AWS (via AWS Artifact)
- Audit logs retained 90 days minimum
- S3 buckets encrypted (SSE-S3)
- No PHI stored in Pinecone collective-intelligence index (anonymize patterns)

**VNC Security:**
- wayvnc listens only on localhost (not exposed)
- FastAPI proxy validates JWT before relaying
- WebSocket encrypted (wss://)
- Can record streams for audit (HIPAA requirement)

## Performance Targets

**Response Times:**
- API endpoints: <200ms (p95)
- Vision inference: <200ms ScreenAI, <800ms Qwen (p95)
- Dashboard load: <1s (first contentful paint)
- VNC latency: <100ms (p95)

**Throughput:**
- Support 10,000 concurrent tenants by Month 6
- Support 100,000+ tenants by Year 2
- 95%+ agent success rate on tasks

**Scaling Strategy:**
- PostgreSQL: Read replicas for analytics queries
- FastAPI: Horizontal scaling (load balancer + multiple instances)
- LangGraph: Separate service, can scale independently
- Modal: Auto-scales GPUs (serverless)

## Deployment Architecture

**Environments:**
- **Local:** docker-compose (PostgreSQL, FastAPI, Next.js)
- **Staging:** Hetzner VMs + AWS RDS (mirrors production)
- **Production:**
  - FastAPI: Hetzner Cloud VMs (behind load balancer)
  - PostgreSQL: AWS RDS (Multi-AZ for HA)
  - Next.js: Vercel (automatic deployment)
  - LangGraph: Hetzner Cloud VM (separate instance)
  - Agent VMs: Hetzner (standard) / AWS (HIPAA)

**CI/CD:**
- GitHub Actions for tests + deployment
- Backend tests run on every PR
- Frontend tests run on every PR
- Staging deploy on merge to `main`
- Production deploy on git tag (manual approval)

## Development Environment

### Prerequisites

- Python 3.11.7 with pip
- Node.js 20.11.0 LTS with npm/pnpm
- PostgreSQL 18 (local or Docker)
- Docker & Docker Compose
- Hetzner Cloud account + API token
- AWS account + credentials (for HIPAA customers)
- Pinecone account + API key (serverless indexes)
- Embedding model API access (for vector embeddings)

### Setup Commands

```bash
# Clone repository
git clone https://github.com/your-org/ai-ceo.git
cd ai-ceo

# Backend setup
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env  # Configure environment variables
alembic upgrade head  # Run database migrations

# Frontend setup
cd ../frontend
npm install
cp .env.example .env.local  # Configure environment variables

# Start local development stack
cd ..
docker-compose up -d  # Starts PostgreSQL, Redis, etc.

# Run backend (terminal 1)
cd backend
uvicorn app.main:app --reload --port 8000

# Run frontend (terminal 2)
cd frontend
npm run dev  # Starts Next.js on port 3000

# Run LangGraph coordinator (terminal 3)
cd langgraph
python main.py  # Starts LangGraph service on port 8001
```

## Critical Architecture Decisions

### ADR-001: Multi-Cloud Strategy (Hetzner + AWS)

**Decision:** Use Hetzner Cloud for regular customers, AWS EC2 for healthcare customers

**Rationale:**
- Hetzner: 90% margins (€6 cost vs $99-299 pricing)
- AWS: HIPAA BAA available, compliance requirement for healthcare
- Multi-cloud adds complexity but margin difference is massive ($34-170 more profit per customer)

**Consequences:**
- Need to maintain two cloud provider integrations
- VMOrchestrator abstraction shields rest of codebase
- Can optimize per-customer type (cost vs compliance)

### ADR-002: Hybrid LangGraph Architecture

**Decision:** Centralized LangGraph coordinator + lightweight VM execution agents

**Rationale:**
- Centralized: Pinecone semantic search (RAG), collective intelligence, task decomposition
- Lightweight VM agents: Cheaper infrastructure, stateless, easily replaced
- Avoids having full LangGraph + Pinecone client in every VM (~500MB+ overhead)

**Consequences:**
- Network latency between coordinator and VM agents (<50ms typical)
- Coordinator becomes critical service (needs high availability)
- VM agents can be destroyed/recreated without state loss
- All Pinecone queries happen at coordinator level (single point for collective intelligence)

### ADR-003: Pinecone Semantic Memory for Collective Intelligence

**Decision:** Use Pinecone vector database for cross-platform agent learning and RAG

**Rationale:**
- **Semantic Understanding:** Vector search finds conceptually similar patterns (not just keyword matching)
- **Compounding Moat:** Network effects - more users = richer embeddings = smarter agents
- **Privacy-Preserving:** Collective intelligence embeddings are anonymized (no PII)
- **Real-Time RAG:** LangGraph queries Pinecone during planning for relevant patterns
- **Proprietary from Day 1:** Unlike Port.io, Pinecone data structure is custom-built competitive advantage

**Consequences:**
- ALL Pinecone access through PineconeClient abstraction (future optimizations)
- Two indexes required: `action-history` (tenant-specific) and `collective-intelligence` (cross-tenant)
- Must carefully anonymize collective intelligence embeddings (privacy + competitive advantage)
- Embedding quality directly impacts agent performance (invest in good embedding models)

### ADR-004: Planning-Time Vision Model Assignment (**INTERNAL**)

**Decision:** LLM plans workflow upfront with vision model assignments, user only sees business outcomes

**Rationale:**
- **73% Cost Savings:** Intelligent routing (ScreenAI-5B for 80% of tasks, Qwen2.5-VL-72B for 15%, Molmo-7B for 5%)
- **Competitive Advantage:** Model selection is proprietary, must remain hidden from users/competitors
- **User Experience:** Users see "Agent will do X, Y, Z. Est: 2 min" (not which models are used)
- **Planning-Time vs Runtime:** Assignment happens during workflow planning (not runtime) for efficiency

**Consequences:**
- NEVER expose model names/types in user-facing APIs, dashboards, or logs
- Error messages show business outcomes ("Failed to analyze invoice") not technical details ("Qwen API timeout")
- Monitoring/admin tools can show model usage (internal only, competitive intelligence)
- All model assignment logic lives in `PlanningNode.plan_workflow()` (single source of truth)

---

**Generated by BMAD Decision Architecture Workflow v1.0**
**Date:** 2025-01-11
**Updated:** 2025-11-12 (Port.io → Pinecone migration, Planning-Time Vision Model Assignment)
**For:** AI CEO Platform
**Project Level:** 4 (Complex Multi-System Platform)

**Document Status:** ✅ Updated and Ready for Implementation
**Architecture Version:** 2.0 (LangGraph + Pinecone + PostgreSQL)

**Key Changes from v1.0:**
- Replaced Port.io with Pinecone semantic memory for collective intelligence
- Added Planning-Time Vision Model Assignment pattern (INTERNAL implementation detail)
- Updated all data flows to use LangGraph + Pinecone RAG
- Marked LLM/model implementation details as INTERNAL (privacy requirement)
- Adopted hybrid starter template approach (cherry-pick from FastAPI + LangGraph templates)

**Next Steps:**
1. ✅ All technology versions pinned and verified
2. Share this document with all implementing AI agents
3. Run solutioning-gate-check workflow (validate PRD v3.0 → Architecture v2.0 → Stories alignment)
4. Begin Phase 1 implementation (Dual Agent Demo with Planning-Time Model Assignment)
5. Set up Pinecone organization and indexes (`action-history`, `collective-intelligence`)
6. Provision Hetzner Cloud and AWS accounts
7. Build AI CEO OS base image
