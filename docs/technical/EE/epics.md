# AI CEO - Epic Breakdown (Architecture-Aligned)

**Author:** Bailey
**Date:** 2025-11-11
**Project Level:** High Complexity SaaS B2B Platform
**Target Scale:** Enterprise-ready with network effects moat
**Architecture Reference:** [architecture.md](./architecture.md) (Validated 94% Pass Rate)
**Aligned With:** Decision Summary (Lines 31-49), Version Verification (Lines 58-75), Novel Patterns (Lines 372-753)

---

## Overview

This document provides the complete epic and story breakdown for AI CEO, **fully aligned with the validated architecture.md** (94% pass rate). All technology decisions, versions, and patterns match the authoritative architecture document.

**Key Alignment Changes from Previous Version:**
- ✅ Epic 2: Replaced MLX-LM local inference → Modal cloud GPU integration
- ✅ Epic 3: Replaced browser automation → AI CEO OS + Wayland desktop automation
- ✅ Epic 4: Replaced Docker VNC → Multi-cloud VM provisioning (Hetzner + AWS)
- ✅ Epic 9: Added CEO Dashboard (Next.js 15.1.0 + React 19.2)
- ✅ Epic 6: Updated to reflect Hybrid LangGraph architecture
- ✅ Epic 7: Added wayvnc security considerations

---

## Architecture-Aligned Epic Structure

AI CEO's implementation is structured around **9 architectural epics** that map directly to the validated technology stack and enable Week 1 MVP → Year 2 production evolution.

### Epic Mapping to Architecture

| Epic | Architecture Layer | Primary Technologies | Architecture Reference |
|------|-------------------|---------------------|------------------------|
| **Epic 1** | Foundation & Core Infrastructure | FastAPI 0.121.1, PostgreSQL 18, SQLAlchemy 2.0.44 | Lines 260-277, 88-233 |
| **Epic 2** | AI Inference Layer | vLLM, OmniParser, Qwen2.5-VL-7B, Claude Sonnet 4, Pinecone | Lines 264-268, 303-311, 469-524 |
| **Epic 3** | AI CEO OS & Wayland Automation | Ubuntu 22.04, KWin + Wayland, ydotool, grim, Flatpak | Lines 148-161, 292-310, 332-352 |
| **Epic 4** | Multi-Cloud VM Provisioning | Hetzner Cloud (hcloud 2.11.0), AWS EC2 (boto3 1.40.70), wayvnc 0.9.1 | Lines 275-286, 314-327, 373-412, 526-585 |
| **Epic 5** | Pinecone Collective Intelligence | Pinecone serverless, text-embedding-3-small, RAG retrieval | Lines 347-377 (Pinecone integration) |
| **Epic 6** | AI CEO Brain & Orchestration | LangGraph 0.2.65 (Hybrid: Central + VM agents) | Lines 299-302, 414-467, 453-508 |
| **Epic 7** | Privacy, Security & Compliance | JWT, wayvnc localhost-only, FastAPI VNC proxy | Lines 273-277, 526-585, 1105-1150 |
| **Epic 8** | Collective Intelligence & RL | Pinecone pattern library, RL-based optimization | Lines 347-377 (Pinecone), Epic 5 integration |
| **Epic 9** | CEO Dashboard (Next.js + React) | Next.js 15.1.0, React 19.2, React Query 5.62.8, noVNC 1.1.6 | Lines 241-257, 279-297, 315-323 |

### Sequencing Rationale

1. **Epic 1** establishes foundation (must come first) - PostgreSQL, FastAPI, project structure
2. **Epic 2** sets up self-hosted vLLM inference - OmniParser + Qwen2.5-VL-7B vision, Claude Sonnet 4 strategic brain, Pinecone collective intelligence
3. **Epic 3** builds AI CEO OS - Ubuntu 22.04 LTS with Wayland automation stack
4. **Epic 4** implements multi-cloud provisioning - Hetzner (regular) + AWS (HIPAA) VMs with wayvnc
5. **Epic 5** integrates Pinecone collective intelligence - Required before agent orchestration
6. **Epic 6** implements AI CEO brain - Hybrid LangGraph (central coordinator + VM agents)
7. **Epic 7** adds security throughout - Interwoven from start, not a final phase
8. **Epic 8** enables self-learning - Builds on working agent foundation from Epic 6
9. **Epic 9** delivers CEO Dashboard - User-facing interface with VNC streaming

This structure delivers:
- ✅ Clear architectural boundaries aligned with validated decisions
- ✅ Multi-cloud strategy (Hetzner 90% margins + AWS HIPAA compliance)
- ✅ Week 1 MVP capability (Epics 1-6 minimal stories)
- ✅ Production-ready foundation (Epic 7 security from start)
- ✅ Scalable learning infrastructure (Epic 8 network effects)
- ✅ Trust-building transparency (Epic 9 live VNC streaming)

---

## Epic 1: Core Platform Foundation & Repository Setup

**Goal:** Establish the technical foundation using FastAPI 0.121.1 + PostgreSQL 18, configure database with complete schema, set up project structure, and create production-ready monitoring/logging infrastructure.

**Business Value:** Week 1 infrastructure that supports all subsequent development with production-ready monitoring, logging, and deployment from day one.

**Architecture References:**
- [architecture.md - Project Structure](./architecture.md) Lines 88-233
- [architecture.md - Technology Stack Details](./architecture.md) Lines 255-411
- [architecture.md - Decision Summary](./architecture.md) Lines 31-49

---

### Story 1.1: Initialize FastAPI 0.121.1 Backend Project

As a developer,
I want to initialize the AI CEO backend project with FastAPI 0.121.1,
So that I have a solid foundation with async support and automatic OpenAPI documentation.

**Acceptance Criteria:**

**Given** I have Python 3.11.7 installed
**When** I create the FastAPI backend project
**Then** I have a working FastAPI application with async endpoints

**And** The application includes:
- FastAPI 0.121.1 with async endpoints
- PostgreSQL 18 connection setup (asyncpg driver)
- SQLAlchemy 2.0.44 async ORM
- Pydantic v2 for request/response validation
- CORS middleware for Next.js frontend communication
- Automatic OpenAPI documentation at `/docs`

**And** I can run `uvicorn app.main:app --reload` and access API docs at `http://localhost:8000/docs`

**Prerequisites:** None (first story)

**Technical Notes:**
- Create `backend/` directory structure from architecture.md lines 88-128
- Install dependencies: `pip install fastapi==0.121.1 uvicorn[standard] sqlalchemy==2.0.44 asyncpg psycopg2-binary alembic pydantic pydantic-settings`
- Configure .env file structure with environment variables
- Create `backend/app/main.py` as FastAPI entry point
- **Architecture Decision Reference:** Lines 260-264 (FastAPI high-performance async)

---

### Story 1.2: Implement Complete PostgreSQL 18 Database Schema

As a developer,
I want to create the full PostgreSQL 18 database schema with all tables, indexes, and relationships,
So that I can store tenant state, agent tasks, credentials, and audit logs securely.

**Acceptance Criteria:**

**Given** PostgreSQL 18 is running (via Docker or local install)
**When** I execute the database initialization script via Alembic migrations
**Then** All tables are created with proper constraints

**And** The schema includes:
- **Core Tables:** tenants (with compliance_tier: standard/hipaa), users, agents, agent_tasks
- **Money Metrics:** money_spent, money_made, net_profit (calculated)
- **Credentials:** Encrypted platform credentials, API tokens
- **Audit Logs:** All sensitive operations logged
- **Proper Indexes:** Performance-optimized queries on tenant_id, agent_id, status, created_at
- **Cascading Deletes:** Tenant deletion removes all related data (GDPR compliance)

**And** Database models match architecture.md lines 265-277 (PostgreSQL stores: Tenants, Agents, AgentTasks, MoneyMetrics, Users)
**And** I can query the database and verify schema matches architecture decisions

**Prerequisites:** Story 1.1 (FastAPI project initialized)

**Technical Notes:**
- Create SQLAlchemy models in `backend/app/models/`:
  - `tenant.py` (with compliance_tier enum: 'standard', 'hipaa')
  - `agent.py` (with vm_provider enum: 'hetzner', 'aws')
  - `task.py` (AgentTask execution logs)
  - `metrics.py` (MoneyMetrics: spent/made/profit)
  - `user.py` (Users with NextAuth.js integration)
- Use Alembic for database migrations: `alembic init alembic`
- Create indexes for all foreign keys and query patterns
- Connection pooling via asyncpg
- **Architecture Reference:** Lines 265-277 (PostgreSQL ACID transactions for financial data)

---

### Story 1.3: Configure Development Environment with Docker Compose

As a developer,
I want a complete development environment setup,
So that I can run PostgreSQL, Redis, and other services locally with one command.

**Acceptance Criteria:**

**Given** I have Docker and Docker Compose installed
**When** I run `docker-compose up -d`
**Then** All development services start successfully

**And** The following containers are running:
- **postgres:** PostgreSQL 18 with persistent volume
- **redis:** Redis cache for task queue and WebSocket connection management
- **Optional future:** Prometheus + Grafana for monitoring

**And** Services have proper health checks and dependencies
**And** Environment variables are loaded from .env file
**And** Volumes persist data across container restarts

**Prerequisites:** Story 1.2 (Database schema ready)

**Technical Notes:**
- Create `docker-compose.yml` in project root
- Configure PostgreSQL 18 container with:
  - `POSTGRES_DB=aiceo`
  - `POSTGRES_USER` and `POSTGRES_PASSWORD` from .env
  - Volume: `postgres_data:/var/lib/postgresql/data`
- Configure Redis container for caching
- Set restart policies: `restart: unless-stopped`
- Health checks for PostgreSQL: `pg_isready -U $POSTGRES_USER`
- **Architecture Reference:** Lines 265-277 (PostgreSQL 18 database)

---

### Story 1.4: Set Up Project Structure and Code Organization

As a developer,
I want a well-organized project structure following architecture patterns,
So that code is maintainable and follows the validated architecture design.

**Acceptance Criteria:**

**Given** The FastAPI backend is initialized
**When** I create the complete directory structure
**Then** The project follows the architecture-defined organization (lines 88-233)

**And** The structure includes:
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
│   │   ├── schemas/                  # Pydantic schemas
│   │   ├── services/                 # Business logic layer
│   │   │   ├── vm_orchestrator.py    # Multi-cloud VM management
│   │   │   ├── langgraph_coordinator.py  # LangGraph RPC client
│   │   │   ├── port_io_client.py     # Port.io integration
│   │   │   ├── modal_inference.py    # Modal GPU inference calls
│   │   │   └── vnc_proxy.py          # Authenticated VNC relay
│   │   └── main.py                   # FastAPI app entry point
│   ├── alembic/                      # Database migrations
│   ├── tests/                        # pytest tests
│   ├── requirements.txt              # Python dependencies
│   └── Dockerfile
├── langgraph/                        # LangGraph Orchestration Service
├── vm-agent/                         # Lightweight VM Execution Agent
├── ai-ceo-os/                        # Custom Linux OS Build Scripts
├── frontend/                         # Next.js 15 Dashboard
└── infrastructure/                   # Terraform configs
```

**Prerequisites:** Story 1.1 (Project initialized)

**Technical Notes:**
- Structure defined in architecture.md lines 88-233
- Create __init__.py files for all Python packages
- Add README.md files explaining each module's purpose
- Set up .gitignore for Python, Docker, IDE files
- **Naming Conventions (Lines 1008-1032):**
  - Files: `snake_case.py`
  - Classes: `PascalCase`
  - Functions: `snake_case`
  - Constants: `UPPER_SNAKE_CASE`

---

### Story 1.5: Implement Structured Logging and Monitoring

As a developer,
I want structured JSON logging with proper log levels,
So that I can debug issues and monitor system performance in production.

**Acceptance Criteria:**

**Given** The application is running
**When** Events occur (API calls, agent tasks, errors)
**Then** Structured JSON logs are emitted

**And** Logging includes:
- **Structlog Configuration:** JSON format with timestamps, levels, context
- **Log Levels (Lines 929-935):**
  - DEBUG: Development only (verbose details, not in production)
  - INFO: Normal operations (agent started, task completed)
  - WARNING: Degraded performance (high inference latency, retry attempts)
  - ERROR: Operation failures (VM provision failed, vision model timeout)
  - CRITICAL: System down (database unreachable, Port.io webhook verification failed)
- **Structured Context:** tenant_id, agent_id, task_id for filtering
- **Log Retention:** Standard 7 days, Healthcare (HIPAA) 90 days minimum

**And** Logs can be queried by tenant_id, agent_id, task_id
**And** All PII is tokenized before logging (NEVER log PII in plain text)

**Prerequisites:** Story 1.3 (Development environment running)

**Technical Notes:**
- Use structlog library for structured logging
- Configure JSON formatting: `pip install structlog python-json-logger`
- Add correlation IDs to track requests across services
- **Critical:** Never log PII in plain text (use tokens only) - Lines 254, 1071-1087
- Store logs in structured format for easy querying
- **Architecture Reference:** Lines 912-939 (Structured JSON Logging)

---

### Story 1.6: Implement Error Handling and Retry Logic

As a developer,
I want resilient error handling with exponential backoff,
So that transient failures don't break agent execution.

**Acceptance Criteria:**

**Given** An operation that may fail temporarily (API call, VM provisioning, Modal inference)
**When** The operation fails
**Then** It retries with exponential backoff

**And** Retry logic includes:
- **Tenacity Library Integration:** Configurable retry strategies
- **Retry Strategies (Lines 885-896):**
  - VM provisioning: 3 attempts, exponential backoff
  - Modal inference: 3 attempts with tenacity
  - Port.io API calls: Retry with exponential backoff
- **Error Categorization:** Transient (retry) vs. permanent (fail fast)
- **Circuit Breaker Pattern:** Stop retrying if service consistently fails

**And** All retries are logged with attempt count at WARNING level
**And** After exhausting retries, clear error messages are returned
**And** User-facing errors never expose stack traces (Lines 898-909)

**Prerequisites:** Story 1.5 (Logging configured)

**Technical Notes:**
- Use tenacity library: `pip install tenacity`
- Implement retry decorators from architecture.md lines 885-896
- Configure per-operation retry strategies
- Add jitter to avoid thundering herd
- **Error Response Format (Lines 956-966):**
  ```json
  {
    "success": false,
    "error": {
      "code": "VM_PROVISION_FAILED",
      "message": "Unable to start agent. Our team has been notified.",
      "details": "Hetzner API returned 503 Service Unavailable"
    },
    "timestamp": "2025-01-11T10:30:00Z"
  }
  ```

---

## Epic 2: Self-Hosted AI Inference Layer

**Goal:** Deploy self-hosted vLLM infrastructure for vision and strategic reasoning (OmniParser + Qwen2.5-VL-7B + Claude Sonnet 4 API), establish Pinecone collective intelligence, and build LangGraph orchestration for the AI CEO brain.

**Business Value:** 75% cost reduction vs serverless ($12.19/agent vs $23.92), predictable costs at scale, full control over inference infrastructure, and 220ms vision latency. Simplified 2-model vision stack eliminates routing complexity.

**Architecture References:**
- [architecture.md - Agent Orchestration Stack](./architecture.md) Lines 347-377 (vLLM + OmniParser)
- [PRD.md - 3-Layer Architecture](./PRD.md) (Claude strategic brain, Qwen vision, Pinecone collective intelligence)
- [MVP-TECH-STACK-FINAL.md](./MVP-TECH-STACK-FINAL.md) (Complete deployment guide)

---

### Story 2.1: Provision Hetzner GPU Server and Install vLLM

As a developer,
I want Hetzner CCX43 GPU server provisioned with vLLM installed,
So that I can run Qwen2.5-VL-7B inference with 200ms latency and 50 agents/GPU capacity.

**Acceptance Criteria:**

**Given** I have Hetzner Cloud account access
**When** I provision CCX43 GPU server and install vLLM
**Then** vLLM is running and ready to serve Qwen2.5-VL-7B

**And** Server provisioning includes:
- Hetzner CCX43 server: L40S GPU, 48GB VRAM, 8 vCPU, 64GB RAM
- Ubuntu 22.04 LTS installed
- CUDA 12.1+ drivers installed
- Docker installed and configured
- vLLM installed via pip or Docker

**And** vLLM configuration includes:
- Model: `Qwen/Qwen2.5-VL-7B-Instruct`
- Port: 8001 (vision inference)
- GPU memory utilization: 90%
- Max concurrent requests: 50
- Tensor parallelism: 1 (single GPU)

**And** I can curl `http://gpu-server:8001/v1/chat/completions` and get valid response
**And** Server costs $190/month with 50 agent capacity ($3.80/agent)

**Prerequisites:** Epic 1 Story 1.1 (Infrastructure planning)

**Technical Notes:**
- Follow [MVP-TECH-STACK-FINAL.md](./MVP-TECH-STACK-FINAL.md) vLLM installation guide
- vLLM GitHub: https://github.com/vllm-project/vllm
- Enable PagedAttention and continuous batching (24x faster than HuggingFace)
- Test with vision tasks: screenshot analysis, UI element detection
- **Architecture Reference:** Lines 347-377 (vLLM deployment on Hetzner)
- **Cost Model:** $190/month ÷ 50 agents = $3.80/agent/month

---

### Story 2.2: Deploy OmniParser CPU Service

As a developer,
I want OmniParser deployed on Hetzner CCX22 CPU server,
So that agents can parse UI elements in 10ms with zero GPU cost.

**Acceptance Criteria:**

**Given** I have Hetzner CCX22 CPU server provisioned
**When** I deploy OmniParser service
**Then** OmniParser is running and accessible via HTTP API

**And** OmniParser deployment includes:
- Hetzner CCX22 server: 4 vCPU, 16GB RAM (CPU-only, no GPU)
- Ubuntu 22.04 LTS
- Python 3.11+ environment
- OmniParser from Microsoft Research (CPU-optimized)
- FastAPI service on port 8000

**And** OmniParser API includes:
- POST `/parse` endpoint accepting screenshot bytes
- Response: JSON with detected elements (buttons, text fields, icons)
- Performance: ~10ms per parse (CPU-based)
- Capacity: 100+ agents per server
- Output format: `{"elements": [{"type": "button", "box": [x1, y1, x2, y2], "text": "Submit"}]}`

**And** I can send screenshots and receive parsed UI elements in <10ms
**And** Server costs $43/month with 50+ agent capacity ($0.86/agent)

**Prerequisites:** Story 2.1 (Infrastructure ready)

**Technical Notes:**
- OmniParser: https://github.com/microsoft/OmniParser
- CPU-based parsing (no GPU required)
- Stage 1 of 2-stage vision pipeline: OmniParser → Qwen
- Create `backend/app/services/omniparser_client.py`
- **Architecture Reference:** Lines 347-377 (OmniParser CPU deployment)
- **Cost Model:** $43/month ÷ 50 agents = $0.86/agent (included in $4.35 VM hosting)

---

### Story 2.3: Integrate Claude Sonnet 4 Strategic Brain

As a developer,
I want Claude Sonnet 4 API integrated as the strategic reasoning brain,
So that AI CEO can perform McKinsey-level business analysis on text data.

**Acceptance Criteria:**

**Given** I have Anthropic API key
**When** I integrate Claude Sonnet 4 via API
**Then** Strategic brain is accessible for business reasoning tasks

**And** Claude Sonnet 4 integration includes:
- Anthropic Python SDK installed
- API key configured in environment
- Strategic reasoning prompts designed
- Input: Business data (text only - no vision)
- Output: Strategic recommendations, task prioritization
- Temperature: 0.7 for balanced reasoning
- Max tokens: 4096 for detailed analysis

**And** Claude usage includes:
- Business context analysis
- Task decomposition and prioritization
- Strategic decision recommendations
- Natural language understanding of business goals
- Cost: $3.83/agent/month (~100 conversations)

**And** API calls have proper error handling and retry logic
**And** Usage is tracked for billing (input/output tokens)

**Prerequisites:** Story 2.1 (Infrastructure ready)

**Technical Notes:**
- Claude Sonnet 4 API (not self-hosted - API only)
- Model ID: `claude-sonnet-4-20250514`
- Input: $3/M tokens, Output: $15/M tokens
- Average conversation: ~10K input + 2K output tokens
- 100 conversations/month = $3.83/agent
- Create `backend/app/services/claude_client.py`
- **Architecture Reference:** PRD.md Layer 1 (Strategic Brain)
- **Cost Model:** See PRD.md conversation pricing section

---

### Story 2.4: Set Up Pinecone Collective Intelligence Database

As a developer,
I want Pinecone vector database configured for collective intelligence,
So that agents can learn from successful workflows across 1000+ businesses.

**Acceptance Criteria:**

**Given** I have Pinecone account
**When** I configure Pinecone index and embeddings
**Then** Collective intelligence database is ready for RAG retrieval

**And** Pinecone setup includes:
- Pinecone serverless index created
- Embedding model: `text-embedding-3-small` (OpenAI) or similar
- Dimension: 1536 (for text-embedding-3-small)
- Metric: cosine similarity
- Namespaces: workflows, patterns, successful_tasks

**And** Database schema includes:
- Workflow vectors (successful task sequences)
- Business pattern vectors (industry-specific workflows)
- Error resolution vectors (how to fix common issues)
- Metadata: business_type, task_type, success_rate, timestamp

**And** I can store and retrieve workflow patterns via similarity search
**And** Cost: ~$0.10/agent/month for vector storage

**Prerequisites:** Story 2.1 (Infrastructure ready)

**Technical Notes:**
- Pinecone serverless (not pod-based) for cost efficiency
- Store successful workflows as vectors
- RAG retrieval before task execution: "How did other agents handle similar tasks?"
- Create `backend/app/services/pinecone_client.py`
- **Architecture Reference:** PRD.md Layer 3 (Collective Intelligence)
- **Cost Model:** ~$70-100/month total = $0.10/agent for 1000 agents

---

### Story 2.5: Build LangGraph Orchestration Layer

As a developer,
I want LangGraph orchestration layer built to coordinate all AI services,
So that the AI CEO brain can execute complex multi-step workflows.

**Acceptance Criteria:**

**Given** All AI services are deployed (OmniParser, Qwen, Claude, Pinecone)
**When** I build LangGraph orchestration layer
**Then** Agent can execute end-to-end workflows with all 3 layers

**And** LangGraph orchestration includes:
- LangGraph state machine for workflow execution
- Nodes: Strategic Planning (Claude), Vision Analysis (OmniParser + Qwen), Action Execution
- Edges: Conditional routing based on task type and business context
- State: Current task, business context, workflow history
- Checkpointing: Save/restore workflow state

**And** Orchestration flow:
1. User provides business goal → Claude strategic planning
2. Claude breaks down into tasks → Pinecone retrieves similar workflows
3. For each task: OmniParser parses screen → Qwen predicts action
4. Execute action → Verify result → Continue or retry
5. Store successful workflows → Pinecone for collective learning

**And** I can execute "Post on LinkedIn" and see agent complete the workflow
**And** Workflow state is persisted and recoverable on failures

**Prerequisites:** Stories 2.1-2.4 (All AI services deployed)

**Technical Notes:**
- LangGraph for multi-agent orchestration
- Create `backend/app/orchestration/langgraph_agent.py`
- State machine nodes: StrategicBrain, VisionAnalysis, ActionExecution, Verification
- Integrate all services: Claude, Qwen (via vLLM), OmniParser, Pinecone
- **Architecture Reference:** architecture.md LangGraph orchestration section
- **3-Layer Flow:** Claude (strategic) → Qwen (vision) → Pinecone (collective intelligence)

---

### Story 2.6: Build Two-Stage Vision Pipeline (OmniParser → Qwen)

As a developer,
I want two-stage vision pipeline coordinating OmniParser and Qwen2.5-VL-7B,
So that agents get 220ms total latency with simplified architecture.

**Acceptance Criteria:**

**Given** OmniParser and Qwen vLLM are deployed
**When** Agent needs to analyze UI and predict action
**Then** Pipeline executes: OmniParser parse (10ms) → Qwen action prediction (200ms)

**And** Vision pipeline implementation includes:
- **Stage 1:** OmniParser parses screenshot → UI element bounding boxes
- **Stage 2:** Qwen2.5-VL-7B receives screenshot + OmniParser boxes → predicts action
- Total latency: 220ms (10ms + 200ms + 10ms network)
- Single vision model (no routing complexity)
- Deterministic pipeline (always OmniParser → Qwen)

**And** Pipeline handles:
- UI element detection (buttons, text fields, icons)
- Action prediction (click, type, scroll)
- Coordinate generation (x, y from bounding boxes)
- Verification (screenshot analysis to confirm action success)

**And** Cost comparison:
- Old multi-model: $0.08/action (Qwen-72B) or $0.01-0.08 with routing
- New simplified: $0.02/action (75% reduction)

**Prerequisites:** Stories 2.1, 2.2 (vLLM + OmniParser deployed)

**Technical Notes:**
- Create `backend/app/services/vision_pipeline.py`
- Simplified 2-stage pipeline (no multi-model routing)
- OmniParser provides semantic understanding → Qwen uses it for action prediction
- **Architecture Reference:** Lines 347-377 (Two-stage vision pipeline)
- **Cost Model:** $3.80/agent/month (Qwen inference on vLLM)

---

## Epic 3: AI CEO OS & Wayland Desktop Automation

**Goal:** Build custom AI CEO OS based on Ubuntu 22.04 LTS + KWin + Wayland, integrate ydotool for input injection, grim for screenshots, wayvnc 0.9.1 for VNC streaming, and configure Flatpak repository for universal app support (18,000+ apps).

**Business Value:** Universal platform compatibility enabling agents to work with ANY desktop application immediately, no API partnerships needed, 100% coverage from day one. Wayland provides security-by-design and modern architecture.

**Architecture References:**
- [architecture.md - AI CEO OS Stack](./architecture.md) Lines 148-161, 187-200, 332-352
- [architecture.md - Wayland Automation Infrastructure](./architecture.md) Lines 292-310
- [architecture.md - Epic to Architecture Mapping](./architecture.md) Line 240

---

### Story 3.1: Set Up Ubuntu 22.04 Base System

As a developer,
I want Ubuntu 22.04 LTS base system configured for AI CEO OS,
So that I have a minimal, customizable foundation for the automation stack.

**Acceptance Criteria:**

**Given** I have access to a VM or physical machine
**When** I install Ubuntu 22.04 LTS base system
**Then** I have a minimal Linux installation ready for desktop configuration

**And** Ubuntu 22.04 LTS setup includes:
- Ubuntu 22.04 LTS base installation (ubuntu-minimal)
- apt package manager configured
- System updates applied
- Network configuration (netplan)
- SSH access configured for remote management
- Base packages: `build-essential`, `git`, `vim`, `sudo`
- cloud-init for cloud deployment automation

**And** System boots successfully
**And** Package manager works: `apt update && apt upgrade`
**And** User account 'aiceo' created with sudo privileges

**Prerequisites:** Epic 1 Story 1.3 (Infrastructure ready)

**Technical Notes:**
- Follow Ubuntu 22.04 LTS Server installation guide
- Use minimal installation (ubuntu-minimal, no bloat)
- Configure systemd services for networking
- Create `ubuntu-deployment/base/packages.txt` with required packages
- **Architecture Reference:** Lines 187-200, 332-334 (Ubuntu 22.04 LTS base, minimal installation)

---

### Story 3.2: Install and Configure KWin + Wayland Desktop

As a developer,
I want KWin window manager with Wayland display protocol,
So that I have a modern, secure desktop environment for agent automation.

**Acceptance Criteria:**

**Given** Ubuntu 22.04 LTS base is installed
**When** I install KWin and Wayland
**Then** I have a working desktop environment accessible via Wayland

**And** KWin + Wayland setup includes:
- KWin window manager installed: `apt install kwin plasma-desktop`
- Wayland display server configured
- Minimal Plasma Desktop environment
- Wayland session startup script: `ai-ceo-os/wayland/wayland-session.sh`
- KWin configuration: `ai-ceo-os/wayland/kwin.conf`
- Auto-login configured for automation user

**And** Wayland session starts successfully
**And** Desktop is accessible (verify via VNC or local display)
**And** Window management works correctly

**Prerequisites:** Story 3.1 (Ubuntu 22.04 base)

**Technical Notes:**
- Install packages: `kwin`, `plasma-desktop`, `wayland`
- Configure KWin for automation: disable animations, set fixed resolution
- Create wayland-session startup script in `ai-ceo-os/wayland/`
- **Security Benefit (Lines 335-337):** Wayland secure by design vs X11
- **Architecture Reference:** Lines 148-161, 292-310, 334-338 (KWin + Wayland)

---

### Story 3.3: Install ydotool for Input Injection

As a developer,
I want ydotool installed for keyboard and mouse automation on Wayland,
So that agents can inject input events into desktop applications.

**Acceptance Criteria:**

**Given** KWin + Wayland is running
**When** I install and configure ydotool
**Then** Agents can programmatically control keyboard and mouse

**And** ydotool setup includes:
- ydotool installed: `pacman -S ydotool`
- ydotool daemon running: `systemctl enable ydotoold.service`
- Test scripts to verify keyboard input: `ydotool type "Hello World"`
- Test scripts to verify mouse clicks: `ydotool click 500 300`
- Python integration: `subprocess.run(['ydotool', 'type', 'text'])`

**And** ydotool can type text into applications
**And** ydotool can click at specific coordinates
**And** ydotool works under Wayland (not X11 dependent)

**Prerequisites:** Story 3.2 (KWin + Wayland running)

**Technical Notes:**
- ydotool is Wayland-compatible (vs xdotool for X11)
- Requires ydotoold daemon running in background
- Create setup script: `ai-ceo-os/automation/ydotool.sh`
- **VM Agent Integration:** VM agent calls ydotool for execution (architecture lines 180-186)
- **Architecture Reference:** Lines 346-348 (ydotool keyboard and mouse automation)

---

### Story 3.4: Install grim + slurp for Screenshot Capture

As a developer,
I want grim and slurp installed for Wayland screenshot capture,
So that agents can capture screenshots for vision model analysis.

**Acceptance Criteria:**

**Given** KWin + Wayland is running
**When** I install grim and slurp
**Then** Agents can capture full-screen and window-specific screenshots

**And** grim + slurp setup includes:
- grim installed: `pacman -S grim`
- slurp installed: `pacman -S slurp` (for region selection)
- Full screenshot capture: `grim screenshot.png`
- Window-specific capture: `grim -g "$(slurp)" screenshot.png`
- Python integration for VM agent: `subprocess.run(['grim', 'screenshot.png'])`

**And** Screenshots captured successfully
**And** Screenshots saved to VM agent workspace directory
**And** Image format is PNG (compressed for storage efficiency)

**Prerequisites:** Story 3.2 (KWin + Wayland running)

**Technical Notes:**
- grim and slurp are Wayland-native screenshot tools
- Replace X11 tools (scrot, import)
- Create setup script: `ai-ceo-os/automation/grim.sh`
- **VM Agent Integration (Lines 180-186):**
  - `screenshot.py` uses grim for capture
  - Screenshots sent to Modal vision models for analysis
- **Architecture Reference:** Lines 349-351 (grim + slurp screenshot tools)

---

### Story 3.5: Install and Configure wayvnc 0.9.1 VNC Server

As a developer,
I want wayvnc 0.9.1 VNC server installed,
So that users can stream agent desktops to their browser via noVNC.

**Acceptance Criteria:**

**Given** KWin + Wayland desktop is running
**When** I install and start wayvnc
**Then** VNC server streams Wayland desktop on port 5900

**And** wayvnc setup includes:
- wayvnc 0.9.1 installed (build from source or AUR)
- wayvnc running on localhost:5900 (not exposed to internet)
- Systemd service for wayvnc: `ai-ceo-os/automation/wayvnc.sh`
- Configuration: 1920x1080 resolution, 30 FPS
- Auto-start wayvnc on boot

**And** VNC server accessible on localhost:5900
**And** noVNC web client can connect via WebSocket proxy
**And** Desktop streams smoothly (<100ms latency p95)

**Prerequisites:** Story 3.2 (Wayland desktop running)

**Technical Notes:**
- wayvnc version: 0.9.1 (verified latest stable, architecture.md line 74)
- **CRITICAL SECURITY (Lines 526-585, 1145-1150):**
  - wayvnc listens ONLY on localhost (not exposed to internet)
  - FastAPI VNC proxy validates JWT before relaying
  - No direct VM access from internet
- Create setup script: `ai-ceo-os/automation/wayvnc.sh`
- **Architecture Reference:** Lines 39, 74, 343-345 (wayvnc 0.9.1 VNC server for Wayland)

---

### Story 3.6: Configure Flatpak Repository for Universal App Support

As a developer,
I want Flatpak configured with Flathub repository,
So that agents can install and use 18,000+ desktop applications on-demand.

**Acceptance Criteria:**

**Given** AI CEO OS is running with Wayland desktop
**When** I configure Flatpak and Flathub
**Then** Agents can install any app from Flathub on-demand

**And** Flatpak setup includes:
- Flatpak installed: `pacman -S flatpak`
- Flathub repository added: `flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo`
- Test app installation: `flatpak install flathub org.mozilla.firefox`
- Sandboxed app execution
- 18,000+ apps available (Firefox, LibreOffice, Slack, Zoom, etc.)

**And** Flatpak apps can be installed: `flatpak install <app-id>`
**And** Flatpak apps can be launched: `flatpak run <app-id>`
**And** Apps run sandboxed (security isolation)

**Prerequisites:** Story 3.2 (Wayland desktop running)

**Technical Notes:**
- Flathub repository: https://flathub.org
- Create setup script: `ai-ceo-os/flatpak/flathub.sh`
- **Universal Platform Support (Lines 339-342):**
  - 18,000+ apps available
  - On-demand installation
  - Sandboxed execution
- **Business Value:** No API partnerships needed, 100% coverage day one
- **Architecture Reference:** Lines 198-200, 339-342 (Flatpak 18,000+ apps)

---

### Story 3.7: Create AI CEO OS Build Script

As a developer,
I want an automated build script for AI CEO OS,
So that I can create reproducible VM images for Hetzner and AWS deployment.

**Acceptance Criteria:**

**Given** All AI CEO OS components are configured (Stories 3.1-3.6)
**When** I run the build script
**Then** A complete AI CEO OS image is created

**And** Build script includes:
- Packer or cloud-init configuration for automated builds
- All packages installed (Arch base, KWin, Wayland, ydotool, grim, wayvnc, Flatpak)
- Systemd services configured (wayvnc auto-start)
- VM agent pre-installed: `vm-agent/` directory copied to image
- Configuration files: KWin, Wayland, wayvnc
- User account: `aiceo` with sudo privileges

**And** Build produces:
- Hetzner Cloud snapshot image
- AWS AMI (Amazon Machine Image)
- Both images identical (multi-cloud compatibility)

**And** Image boots successfully on both Hetzner and AWS
**And** wayvnc starts automatically on boot
**And** VM agent service starts automatically

**Prerequisites:** Stories 3.1-3.6 (All components configured)

**Technical Notes:**
- Create build script: `ai-ceo-os/build.sh`
- Use Packer for automated image builds (supports Hetzner + AWS)
- **Image Distribution (Lines 317, 323):**
  - Hetzner: Image snapshots
  - AWS: AMI with EBS encryption
- Store image IDs in Terraform variables
- **Architecture Reference:** Lines 187-200 (AI CEO OS Build Scripts)

---

## Epic 4: Multi-Cloud VM Provisioning & wayvnc Streaming

**Goal:** Implement multi-cloud VM orchestration with Hetzner Cloud (hcloud 2.11.0) for regular customers and AWS EC2 (boto3 1.40.70) for HIPAA customers, deploy AI CEO OS images, configure wayvnc streaming, and establish VNC proxy with JWT authentication.

**Business Value:** 90% margins with Hetzner for regular customers ($34-170 more profit per customer), HIPAA compliance with AWS for healthcare customers, intelligent tenant segmentation based on compliance_tier.

**Architecture References:**
- [architecture.md - Multi-Cloud VM Orchestration](./architecture.md) Lines 275-286, 314-327, 373-412, 416-451
- [architecture.md - VNC Stream Relay Pattern](./architecture.md) Lines 526-585, 566-625
- [architecture.md - ADR-001: Multi-Cloud Strategy](./architecture.md) Lines 1241-1254

---

### Story 4.1: Install and Configure Hetzner Cloud SDK (hcloud 2.11.0)

As a developer,
I want hcloud Python SDK 2.11.0 installed and configured,
So that I can provision VMs for regular customers with 90% margins.

**Acceptance Criteria:**

**Given** I have Hetzner Cloud account and API token
**When** I install hcloud SDK and configure authentication
**Then** I can programmatically provision VMs on Hetzner Cloud

**And** Hetzner SDK setup includes:
- hcloud Python SDK installed: `pip install hcloud==2.11.0`
- API token stored in environment: `HETZNER_API_TOKEN`
- HetznerProvider class created: `backend/app/services/hetzner_provider.py`
- Test VM creation: CX21 instance (€5.83/month, 2 vCPU, 4GB RAM, 20TB bandwidth)
- Image snapshot: AI CEO OS loaded from snapshot ID

**And** I can create VM: `hetzner_provider.create_server(server_type='cx21', image='ai-ceo-os-snapshot')`
**And** VM boots successfully with AI CEO OS
**And** SSH access works for management

**Prerequisites:** Epic 3 Story 3.7 (AI CEO OS image built)

**Technical Notes:**
- hcloud version: 2.11.0 (verified latest stable, architecture.md line 70)
- Create `backend/app/services/hetzner_provider.py`
- **Pricing (Lines 316-317):**
  - CX21: €5.83/month ($6.37), 2 vCPU, 4GB RAM, 20TB bandwidth
  - 90% margins for regular customers
- Store Hetzner API token securely
- **Architecture Reference:** Lines 40-41, 70, 314-317 (Hetzner Cloud primary VM provider)

---

### Story 4.2: Install and Configure AWS EC2 SDK (boto3 1.40.70)

As a developer,
I want boto3 Python SDK 1.40.70 installed and configured,
So that I can provision HIPAA-compliant VMs for healthcare customers.

**Acceptance Criteria:**

**Given** I have AWS account with HIPAA BAA signed
**When** I install boto3 SDK and configure authentication
**Then** I can programmatically provision HIPAA-compliant EC2 instances

**And** AWS SDK setup includes:
- boto3 installed: `pip install boto3==1.40.70`
- AWS credentials configured: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`
- AWSProvider class created: `backend/app/services/aws_provider.py`
- Test VM creation: t3.medium instance ($30.37/month, 2 vCPU, 4GB RAM)
- AMI: AI CEO OS loaded from AWS AMI ID
- EBS encryption enabled (AES-256)
- BAA configuration verified

**And** I can create VM: `aws_provider.create_instance(instance_type='t3.medium', ami='ai-ceo-os-ami')`
**And** VM boots with encrypted EBS volume
**And** Instance tagged with `compliance: hipaa`

**Prerequisites:** Epic 3 Story 3.7 (AI CEO OS AMI built)

**Technical Notes:**
- boto3 version: 1.40.70 (verified latest stable, architecture.md line 71)
- Create `backend/app/services/aws_provider.py`
- **Pricing (Lines 320-322):**
  - t3.medium: $30.37/month, 2 vCPU, 4GB RAM
  - HIPAA BAA required (via AWS Artifact)
  - EBS encryption at rest (AES-256)
- **Architecture Reference:** Lines 40-41, 71, 318-323 (AWS EC2 HIPAA-compliant)

---

### Story 4.3: Implement VMOrchestrator Multi-Cloud Abstraction

As a developer,
I want VMOrchestrator service that abstracts Hetzner and AWS,
So that agents provision VMs based on tenant compliance_tier automatically.

**Acceptance Criteria:**

**Given** Both Hetzner and AWS providers are configured
**When** I call `VMOrchestrator.provision_vm(tenant)`
**Then** VM is provisioned on the correct cloud based on compliance_tier

**And** VMOrchestrator includes:
- **provision_vm(tenant: Tenant) -> VM** method (Lines 424-443)
- **Routing Logic:**
  - If `tenant.compliance_tier == "hipaa"` → AWS EC2 with BAA, encryption
  - If `tenant.compliance_tier == "standard"` → Hetzner Cloud for cost efficiency
- **Abstraction:** Cloud-specific logic hidden behind unified interface
- **VM Metadata:** Tags include tenant_id, compliance_tier, created_at
- **Error Handling:** Retry with exponential backoff on provisioning failures

**And** ALL VM provisioning goes through VMOrchestrator (NEVER call Hetzner/AWS directly)
**And** Tenant model has `compliance_tier: Enum['standard', 'hipaa']` field
**And** VMs tagged with tenant_id for tracking

**Prerequisites:** Stories 4.1, 4.2 (Both cloud providers configured)

**Technical Notes:**
- Create `backend/app/services/vm_orchestrator.py`
- Implement VMOrchestrator from architecture.md lines 416-451
- **Critical Pattern (Lines 445-451):**
  - ALL VM provisioning goes through `VMOrchestrator.provision_vm()`
  - NEVER call Hetzner/AWS APIs directly from other services
  - Tenant model MUST have `compliance_tier` field
  - VM metadata MUST include tenant_id
- **Architecture Reference:** Lines 373-412, 416-451 (Multi-Cloud VM Orchestration Pattern)

---

### Story 4.4: Deploy VM Agent to AI CEO OS VMs

As a developer,
I want VM Agent deployed to AI CEO OS instances,
So that LangGraph coordinator can send commands to VM agents for execution.

**Acceptance Criteria:**

**Given** AI CEO OS VM is provisioned via VMOrchestrator
**When** VM boots
**Then** VM Agent service starts automatically and listens for RPC commands

**And** VM Agent deployment includes:
- VM Agent code pre-installed in AI CEO OS image: `vm-agent/` directory
- Systemd service: `aiceo-vm-agent.service` starts on boot
- VM Agent exposes HTTP API on localhost:8002
- Endpoints: `POST /execute` (execute actions), `GET /health` (health check)
- VM Agent modules (Lines 178-186):
  - `executor.py` - Execute ydotool actions
  - `screenshot.py` - grim screenshot capture
  - `verifier.py` - Verify actions with vision model
  - `vnc_server.py` - wayvnc lifecycle management

**And** VM Agent responds to health check: `curl localhost:8002/health`
**And** VM Agent can execute actions: `POST /execute {"action": "click", "x": 500, "y": 300}`
**And** VM Agent captures screenshots and sends to Modal vision models

**Prerequisites:** Story 4.3 (VMs provisioned) + Epic 3 Stories 3.3, 3.4 (ydotool, grim installed)

**Technical Notes:**
- Create `vm-agent/` directory with lightweight execution agent
- VM Agent is stateless (state lives in LangGraph coordinator)
- HTTP API for simplicity (not LangGraph in VM)
- **Architecture Pattern (Lines 453-508):**
  - LangGraph coordinator (centralized) sends commands via HTTP RPC
  - VM Agent (local, lightweight) executes and returns results
  - Port.io queries happen in LangGraph (NEVER in VM agents)
- **Architecture Reference:** Lines 165-186, 453-508 (Lightweight VM Execution Agent)

---

### Story 4.5: Implement FastAPI VNC Proxy with JWT Authentication

As a developer,
I want FastAPI VNC proxy with JWT authentication,
So that users can securely stream agent desktops without direct VM access.

**Acceptance Criteria:**

**Given** wayvnc is running on VM localhost:5900
**When** User requests VNC stream via `/api/v1/vnc/stream/{agent_id}`
**Then** FastAPI validates JWT and relays VNC stream to browser

**And** VNC proxy implementation includes (Lines 566-625):
- **WebSocket Endpoint:** `@router.websocket("/vnc/stream/{agent_id}")`
- **JWT Validation:** Verify token and user ownership of agent
- **Ownership Check:** `agent.tenant.user_id == current_user.id`
- **VNC Connection:** Connect to VM's wayvnc on localhost:5900
- **Bidirectional Relay:** Relay frames between browser and wayvnc
- **Security:** wayvnc ONLY on localhost, never exposed to internet
- **Encryption:** WebSocket connection encrypted (wss://)

**And** Users NEVER get direct VM access (security)
**And** VNC streams only accessible to agent owner
**And** WebSocket relay adds <50ms latency
**And** Can log/record VNC sessions for audit trails

**Prerequisites:** Story 4.4 (VM Agent + wayvnc running)

**Technical Notes:**
- Create `backend/app/api/v1/vnc.py`
- Implement VNC proxy from architecture.md lines 566-625
- **CRITICAL SECURITY (Lines 620-625, 1145-1150):**
  - wayvnc listens ONLY on localhost in VM (not exposed to internet)
  - FastAPI MUST validate JWT token before relaying
  - MUST verify user owns tenant that owns agent
  - WebSocket connection MUST be encrypted (wss://)
  - Rate limit VNC connections (prevent DoS)
- **Architecture Reference:** Lines 526-585, 566-625 (VNC Stream Relay Pattern)

---

### Story 4.6: Implement VM Lifecycle Management

As a developer,
I want VM lifecycle management (start, stop, pause, terminate),
So that tenants can control their agent VMs and we can optimize costs.

**Acceptance Criteria:**

**Given** VMs are provisioned via VMOrchestrator
**When** Tenant requests VM lifecycle action
**Then** VM state changes correctly on both Hetzner and AWS

**And** Lifecycle management includes:
- **start_vm(agent_id):** Start stopped VM
- **stop_vm(agent_id):** Stop VM (save state, no billing)
- **pause_vm(agent_id):** Pause agent execution (VM keeps running)
- **terminate_vm(agent_id):** Delete VM permanently (GDPR compliance)
- **Abstraction:** Works identically on Hetzner and AWS
- **State Tracking:** Update agent.status in database

**And** Stopped VMs don't incur compute charges
**And** Terminated VMs delete all data (workspace cleanup)
**And** Lifecycle actions logged in audit log

**Prerequisites:** Story 4.3 (VMOrchestrator implemented)

**Technical Notes:**
- Add lifecycle methods to VMOrchestrator
- Update Agent model status: `provisioning`, `active`, `paused`, `stopped`, `terminated`
- **Hetzner:** Use `server.power_off()`, `server.delete()`
- **AWS:** Use `instance.stop()`, `instance.terminate()`
- Cleanup agent workspace on termination
- **Architecture Reference:** Lines 373-412 (VM Orchestration abstraction)

---

### Story 4.7: Configure VNC Security and Rate Limiting

As a developer,
I want VNC security hardening and rate limiting,
So that VNC streaming is secure and protected against DoS attacks.

**Acceptance Criteria:**

**Given** VNC proxy is implemented
**When** Security hardening is applied
**Then** VNC streaming is protected against common attacks

**And** Security hardening includes:
- **wayvnc Localhost-Only (Lines 621-625):**
  - wayvnc binds to 127.0.0.1:5900 (NOT 0.0.0.0)
  - No direct internet exposure
- **JWT Validation:** All VNC requests require valid JWT token
- **Ownership Verification:** Users can ONLY view their own agents
- **Rate Limiting:** Max 10 VNC connections per user per minute
- **Session Timeout:** Terminate idle VNC sessions after 30 minutes
- **Audit Logging:** Log all VNC access attempts

**And** Direct access to VM port 5900 is blocked (firewall)
**And** Only FastAPI proxy can access wayvnc
**And** Rate limits prevent DoS attacks

**Prerequisites:** Story 4.5 (VNC proxy implemented)

**Technical Notes:**
- Configure wayvnc to bind localhost only: `wayvnc 127.0.0.1 5900`
- Add rate limiting middleware to VNC WebSocket endpoint
- Implement session timeout monitoring
- **Security Architecture (Lines 1145-1150):**
  - wayvnc listens only on localhost (not exposed)
  - FastAPI proxy validates JWT before relaying
  - WebSocket encrypted (wss://)
  - Can record streams for audit (HIPAA requirement)
- **Architecture Reference:** Lines 526-585, 1145-1150 (VNC Security)

---

## Epic 5: Pinecone Collective Intelligence

**Goal:** Build Pinecone vector database for collective intelligence, implement workflow storage/retrieval system, establish RAG-based pattern matching, and enable agents to learn from 1000+ businesses' successful workflows.

**Business Value:** Agents learn from collective experience, reducing trial-and-error by 60-80%. Each business benefits from patterns discovered across all AI CEO customers. Network effects create competitive moat as pattern library grows.

**Architecture References:**
- [architecture.md - Agent Orchestration Stack](./architecture.md) Lines 347-377 (Pinecone integration)
- [PRD.md - Layer 3: Collective Intelligence](../PRD.md) (Pinecone vector database)
- [tech-spec-epic-002.md - Story 2.4](./epics/tech-spec-epic-002.md) (Pinecone setup)

---

### Story 5.1: Set Up Pinecone Serverless Index

As a developer,
I want Pinecone serverless index configured for workflow storage,
So that agents can store and retrieve successful workflows via vector similarity.

**Acceptance Criteria:**

**Given** I have Pinecone account credentials
**When** I create serverless index and configure SDK
**Then** I can store and query workflow vectors

**And** Pinecone setup includes:
- Pinecone account created (serverless tier)
- Python SDK installed: `pip install pinecone-client`
- Serverless index created: `ai-ceo-workflows`
- Dimension: 1536 (for text-embedding-3-small)
- Metric: cosine similarity
- Namespaces: `workflows`, `patterns`, `errors`

**And** I can upsert test vector and query successfully
**And** Cost: ~$0.10/agent/month for vector storage

**Prerequisites:** None (first story in Epic 5)

**Technical Notes:**
- Pinecone serverless (not pod-based) for cost efficiency
- Create `backend/app/services/pinecone_client.py`
- Store Pinecone API key in environment
- **Architecture Reference:** tech-spec-epic-002.md Story 2.4
- **Cost Model:** ~$70-100/month total for 1000 agents

---

### Story 5.2: Build PineconeClient Service Abstraction

As a developer,
I want PineconeClient service abstraction layer,
So that all Pinecone access is centralized and abstracted for future flexibility.

**Acceptance Criteria:**

**Given** Pinecone index is created (Story 5.1)
**When** I build PineconeClient service
**Then** All Pinecone operations go through abstraction layer

**And** PineconeClient includes:
- **store_workflow(workflow, metadata)** - Store successful workflow as vector
- **query_similar(query, top_k, filters)** - Find similar workflows via RAG
- **update_success_rate(workflow_id, rate)** - Update metadata after execution
- **get_patterns(business_type)** - Retrieve common patterns for industry

**And** Metadata schema includes:
- `business_type`: "e-commerce", "healthcare", "SaaS", etc.
- `task_category`: "collections", "AR", "customer_support"
- `success_rate`: 0.0-1.0 (updated over time)
- `timestamp`: When workflow was stored
- `workflow_steps`: List of actions taken

**And** ALL Pinecone access goes through this service (never direct SDK calls)

**Prerequisites:** Story 5.1 (Pinecone index created)

**Technical Notes:**
- Singleton pattern for Pinecone client
- Abstract Pinecone API for future migration flexibility
- Use environment variables for configuration
- Create `backend/app/services/pinecone_client.py`

---

### Story 5.3: Implement Workflow Vector Embeddings

As a developer,
I want workflow embedding generation using OpenAI text-embedding-3-small,
So that workflows can be stored as vectors for similarity search.

**Acceptance Criteria:**

**Given** PineconeClient service exists (Story 5.2)
**When** I generate embeddings for workflows
**Then** Workflows are converted to 1536-dimensional vectors

**And** Embedding pipeline includes:
- OpenAI text-embedding-3-small integration
- Convert workflow description to natural language
- Generate 1536-dimensional vector
- Store vector with rich metadata in Pinecone

**And** Workflow description format:
```
Business Type: e-commerce
Task: Send collection reminder for overdue invoice
Steps: 1. Login to QuickBooks, 2. Navigate to Invoices, 3. Find overdue invoice, 4. Open Gmail, 5. Draft reminder email, 6. Send email
Success Rate: 0.92
```

**And** Embeddings cost: ~$0.02 per 1000 workflows (negligible)

**Prerequisites:** Story 5.2 (PineconeClient ready)

**Technical Notes:**
- OpenAI text-embedding-3-small: $0.02 per 1M tokens
- Cache embeddings (don't regenerate for same workflow)
- Batch embedding generation for efficiency
- Store embedding along with metadata

---

### Story 5.4: Build RAG Retrieval System

As a developer,
I want RAG-based retrieval before task execution,
So that agents can find similar successful workflows and learn from them.

**Acceptance Criteria:**

**Given** Workflows are stored as vectors (Story 5.3)
**When** Agent needs to execute a task
**Then** System queries Pinecone for top-5 similar workflows

**And** RAG retrieval includes:
- Query embedding generation (same model as storage)
- Pinecone similarity search (cosine distance)
- Metadata filtering by business_type and task_category
- Return top-k workflows ranked by similarity + success_rate

**And** Retrieval happens BEFORE task execution:
1. User requests: "Send collection reminder to Acme Corp"
2. Generate query embedding
3. Search Pinecone: business_type="e-commerce", task="collections"
4. Return top-5 workflows with success_rate > 0.8
5. Agent uses patterns to inform execution

**And** Query latency: <50ms (p95)

**Prerequisites:** Story 5.3 (Embeddings ready)

**Technical Notes:**
- Integrate with LangGraph orchestration (Epic 6)
- Filter by metadata: business_type, task_category
- Rank by: similarity * success_rate (weighted score)
- Cache frequent queries

---

### Story 5.5: Implement Workflow Success Tracking

As a developer,
I want workflow success/failure tracking with metadata updates,
So that Pinecone stores accurate success rates for pattern ranking.

**Acceptance Criteria:**

**Given** Workflows are stored in Pinecone (Story 5.3)
**When** Agent executes a workflow and completes
**Then** Success rate metadata is updated in Pinecone

**And** Success tracking includes:
- Track workflow execution success/failure
- Update `success_rate` metadata in Pinecone
- Increment `execution_count` for statistical significance
- Store failure reasons for learning

**And** Success rate calculation:
```python
new_success_rate = (
    (old_success_rate * execution_count) + (1 if success else 0)
) / (execution_count + 1)
```

**And** Workflows with >50 executions are considered "validated"
**And** Low success rate (<0.5) workflows are flagged for review

**Prerequisites:** Story 5.4 (RAG retrieval working)

**Technical Notes:**
- Update metadata via Pinecone update API
- Store error messages for failed workflows
- Build feedback loop: execution → success/fail → update → future retrieval

---

### Story 5.6: Create Pattern Discovery System

As a developer,
I want automated pattern discovery across all workflows,
So that common best practices are identified and recommended.

**Acceptance Criteria:**

**Given** Multiple workflows are stored (Story 5.5)
**When** Pattern discovery runs daily
**Then** Common patterns are identified and clustered

**And** Pattern discovery includes:
- Cluster similar workflows using vector similarity
- Identify common sequences (e.g., "Login → Navigate → Execute" pattern)
- Extract industry-specific best practices
- Rank patterns by aggregate success rate

**And** Pattern examples:
- "E-commerce collections: Email reminder before phone call (92% success)"
- "Healthcare AR: Verify insurance before invoice (88% success)"
- "SaaS renewals: 7-day notice increases conversion by 23%"

**And** Patterns are stored in separate Pinecone namespace: `patterns`
**And** Dashboard shows top 10 patterns per industry

**Prerequisites:** Story 5.5 (Success tracking working)

**Technical Notes:**
- Run pattern discovery as background job (daily)
- Use clustering algorithms (HDBSCAN or K-means on embeddings)
- Store patterns with metadata: industry, success_rate, sample_count
- Build pattern recommendation engine

---

## Epic 6: AI CEO Brain & Agent Orchestration (Hybrid LangGraph)

**Goal:** Implement LangGraph 0.2.65 with **Hybrid Architecture** (centralized coordinator + lightweight VM agents), create vision-planning-execution loop with vLLM self-hosted models, build task decomposition with Claude Sonnet 4, and establish Pinecone pattern querying for collective intelligence.

**Business Value:** Core intelligence layer that differentiates AI CEO - centralized coordination for Pinecone RAG queries and Claude Sonnet 4 task decomposition, lightweight VM execution for cost efficiency. Proactive business consultant that detects problems and orchestrates agents autonomously.

**Architecture References:**
- [architecture.md - Hybrid LangGraph Architecture](./architecture.md) Lines 42, 299-302, 414-467, 453-508
- [architecture.md - LangGraph Orchestration Service](./architecture.md) Lines 165-177
- [architecture.md - ADR-002: Hybrid LangGraph Architecture](./architecture.md) Lines 1255-1268

---

### Story 6.1: Install LangGraph 0.2.65 and Set Up Coordinator Service

As a developer,
I want LangGraph 0.2.65 installed as a separate coordinator service,
So that I can build centralized task decomposition and Pinecone pattern queries.

**Acceptance Criteria:**

**Given** Python 3.11.7 environment is ready
**When** I install LangGraph and create coordinator service
**Then** I have centralized orchestration framework

**And** LangGraph setup includes:
- LangGraph 0.2.65 installed: `pip install langgraph==0.2.65`
- Separate service directory: `langgraph/` (not in VMs)
- FastAPI entry point: `langgraph/main.py` (runs on port 8001)
- StateGraph foundations for agent workflows
- RPC interface for backend to submit tasks

**And** LangGraph coordinator runs as separate service (not in VMs)
**And** Backend can submit tasks via HTTP RPC
**And** Coordinator accessible at `http://localhost:8001`

**Prerequisites:** Epic 1 Story 1.1 (Python environment)

**Technical Notes:**
- LangGraph version: 0.2.65 (verified latest, architecture.md line 66)
- Create `langgraph/` directory structure (lines 165-177)
- LangGraph runs as separate FastAPI service (not in tenant VMs)
- **Architecture Reference:** Lines 42, 66, 299-302 (LangGraph 0.2.65 hybrid architecture)

---

### Story 6.2: Implement Hybrid LangGraph Pattern (Central + Local)

As a developer,
I want Hybrid LangGraph architecture with centralized coordinator and lightweight VM agents,
So that we achieve cost efficiency while maintaining collective intelligence.

**Acceptance Criteria:**

**Given** LangGraph coordinator service is running
**When** Task is submitted for execution
**Then** Coordinator decomposes task and sends commands to VM agent

**And** Hybrid architecture includes (Lines 453-508):
- **LangGraph Coordinator (Centralized, runs on cloud):**
  - Task decomposition (break high-level tasks into steps)
  - Pinecone pattern queries (collective intelligence via RAG)
  - Multi-agent coordination
  - State management
- **VM Agent (Local, runs in tenant VM):**
  - Screenshot capture (grim)
  - Vision model calls (vLLM self-hosted)
  - Action execution (ydotool)
  - Verification (screenshot + vision)
  - Lightweight (~100MB RAM overhead)

**And** Data flow follows pattern (Lines 479-495):
1. User: "Collect payment from Acme Corp"
2. LangGraph Coordinator queries Pinecone for QuickBooks patterns (via RAG)
3. Coordinator decomposes into steps using Claude Sonnet 4
4. For each step, Coordinator → VM Agent via HTTP RPC: "Click Customers menu at (120, 45)"
5. VM Agent: screenshot → vLLM vision (OmniParser + Qwen) → ydotool click → verify
6. VM Agent returns success to Coordinator
7. Coordinator continues to next step

**And** ALL Pinecone queries happen in LangGraph (NEVER in VM agents)
**And** VM agents are stateless (state lives in coordinator)
**And** VMs can be destroyed/recreated without losing coordination state

**Prerequisites:** Story 6.1 (LangGraph coordinator) + Epic 4 Story 4.4 (VM Agent)

**Technical Notes:**
- Implement from architecture.md lines 453-508
- LangGraph coordinator runs as separate service (not in VMs)
- VM agents expose simple HTTP API: `POST /execute` endpoint
- **Critical Rules (Lines 503-508):**
  - All Pinecone queries happen in LangGraph (NEVER in VM agents)
  - VM agents are stateless
  - Coordinator maintains all workflow state
- **Architecture Reference:** Lines 414-467 (Hybrid LangGraph Orchestration Pattern)

---

### Story 6.3: Create Task Decomposer Node with Claude Sonnet 4

As a developer,
I want task decomposer node using Claude Sonnet 4 Strategic Brain,
So that high-level business tasks are broken into executable steps with McKinsey-level reasoning.

**Acceptance Criteria:**

**Given** LangGraph coordinator is running with Claude API access
**When** High-level task is submitted (e.g., "Collect payment from Acme Corp")
**Then** Task decomposer breaks it into executable steps using Claude Sonnet 4

**And** Task decomposer includes:
- **task_decomposer.py Node:** LangGraph node for task breakdown
- **Strategic Brain Call:** Claude Sonnet 4 API for business reasoning
- **Structured Output:** JSON list of steps with action_type, target, parameters
- **Context-Aware:** Uses business context (tenant, platform, previous patterns)
- **200K Context Window:** Can handle complex multi-step workflows

**And** Example decomposition:
- Input: "Collect payment from Acme Corp"
- Output:
  ```json
  [
    {"step": 1, "action": "open_quickbooks", "target": "QuickBooks Desktop"},
    {"step": 2, "action": "find_invoice", "customer": "Acme Corp"},
    {"step": 3, "action": "export_pdf", "invoice_id": "INV-12345"},
    {"step": 4, "action": "send_email", "recipient": "billing@acmecorp.com"}
  ]
  ```

**And** Decomposition is logged for audit trail
**And** Steps feed into vision-planning-execution loop

**Prerequisites:** Story 6.2 (Hybrid architecture) + Epic 2 Story 2.3 (Claude Sonnet 4)

**Technical Notes:**
- Create `langgraph/graphs/task_decomposer.py`
- Use Claude Sonnet 4 API for strategic planning
- Low temperature (0.3) for deterministic structured output
- **Architecture Reference:** Lines 168-169 (Task decomposer), 479-495 (Data flow)

---

### Story 6.4: Implement Pinecone Pattern Matcher Node

As a developer,
I want pattern matcher node that queries Pinecone for similar workflows via RAG,
So that agents use proven patterns from collective intelligence before trying new approaches.

**Acceptance Criteria:**

**Given** Task decomposer has broken down task into steps
**When** Pattern matcher node executes
**Then** It queries Pinecone for similar workflows and selects highest success rate

**And** Pattern matcher includes:
- **pattern_matcher.py Node:** LangGraph node for pattern querying
- **Pinecone RAG Query:** Search similar workflows by business_type + task_category
- **Pattern Selection:** Choose workflow with highest similarity * success_rate
- **Fallback:** If no pattern exists, agent discovers new pattern
- **Pattern Details:** Returns workflow_steps, success_rate, metadata

**And** Example RAG query:
- Search: `business_type="e-commerce"` AND `task_category="collections"`
- Returns: Top-5 workflows ranked by similarity and success rate
- Pattern includes: step-by-step workflow, success rate, execution count

**And** Coordinator uses pattern to guide VM agent execution
**And** If pattern fails, fallback to discovery mode

**Prerequisites:** Story 6.3 (Task decomposer) + Epic 5 Story 5.4 (Pinecone RAG retrieval)

**Technical Notes:**
- Create `langgraph/graphs/pattern_matcher.py`
- Query Pinecone via PineconeClient.query_similar()
- **Collective Intelligence:**
  - Agent discovers new workflow → saves to Pinecone as vector
  - Pattern becomes available to ALL tenants via similarity search
  - Network effects: More users = smarter agents
- **Architecture Reference:** Lines 169, 249 (Pattern matcher), Epic 5 (Pinecone RAG)

---

### Story 6.5: Build Vision Pipeline Node

As a developer,
I want vision pipeline node using OmniParser + Qwen2.5-VL-7B,
So that agents can analyze screenshots and predict UI actions in 220ms.

**Acceptance Criteria:**

**Given** VM agent needs vision inference for screenshot analysis
**When** Vision pipeline node receives screenshot
**Then** Two-stage pipeline executes: OmniParser → Qwen

**And** Vision pipeline includes:
- **vision_pipeline.py Node:** LangGraph node for vision analysis
- **Stage 1 - OmniParser:** Fast UI element detection (10ms on CPU)
  - Parse screenshot for buttons, text fields, icons
  - Return bounding boxes with element types
- **Stage 2 - Qwen2.5-VL-7B:** Action prediction (200ms with vLLM)
  - Analyze parsed elements + screenshot
  - Predict optimal action with coordinates
  - Return confidence score
- **Total latency:** 220ms (10ms + 200ms)

**And** Vision pipeline handles all UI tasks:
- Button clicks, form fills, menu navigation
- Document analysis, invoice reading
- Coordinate generation, verification

**And** Vision results fed to execution node

**Prerequisites:** Story 6.2 (LangGraph coordinator) + Epic 2 Stories 2.1, 2.2, 2.6 (vLLM + OmniParser)

**Technical Notes:**
- Create `langgraph/nodes/vision_pipeline.py`
- Call OmniParser CPU service first (fast UI detection)
- Call Qwen vLLM endpoint second (action prediction)
- No multi-model routing complexity (simplified architecture)
- Track metrics: `vision_latency`, `vision_accuracy`
- **Architecture Reference:** Epic 2 Story 2.6 (Two-stage vision pipeline)

---

### Story 6.6: Implement Execution Node with VM Agent RPC

As a developer,
I want execution node that sends commands to VM agents via HTTP RPC,
So that centralized coordinator can trigger actions in tenant VMs.

**Acceptance Criteria:**

**Given** LangGraph coordinator has planned actions and selected patterns
**When** Execution node runs
**Then** Commands are sent to VM agent via HTTP RPC and results returned

**And** Execution node includes:
- **execution_node.py:** LangGraph node for VM agent RPC
- **HTTP RPC Call:** `POST http://{vm_ip}:8002/execute` with action payload
- **Action Types:** click, type, screenshot, verify
- **Retry Logic:** Exponential backoff on failures
- **State Updates:** Record execution results in LangGraph state

**And** Example RPC call:
  ```json
  POST http://10.0.1.50:8002/execute
  {
    "action": "click",
    "x": 120,
    "y": 45,
    "verify": true
  }
  ```

**And** VM agent executes action and returns result
**And** Execution results feed into verification node
**And** Failures trigger replanning or alternative strategies

**Prerequisites:** Story 6.2 (Hybrid architecture) + Epic 4 Story 4.4 (VM Agent HTTP API)

**Technical Notes:**
- Create `langgraph/nodes/execution_node.py`
- VM agent exposes `POST /execute` endpoint
- **Data Flow (Lines 479-495):**
  - LangGraph → VM Agent: "Click Customers menu at (120, 45)"
  - VM Agent: screenshot → vision → click → verify → return success
- **Architecture Reference:** Lines 173, 453-508 (Execution node, hybrid pattern)

---

### Story 6.7: Build Agent Coordinator Graph

As a developer,
I want complete agent coordinator graph that orchestrates all nodes,
So that end-to-end agent workflows execute seamlessly.

**Acceptance Criteria:**

**Given** All LangGraph nodes are implemented (task decomposer, pattern matcher, vision router, execution, verification)
**When** I create agent coordinator graph
**Then** Complete workflow executes from task submission to completion

**And** Agent coordinator graph includes:
- **StateGraph Definition:** AgentState with task, screenshot, visual_analysis, task_plan, execution_results, status
- **Node Sequence:**
  1. task_decomposer → pattern_matcher → vision_router → execution → verification
- **Conditional Edges:**
  - If verification fails → replan (back to pattern_matcher)
  - If verification succeeds → next step or END
- **Error Recovery:** Retry failed steps with alternative strategies
- **Milestone Tracking:** Update Port.io AgentTask at each step

**And** Graph compiles successfully
**And** End-to-end workflow executes: "Send follow-up emails in GoHighLevel"
**And** All steps logged and visible in dashboard

**Prerequisites:** Stories 6.3-6.6 (All nodes implemented)

**Technical Notes:**
- Create `langgraph/graphs/agent_coordinator.py`
- Implement StateGraph with all nodes and edges
- **Vision-Planning-Execution Loop (Lines 479-495):**
  1. Vision: Analyze state
  2. Planning: Decide actions (with patterns)
  3. Execution: Perform actions (via VM agent)
  4. Verification: Confirm success
  5. Repeat or complete
- **Architecture Reference:** Lines 165-177, 414-467 (Agent coordinator graph)

---

## Epic 7: Privacy, Security & Compliance

**Goal:** Implement JWT authentication with NextAuth.js 5.0.0-beta.25, VNC security (wayvnc localhost-only + FastAPI proxy with JWT validation), audit logging, GDPR compliance, and HIPAA foundations for healthcare customers.

**Business Value:** Build trust and meet enterprise requirements with secure architecture, ensuring sensitive data protected while maintaining compliance readiness for healthcare and EU markets.

**Architecture References:**
- [architecture.md - Security Architecture](./architecture.md) Lines 1124-1150
- [architecture.md - VNC Security](./architecture.md) Lines 526-585, 1145-1150
- [architecture.md - Authentication](./architecture.md) Lines 273-277, 1126-1137

---

### Story 7.1: Install and Configure NextAuth.js 5.0.0-beta.25

As a developer,
I want NextAuth.js 5.0.0-beta.25 configured for authentication,
So that users can log in via OAuth or email/password with JWT tokens for API access.

**Acceptance Criteria:**

**Given** Next.js 15 frontend is ready (Epic 9)
**When** I install and configure NextAuth.js
**Then** Users can authenticate and receive session cookies

**And** NextAuth.js setup includes:
- NextAuth.js 5.0.0-beta.25 installed (required for Next.js 15 App Router)
- OAuth providers: Google, GitHub
- Email/password authentication with bcrypt hashing
- JWT token generation for API authentication
- Session configuration: 24-hour expiration
- 2FA support foundation (for healthcare customers)

**And** Users can log in via Google/GitHub OAuth
**And** Email/password login works
**And** JWT tokens generated for FastAPI API calls
**And** Session persists across page refreshes

**Prerequisites:** Epic 9 Story 9.1 (Next.js frontend initialized)

**Technical Notes:**
- NextAuth.js version: 5.0.0-beta.25 (required for Next.js 15, architecture.md line 68)
- Create `frontend/app/api/auth/[...nextauth]/route.ts`
- Configure in `frontend/lib/auth.ts`
- **JWT Payload (Line 1136):** `{"sub": user_id, "tenant_id": tenant_id, "role": role, "exp": expiration}`
- **Architecture Reference:** Lines 46, 68, 273-277 (NextAuth.js 5.0.0-beta.25)

---

### Story 7.2: Implement JWT Token Verification in FastAPI

As a developer,
I want JWT token verification in FastAPI backend,
So that API endpoints are protected and users are authenticated.

**Acceptance Criteria:**

**Given** NextAuth.js generates JWT tokens
**When** Frontend calls FastAPI API with JWT token
**Then** FastAPI verifies token and extracts user identity

**And** JWT verification includes:
- JWT secret shared between NextAuth.js and FastAPI
- Token verification middleware: `verify_token(token) -> user payload`
- Extract user_id, tenant_id, role from token
- Token expiration validation
- Unauthorized access returns 401
- Invalid tokens return 401

**And** Protected endpoints require JWT token in Authorization header
**And** Token payload includes: user_id, tenant_id, role
**And** Expired tokens rejected

**Prerequisites:** Story 7.1 (NextAuth.js configured)

**Technical Notes:**
- Use jose library for JWT: `pip install python-jose[cryptography]`
- Store JWT secret in environment: `JWT_SECRET_KEY` (shared with NextAuth.js)
- Create `backend/app/core/security.py` for JWT utilities
- **Token Verification (Lines 1126-1137):**
  1. User logs in via NextAuth.js
  2. NextAuth generates session cookie
  3. Frontend calls `/api/auth/session` to get JWT token
  4. JWT included in Authorization header for FastAPI
  5. FastAPI verifies signature and expiration
- **Architecture Reference:** Lines 273-277, 1126-1137 (Authentication flow)

---

### Story 7.3: Implement Role-Based Access Control (RBAC)

As a developer,
I want RBAC with roles (Owner, Admin, Manager, Viewer),
So that users have appropriate permissions for their role.

**Acceptance Criteria:**

**Given** Users are authenticated with JWT tokens
**When** User requests action (create agent, approve task, view dashboard)
**Then** RBAC checks if user has required permission

**And** RBAC implementation includes:
- **Roles:** Owner, Admin, Manager, Viewer
- **Permissions:**
  - Owner: Full access (all permissions)
  - Admin: Agents, credentials, settings (no billing)
  - Manager: Execute agents, approve tasks (no config)
  - Viewer: Dashboard view only (read-only)
- **Permission Decorators:** `@check_permission("agents.create")`
- **User Model:** role field in users table

**And** API endpoints protected with permission decorators
**And** Unauthorized access returns 403 Forbidden
**And** Users can only access their tenant's data

**Prerequisites:** Story 7.2 (JWT verification)

**Technical Notes:**
- Create permission system in `backend/app/core/security.py`
- Store role in JWT token payload
- Add permission decorators to API routes
- **Authorization (Lines 1133-1137):**
  - User can only access their own tenant's data
  - FastAPI checks: `agent.tenant.user_id == current_user.id`
  - Database queries filter by tenant_id automatically
- **Architecture Reference:** Lines 1133-1137 (Authorization)

---

### Story 7.4: Secure VNC Streaming with Localhost-Only wayvnc

As a developer,
I want wayvnc configured to listen only on localhost,
So that VNC is never directly exposed to the internet.

**Acceptance Criteria:**

**Given** wayvnc is installed in AI CEO OS
**When** wayvnc starts
**Then** It listens ONLY on localhost:5900 (not exposed to internet)

**And** VNC security configuration includes:
- **wayvnc Localhost-Only Binding:** `wayvnc 127.0.0.1 5900` (NOT 0.0.0.0)
- **No Direct Internet Exposure:** VM firewall blocks external access to port 5900
- **FastAPI Proxy Required:** Only FastAPI can access wayvnc (via SSH tunnel or internal network)
- **JWT Validation:** FastAPI validates JWT before relaying VNC stream

**And** Direct access to VM port 5900 is blocked
**And** Only FastAPI VNC proxy can connect to wayvnc
**And** Users can ONLY access VNC via authenticated FastAPI endpoint

**Prerequisites:** Epic 3 Story 3.5 (wayvnc installed) + Epic 4 Story 4.5 (VNC proxy)

**Technical Notes:**
- Configure wayvnc to bind localhost: `wayvnc 127.0.0.1 5900`
- Update systemd service: `ai-ceo-os/automation/wayvnc.sh`
- **CRITICAL SECURITY (Lines 621-625, 1145-1150):**
  - wayvnc listens ONLY on localhost (not exposed)
  - FastAPI proxy validates JWT before relaying
  - WebSocket encrypted (wss://)
  - Can record streams for audit (HIPAA requirement)
- **Architecture Reference:** Lines 526-585, 1145-1150 (VNC Security)

---

### Story 7.5: Implement Audit Logging for Compliance

As a developer,
I want comprehensive audit logging for all sensitive operations,
So that we have compliance-ready audit trails for GDPR/HIPAA.

**Acceptance Criteria:**

**Given** Sensitive operations occur (agent actions, credential access, data modifications)
**When** Operations complete
**Then** Audit logs are written with full context

**And** Audit logging includes:
- **audit_log Table:** tenant_id, user_id, agent_id, action, resource_type, resource_id, details (JSONB), ip_address, user_agent, created_at
- **Logged Actions:**
  - agent.created, agent.paused, agent.deleted
  - task.approved, task.executed, task.failed
  - credential.created, credential.updated, credential.accessed
  - user.login, user.logout, user.permission_changed
  - data.exported, data.deleted (GDPR compliance)
- **Retention:** 1 year standard, 90 days minimum for HIPAA (Lines 938-939)

**And** All agent actions logged automatically
**And** User actions logged via middleware
**And** Logs queryable by tenant_id, user_id, date range
**And** Audit logs cannot be modified (append-only)

**Prerequisites:** Epic 1 Story 1.2 (Database schema)

**Technical Notes:**
- Create `backend/app/utils/audit_logger.py`
- Add FastAPI middleware to capture request context
- **Log Retention (Lines 936-939):**
  - Standard: 7 days
  - Healthcare (HIPAA): 90 days minimum
- **HIPAA Compliance (Lines 1138-1144):**
  - Audit logs retained 90 days minimum
  - All sensitive operations logged
- **Architecture Reference:** Lines 1124-1150 (Security Architecture)

---

### Story 7.6: Implement GDPR Compliance Features

As a developer,
I want GDPR compliance features (data export, deletion),
So that we can operate legally in EU markets.

**Acceptance Criteria:**

**Given** The platform handles EU user data
**When** GDPR rights are exercised
**Then** We can comply with legal requirements

**And** GDPR features include:
- **Right to Access:** API endpoint to export all tenant data in JSON format
- **Right to Deletion:** API endpoint to delete tenant and all related data (CASCADE DELETE)
- **Data Minimization:** Only collect necessary data
- **Consent Management:** Track user consent for data processing
- **Data Portability:** Export data in machine-readable format (JSON)

**And** Tenant deletion removes:
- All agents, tasks, credentials
- All Port.io entities (via webhook)
- All audit logs, training data

**And** Data export includes:
- All tenant entities (agents, tasks, problems)
- Aggregated metrics (no raw PII)
- Audit log

**Prerequisites:** Epic 1 Story 1.2 (Database CASCADE DELETE configured)

**Technical Notes:**
- Create `backend/app/api/v1/gdpr.py`
- Endpoints:
  - `GET /api/v1/tenants/{tenant_id}/export` - Export all data
  - `DELETE /api/v1/tenants/{tenant_id}` - Delete all data
- Require owner role for deletion
- **GDPR Note:** Response within 30 days required
- **Architecture Reference:** Lines 1124-1150 (Security compliance)

---

### Story 7.7: Configure HIPAA Compliance for Healthcare Customers

As a developer,
I want HIPAA compliance features for healthcare tenants,
So that healthcare customers can use AI CEO securely.

**Acceptance Criteria:**

**Given** Tenant has `compliance_tier="hipaa"`
**When** Agent is provisioned
**Then** HIPAA-compliant infrastructure is used (AWS with BAA)

**And** HIPAA compliance includes:
- **AWS EC2 with BAA:** Business Associate Agreement signed (via AWS Artifact)
- **EBS Encryption:** AES-256 encryption at rest (Lines 1139-1140)
- **S3 Encryption:** Server-side encryption SSE-S3 (Lines 1142-1143)
- **Audit Logs:** 90 days retention minimum (Lines 938-939, 1141)
- **VNC Recording:** Can record streams for audit (Line 1149)
- **No PHI in Port.io:** Anonymize patterns (Line 1143)

**And** Healthcare tenants routed to AWS (not Hetzner)
**And** All data encrypted at rest
**And** Audit logs retained 90+ days
**And** BAA signed with AWS

**Prerequisites:** Epic 4 Story 4.3 (VMOrchestrator with compliance routing)

**Technical Notes:**
- VMOrchestrator routes `compliance_tier="hipaa"` → AWS
- AWS BAA obtained via AWS Artifact
- **HIPAA Requirements (Lines 1138-1144):**
  - EBS volumes encrypted at rest (AES-256)
  - BAA signed with AWS
  - Audit logs retained 90 days minimum
  - S3 buckets encrypted (SSE-S3)
  - No PHI stored in Port.io
- **Architecture Reference:** Lines 1138-1144 (HIPAA Compliance)

---

## Epic 8: Collective Intelligence & Self-Learning

**Goal:** Leverage Port.io DesktopPattern catalog for cross-tenant learning, implement pattern contribution after successful workflows, establish pattern usage tracking, and enable agents to inherit knowledge from thousands of businesses.

**Business Value:** Network effects moat - agents get smarter as platform grows, learning from thousands of businesses simultaneously, creating compounding advantage that cannot be replicated by competitors. First-mover advantage in collective intelligence.

**Architecture References:**
- [architecture.md - Port.io DesktopPattern Catalog](./architecture.md) Lines 249, 328-330
- [architecture.md - Port.io Data Flow](./architecture.md) Lines 692-793
- [architecture.md - Collective Intelligence Loop](./architecture.md) Lines 788-793

---

### Story 8.1: Create DesktopPattern Blueprint in Port.io

As a developer,
I want DesktopPattern blueprint created in Port.io,
So that agents can share and query proven automation patterns.

**Acceptance Criteria:**

**Given** Port.io organization is configured
**When** I create DesktopPattern blueprint
**Then** Agents can store and query automation patterns

**And** DesktopPattern blueprint includes:
- **Properties:**
  - app_name (string): Platform name (e.g., "QuickBooks Desktop")
  - action_type (string): Action category (e.g., "invoice_export")
  - action_sequence (array): Step-by-step automation workflow
  - wayland_coordinates (object): Click coordinates for Wayland
  - success_rate (number): Exponential moving average of success
  - usage_count (number): Times pattern used across all tenants
  - is_public (boolean): Whether pattern is shared (default: true)
- **Relations:**
  - contributed_by_tenant (optional, for analytics only)

**And** Blueprint matches architecture definition (Lines 748-760)
**And** Patterns are anonymized (no PII)
**And** Success rates update with usage

**Prerequisites:** Epic 5 Story 5.3 (Port.io blueprints)

**Technical Notes:**
- Create DesktopPattern blueprint via Port.io API or web UI
- **Pattern Structure (Lines 748-760):**
  ```json
  {
    "identifier": "quickbooks-invoice-export-pattern-v2",
    "properties": {
      "app_name": "QuickBooks Desktop",
      "action_sequence": ["click_customers", "select_invoice", "export_pdf"],
      "wayland_coordinates": {
        "click_customers": {"x": 120, "y": 45},
        "select_invoice": {"x": 300, "y": 150}
      },
      "success_rate": 0.95,
      "usage_count": 1247
    }
  }
  ```
- **Architecture Reference:** Lines 249, 328-330 (DesktopPattern entities)

---

### Story 8.2: Implement Pattern Query Before Task Execution

As a developer,
I want agents to query DesktopPattern catalog before executing tasks,
So that agents use proven patterns from collective intelligence.

**Acceptance Criteria:**

**Given** Agent needs to perform action (e.g., "QuickBooks invoice export")
**When** LangGraph pattern_matcher node executes
**Then** It queries Port.io DesktopPattern catalog and selects highest success rate

**And** Pattern query includes:
- **Query by app_name + action_type:** Find relevant patterns
- **Sort by success_rate + usage_count:** Prefer proven patterns
- **Return pattern details:** action_sequence, coordinates, success_rate
- **Collective Intelligence:** Patterns learned from other tenants
- **Fallback:** If no pattern exists, agent discovers new approach

**And** Agent finds existing pattern before trying new approach
**And** Pattern includes proven coordinates and action sequence (e.g., 1247 uses, 95% success)
**And** Agent inherits knowledge from thousands of previous executions

**Prerequisites:** Story 8.1 (DesktopPattern blueprint) + Epic 6 Story 6.4 (Pattern matcher node)

**Technical Notes:**
- Implement in `langgraph/graphs/pattern_matcher.py`
- **Example Query (Lines 743-761):**
  ```
  GET /v1/blueprints/DesktopPattern/entities?search={
    "property": "app_name",
    "operator": "=",
    "value": "QuickBooks Desktop"
  }
  ```
- Port.io returns learned pattern from 1000+ tenants
- **Architecture Reference:** Lines 743-786 (Port.io pattern query)

---

### Story 8.3: Implement Pattern Contribution After Success

As a developer,
I want agents to save successful workflows to Port.io DesktopPattern catalog,
So that all tenants benefit from discovered patterns.

**Acceptance Criteria:**

**Given** Agent completes task successfully with new approach (no pattern existed)
**When** Task verification confirms success
**Then** Agent saves new pattern to Port.io DesktopPattern catalog

**And** Pattern contribution includes:
- **Save Pattern:** Create DesktopPattern entity in Port.io
- **Anonymization:** Remove tenant-specific data (PII, identifiers)
- **Initial Metrics:** success_rate=1.0, usage_count=1
- **Public by Default:** is_public=true (opt-out available)
- **Pattern Details:** app_name, action_type, action_sequence, coordinates

**And** Successful pattern saved to Port.io
**And** Pattern immediately available to other tenants
**And** No PII in saved pattern (anonymized)

**Prerequisites:** Story 8.2 (Pattern queries) + Epic 6 Story 6.7 (Agent coordinator)

**Technical Notes:**
- Implement pattern saving in agent verification step
- **Collective Intelligence Loop (Lines 788-793):**
  1. Agent discovers new coordinate or workflow
  2. Saves to Port.io DesktopPattern (anonymized)
  3. Pattern becomes available to ALL tenants
  4. Network effects: More users = smarter agents
- **Architecture Reference:** Lines 788-793 (Collective Intelligence Loop)

---

### Story 8.4: Implement Pattern Success Rate Updates

As a developer,
I want pattern success rates updated with exponential moving average,
So that pattern quality reflects recent performance.

**Acceptance Criteria:**

**Given** Agent uses existing pattern from Port.io
**When** Task completes (success or failure)
**Then** Pattern success_rate and usage_count are updated

**And** Pattern updates include:
- **Increment usage_count:** Track total uses across all tenants
- **Update success_rate:** Exponential moving average
  - Formula: `success_rate = success_rate * 0.9 + (1.0 if success else 0.0) * 0.1`
- **Real-time Updates:** Update Port.io entity immediately
- **Feedback Loop:** Better patterns rise to top, poor patterns sink

**And** Pattern success rates reflect recent performance
**And** High-quality patterns have high success_rate + usage_count
**And** Poor patterns decline in success_rate

**Prerequisites:** Story 8.3 (Pattern contribution)

**Technical Notes:**
- Update DesktopPattern entity in Port.io after each use
- **Exponential Moving Average:** Weights recent performance higher
- Track both success_rate (quality) and usage_count (popularity)
- **Architecture Reference:** Lines 748-786 (Pattern catalog with success metrics)

---

### Story 8.5: Build Pattern Analytics Dashboard

As a developer,
I want pattern analytics dashboard for monitoring collective intelligence,
So that I can track network effects and learning velocity.

**Acceptance Criteria:**

**Given** Agents are using and contributing patterns
**When** I access pattern analytics dashboard
**Then** I see comprehensive collective intelligence metrics

**And** Dashboard displays:
- **Top Patterns:** Most-used patterns across all tenants
- **Success Rates:** Pattern quality distribution
- **Contribution Stats:** Patterns contributed per tenant (anonymized)
- **Learning Velocity:** Performance improvement per 100 users
- **Coverage:** Percentage of tasks using proven patterns vs discovery
- **Network Effects:** Chart showing agent performance improving with user growth

**And** Metrics update in real-time
**And** Historical trends shown with charts
**And** Dashboard filterable by platform, action_type

**Prerequisites:** Stories 8.1-8.4 (All pattern features)

**Technical Notes:**
- Create `backend/app/api/v1/pattern_analytics.py`
- Query Port.io DesktopPattern entities for analytics
- Calculate metrics:
  - Total patterns, total usage, average success_rate
  - Learning velocity: performance improvement over time
  - Network effects: correlation between user count and success_rate
- **Architecture Reference:** Lines 692-793 (Collective intelligence data flow)

---

### Story 8.6: Implement Pattern Opt-Out for Privacy

As a developer,
I want tenants to opt-out of pattern sharing,
So that privacy-sensitive customers can keep patterns private.

**Acceptance Criteria:**

**Given** Tenant wants to keep automation patterns private
**When** Tenant configures privacy settings
**Then** Their patterns are not shared with other tenants

**And** Privacy controls include:
- **Tenant Setting:** `share_patterns` boolean (default: true)
- **Pattern Visibility:** If `share_patterns=false`, set `is_public=false` on all patterns
- **Query Filtering:** Pattern queries only return `is_public=true` patterns
- **Opt-In/Opt-Out:** Tenants can change setting anytime
- **Existing Patterns:** Changing setting updates all tenant's patterns

**And** Opted-out tenants don't contribute to collective intelligence
**And** Opted-out tenants can still benefit from public patterns (one-way)
**And** Privacy preference stored in Tenant model

**Prerequisites:** Story 8.1 (DesktopPattern blueprint)

**Technical Notes:**
- Add `share_patterns` field to Tenant model (default: true)
- Update pattern creation: check `tenant.share_patterns` before saving
- Pattern queries filter: `is_public=true`
- **Privacy Guarantee:** No tenant_id exposed in shared patterns
- **Architecture Reference:** Lines 788-793, 850 (Pattern privacy)

---

## Epic 9: CEO Dashboard (Next.js 15 + React 19)

**Goal:** Build CEO Dashboard with Next.js 15.1.0 + React 19.2, implement money metrics display (spent/made/profit), embed noVNC 1.1.6 viewer for live agent streaming, integrate real-time WebSocket updates, and create beautiful user-facing interface.

**Business Value:** Trust-building transparency - users see exactly what agents are doing in real-time via VNC streaming. Beautiful dashboard creates professional impression and showcases money metrics (revenue impact) front and center.

**Architecture References:**
- [architecture.md - Frontend Stack](./architecture.md) Lines 130-163, 279-297
- [architecture.md - Epic to Architecture Mapping](./architecture.md) Line 241
- [architecture.md - Decision Summary](./architecture.md) Lines 36, 38, 49

---

### Story 9.1: Initialize Next.js 15.1.0 Frontend with App Router

As a developer,
I want Next.js 15.1.0 frontend initialized with App Router,
So that I have a modern React framework for the CEO Dashboard.

**Acceptance Criteria:**

**Given** Node.js 20.11.0 LTS is installed
**When** I initialize Next.js project
**Then** I have a working Next.js 15 application with App Router

**And** Next.js setup includes:
- Next.js 15.1.0 installed with App Router
- React 19.2 as UI library
- TypeScript configuration
- Tailwind CSS for styling
- App Router directory structure: `frontend/app/`
- Development server runs on port 3000

**And** I can run `npm run dev` and access `http://localhost:3000`
**And** TypeScript compilation works
**And** Tailwind CSS styles apply

**Prerequisites:** None (first frontend story)

**Technical Notes:**
- Next.js version: 15.1.0 (verified latest stable, architecture.md line 63)
- React version: 19.2 (verified latest stable, architecture.md line 64)
- Node.js version: 20.11.0 LTS (active LTS until 2026-04-30, architecture.md line 62)
- Create `frontend/` directory structure (lines 130-163)
- **Architecture Reference:** Lines 36, 63-64, 279-285 (Next.js 15 + React 19.2)

---

### Story 9.2: Install and Configure React Query 5.62.8

As a developer,
I want React Query 5.62.8 configured for data fetching,
So that I can manage real-time data and WebSocket integration efficiently.

**Acceptance Criteria:**

**Given** Next.js frontend is initialized
**When** I install React Query
**Then** I can fetch and cache API data efficiently

**And** React Query setup includes:
- @tanstack/react-query 5.62.8 installed
- QueryClient configured with defaults
- React Query provider in root layout
- Automatic caching and refetching
- WebSocket integration for real-time updates
- Optimistic updates for instant UI feedback

**And** API calls use React Query hooks
**And** Data automatically cached
**And** Real-time updates work via WebSocket

**Prerequisites:** Story 9.1 (Next.js initialized)

**Technical Notes:**
- React Query version: @tanstack/react-query 5.62.8 (verified latest, architecture.md line 69)
- Create `frontend/lib/react-query.ts` for QueryClient setup
- **Architecture Reference:** Lines 49, 69, 288-291 (React Query for real-time updates)

---

### Story 9.3: Create Money Metrics Dashboard Component

As a developer,
I want money metrics dashboard component showing spent/made/profit,
So that users see financial impact of agents front and center.

**Acceptance Criteria:**

**Given** React Query is configured
**When** User accesses main dashboard page
**Then** Money metrics are prominently displayed

**And** Money metrics component includes:
- **MoneyMetrics.tsx Component:** Display revenue, costs, profit
- **API Integration:** Fetch metrics from `/api/v1/metrics` endpoint
- **Real-time Updates:** WebSocket updates when metrics change
- **Metrics Displayed:**
  - Money Spent: Total agent operational costs
  - Money Made: Revenue generated/recovered by agents
  - Net Profit: Money Made - Money Spent
- **Visual Design:** Large numbers, color-coded (green profit, red loss)
- **Time Filters:** Today, This Week, This Month, All Time

**And** Metrics update in real-time via WebSocket
**And** Numbers formatted with currency: $15,234.56
**And** Dashboard shows profit prominently

**Prerequisites:** Story 9.2 (React Query configured)

**Technical Notes:**
- Create `frontend/components/dashboard/MoneyMetrics.tsx`
- Fetch data from FastAPI `/api/v1/metrics` endpoint
- Use React Query for caching
- **Architecture Reference:** Lines 138-149 (Dashboard components, money metrics)

---

### Story 9.4: Integrate noVNC 1.1.6 for Live Agent Streaming

As a developer,
I want noVNC 1.1.6 embedded in dashboard,
So that users can watch agents work in real-time via browser-based VNC.

**Acceptance Criteria:**

**Given** wayvnc is streaming from agent VMs
**When** User clicks "Watch Agent" button
**Then** Embedded noVNC viewer shows live agent desktop

**And** noVNC integration includes:
- noVNC 1.1.6 JavaScript library loaded
- **VNCViewer.tsx Component:** Embedded noVNC client
- **WebSocket Connection:** Connect to FastAPI VNC proxy `/api/v1/vnc/stream/{agent_id}`
- **JWT Authentication:** Include JWT token in WebSocket connection
- **Connection Status:** Show connecting/connected/disconnected states
- **Fullscreen Support:** Option to view VNC in fullscreen

**And** Users can watch agent working in real-time
**And** VNC stream shows agent desktop with <100ms latency
**And** Connection handles network interruptions gracefully

**Prerequisites:** Story 9.1 (Next.js frontend) + Epic 4 Story 4.5 (VNC proxy)

**Technical Notes:**
- noVNC version: 1.1.6 (verified latest stable, architecture.md line 73)
- Create `frontend/components/dashboard/VNCViewer.tsx`
- Load noVNC from CDN or npm package
- **Architecture Reference:** Lines 39, 73, 150, 294-296 (noVNC 1.1.6 browser VNC client)

---

### Story 9.5: Create Agent Status Card Component

As a developer,
I want agent status card component showing live agent state,
So that users see all their agents at a glance.

**Acceptance Criteria:**

**Given** User has multiple agents deployed
**When** User accesses dashboard
**Then** All agents are displayed with status cards

**And** Agent card component includes:
- **AgentCard.tsx Component:** Display agent info
- **Agent Details:**
  - Agent name and type (Collections, Lead Follow-Up, etc.)
  - Current status (active, paused, stopped)
  - Current task/milestone
  - Success rate
  - Revenue impact
- **Live Updates:** Real-time status via WebSocket
- **Actions:** Watch (open VNC), Pause, Stop, Configure
- **Visual Indicators:** Color-coded status (green=active, yellow=paused, red=error)

**And** Agent cards update in real-time
**And** Clicking "Watch" opens VNC viewer
**And** Agent actions work (pause, stop)

**Prerequisites:** Story 9.3 (Dashboard components)

**Technical Notes:**
- Create `frontend/components/dashboard/AgentCard.tsx`
- Fetch agents from `/api/v1/agents` endpoint
- WebSocket updates for real-time status
- **Architecture Reference:** Lines 146-150 (Dashboard components)

---

### Story 9.6: Implement Real-Time WebSocket Integration

As a developer,
I want WebSocket connection for real-time dashboard updates,
So that users see live agent status, milestones, and metrics.

**Acceptance Criteria:**

**Given** Dashboard is loaded
**When** Agent status changes or milestones reached
**Then** Dashboard receives real-time updates via WebSocket

**And** WebSocket integration includes:
- **WebSocket Connection Manager:** Handle connection lifecycle
- **Connect to:** `ws://localhost:8000/ws/dashboard/{tenant_id}`
- **JWT Authentication:** Include JWT token in connection
- **Event Handling:**
  - task.started, task.milestone, task.completed, task.failed
  - agent.status_changed
  - metrics.updated
- **Automatic Reconnection:** Reconnect on disconnect
- **React Query Integration:** Update cached data on WebSocket events

**And** Dashboard updates instantly when events occur
**And** WebSocket connection resilient to network issues
**And** Events logged for debugging

**Prerequisites:** Story 9.2 (React Query) + Epic 1 Story 1.1 (FastAPI WebSocket)

**Technical Notes:**
- Create `frontend/lib/websocket.ts` for WebSocket manager
- Create `frontend/hooks/useWebSocket.ts` hook
- **Event Format (Lines 901-913):**
  ```json
  {
    "event": "task.completed",
    "data": {
      "agent_id": "uuid",
      "task_id": "uuid",
      "milestone": "Email sent to 5 leads",
      "revenue_impact": 150.00
    },
    "timestamp": "2025-01-11T10:30:00Z"
  }
  ```
- **Architecture Reference:** Lines 38, 154-159, 360-363 (WebSocket real-time communication)

---

### Story 9.7: Build Dashboard Layout with Sidebar Navigation

As a developer,
I want dashboard layout with sidebar navigation,
So that users can navigate between dashboard sections.

**Acceptance Criteria:**

**Given** Next.js App Router is configured
**When** User accesses dashboard
**Then** Clean layout with sidebar navigation is displayed

**And** Dashboard layout includes:
- **Dashboard Layout:** `frontend/app/(dashboard)/layout.tsx`
- **Sidebar Navigation:**
  - Dashboard (home)
  - Agents (agent management)
  - Metrics (detailed money metrics)
  - Approvals (approval queue for Months 1-6)
  - Settings
- **Responsive Design:** Works on desktop and mobile
- **Active State:** Highlight current page
- **User Menu:** Profile, logout

**And** Navigation works smoothly (client-side routing)
**And** Layout is responsive
**And** User can navigate between sections

**Prerequisites:** Story 9.1 (Next.js App Router)

**Technical Notes:**
- Create `frontend/app/(dashboard)/layout.tsx`
- Protected dashboard routes in `(dashboard)/` group
- Use Next.js Link component for navigation
- **Architecture Reference:** Lines 135-141 (Dashboard layout + sidebar)

---

### Story 9.8: Implement Authentication Pages (Login/Signup)

As a developer,
I want login and signup pages with NextAuth.js integration,
So that users can authenticate and access the dashboard.

**Acceptance Criteria:**

**Given** NextAuth.js is configured (Epic 7 Story 7.1)
**When** User navigates to login page
**Then** Authentication form is displayed

**And** Authentication pages include:
- **Login Page:** `frontend/app/(auth)/login/page.tsx`
- **Signup Page:** `frontend/app/(auth)/signup/page.tsx`
- **OAuth Buttons:** Sign in with Google, GitHub
- **Email/Password Form:** Traditional authentication
- **Error Handling:** Display authentication errors
- **Redirect:** Redirect to dashboard after successful login

**And** Users can log in via OAuth or email/password
**And** Successful login redirects to dashboard
**And** Errors displayed clearly

**Prerequisites:** Epic 7 Story 7.1 (NextAuth.js configured)

**Technical Notes:**
- Create auth routes in `frontend/app/(auth)/`
- Integrate with NextAuth.js sign-in API
- Use NextAuth.js providers: Google, GitHub
- **Architecture Reference:** Lines 132-134, 273-277 (Auth routes, NextAuth.js)

---

### Story 9.9: Add Dashboard Charts and Visualizations

As a developer,
I want charts for visualizing metrics and trends,
So that users can see historical performance and trends.

**Acceptance Criteria:**

**Given** Money metrics and agent data are available
**When** User accesses metrics page
**Then** Charts and visualizations display trends

**And** Visualizations include:
- **Revenue Chart:** Line chart showing revenue over time
- **Agent Performance:** Bar chart comparing agent success rates
- **Task Completion:** Pie chart showing task status distribution
- **Cost Trends:** Line chart showing operational costs over time
- **Time Filters:** Filter charts by date range

**And** Charts update with real-time data
**And** Interactive tooltips show details
**And** Responsive design works on all screen sizes

**Prerequisites:** Story 9.3 (Money metrics component)

**Technical Notes:**
- Use charting library: Recharts or Chart.js
- Create `frontend/components/charts/` directory
- Fetch historical data from `/api/v1/metrics/history` endpoint
- **Architecture Reference:** Lines 151 (Data visualization charts)

---

## Summary & Implementation Order

This epic breakdown provides **9 architectural epics** with **comprehensive stories** that are **fully aligned with the validated architecture.md** (94% pass rate).

### Major Changes from Previous Version

**Replaced:**
- ❌ **Old Epic 2:** MLX-LM local inference
  - ✅ **New Epic 2:** Modal cloud GPU (ScreenAI-5B, Qwen2.5-VL-72B, Molmo-7B, Llama 3.3 70B)
- ❌ **Old Epic 3:** Browser automation (Playwright, Browser-Use)
  - ✅ **New Epic 3:** AI CEO OS + Wayland (Ubuntu 22.04 LTS, KWin, ydotool, grim, Flatpak)
- ❌ **Old Epic 4:** Docker VNC containers
  - ✅ **New Epic 4:** Multi-cloud VM provisioning (Hetzner + AWS, wayvnc)

**Added:**
- ✅ **Epic 9:** CEO Dashboard (Next.js 15.1.0 + React 19.2 + noVNC)

**Updated:**
- ✅ **Epic 6:** Clarified Hybrid LangGraph (central coordinator + lightweight VM agents)
- ✅ **Epic 7:** Added wayvnc security (localhost-only + FastAPI proxy)

### Week 1 MVP Critical Path

To achieve Week 1 MVP, implement stories in this order:

**Day 1-2: Foundation**
- Epic 1: Stories 1.1, 1.2, 1.3, 1.4 (FastAPI, PostgreSQL, project structure)

**Day 3-4: Cloud GPU + AI CEO OS Start**
- Epic 2: Stories 2.1, 2.2, 2.5 (Modal setup, ScreenAI, Llama 3.3 70B)
- Epic 3: Stories 3.1, 3.2 (Ubuntu 22.04 LTS base, KWin + Wayland)

**Day 5-6: VM Provisioning + Port.io**
- Epic 3: Stories 3.3, 3.4, 3.5 (ydotool, grim, wayvnc)
- Epic 4: Stories 4.1, 4.3, 4.4 (Hetzner, VMOrchestrator, VM Agent)
- Epic 5: Stories 5.1, 5.2, 5.3 (Port.io SDK, blueprints)

**Day 7: Orchestration + Demo**
- Epic 6: Stories 6.1, 6.2, 6.3, 6.7 (LangGraph coordinator, hybrid pattern)
- Epic 9: Stories 9.1, 9.4 (Next.js, noVNC viewer)
- Test end-to-end demo

### Stories Changed Summary

| Category | Count | Details |
|----------|-------|---------|
| **Stories Changed** | 24 | Epic 2 (7 stories), Epic 3 (7 stories), Epic 4 (7 stories), Epic 6 (3 stories) |
| **Stories Added** | 9 | Epic 9 (CEO Dashboard - completely new) |
| **Stories Removed** | 18 | Old Epic 2 MLX-LM (6), Old Epic 3 Browser automation (6), Old Epic 4 Docker VNC (6) |
| **Stories Preserved** | 24 | Epic 1 (6), Epic 5 (7), Epic 7 (most - 5), Epic 8 (6) |
| **Total Stories** | 57 | Across 9 epics |

**Major Structural Changes:**
1. ✅ Epic 2: Completely rewritten for Modal cloud GPU (was local MLX-LM)
2. ✅ Epic 3: Completely rewritten for AI CEO OS + Wayland (was browser automation)
3. ✅ Epic 4: Completely rewritten for multi-cloud VMs (was Docker VNC)
4. ✅ Epic 6: Updated to clarify Hybrid LangGraph architecture
5. ✅ Epic 7: Enhanced with wayvnc security considerations
6. ✅ Epic 9: Completely new (CEO Dashboard with Next.js + React)

---

**Next Step:** Begin implementation with Epic 1, Story 1.1 - Initialize FastAPI 0.121.1 Backend Project.

---

_This epic breakdown is **fully aligned** with [architecture.md](./architecture.md) (Validated 94% Pass Rate). Every technology version, decision, and pattern matches the authoritative architecture document. Each story references specific architecture sections and line numbers for implementation guidance._
