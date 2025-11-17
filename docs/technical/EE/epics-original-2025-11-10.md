# AI CEO - Epic Breakdown

**Author:** Bailey
**Date:** 2025-11-10
**Project Level:** High Complexity SaaS B2B Platform
**Target Scale:** Enterprise-ready with network effects moat
**Architecture Reference:** [architecture.md](./architecture.md), [architecture-decisions.md](./architecture-decisions.md), [architecture-tech-stack.md](./architecture-tech-stack.md)

---

## Overview

This document provides the complete epic and story breakdown for AI CEO, decomposing the requirements from the [PRD](./PRD.md) into implementable stories **aligned with the multi-repository architecture** defined in the architecture documents.

Each epic corresponds to a major architectural component or repository, ensuring clear implementation paths and enabling parallel development across the technology stack.

---

## Architecture-Aligned Epic Structure

AI CEO's implementation is structured around **8 architectural epics** that map directly to the technology stack and repository structure. These epics follow the architecture decisions and enable Week 1 MVP → Year 2 production evolution.

### Epic Mapping to Architecture

| Epic | Architecture Layer | Primary Technologies | GitHub Repos |
|------|-------------------|---------------------|--------------|
| **Epic 1** | Foundation & Core Infrastructure | FastAPI, LangGraph, PostgreSQL, Docker | fastapi-langgraph-template |
| **Epic 2** | ML Model Infrastructure | MLX-LM, Florence-2, Unsloth | mlx-lm, Florence-2-toolkit, unsloth |
| **Epic 3** | Browser Automation Stack | Browser-Use, Stagehand, Playwright | browser-use, stagehand-python |
| **Epic 4** | VM Streaming & Transparency | noVNC, websockify, Docker VNC | noVNC, docker-ubuntu-vnc-desktop |
| **Epic 5** | Port.io Catalog Integration | Port.io REST API, Webhooks | port-labs (Ocean framework) |
| **Epic 6** | AI CEO Brain & Orchestration | LangGraph Supervisor, Multi-Agent | langgraph, langgraph-supervisor-py |
| **Epic 7** | Privacy, Security & Compliance | Presidio, AES-256-GCM, JWT, RBAC | presidio-analyzer, cryptography |
| **Epic 8** | Collective Intelligence & RL | Pattern Library, Cross-Tenant Learning, A/B Testing | Database-driven, Unsloth training |

### Sequencing Rationale

1. **Epic 1** establishes foundation (must come first) - Repository setup, database, Docker environment
2. **Epics 2-4** build core capabilities in parallel - ML models, browser automation, VM streaming can be developed independently
3. **Epic 5** integrates Port.io catalog - Required before agent orchestration
4. **Epic 6** implements AI CEO brain - Depends on Epics 1-5 being functional
5. **Epic 7** adds security throughout - Interwoven from start, not a final phase
6. **Epic 8** enables self-learning - Builds on working agent foundation from Epic 6

This structure delivers:
- ✅ Clear repository boundaries for parallel development
- ✅ Architecture document alignment (all decisions mapped)
- ✅ Week 1 MVP capability (Epics 1-6 minimal stories)
- ✅ Production-ready foundation (Epic 7 security from start)
- ✅ Scalable learning infrastructure (Epic 8 network effects)

---

## Epic 1: Core Platform Foundation & Repository Setup

**Goal:** Establish the technical foundation using FastAPI + LangGraph production template, configure PostgreSQL database with complete schema, set up Docker Compose environment, and create project structure following architecture decisions.

**Business Value:** Week 1 infrastructure that supports all subsequent development with production-ready monitoring, logging, and deployment from day one.

**Architecture References:**
- [architecture.md - Section 4: System Architecture](./architecture.md#4-system-architecture)
- [architecture-decisions.md - Decision 1: Database & Data Architecture](./architecture-decisions.md#1-database--data-architecture)
- [architecture-tech-stack.md - Section 1: Foundation & Starter Template](./architecture-tech-stack.md#1-fastapi--langgraph-production-template)

---

### Story 1.1: Clone and Initialize FastAPI + LangGraph Template

As a developer,
I want to initialize the AI CEO project from the production-ready FastAPI + LangGraph template,
So that I have a solid foundation with monitoring, logging, and best practices built-in.

**Acceptance Criteria:**

**Given** I have access to the GitHub repository
**When** I clone the template and configure it for AI CEO
**Then** I have a working FastAPI application with LangGraph integration

**And** The application includes:
- FastAPI with async endpoints
- LangGraph orchestration framework
- PostgreSQL connection setup
- Prometheus + Grafana monitoring
- Docker Compose configuration
- Rate limiting and security middleware

**And** I can run `docker-compose up` and access API docs at `http://localhost:8000/docs`

**Prerequisites:** None (first story)

**Technical Notes:**
- Repository: https://github.com/wassim249/fastapi-langgraph-agent-production-ready-template
- Clone to `ai-ceo` directory
- Rename project references from template to "AI CEO"
- Configure .env file structure
- Test all template features work before customization
- **Architecture Decision Reference:** [Architecture Decisions - Decision 4.1 Week 1 MVP Deployment](./architecture-decisions.md#decision-41-week-1-mvp-deployment)

---

### Story 1.2: Implement Complete PostgreSQL Database Schema

As a developer,
I want to create the full PostgreSQL database schema with all tables, indexes, and relationships,
So that I can store agent state, training data, credentials, and audit logs securely.

**Acceptance Criteria:**

**Given** PostgreSQL container is running via Docker Compose
**When** I execute the database initialization script
**Then** All tables are created with proper constraints

**And** The schema includes:
- **Core Tables:** tenants, users, agents, agent_tasks
- **RL Training:** rl_training_data
- **Collective Intelligence:** browser_patterns
- **Security:** platform_credentials (encrypted), token_map (encrypted), audit_log
- **Proper Indexes:** Performance-optimized queries on tenant_id, agent_id, status, created_at
- **Cascading Deletes:** Tenant deletion removes all related data (GDPR compliance)

**And** I can query the database and verify schema matches architecture decisions

**Prerequisites:** Story 1.1 (Docker Compose running)

**Technical Notes:**
- Implement schema from [architecture-decisions.md - Decision 1.2](./architecture-decisions.md#decision-12-database-schema-design)
- Use UUIDs for all primary keys (distributed-friendly)
- JSONB columns for flexible agent config storage
- Timestamps with timezone for multi-region support
- Create indexes for all foreign keys and query patterns
- Connection pooling with PgBouncer settings
- **Database Migration Tool:** Alembic for schema versioning

---

### Story 1.3: Configure Docker Compose for Local Development

As a developer,
I want a complete Docker Compose setup with all services,
So that I can run the entire stack locally with one command.

**Acceptance Criteria:**

**Given** I have Docker and Docker Compose installed
**When** I run `docker-compose up -d`
**Then** All services start successfully

**And** The following containers are running:
- **postgres:** PostgreSQL 15+ with persistent volume
- **api:** FastAPI backend with hot reload
- **redis:** Redis cache for task queue
- **vnc-desktop:** VNC container for browser automation (Epic 4 dependency)
- **prometheus:** Metrics collection
- **grafana:** Metrics visualization

**And** Services have proper health checks and dependencies
**And** Environment variables are loaded from .env file
**And** Volumes persist data across container restarts

**Prerequisites:** Story 1.2 (Database schema ready)

**Technical Notes:**
- Implement docker-compose.yml from [architecture-decisions.md - Decision 4.1](./architecture-decisions.md#decision-41-week-1-mvp-deployment)
- Configure service dependencies (api waits for postgres health check)
- Mount volumes for: postgres_data, redis_data, agent_workspaces, models
- Set shared memory size for browser containers (2GB)
- Configure restart policies (unless-stopped)
- Add logging drivers for centralized log collection

---

### Story 1.4: Set Up Project Structure and Code Organization

As a developer,
I want a well-organized project structure following architecture patterns,
So that code is maintainable and multiple developers can work in parallel.

**Acceptance Criteria:**

**Given** The FastAPI template is initialized
**When** I create the complete directory structure
**Then** The project follows the architecture-defined organization

**And** The structure includes:
```
ai-ceo/
├── app/
│   ├── main.py                 # FastAPI entry
│   ├── config.py               # Configuration
│   ├── database.py             # Database connection
│   ├── api/                    # API layer (routes, websockets)
│   ├── models/                 # SQLAlchemy models
│   ├── schemas/                # Pydantic schemas
│   ├── services/               # Business logic
│   ├── orchestration/          # LangGraph workflows
│   ├── integrations/           # External integrations
│   ├── ml/                     # ML models
│   ├── privacy/                # Privacy & security
│   └── utils/                  # Utilities
├── tests/                      # Test suite (unit, integration, e2e)
├── db/                         # Database migrations
├── models/                     # Local model cache
├── docs/                       # Documentation
├── docker-compose.yml
├── Dockerfile
└── requirements.txt
```

**And** Naming conventions are documented and enforced:
- snake_case for Python files
- PascalCase for classes
- Plural resource names for API endpoints

**Prerequisites:** Story 1.1 (Template initialized)

**Technical Notes:**
- Structure defined in [architecture-decisions.md - Decision 9.2](./architecture-decisions.md#decision-92-code-organization)
- Create __init__.py files for all packages
- Add README.md files explaining each module's purpose
- Configure Python path for imports
- Set up pre-commit hooks for code formatting (black, isort)
- Add .gitignore for Python, Docker, IDE files

---

### Story 1.5: Implement Structured Logging and Monitoring

As a developer,
I want structured JSON logging with Prometheus metrics,
So that I can debug issues and monitor system performance in production.

**Acceptance Criteria:**

**Given** The application is running
**When** Events occur (API calls, agent tasks, errors)
**Then** Structured JSON logs are emitted

**And** Logging includes:
- **Structlog Configuration:** JSON format with timestamps, levels, context
- **Log Levels:** DEBUG (browser actions), INFO (lifecycle), WARNING (retries), ERROR (failures), CRITICAL (system failures)
- **Prometheus Metrics:** agent_tasks_total, agent_task_duration_seconds, active_agents_gauge, model_inference_duration_seconds, tenant_revenue_gauge
- **Grafana Dashboards:** Pre-configured dashboards for agent performance, system health, revenue metrics

**And** Logs can be queried by tenant_id, agent_id, task_id
**And** Metrics are exposed at /metrics endpoint

**Prerequisites:** Story 1.3 (Docker Compose with Prometheus/Grafana)

**Technical Notes:**
- Implement logging from [architecture-decisions.md - Decision 5.2](./architecture-decisions.md#decision-52-structured-json-logging)
- Use structlog library for structured logging
- Configure pythonjsonlogger for JSON formatting
- Add correlation IDs to track requests across services
- Set up Prometheus metric collectors
- Create Grafana dashboards for Week 1 MVP monitoring
- **Critical:** Never log PII in plain text (use tokens only)

---

### Story 1.6: Implement Error Handling and Retry Logic

As a developer,
I want resilient error handling with exponential backoff,
So that transient failures don't break agent execution.

**Acceptance Criteria:**

**Given** An operation that may fail temporarily (API call, browser action)
**When** The operation fails
**Then** It retries with exponential backoff

**And** Retry logic includes:
- **Tenacity Library Integration:** Configurable retry strategies
- **Browser Automation Retries:** 3 attempts, 2-4-8 second backoff
- **API Call Retries:** 3 attempts, 1-2-5 second backoff
- **Circuit Breaker Pattern:** Stop retrying if service consistently fails
- **Error Categorization:** Transient (retry) vs. permanent (fail fast)

**And** All retries are logged with attempt count
**And** After exhausting retries, clear error messages are returned

**Prerequisites:** Story 1.5 (Logging configured)

**Technical Notes:**
- Implement retry logic from [architecture-decisions.md - Decision 5.1](./architecture-decisions.md#decision-51-retry-logic-with-exponential-backoff)
- Use tenacity library for retry decorators
- Configure retry strategies per operation type
- Add jitter to avoid thundering herd
- Implement circuit breaker for external services
- Log retry attempts at WARNING level
- Record failed operations in audit log

---

## Epic 2: ML Model Infrastructure & Local Inference

**Goal:** Set up local ML model infrastructure on M4 Max including MLX-LM for Llama 3.3 70B (Planning LLM), Florence-2 for vision (vLLM), model caching, inference pipeline, and establish multi-model orchestration foundation for the AI CEO brain.

**Business Value:** Zero-cost local inference enabling privacy-first processing with no ongoing API fees, full model control, and ability to fine-tune on proprietary data.

**Architecture References:**
- [architecture.md - Section 5.4: Vision-Language Model Component](./architecture.md#54-vision-language-model-vllm-component)
- [architecture.md - Section 5.5: Planning LLM Component](./architecture.md#55-planning-llm-component)
- [architecture-tech-stack.md - Sections 8-10: LLM Training & Fine-tuning](./architecture-tech-stack.md#-llm-training--fine-tuning-local-m4-max)

---

### Story 2.1: Install and Configure MLX-LM for Apple Silicon

As a developer,
I want MLX-LM installed and optimized for M4 Max,
So that I can run Llama 3.3 70B locally for planning and reasoning.

**Acceptance Criteria:**

**Given** I have an M4 Max MacBook with macOS >= 14.0
**When** I install MLX-LM and its dependencies
**Then** I can load and run models optimized for Apple Silicon

**And** The installation includes:
- MLX framework (Apple's ML framework for unified memory)
- MLX-LM library for LLM inference
- Python >= 3.9 and <= 3.13
- Verified installation with test model load

**And** I can run: `mlx_lm.generate --model mistralai/Mistral-7B-Instruct-v0.3 --prompt "test"`
**And** Model inference uses unified memory efficiently (monitored via Activity Monitor)

**Prerequisites:** Epic 1 Story 1.1 (Project initialized)

**Technical Notes:**
- Repository: https://github.com/ml-explore/mlx-lm
- Installation: `pip install mlx-lm mlx`
- Performance target: 70B models at ~10 tokens/sec on M4 Max
- Configure model cache directory: `./models/mlx-cache`
- Set environment variable `MLX_MODEL_PATH` for cache location
- **Architecture Reference:** [Architecture Tech Stack - Section 9: MLX-LM](./architecture-tech-stack.md#9-mlx-lm---apple-silicon-llm-runtime)

---

### Story 2.2: Download and Configure Llama 3.3 70B Model

As a developer,
I want Llama 3.3 70B model downloaded and optimized for MLX,
So that I can use it as the Planning LLM for strategic reasoning.

**Acceptance Criteria:**

**Given** MLX-LM is installed (Story 2.1)
**When** I download Llama 3.3 70B Instruct model
**Then** The model is cached locally and ready for inference

**And** Model setup includes:
- Download `mlx-community/Llama-3.3-70B-Instruct` from HuggingFace
- Model stored in `./models/llama-3.3-70b/`
- Verify model integrity and file sizes
- Test inference with sample prompt
- Measure inference speed (target: ~10 tokens/sec)

**And** Model responds to test prompt within reasonable time
**And** Memory usage stays within M4 Max capabilities (~60-70GB for 70B model)

**Prerequisites:** Story 2.1 (MLX-LM installed)

**Technical Notes:**
- Model size: ~140GB disk space (quantized version)
- First load may take 2-3 minutes to load into unified memory
- Use `from mlx_lm import load, generate` API
- Configure temperature, max_tokens, top_p for deterministic output
- **Critical:** Set low temperature (0.3) for structured JSON output
- **Architecture Reference:** [Architecture Decisions - Section 5.5: Planning LLM](./architecture.md#55-planning-llm-component)

---

### Story 2.3: Integrate Florence-2 Vision Model for vLLM

As a developer,
I want Florence-2 vision model integrated for screenshot analysis,
So that agents can visually understand UI elements and verify actions.

**Acceptance Criteria:**

**Given** Python environment with transformers and torch installed
**When** I integrate Florence-2 model
**Then** The vLLM can analyze screenshots and detect UI elements

**And** Vision integration includes:
- Install transformers, torch, pillow libraries
- Download `microsoft/Florence-2-base` (230M params) for MVP
- Implement FlorenceModel class with methods:
  - `analyze_screenshot(bytes) -> Dict` (object detection + OCR)
  - `verify_action(bytes, expected) -> Dict` (visual verification)
  - `extract_data(bytes, schema) -> Dict` (structured data extraction)
- Configure for MPS device (Apple Silicon GPU)

**And** Model can detect UI elements in test screenshot
**And** Inference time < 500ms for base model on M4 Max
**And** Object detection identifies buttons, forms, tables correctly

**Prerequisites:** Story 2.1 (Python environment ready)

**Technical Notes:**
- Repository reference: https://github.com/Limbicnation/multi-vision-toolkit
- Model: microsoft/Florence-2-base (230M) or Florence-2-large (770M)
- Use prompt tasks: `<OD>` (object detection), `<VQA>` (visual QA), `<CAPTION_TO_PHRASE_GROUNDING>` (data extraction)
- Set device to "mps" for M4 Max GPU acceleration
- **Architecture Reference:** [Architecture Section 5.4: Vision-Language Model](./architecture.md#54-vision-language-model-vllm-component)

---

### Story 2.4: Create Model Inference Pipeline and Orchestration

As a developer,
I want a unified inference pipeline that coordinates both vLLM and Planning LLM,
So that the AI CEO brain can use both models in vision-planning-execution workflows.

**Acceptance Criteria:**

**Given** Both Florence-2 (vLLM) and Llama 3.3 70B (Planning LLM) are loaded
**When** I execute a multi-step workflow
**Then** Models coordinate seamlessly with proper error handling

**And** Inference pipeline includes:
- **ModelOrchestrator Class:** Manages model lifecycle and coordination
- **Vision-Planning Loop:** vLLM analyzes → Planning LLM decides → Execute → vLLM verifies
- **Model Caching:** Keep models in memory between requests
- **Request Queueing:** Handle concurrent requests gracefully
- **Performance Monitoring:** Track inference times via Prometheus metrics

**And** Pipeline handles errors (model load failures, OOM, timeouts)
**And** Inference metrics are collected (model_inference_duration_seconds)
**And** Models can be reloaded without restarting application

**Prerequisites:** Stories 2.2 and 2.3 (Both models integrated)

**Technical Notes:**
- Create `app/ml/model_orchestrator.py`
- Implement singleton pattern for model instances
- Add warmup on application startup
- Configure inference timeouts (vLLM: 5s, Planning LLM: 60s)
- Implement model unload/reload for memory management
- **Architecture Reference:** [Architecture Section 3.2: Design Patterns - Vision-Planning-Execution Loop](./architecture.md#32-design-patterns)

---

### Story 2.5: Set Up Unsloth for RL Training Infrastructure

As a developer,
I want Unsloth installed and configured for LoRA/QLoRA fine-tuning,
So that I can train models on agent outcomes for continuous improvement.

**Acceptance Criteria:**

**Given** Python environment with GPU support
**When** I install Unsloth and create training pipeline
**Then** I can fine-tune Llama 3.3 70B with LoRA on agent outcomes

**And** Training infrastructure includes:
- Unsloth library installed (`pip install unsloth`)
- Training script template for LoRA fine-tuning
- Training data loader from `rl_training_data` table
- QLoRA configuration for memory efficiency (fits in 128GB M4 Max)
- Training monitoring and checkpoint saving

**And** Training runs without OOM errors on M4 Max
**And** Fine-tuned model can be loaded and tested
**And** Training completes for test dataset (100 examples) in < 30 minutes

**Prerequisites:** Story 2.2 (Llama model available)

**Technical Notes:**
- Repository: https://github.com/unslothai/unsloth
- Configure LoRA rank=16, alpha=16 for efficiency
- Use 4-bit quantization (QLoRA) to fit 70B in memory
- Training targets: q_proj, k_proj, v_proj, o_proj modules
- Save LoRA adapters separately (smaller storage)
- **Architecture Reference:** [Architecture Section 5.6: RL & Training Component](./architecture.md#56-reinforcement-learning--training-component)
- **Note:** Full training workflow in Epic 8

---

### Story 2.6: Implement Model Performance Benchmarking

As a developer,
I want automated benchmarks for model inference performance,
So that I can verify models meet NFR requirements and track degradation.

**Acceptance Criteria:**

**Given** All models are loaded and configured
**When** I run the benchmark suite
**Then** I get detailed performance metrics for each model

**And** Benchmarks measure:
- **vLLM (Florence-2):** Screenshot analysis time (target: < 500ms)
- **Planning LLM (Llama 3.3 70B):** Task decomposition time (target: 20-50s for 200-500 tokens)
- **Memory Usage:** Peak memory consumption per model
- **Throughput:** Requests per second under load
- **Accuracy:** Visual detection accuracy on test dataset

**And** Benchmark results are saved to file with timestamp
**And** Performance meets or exceeds NFR targets
**And** Benchmarks can run in CI/CD pipeline

**Prerequisites:** Story 2.4 (Model orchestration ready)

**Technical Notes:**
- Create `tests/benchmarks/test_model_performance.py`
- Use pytest-benchmark for structured benchmarking
- Test with representative data (real screenshots, typical tasks)
- Measure p50, p95, p99 latencies
- Compare against architecture performance targets
- **NFR Reference:** [PRD NFR-P1: Response time requirements](./PRD.md)

---

## Epic 3: Browser Automation Stack Integration

**Goal:** Integrate complete browser automation stack with Browser-Use as primary layer, Stagehand as fallback, Playwright as foundation, and implement browser pool management for concurrent agent execution.

**Business Value:** Universal platform compatibility enabling agents to work with ANY web application immediately, no API partnerships needed, 100% coverage from day one.

**Architecture References:**
- [architecture.md - Section 5.3: Browser Automation Stack](./architecture.md#53-browser-automation-stack)
- [architecture-decisions.md - Decision 3: Browser Automation](./architecture-decisions.md)
- [architecture-tech-stack.md - Section 4: Browser Automation](./architecture-tech-stack.md#-browser-automation-universal-platform-support)

---

### Story 3.1: Install Playwright and Configure Browser Instances

As a developer,
I want Playwright installed with Chromium browsers,
So that I have the foundation for browser automation.

**Acceptance Criteria:**

**Given** Python environment is ready
**When** I install Playwright and browsers
**Then** I can launch automated Chromium instances

**And** Installation includes:
- Playwright library (`pip install playwright`)
- Chromium browser (`playwright install chromium`)
- Browser binaries cached for offline use
- Configuration for headless and headed modes
- Screenshot capture capabilities tested

**And** I can run test script that opens browser, navigates to URL, takes screenshot
**And** Browsers launch without errors in Docker environment
**And** Browser instances are isolated (separate profiles)

**Prerequisites:** Epic 1 Story 1.3 (Docker environment ready)

**Technical Notes:**
- Configure browser launch options: headless=False for VNC streaming
- Set user agent to avoid bot detection
- Configure viewport size (1920x1080 for consistency)
- Enable browser context isolation for multi-agent safety
- Mount browser profiles to persistent volume
- **Architecture Reference:** [Architecture Tech Stack - Browser Automation Layer 3](./architecture-tech-stack.md#layer-3-low-level-control-playwright)

---

### Story 3.2: Integrate Browser-Use as Primary Automation Layer

As a developer,
I want Browser-Use integrated as the primary browser automation tool,
So that agents can perform high-level automation with natural language commands.

**Acceptance Criteria:**

**Given** Playwright is installed (Story 3.1)
**When** I integrate Browser-Use library
**Then** Agents can execute natural language browser automation tasks

**And** Browser-Use integration includes:
- Install browser-use library (`pip install browser-use`)
- Create BrowserUseClient wrapper class
- Implement high-level automation methods (navigate, click, fill, extract)
- Configure for use with Playwright backend
- Test with sample automation workflow

**And** I can execute: `browser.execute("Log into example.com and search for 'AI CEO'")`
**And** Actions are recorded for audit trail
**And** Errors are handled gracefully with retry logic

**Prerequisites:** Story 3.1 (Playwright installed)

**Technical Notes:**
- Repository: https://github.com/browser-use/browser-use
- Used by OpenAI (72k+ GitHub stars)
- Supports pattern-based automation for common workflows
- Configure ChatBrowserUse for 3-5x performance on common tasks
- Integrate with model orchestrator for AI-powered decisions
- **Architecture Reference:** [Architecture Section 5.3 - Layer 1: High-Level Automation](./architecture.md#53-browser-automation-stack)

---

### Story 3.3: Add Stagehand as Fallback Automation Option

As a developer,
I want Stagehand integrated as a fallback automation method,
So that I have alternative approaches when Browser-Use encounters edge cases.

**Acceptance Criteria:**

**Given** Browser-Use is integrated (Story 3.2)
**When** I add Stagehand library
**Then** I have hybrid code + natural language control available

**And** Stagehand integration includes:
- Install stagehand library (`pip install stagehand`)
- Create StagehandClient wrapper class
- Implement act, extract, observe, agent methods
- Configure preview and caching for token efficiency
- Implement fallback strategy (Browser-Use → Stagehand → Playwright)

**And** I can use Stagehand's `act("Click submit button")` command
**And** I can extract structured data with schema: `extract({"name": "string", "email": "string"})`
**And** Fallback logic tries Browser-Use first, then Stagehand on failure

**Prerequisites:** Story 3.2 (Browser-Use integrated)

**Technical Notes:**
- Repository: https://github.com/browserbase/stagehand-python
- Version: 0.5.5+
- Four primitives: act (actions), extract (data), observe (preview), agent (autonomous)
- Use observe() to cache AI actions and avoid repeated LLM calls
- **Architecture Reference:** [Architecture Section 5.3 - Layer 2: Hybrid Control](./architecture.md#53-browser-automation-stack)

---

### Story 3.4: Implement Browser Pool Management

As a developer,
I want a browser pool manager for concurrent agent execution,
So that multiple agents can work in parallel without conflicts.

**Acceptance Criteria:**

**Given** Browser automation layers are integrated
**When** Multiple agents request browser instances simultaneously
**Then** Each agent gets an isolated browser instance from the pool

**And** Browser pool includes:
- **BrowserPool Class:** Manages available browser instances
- **Instance Allocation:** Assign browser to agent task
- **Resource Limits:** Max concurrent browsers (configurable, default: 5)
- **Session Isolation:** Each browser has separate profile/cookies
- **Cleanup:** Browsers released back to pool after task completion
- **Health Checks:** Detect and restart crashed browsers

**And** Pool scales up/down based on load
**And** Agents queue when pool is exhausted
**And** Browser instances are properly closed on shutdown

**Prerequisites:** Story 3.1 (Playwright configured)

**Technical Notes:**
- Create `app/services/browser_pool.py`
- Use asyncio.Queue for browser instance management
- Configure max pool size via environment variable
- Implement browser warmup on pool initialization
- Add metrics: browsers_active, browsers_available, queue_length
- **Architecture Reference:** [Architecture Section 4: Physical Architecture - VNC Containers](./architecture.md#42-physical-architecture-week-1-mvp)

---

### Story 3.5: Implement Visual Verification with vLLM Integration

As a developer,
I want browser actions verified visually using Florence-2 vLLM,
So that agents can confirm actions succeeded by "seeing" the results.

**Acceptance Criteria:**

**Given** Browser automation is working and Florence-2 vLLM is integrated
**When** An agent completes a browser action
**Then** The vLLM verifies success by analyzing a screenshot

**And** Visual verification includes:
- Screenshot capture after each action
- vLLM analyzes screenshot for expected outcome
- Verification results logged (success/failure, confidence, reason)
- Retry logic if verification fails
- Visual audit trail stored for debugging

**And** Verification returns: `{"success": True, "confidence": 0.95, "reason": "Submit button clicked, form submitted"}`
**And** Failed verifications trigger alternative strategies
**And** All screenshots saved to `agent_workspaces/` for audit

**Prerequisites:** Story 3.2 (Browser automation) + Story 2.3 (Florence-2 vLLM)

**Technical Notes:**
- Integrate browser screenshot with vLLM verify_action method
- Store screenshots with task_id for traceability
- Configure confidence threshold (0.8 = retry, 0.9 = success)
- Compress screenshots for storage efficiency
- **Architecture Reference:** [Architecture Section 3.2: Vision-Planning-Execution Loop](./architecture.md#32-design-patterns)

---

### Story 3.6: Create Browser Automation Test Suite

As a developer,
I want comprehensive tests for browser automation stack,
So that I can verify all layers work correctly and catch regressions.

**Acceptance Criteria:**

**Given** Browser automation stack is integrated
**When** I run the test suite
**Then** All browser automation functionality is verified

**And** Tests include:
- **Unit Tests:** BrowserPool, wrapper classes, fallback logic
- **Integration Tests:** Playwright + Browser-Use + Stagehand working together
- **E2E Tests:** Complete workflows (login, navigate, extract, verify)
- **Performance Tests:** Concurrent browser instances, memory usage
- **Failure Tests:** Browser crashes, timeouts, network errors

**And** Tests run in CI/CD pipeline
**And** Test coverage > 80% for browser automation code
**And** E2E tests use real websites (example.com, test sites)

**Prerequisites:** Stories 3.1-3.5 (All browser components integrated)

**Technical Notes:**
- Create `tests/integration/test_browser_automation.py`
- Use pytest-playwright for browser testing
- Mock external services where appropriate
- Test fallback strategy (Browser-Use fails → Stagehand succeeds)
- Add performance benchmarks for browser operations
- **Testing Reference:** [Architecture Section 10.2: Testing Strategy](./architecture.md#102-testing-strategy)

---

## Epic 4: VM Streaming & Transparency Layer

**Goal:** Implement real-time VM streaming infrastructure with noVNC + websockify + Docker VNC containers, enabling Warmwind-style transparency where users watch agents work in real-time from their browser.

**Business Value:** Build trust through transparency - users see exactly what agents are doing, creating confidence and enabling visual debugging. Key differentiator from black-box automation tools.

**Architecture References:**
- [architecture.md - Section 2: System Overview - VM Streaming Layer](./architecture.md#2-system-overview)
- [architecture-decisions.md - Decision 7: VM Streaming](./architecture-decisions.md)
- [architecture-tech-stack.md - Section 11-14: VM Streaming](./architecture-tech-stack.md#-vm-streaming-warmwind-style-real-time-viewing)

---

### Story 4.1: Set Up noVNC and websockify Infrastructure

As a developer,
I want noVNC and websockify installed and configured,
So that users can watch agents work via browser without VNC clients.

**Acceptance Criteria:**

**Given** I have access to the server/local machine
**When** I install noVNC and websockify
**Then** Users can access VNC sessions via web browser

**And** Installation includes:
- Clone noVNC repository to `/opt/noVNC`
- Clone websockify repository to `/opt/noVNC/utils/websockify`
- Configure noVNC web server on port 6080
- Set up WebSocket-to-TCP bridge for VNC protocol
- Test connection to test VNC server

**And** I can access `http://localhost:6080` and see noVNC interface
**And** WebSocket connections work through proxy/firewall
**And** Password protection is configured for VNC access

**Prerequisites:** Epic 1 Story 1.3 (Docker environment ready)

**Technical Notes:**
- Repositories:
  - https://github.com/novnc/noVNC
  - https://github.com/novnc/websockify
- Configure websockify: `./utils/novnc_proxy --vnc localhost:5900`
- Enable HTTPS for production (WSS protocol)
- Set VNC password via environment variable
- **Architecture Reference:** [Architecture Tech Stack - Section 11: noVNC](./architecture-tech-stack.md#11-novnc---browser-based-vnc-client)

---

### Story 4.2: Deploy Docker VNC Desktop Container

As a developer,
I want Docker containers with VNC + desktop environment,
So that agents have isolated environments for browser automation.

**Acceptance Criteria:**

**Given** Docker is running
**When** I deploy VNC desktop container
**Then** I have a Linux desktop accessible via VNC and noVNC

**And** Container includes:
- Ubuntu + LXDE desktop environment
- VNC server (TigerVNC or x11vnc)
- noVNC web interface built-in
- Chromium browser pre-installed
- Xvfb virtual display (:99)
- Shared memory configured (2GB for browsers)

**And** Container exposes ports 6080 (noVNC) and 5900 (VNC direct)
**And** Desktop is accessible via browser at `http://localhost:6080`
**And** Chromium launches and works correctly in VNC environment
**And** Multiple agent workspaces can be isolated

**Prerequisites:** Story 4.1 (noVNC infrastructure ready)

**Technical Notes:**
- Use pre-built image: `fcwu/docker-ubuntu-vnc-desktop:latest`
- Repository: https://github.com/fcwu/docker-ubuntu-vnc-desktop
- Configure in docker-compose.yml:
  ```yaml
  vnc-desktop:
    image: fcwu/docker-ubuntu-vnc-desktop:latest
    ports:
      - "6080:6080"
      - "5900:5900"
    environment:
      VNC_PASSWORD: ${VNC_PASSWORD}
      RESOLUTION: 1920x1080
    shm_size: '2gb'
    volumes:
      - ./agent_workspaces:/home/ubuntu/workspaces
  ```
- **Architecture Reference:** [Architecture Decisions - Decision 4.1 Docker Compose](./architecture-decisions.md#decision-41-week-1-mvp-deployment)

---

### Story 4.3: Integrate Browser Automation with VNC Streaming

As a developer,
I want browser automation to run inside VNC containers,
So that users can watch agents work in real-time.

**Acceptance Criteria:**

**Given** VNC container is running and browser automation is configured
**When** An agent executes a task
**Then** The browser automation runs inside the VNC container and is visible to users

**And** Integration includes:
- Configure Playwright to connect to browsers in VNC container
- Map browser automation commands to VNC display
- Ensure all browser windows appear on VNC desktop
- Synchronize browser launch with VNC container lifecycle
- Handle multiple agents with separate VNC sessions

**And** User watches live browser automation via noVNC
**And** Screenshot capture works from VNC environment
**And** No visual lag or significant performance degradation

**Prerequisites:** Story 4.2 (VNC container deployed) + Story 3.1 (Browser automation ready)

**Technical Notes:**
- Set `DISPLAY=:99` environment variable for browsers
- Configure Playwright to use remote browser in container
- Use Chromium with `--no-sandbox` flag in container
- Ensure browser profile persistence across sessions
- **Architecture Reference:** [Architecture Section 2.1: High-Level Architecture - VM Streaming Layer](./architecture.md#21-high-level-architecture)

---

### Story 4.4: Implement WebSocket Updates to Dashboard

As a developer,
I want real-time WebSocket updates from agents to dashboard,
So that users see live status updates alongside VNC streaming.

**Acceptance Criteria:**

**Given** Dashboard is connected via WebSocket
**When** Agent status changes or milestones are reached
**Then** Dashboard receives real-time updates

**And** WebSocket integration includes:
- WebSocket endpoint: `/ws/dashboard/{tenant_id}`
- ConnectionManager for multi-tenant WebSocket management
- Broadcast agent events: task_started, milestone_reached, task_completed, task_failed
- Include agent_id, status, milestone description in messages
- Handle connection drops and reconnections gracefully

**And** Dashboard shows live agent status updates
**And** Users receive milestone notifications in real-time
**And** WebSocket messages include timestamp and event type

**Prerequisites:** Epic 1 Story 1.1 (FastAPI with WebSocket support)

**Technical Notes:**
- Implement WebSocket handler from [Architecture Decisions - Decision 3.1](./architecture-decisions.md#decision-31-rest--websocket-hybrid)
- Use FastAPI WebSocket support
- Create ConnectionManager class for tenant-specific connections
- Send ping/pong for keep-alive (30s interval)
- Buffer messages if connection temporarily lost
- **Event Format:**
  ```json
  {
    "event": "task.completed",
    "data": {
      "agent_id": "uuid",
      "task_id": "uuid",
      "milestone": "Email sent to 5 leads",
      "revenue_impact": 150.00
    },
    "timestamp": "2025-11-10T14:32:15.123Z"
  }
  ```

---

### Story 4.5: Create Agent Workspace Isolation

As a developer,
I want isolated workspaces for each agent,
So that agents don't interfere with each other's files and sessions.

**Acceptance Criteria:**

**Given** Multiple agents are running concurrently
**When** Each agent starts a task
**Then** Each agent gets an isolated workspace directory

**And** Workspace isolation includes:
- Separate directory per agent: `agent_workspaces/{agent_id}/`
- Isolated browser profiles (cookies, cache, sessions)
- Separate screenshot storage: `{agent_id}/screenshots/`
- Separate download directories
- Workspace cleanup after task completion (configurable retention)

**And** Agent A cannot access Agent B's workspace
**And** Workspaces persist across container restarts (mounted volumes)
**And** Old workspaces are cleaned up automatically (7-day retention)

**Prerequisites:** Story 4.2 (VNC container with volumes)

**Technical Notes:**
- Create workspace directory structure on agent initialization
- Mount `./agent_workspaces` as Docker volume
- Set filesystem permissions for isolation
- Implement cleanup cron job or background task
- Store workspace metadata in database (agent_id → workspace_path)
- **Architecture Reference:** [Architecture Section 4.2: Physical Architecture](./architecture.md#42-physical-architecture-week-1-mvp)

---

### Story 4.6: Implement VNC Session Management

As a developer,
I want VNC session management for multiple concurrent users,
So that multiple agents and users can have isolated VNC sessions.

**Acceptance Criteria:**

**Given** Multiple agents need concurrent browser automation
**When** Users access agent VNC streams
**Then** Each agent/user gets an isolated VNC session

**And** Session management includes:
- Dynamic VNC port allocation (5900, 5901, 5902, ...)
- Session lifecycle: create, assign to agent, monitor, cleanup
- Session metadata: agent_id, user_id, port, created_at
- Automatic session termination after inactivity (30 min)
- Max concurrent sessions limit (configurable, default: 10)

**And** Users can access specific agent streams via: `/agent/{agent_id}/stream`
**And** Sessions don't conflict or overlap
**And** Crashed sessions are detected and cleaned up

**Prerequisites:** Story 4.2 (VNC containers running)

**Technical Notes:**
- Create `app/services/vnc_session_manager.py`
- Use Docker API to spawn containers dynamically
- Map unique ports for each session
- Store session metadata in Redis (fast lookups)
- Implement session heartbeat monitoring
- **Scaling Note:** Week 1 = single container, Production = container per agent
- **Architecture Reference:** [Architecture Section 4: Deployment Architecture](./architecture.md#8-deployment-architecture)

---

## Epic 5: Port.io Catalog Integration

**Goal:** Build Port.io SDK wrapper, create Week 1 core blueprints (Tenant, Agent, AgentTask, BusinessProblem), implement webhook handlers for agent deployment triggers, and establish catalog data synchronization for the AI CEO dashboard.

**Business Value:** Fast MVP launch using Port.io as temporary control plane, enabling rapid validation of catalog architecture while building toward proprietary "AI CEO Command Center" moat by Year 2.

**Architecture References:**
- [architecture.md - Section 6.2: Port.io Catalog Design](./architecture.md#62-portio-catalog-design)
- [architecture-decisions.md - Decision 2: Port.io Blueprint Design](./architecture-decisions.md#2-portio-blueprint-design)
- [architecture-tech-stack.md - Section 16: Port.io Integration](./architecture-tech-stack.md#-portio-integration-catalog--control-plane)
- [PRD - Port.io Catalog Infrastructure](./PRD.md)

---

### Story 5.1: Create Port.io SDK Wrapper with Authentication

As a developer,
I want a Python SDK wrapper for Port.io REST API,
So that I can interact with the catalog programmatically.

**Acceptance Criteria:**

**Given** I have Port.io credentials (client ID and secret)
**When** I use the PortClient class
**Then** I can authenticate and make API calls to Port.io

**And** SDK wrapper includes:
- **PortClient Class** with authentication flow
- Token caching (avoid re-auth on every call)
- Automatic token refresh on expiration
- CRUD methods: create_entity, update_entity, get_entity, search_entities, delete_entity
- Webhook registration: register_webhook
- Error handling for API failures
- Retry logic with exponential backoff

**And** I can successfully authenticate and get access token
**And** Token is cached and reused across requests
**And** API calls include proper Authorization headers

**Prerequisites:** Epic 1 Story 1.1 (FastAPI project initialized)

**Technical Notes:**
- Implement PortClient from [Architecture Decisions - Decision 2.2](./architecture-decisions.md#decision-22-portio-python-sdk-wrapper)
- Store credentials in environment variables:
  - `PORT_CLIENT_ID`
  - `PORT_CLIENT_SECRET`
  - `PORT_API_URL` (default: https://api.getport.io/v1)
- Use requests library for HTTP calls
- Create `app/integrations/port_client.py`
- Include comprehensive docstrings and type hints
- **Repository Reference:** https://github.com/port-labs

---

### Story 5.2: Define and Create Week 1 Core Blueprints

As a developer,
I want Week 1 core blueprints created in Port.io,
So that I can store Tenant, Agent, AgentTask, and BusinessProblem entities.

**Acceptance Criteria:**

**Given** PortClient is authenticated
**When** I create the four core blueprints
**Then** Port.io catalog has the complete data model for Week 1 MVP

**And** Blueprints created:
1. **Tenant Blueprint:**
   - Properties: name, tier (enum), subscription_status (enum), money_spent, money_made, net_profit (calculated), agents_count
   - Relations: agents[] (many), team_members[] (many), business_problems[] (many)

2. **Agent Blueprint:**
   - Properties: agent_type (enum), status (enum), platform, success_rate, revenue_impact, last_execution, agent_behavior_config (object)
   - Relations: tenant (required), tasks[] (many), solves_problem, uses_patterns[] (many)

3. **AgentTask Blueprint:**
   - Properties: status (enum), task_type, milestone, target_resource, execution_time_ms, error_message
   - Relations: agent (required), business_problem

4. **BusinessProblem Blueprint:**
   - Properties: severity (enum), financial_impact, status (enum), detection_method, description (markdown)
   - Relations: tenant (required), solved_by_agent, recommended_solutions

**And** Blueprints match schema definitions in architecture decisions
**And** All enum values are defined correctly
**And** Relations are properly configured (direction, required, cardinality)

**Prerequisites:** Story 5.1 (Port.io SDK wrapper ready)

**Technical Notes:**
- Blueprint schemas defined in [Architecture Decisions - Decision 2.1](./architecture-decisions.md#decision-21-week-1-core-blueprints)
- Use Port.io API or web UI to create blueprints initially
- Store blueprint identifiers in config file
- Verify blueprints via Port.io web interface
- **Create script:** `scripts/setup_port_blueprints.py` for automated setup

---

### Story 5.3: Implement Catalog CRUD Operations

As a developer,
I want CRUD operations for all Port.io entities,
So that agents can create, read, update, and delete catalog entries.

**Acceptance Criteria:**

**Given** Port.io blueprints are created
**When** I use the PortClient CRUD methods
**Then** I can manage entities in the catalog

**And** CRUD operations include:
- **Create:** Create tenant, agent, task, business problem entities
- **Read:** Get entity by identifier, search entities with filters
- **Update:** Update entity properties (status, metrics, config)
- **Delete:** Remove entities (with cascade for related entities)
- **Bulk Operations:** Create multiple entities in batch

**And** All operations handle errors gracefully (400, 404, 500 responses)
**And** Operations are logged for audit trail
**And** Database and Port.io stay in sync

**Prerequisites:** Story 5.2 (Blueprints created)

**Technical Notes:**
- Implement methods in PortClient class
- Add validation before API calls (schema checks)
- Use pagination for large result sets (search_entities)
- Implement retry logic for transient failures
- Create test suite: `tests/integration/test_port_client.py`
- **Sync Strategy:** Write to PostgreSQL first, then Port.io (source of truth = PostgreSQL)

---

### Story 5.4: Implement Webhook Handlers for Agent Deployment

As a developer,
I want webhook handlers that respond to Port.io events,
So that agent deployment is triggered automatically when agents are created.

**Acceptance Criteria:**

**Given** Port.io webhooks are configured to call our API
**When** An agent is created in Port.io catalog
**Then** A webhook triggers LangGraph agent deployment

**And** Webhook implementation includes:
- **FastAPI Endpoint:** `POST /webhooks/port/agent-created`
- **Event Handling:** Parse Port.io webhook payload
- **Agent Deployment:** Trigger LangGraph workflow to deploy agent
- **Webhook Verification:** Verify webhook signature (security)
- **Error Handling:** Return 200 OK even if processing fails (acknowledge receipt)
- **Async Processing:** Queue webhook for background processing

**And** Webhook is registered in Port.io: `port.register_webhook("agent.created", "https://api.aiceo.com/webhooks/port/agent-created")`
**And** Agent deployment starts within 5 seconds of webhook receipt
**And** Failed deployments are logged and retry automatically

**Prerequisites:** Story 5.3 (CRUD operations working) + Epic 6 Story 6.1 (LangGraph basics)

**Technical Notes:**
- Create webhook endpoint in `app/api/routes/webhooks.py`
- Implement webhook signature verification (HMAC-SHA256)
- Use background tasks for agent deployment (FastAPI BackgroundTasks)
- Store webhook events in database for replay capability
- **Architecture Reference:** [Architecture Section 6.2: Port.io Catalog - Webhook Integration](./architecture.md#62-portio-catalog-design)
- **Data Flow:** Port.io webhook → FastAPI endpoint → Queue task → LangGraph agent deployment

---

### Story 5.5: Build Dashboard Data Sync from Port.io

As a developer,
I want the CEO Dashboard to fetch real-time data from Port.io,
So that users see live agent status, metrics, and business problems.

**Acceptance Criteria:**

**Given** Port.io catalog has tenant data
**When** Dashboard requests data
**Then** Latest data is fetched from Port.io and displayed

**And** Dashboard data sync includes:
- **API Endpoints:** GET /api/dashboard/overview, /api/dashboard/agents, /api/dashboard/metrics
- **Port.io Queries:** Search entities with filters (tenant_id, status, date ranges)
- **Real-time Updates:** WebSocket pushes when Port.io data changes
- **Caching:** Redis cache for frequently accessed data (5 min TTL)
- **Money Metrics:** Calculate spent/made/profit from Port.io entity properties

**And** Dashboard shows:
- Active agent count
- Total revenue impact
- Today's completed tasks
- Business problems detected
- Agent success rates

**And** Data refreshes automatically via WebSocket
**And** Dashboard loads in < 2 seconds with cached data

**Prerequisites:** Story 5.3 (CRUD operations) + Epic 1 Story 1.1 (FastAPI endpoints)

**Technical Notes:**
- Create `app/api/routes/dashboard.py`
- Use Port.io search API with filters
- Implement Redis caching for performance
- Calculate aggregations (sum revenue_impact, count agents by status)
- Send WebSocket updates when Port.io entities change
- **Architecture Reference:** [PRD - Port.io Data Flow Architecture](./PRD.md)

---

### Story 5.6: Implement Agent Milestone Tracking in Catalog

As a developer,
I want agents to write milestones to Port.io as they execute tasks,
So that the dashboard shows live progress updates.

**Acceptance Criteria:**

**Given** An agent is executing a task
**When** The agent reaches a milestone
**Then** A new AgentTask entity is created/updated in Port.io

**And** Milestone tracking includes:
- **Milestone Creation:** Agent creates AgentTask entity with status="started"
- **Progress Updates:** Update milestone field with human-readable description
- **Completion:** Update status="completed" with execution_time_ms
- **Failure Handling:** Update status="failed" with error_message
- **Dashboard Sync:** Dashboard receives WebSocket update with milestone

**And** Milestones are human-readable: "Email sent to 5 leads", "Invoice updated in QuickBooks"
**And** Each milestone includes timestamp and target_resource
**And** Port.io entities update within 1 second of milestone event

**Prerequisites:** Story 5.4 (Webhook handlers) + Epic 6 Story 6.2 (Agent execution basics)

**Technical Notes:**
- Agents call `port.create_entity("agent_task", {...})` for new milestones
- Use `port.update_entity("agent_task", task_id, {"milestone": "..."})` for updates
- Write to PostgreSQL first, then Port.io (dual-write pattern)
- Handle Port.io API failures gracefully (retry or queue for later sync)
- **Milestone Examples:**
  - "Started: Log into GoHighLevel"
  - "In Progress: Sending follow-up emails (3/10 complete)"
  - "Completed: All 10 emails sent successfully"

---

## Epic 6: AI CEO Brain & Agent Orchestration

**Goal:** Implement LangGraph supervisor pattern with AI CEO brain coordinating specialized worker agents, create vision-planning-execution loop with vLLM + Planning LLM, build first worker agent (GHL Lead Follow-Up), and establish agent deployment pipeline.

**Business Value:** Core intelligence layer that differentiates AI CEO from competitors - proactive business consultant that detects problems, orchestrates agents, and reports outcomes autonomously.

**Architecture References:**
- [architecture.md - Section 5.1: AI CEO Brain (Supervisor Agent)](./architecture.md#51-ai-ceo-brain-supervisor-agent)
- [architecture.md - Section 5.2: Worker Agents (Specialized Agents)](./architecture.md#52-worker-agents-specialized-agents)
- [architecture-decisions.md - Decision 8.1: Multi-Model Orchestration Pattern](./architecture-decisions.md#decision-81-multi-model-orchestration-pattern)
- [architecture-tech-stack.md - Section 3: LangGraph Supervisor](./architecture-tech-stack.md#3-langgraph-supervisor---multi-agent-pattern)

---

### Story 6.1: Set Up LangGraph Supervisor Pattern Foundation

As a developer,
I want the LangGraph supervisor pattern configured,
So that I can build the AI CEO brain that coordinates worker agents.

**Acceptance Criteria:**

**Given** LangGraph is installed and configured
**When** I create the supervisor graph structure
**Then** I have a foundation for multi-agent orchestration

**And** Supervisor foundation includes:
- **StateGraph Definition:** AgentState TypedDict with task, status, results, error fields
- **Supervisor Node:** AI CEO decision-making node
- **Worker Registry:** Registry of available worker agents
- **Routing Logic:** Supervisor decides which worker to invoke
- **Graph Compilation:** Compile and test basic supervisor workflow

**And** Supervisor can route tasks to workers (mock implementation initially)
**And** State is properly maintained across nodes
**And** Graph can be visualized for debugging

**Prerequisites:** Epic 1 Story 1.1 (LangGraph installed) + Epic 2 Story 2.4 (Model orchestration)

**Technical Notes:**
- Create `app/orchestration/ai_ceo_brain.py`
- Implement StateGraph with supervisor pattern
- Use LangGraph example: https://github.com/langchain-ai/langgraph-supervisor-py
- Define AgentState:
  ```python
  class AgentState(TypedDict):
      task: str
      screenshot: bytes
      visual_analysis: dict
      task_plan: List[dict]
      execution_results: List[dict]
      status: str
      error: str
  ```
- **Architecture Reference:** [Architecture Decisions - Decision 8.1: Multi-Model Orchestration](./architecture-decisions.md#decision-81-multi-model-orchestration-pattern)

---

### Story 6.2: Implement Vision-Planning-Execution Loop

As a developer,
I want the vision-planning-execution loop that coordinates vLLM and Planning LLM,
So that agents can see, plan, execute, and verify actions.

**Acceptance Criteria:**

**Given** Florence-2 vLLM and Llama Planning LLM are integrated
**When** An agent executes a task
**Then** The loop coordinates both models seamlessly

**And** Loop implementation includes:
- **Vision Node:** vLLM analyzes screenshot, detects UI elements
- **Planning Node:** Planning LLM creates task breakdown from visual context
- **Execution Node:** Browser automation executes planned steps
- **Verification Node:** vLLM verifies action success visually
- **Error Recovery:** Loop retries with alternative strategy on failure

**And** Loop can execute end-to-end task: "Log into GoHighLevel"
**And** Each step's output feeds into next step's input
**And** Failed steps trigger replanning
**And** All steps are logged for audit trail

**Prerequisites:** Story 6.1 (LangGraph supervisor) + Epic 2 Stories 2.3, 2.4 (Models ready) + Epic 3 Story 3.2 (Browser automation)

**Technical Notes:**
- Implement workflow from [Architecture Section 3.2: Vision-Planning-Execution Loop](./architecture.md#32-design-patterns)
- Create nodes: vision_node, planning_node, browser_execution_node, verification_node
- Add edges: vision → planning → execution → verification → END
- Add conditional edge: verification fails → planning (replan)
- Store intermediate results in AgentState
- **Flow:**
  1. Vision: Analyze current state
  2. Planning: Decide actions
  3. Execution: Perform actions
  4. Verification: Confirm success
  5. Repeat or complete

---

### Story 6.3: Create Base Worker Agent Class

As a developer,
I want a base worker agent class that all specialized agents inherit from,
So that agents have consistent interfaces and common functionality.

**Acceptance Criteria:**

**Given** LangGraph orchestration is set up
**When** I create the BaseWorkerAgent class
**Then** All worker agents can inherit common functionality

**And** Base class includes:
- **Common Interface:** execute(task) method that all agents implement
- **Browser Automation Access:** Built-in browser pool client
- **Vision + Planning Access:** Built-in vLLM and Planning LLM clients
- **Pattern Library Access:** Query collective intelligence for proven patterns
- **Outcome Recording:** Record success/failure for RL training
- **Error Handling:** Standard retry and fallback logic

**And** Base class provides utility methods:
- `get_pattern(platform, action_type)` - Query proven patterns
- `contribute_pattern(platform, action, sequence, success)` - Share new patterns
- `record_outcome(state, action, reward)` - Log for RL training
- `screenshot_and_verify(expected)` - Visual verification helper

**Prerequisites:** Story 6.2 (Vision-planning-execution loop)

**Technical Notes:**
- Create `app/orchestration/base_worker_agent.py`
- Implement from [Architecture Section 5.2: Worker Agents](./architecture.md#52-worker-agents-specialized-agents)
- Use abstract base class (ABC) for required methods
- Include docstrings and type hints
- **Pattern:**
  ```python
  class BaseWorkerAgent(ABC):
      def __init__(self, agent_id: str, platform: str):
          self.agent_id = agent_id
          self.platform = platform
          self.browser = BrowserUseClient()
          self.vllm = FlorenceModel()
          self.llm = PlanningLLM()

      @abstractmethod
      async def execute(self, task: Task) -> Result:
          pass
  ```

---

### Story 6.4: Build GHL Lead Follow-Up Worker Agent (Week 1 MVP)

As a developer,
I want the GHL Lead Follow-Up agent fully implemented,
So that I can demonstrate Week 1 MVP with real business value.

**Acceptance Criteria:**

**Given** BaseWorkerAgent class exists
**When** I implement the GHL Lead Follow-Up agent
**Then** The agent can autonomously follow up with leads in GoHighLevel

**And** Agent implementation includes:
- **Inherit from BaseWorkerAgent**
- **Task Execution:** Log into GHL, find unanswered leads, send follow-up emails
- **Pattern Usage:** Check collective intelligence for "GHL email follow-up" patterns
- **Visual Verification:** Confirm emails sent via screenshot analysis
- **Outcome Recording:** Track response rates, log outcomes for RL training
- **Error Handling:** Retry failed actions, report errors clearly

**And** Agent successfully:
1. Logs into GoHighLevel test account
2. Navigates to leads list
3. Identifies leads without recent follow-up
4. Composes and sends personalized follow-up emails
5. Verifies emails sent via visual confirmation
6. Records success metrics

**And** Agent writes milestones to Port.io during execution
**And** Users watch agent work via noVNC stream

**Prerequisites:** Story 6.3 (BaseWorkerAgent) + Epic 3 Story 3.2 (Browser automation) + Epic 4 Story 4.3 (VNC streaming)

**Technical Notes:**
- Create `app/orchestration/lead_followup_agent.py`
- Platform: "GoHighLevel"
- Agent type: "lead_followup"
- Test with GHL demo account or sandbox
- **Week 1 MVP Target:** Successfully send 3 follow-up emails autonomously
- **Architecture Reference:** [Architecture Section 5.2: Lead Follow-Up Agent](./architecture.md#52-worker-agents-specialized-agents)

---

### Story 6.5: Implement AI CEO Business Problem Detection

As a developer,
I want the AI CEO brain to detect business problems autonomously,
So that it can proactively identify issues and deploy agents to fix them.

**Acceptance Criteria:**

**Given** The AI CEO brain is running
**When** It audits a tenant's business operations
**Then** It detects problems and estimates financial impact

**And** Problem detection includes:
- **analyze_business(tenant_id)** method that scans platforms
- **Detection Methods:**
  - Unanswered leads > 48 hours (GHL, Salesforce, HubSpot)
  - Overdue invoices > 30 days (QuickBooks, FreshBooks)
  - Unresolved support tickets > 24 hours (Zendesk, Intercom)
  - Negative reviews without responses (Google, Yelp)
- **Financial Impact Estimation:** Calculate potential revenue loss/gain
- **Priority Ranking:** Severity (critical/high/medium/low)
- **BusinessProblem Entity Creation:** Write to Port.io catalog

**And** AI CEO detects at least one problem in test account
**And** Problem includes severity, financial_impact, detection_method
**And** Recommended solutions are provided (which agent to deploy)

**Prerequisites:** Story 6.1 (Supervisor foundation) + Epic 5 Story 5.2 (Port.io blueprints)

**Technical Notes:**
- Implement `analyze_business` method in AI CEO brain
- Use Planning LLM to estimate financial impact from context
- Create BusinessProblem entities in Port.io
- **Detection Logic Examples:**
  - Lead age > 48 hours AND no follow-up email = "Stale leads" problem
  - Invoice due_date < today - 30 days = "Collections needed" problem
- **Future Enhancement:** Learn detection patterns from user feedback

---

### Story 6.6: Build Agent Deployment Pipeline

As a developer,
I want an automated agent deployment pipeline,
So that agents are deployed, monitored, and managed throughout their lifecycle.

**Acceptance Criteria:**

**Given** AI CEO detects a business problem
**When** It decides to deploy an agent
**Then** The agent is deployed automatically with proper configuration

**And** Deployment pipeline includes:
- **Agent Selection:** Choose appropriate worker agent for problem type
- **Agent Provisioning:** Create agent instance with config
- **Resource Allocation:** Assign browser from pool, VNC session, workspace
- **Agent Registration:** Create Agent entity in Port.io with status="active"
- **Task Queue:** Queue initial task for agent execution
- **Monitoring:** Track agent status, success rate, revenue impact
- **Lifecycle Management:** Pause, resume, terminate agents

**And** Agent deployment completes within 30 seconds
**And** Deployed agent appears in dashboard with live status
**And** Agent starts executing task immediately after deployment

**Prerequisites:** Story 6.4 (Worker agent implemented) + Epic 5 Story 5.4 (Webhook handlers)

**Technical Notes:**
- Create `app/services/agent_deployment_service.py`
- Implement `deploy_agent(problem: BusinessProblem) -> Agent`
- Assign agent to VNC session for streaming
- Initialize agent workspace directory
- Create Agent entity in Port.io
- Trigger first task via LangGraph workflow
- **Architecture Reference:** [Architecture Section 5.1: AI CEO Brain - Agent Deployment](./architecture.md#51-ai-ceo-brain-supervisor-agent)

---

## Epic 7: Privacy, Security & Compliance

**Goal:** Implement privacy-first architecture with Presidio PII tokenization, AES-256-GCM encryption for sensitive data, JWT + RBAC authentication, audit logging, and GDPR/HIPAA compliance foundations.

**Business Value:** Build trust and meet enterprise requirements with privacy-preserving data flows, ensuring sensitive data never exposed to AI models while maintaining compliance readiness.

**Architecture References:**
- [architecture.md - Section 6.3: Privacy & Tokenization Architecture](./architecture.md#63-privacy--tokenization-architecture)
- [architecture.md - Section 7: Security Architecture](./architecture.md#7-security-architecture)
- [architecture-decisions.md - Decision 6: Privacy & Security Implementation](./architecture-decisions.md#6-privacy--security-implementation)

---

### Story 7.1: Integrate Presidio for PII Tokenization

As a developer,
I want Presidio PII detection and tokenization integrated,
So that sensitive data is tokenized before being exposed to AI models.

**Acceptance Criteria:**

**Given** Sensitive data exists in agent workflows (emails, phone numbers, names)
**When** Data is processed by AI models
**Then** PII is tokenized and original values are encrypted

**And** Tokenization includes:
- **Presidio Analyzer:** Detect PII entities (email, phone, SSN, credit card, names)
- **Token Generation:** Create unique tokens like [EMAIL_A1B2C3D4]
- **Encrypted Storage:** Store token → original value mapping in token_map table
- **Detokenization:** Replace tokens with original values when executing actions
- **PIITokenizer Class:** Unified interface for tokenize/detokenize operations

**And** Tokenization detects:
- Email addresses
- Phone numbers
- Person names (NER)
- Credit card numbers
- SSN, driver's license
- IP addresses

**And** Tokenized text sent to Planning LLM contains no PII
**And** Detokenization works correctly before browser execution
**And** Token mappings are tenant-isolated

**Prerequisites:** Epic 1 Story 1.2 (Database schema with token_map table)

**Technical Notes:**
- Install Presidio: `pip install presidio-analyzer presidio-anonymizer`
- Implement PIITokenizer from [Architecture Decisions - Decision 6.1](./architecture-decisions.md#decision-61-pii-tokenization-with-presidio)
- Create `app/privacy/tokenizer.py`
- Use UUIDs for token generation (short hex format for readability)
- **Token Format:** `[ENTITY_TYPE_SHORTID]` e.g. `[EMAIL_A1B2C3D4]`
- Encrypt original values before storing in token_map
- **Critical:** Never log original PII values, only tokens

---

### Story 7.2: Implement AES-256-GCM Encryption for Credentials

As a developer,
I want AES-256-GCM encryption for platform credentials and sensitive data,
So that credentials are securely stored and never exposed in plain text.

**Acceptance Criteria:**

**Given** Platform credentials need to be stored (OAuth tokens, API keys, passwords)
**When** Credentials are saved to database
**Then** They are encrypted with AES-256-GCM

**And** Encryption implementation includes:
- **EncryptionService Class:** encrypt(plaintext) and decrypt(ciphertext) methods
- **AES-256-GCM Algorithm:** Authenticated encryption with 256-bit key
- **Key Management:** Load key from environment variable (Week 1 MVP)
- **Nonce Generation:** Unique 96-bit nonce per encryption
- **Encrypted Storage:** Store nonce + ciphertext in platform_credentials table
- **Decryption on Use:** Decrypt only when agent needs to use credential

**And** Credentials encrypted at rest in database
**And** Encryption key never logged or exposed
**And** Decryption only happens in memory, never persisted

**Prerequisites:** Epic 1 Story 1.2 (Database schema with platform_credentials table)

**Technical Notes:**
- Implement EncryptionService from [Architecture Decisions - Decision 6.2](./architecture-decisions.md#decision-62-encryption-strategy)
- Create `app/privacy/encryption.py`
- Use cryptography library: `from cryptography.hazmat.primitives.ciphers.aead import AESGCM`
- Generate encryption key: `base64.b64encode(os.urandom(32))` - store in .env
- Store nonce (12 bytes) + ciphertext together in database
- **Future:** Migrate to AWS KMS or HashiCorp Vault for production

---

### Story 7.3: Implement JWT Authentication and RBAC

As a developer,
I want JWT-based authentication with role-based access control,
So that users are authenticated securely and have appropriate permissions.

**Acceptance Criteria:**

**Given** Users need to access the platform
**When** They authenticate with credentials
**Then** They receive a JWT token with role-based permissions

**And** Authentication includes:
- **JWT Token Generation:** create_access_token(user_data)
- **Token Verification:** verify_token(token) returns user payload
- **Password Hashing:** bcrypt for password storage
- **Token Expiration:** 24-hour expiration
- **RBAC Roles:** Owner, Admin, Manager, Viewer
- **Permission Checking:** check_permission(required_permission) decorator

**And** Roles have permissions:
- **Owner:** Full access (all permissions)
- **Admin:** Agents, credentials, settings (no billing)
- **Manager:** Execute agents, approve tasks (no config)
- **Viewer:** Dashboard view only (read-only)

**And** API endpoints protected with permission decorators
**And** Unauthorized access returns 403 Forbidden
**And** Invalid tokens return 401 Unauthorized

**Prerequisites:** Epic 1 Story 1.2 (Database schema with users table)

**Technical Notes:**
- Implement JWT auth from [Architecture Decisions - Decision 3.2](./architecture-decisions.md#decision-32-authentication--authorization)
- Create `app/auth/jwt.py`
- Use jose library: `from jose import JWTError, jwt`
- Use passlib for bcrypt: `from passlib.context import CryptContext`
- Store JWT secret in environment: `JWT_SECRET_KEY` (32+ characters)
- **Token Payload:** `{"sub": user_id, "tenant_id": tenant_id, "role": role, "exp": expiration}`
- Apply to routes: `@router.post("/agents", dependencies=[Depends(check_permission("agents.create"))])`

---

### Story 7.4: Implement Audit Logging for Compliance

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
- **Tokenized Details:** Sensitive data in details field must be tokenized
- **Retention:** 1 year retention for audit logs

**And** All agent actions logged automatically
**And** User actions logged via middleware
**And** Logs queryable by tenant_id, user_id, date range
**And** Audit logs cannot be modified (append-only)

**Prerequisites:** Epic 1 Story 1.2 (Database schema with audit_log table)

**Technical Notes:**
- Create `app/utils/audit_logger.py`
- Implement audit logging utility function:
  ```python
  async def log_audit(
      tenant_id: str,
      action: str,
      resource_type: str,
      resource_id: str,
      user_id: Optional[str] = None,
      agent_id: Optional[str] = None,
      details: Optional[dict] = None,
      ip_address: Optional[str] = None
  )
  ```
- Add FastAPI middleware to capture request context (IP, user agent)
- Tokenize any PII in details field before logging
- **Compliance:** Audit logs satisfy SOC 2, GDPR, HIPAA requirements

---

### Story 7.5: Configure Security Headers and CORS

As a developer,
I want security headers and CORS properly configured,
So that the application is protected against common web vulnerabilities.

**Acceptance Criteria:**

**Given** The FastAPI application is running
**When** Responses are sent to clients
**Then** Security headers are included to mitigate attacks

**And** Security configuration includes:
- **CORS Middleware:** Allow specific origins (localhost dev, production domain)
- **Security Headers:**
  - X-Content-Type-Options: nosniff
  - X-Frame-Options: DENY
  - X-XSS-Protection: 1; mode=block
  - Strict-Transport-Security: max-age=31536000; includeSubDomains
- **Trusted Host Middleware:** Prevent Host header attacks
- **HTTPS Enforcement:** Redirect HTTP → HTTPS in production

**And** CORS allows frontend origins (http://localhost:3000, https://app.aiceo.com)
**And** CORS credentials enabled (allow cookies)
**And** Security headers present in all responses

**Prerequisites:** Epic 1 Story 1.1 (FastAPI application)

**Technical Notes:**
- Configure from [Architecture Decisions - Decision 6.3](./architecture-decisions.md#decision-63-security-headers--cors)
- Add middleware to `app/main.py`
- Use FastAPI CORSMiddleware, TrustedHostMiddleware
- Add custom middleware for security headers
- Test headers with: `curl -I http://localhost:8000`
- **Production:** Use HTTPS with Let's Encrypt SSL certificate

---

### Story 7.6: Implement GDPR Compliance Features

As a developer,
I want GDPR compliance features implemented,
So that we can operate legally in EU markets.

**Acceptance Criteria:**

**Given** The platform handles EU user data
**When** GDPR rights are exercised
**Then** We can comply with legal requirements

**And** GDPR features include:
- **Right to Access:** API endpoint to export all tenant data in JSON format
- **Right to Deletion:** API endpoint to delete tenant and all related data (CASCADE DELETE)
- **Data Minimization:** Only collect necessary data
- **Privacy by Design:** Tokenization and encryption by default
- **Consent Management:** Track user consent for data processing
- **Data Portability:** Export data in machine-readable format (JSON)

**And** Tenant deletion removes:
- All agents, tasks, training data
- All credentials, tokens, audit logs
- All Port.io entities (via webhook)

**And** Data export includes:
- All tenant entities (agents, tasks, problems)
- Aggregated metrics (no raw PII)
- Audit log (tokenized)

**And** Deletion is permanent and irreversible (with confirmation)

**Prerequisites:** Epic 1 Story 1.2 (Database CASCADE DELETE configured) + Story 7.4 (Audit logging)

**Technical Notes:**
- Create `app/api/routes/gdpr.py`
- Endpoints:
  - `GET /api/v1/tenants/{tenant_id}/export` - Export all data
  - `DELETE /api/v1/tenants/{tenant_id}` - Delete all data
- Require owner role for deletion
- Log all GDPR actions in audit log
- **Compliance Note:** GDPR requires response within 30 days

---

## Epic 8: Collective Intelligence & Self-Learning

**Goal:** Create pattern library database for cross-tenant learning, implement anonymized browser pattern sharing, build RL training pipeline with Unsloth for continuous improvement, and establish 80/20 A/B testing framework for proven vs. experimental strategies.

**Business Value:** Network effects moat - agents get smarter as platform grows, learning from thousands of businesses simultaneously, creating compounding advantage that cannot be replicated by competitors.

**Architecture References:**
- [architecture.md - Section 5.6: Reinforcement Learning & Training Component](./architecture.md#56-reinforcement-learning--training-component)
- [architecture-decisions.md - Decision 8.2: Collective Intelligence Pattern](./architecture-decisions.md#decision-82-collective-intelligence-pattern)
- [PRD - Collective Intelligence Network](./PRD.md)

---

### Story 8.1: Create Browser Pattern Library Database

As a developer,
I want a browser pattern library in the database,
So that agents can share and learn from successful automation workflows.

**Acceptance Criteria:**

**Given** Agents discover successful browser workflows
**When** Workflows succeed or fail
**Then** Patterns are stored in the library with success metrics

**And** Pattern library includes:
- **browser_patterns Table:** platform, action_type, action_sequence (JSONB), success_rate, usage_count, is_public, created_by_tenant_id
- **Pattern Storage:** Store automation step sequences (anonymized)
- **Success Tracking:** Update success_rate with exponential moving average
- **Usage Metrics:** Track how many times pattern used across tenants
- **Public/Private:** Tenants can mark patterns private (opt-out of sharing)

**And** Patterns indexed by platform + action_type for fast lookup
**And** Success rates updated after each pattern use
**And** Pattern sequences contain no PII (tokenized or removed)

**Prerequisites:** Epic 1 Story 1.2 (Database schema with browser_patterns table)

**Technical Notes:**
- Pattern storage schema from [Architecture Decisions - Decision 1.2](./architecture-decisions.md#decision-12-database-schema-design)
- **action_sequence Format:** Array of steps with selectors, actions, values
  ```json
  [
    {"step": 1, "action": "navigate", "url": "https://app.gohighlevel.com"},
    {"step": 2, "action": "fill", "selector": "#email", "value": "[EMAIL_TOKEN]"},
    {"step": 3, "action": "click", "selector": "button[type='submit']"}
  ]
  ```
- Use exponential moving average for success_rate: `success_rate = success_rate * 0.9 + (1.0 if success else 0.0) * 0.1`

---

### Story 8.2: Implement Collective Intelligence Pattern Sharing

As a developer,
I want agents to query and contribute patterns to the collective library,
So that agents learn from each other's successes across all tenants.

**Acceptance Criteria:**

**Given** An agent needs to perform an action (e.g., "GHL send email")
**When** The agent queries the pattern library
**Then** It receives the highest-success pattern from all tenants

**And** Pattern sharing includes:
- **CollectiveIntelligence Class:** Query and contribute patterns
- **get_pattern(platform, action_type):** Returns best pattern (highest success_rate)
- **contribute_pattern(platform, action, sequence, success):** Adds/updates pattern
- **Anonymization:** Remove tenant-specific data from patterns
- **Privacy:** Patterns flagged is_public=true are shared, others private
- **Metrics Update:** Success rates updated with exponential moving average

**And** Agent finds existing pattern before trying new approach
**And** Agent contributes new pattern if none exists
**And** Success rates improve over time as more agents use patterns
**And** Pattern discovery is logged for monitoring

**Prerequisites:** Story 8.1 (Pattern library database)

**Technical Notes:**
- Implement CollectiveIntelligence class from [Architecture Decisions - Decision 8.2](./architecture-decisions.md#decision-82-collective-intelligence-pattern)
- Create `app/intelligence/collective_intelligence.py`
- Query patterns: `SELECT * FROM browser_patterns WHERE platform=$1 AND action_type=$2 AND is_public=true ORDER BY success_rate DESC, usage_count DESC LIMIT 1`
- Increment usage_count when pattern used
- **Privacy Guarantee:** No tenant_id exposed in shared patterns, only anonymized sequences

---

### Story 8.3: Build RL Training Data Collection Pipeline

As a developer,
I want agent outcomes automatically collected for RL training,
So that we can fine-tune models on successful agent behaviors.

**Acceptance Criteria:**

**Given** Agents execute tasks with outcomes (success/failure)
**When** Tasks complete
**Then** Training data is collected in rl_training_data table

**And** Training data collection includes:
- **RLTrainer.record_outcome():** Log agent state, action, reward, outcome
- **Reward Signals:**
  - +10: Lead responded, invoice paid
  - +5: Task completed successfully
  - 0: Neutral outcome (no response)
  - -5: Error occurred, retry needed
  - -10: Customer complained, negative outcome
- **State Description:** vLLM screenshot description + context
- **Action Taken:** Planning LLM decision (tokenized if contains PII)
- **Metadata:** Agent type, platform, timestamp

**And** Outcomes recorded automatically after task completion
**And** Training buffer accumulates examples (target: 100+ before training)
**And** Data is tokenized (no PII in training data)

**Prerequisites:** Epic 1 Story 1.2 (Database with rl_training_data table) + Epic 6 Story 6.4 (Agent execution)

**Technical Notes:**
- Implement RLTrainer from [Architecture Section 5.6](./architecture.md#56-reinforcement-learning--training-component)
- Create `app/ml/rl_trainer.py`
- Call `record_outcome()` from worker agent after task completion
- **Training Data Format:**
  ```python
  {
      "agent_id": "uuid",
      "tenant_id": "uuid",
      "state_description": "Login page with email and password fields visible",
      "action_taken": "Fill email=[EMAIL_TOKEN], password=[PASSWORD_TOKEN], click submit",
      "reward_signal": 5.0,
      "outcome": "success",
      "timestamp": "2025-11-10T14:32:15Z"
  }
  ```

---

### Story 8.4: Implement Unsloth RL Training Pipeline

As a developer,
I want automated RL training pipeline using Unsloth,
So that Planning LLM improves based on agent outcomes.

**Acceptance Criteria:**

**Given** Training buffer has 100+ examples
**When** Training is triggered (manually for MVP, automated later)
**Then** Planning LLM is fine-tuned with LoRA adapters

**And** Training pipeline includes:
- **Training Trigger:** Manual script (Week 1), automatic threshold later
- **Data Preparation:** Convert outcomes to instruction-response format
- **Model Fine-tuning:** Use Unsloth QLoRA for efficiency
- **Filtering:** Train only on successful outcomes (reward > 0)
- **Model Saving:** Save LoRA adapters separately
- **A/B Testing:** Deploy new model to 20% of agents (experimental)
- **Performance Tracking:** Compare proven vs. experimental success rates

**And** Training completes without OOM on M4 Max
**And** Fine-tuned model can be loaded and tested
**And** Training time < 30 minutes for 100 examples

**Prerequisites:** Story 8.3 (Training data collection) + Epic 2 Story 2.5 (Unsloth configured)

**Technical Notes:**
- Implement training pipeline from [Architecture Section 5.6](./architecture.md#56-reinforcement-learning--training-component)
- Create `scripts/train_rl_model.py`
- Training configuration:
  - LoRA rank=16, alpha=16
  - QLoRA 4-bit quantization
  - Batch size=2, gradient accumulation=4
  - Learning rate=2e-4
  - 1 epoch (avoid overfitting)
- **Data Weighting:** Weight examples by reward (higher reward = more important)
- Save adapters to `./models/llama-3.3-70b-finetuned/`

---

### Story 8.5: Establish 80/20 A/B Testing Framework

As a developer,
I want 80/20 proven/experimental A/B testing framework,
So that we safely test new models while maintaining reliability.

**Acceptance Criteria:**

**Given** A new fine-tuned model is available
**When** Agents are deployed
**Then** 80% use proven model, 20% use experimental model

**And** A/B testing framework includes:
- **Model Registry:** Track proven model and experimental model versions
- **Traffic Splitting:** Route 80% to proven, 20% to experimental
- **Success Tracking:** Compare success rates between cohorts
- **Automatic Promotion:** Promote experimental → proven if better performance
- **Rollback:** Revert to proven if experimental performs worse
- **Metrics Dashboard:** Show A/B test results in real-time

**And** New agents randomly assigned to cohort (80/20 split)
**And** Success rates tracked independently
**And** Promotion decision based on statistical significance (> 100 samples)

**Prerequisites:** Story 8.4 (RL training pipeline)

**Technical Notes:**
- Create `app/ml/ab_testing.py`
- Store model versions in database: `model_versions` table
- Track cohort assignments: `agent_model_assignments` table
- **Assignment Logic:** `random.random() < 0.2 ? "experimental" : "proven"`
- Calculate statistical significance: use t-test with p < 0.05
- **Promotion Criteria:**
  - Experimental success rate > proven success rate
  - Minimum 100 samples in experimental cohort
  - Statistical significance achieved
- Automatically promote after criteria met, log decision in audit log

---

### Story 8.6: Build Agent Performance Monitoring Dashboard

As a developer,
I want a performance monitoring dashboard for agent learning,
So that I can track RL training progress and A/B test results.

**Acceptance Criteria:**

**Given** Agents are executing and learning
**When** I access the admin dashboard
**Then** I see comprehensive learning metrics

**And** Dashboard displays:
- **Success Rate Trends:** Agent success rates over time
- **RL Training Metrics:** Training runs, model versions, performance improvements
- **A/B Test Results:** Proven vs. experimental cohort comparison
- **Pattern Library Stats:** Most-used patterns, success rates, contribution stats
- **Collective Intelligence:** Learning velocity (performance improvement per 100 users)
- **Agent Comparison:** Compare agent types (lead follow-up vs. collections)

**And** Metrics update in real-time via WebSocket
**And** Historical data shown with charts (line graphs, bar charts)
**And** Dashboard filterable by date range, agent type, tenant

**Prerequisites:** Epic 1 Story 1.5 (Monitoring configured) + Stories 8.1-8.5 (All learning features)

**Technical Notes:**
- Create `app/api/routes/admin_dashboard.py`
- Use Grafana dashboards for metrics visualization
- Create custom Prometheus metrics:
  - `agent_success_rate` (gauge, by agent_type, model_version)
  - `training_runs_total` (counter)
  - `pattern_usage_total` (counter, by platform, action_type)
  - `ab_test_performance` (gauge, by cohort)
- **Architecture Reference:** [Architecture Section 10: Development Guidelines - Monitoring](./architecture.md#102-testing-strategy)

---

## Summary & Implementation Order

This epic breakdown provides **8 architectural epics** with **48 detailed stories** that map directly to the multi-repository technology stack defined in the architecture documents.

### Week 1 MVP Critical Path

To achieve Week 1 MVP (GHL Lead Follow-Up agent demo), implement stories in this order:

**Day 1-2: Foundation**
- Epic 1: Stories 1.1, 1.2, 1.3 (Template, database, Docker)

**Day 3-4: Models & Browser**
- Epic 2: Stories 2.1, 2.2, 2.3, 2.4 (ML models + orchestration)
- Epic 3: Stories 3.1, 3.2 (Browser automation basics)

**Day 5-6: Streaming & Catalog**
- Epic 4: Stories 4.1, 4.2, 4.3 (noVNC streaming)
- Epic 5: Stories 5.1, 5.2, 5.3 (Port.io integration)

**Day 7: AI CEO & Demo**
- Epic 6: Stories 6.1, 6.2, 6.3, 6.4 (AI CEO brain + worker agent)
- Test end-to-end GHL Lead Follow-Up demo

### Post-MVP Implementation

**Weeks 2-4:**
- Complete remaining Epic 3, 4, 5 stories (polish)
- Epic 7: Stories 7.1-7.6 (Security & privacy)
- Epic 6: Stories 6.5, 6.6 (Problem detection, deployment pipeline)

**Months 2-3:**
- Epic 8: Stories 8.1-8.6 (Collective intelligence & RL)
- Additional worker agents (Collections, Support, Competitive Intel)

---

**Next Step:** Begin implementation with Epic 1, Story 1.1 - Clone FastAPI + LangGraph template and initialize AI CEO project.

---

_This epic breakdown is fully aligned with [architecture.md](./architecture.md), [architecture-decisions.md](./architecture-decisions.md), and [architecture-tech-stack.md](./architecture-tech-stack.md). Each story references specific architecture sections for implementation guidance._
