# Final Documentation Updates - Complete List

**Date:** 2025-11-15
**Status:** Ready to implement

---

## Summary

This document contains ALL remaining updates needed to make documentation 100% consistent with the new architecture:
- OmniParser + Qwen2.5-VL-7B + Claude Sonnet 4
- Hetzner CCX22 (not CCX33) for CPU servers
- Pinecone (not Port.io) for collective intelligence
- vLLM self-hosted (not Modal)

---

## ✅ Already Complete

- Epic 1: AI CEO OS
- Epic 2: AI Inference Layer
- PRD.md
- architecture.md (Agent Orchestration Stack section)
- MVP-TECH-STACK-FINAL.md
- tech-spec-epic-002.md (with CCX22 updates)

---

## 🔄 Updates to Implement

### 1. Global Server Specification Updates

**Find and Replace Across All Files:**

```bash
# In TECH_STACK.md, architecture.md, epics.md:
CCX33 (8 vCPU, 32GB RAM) → CCX22 (4 vCPU, 16GB RAM)
$85/month → $43/month
100+ agents → 50+ agents
10x CCX33 → 20x CCX22
$850/month → $860/month
```

**Files to Update:**
1. `/docs/technical/EE/TECH_STACK.md` - Lines 223, 226, 778, 912, 1056, 1087, 1102, 1351, 1651, 2031
2. `/docs/technical/EE/architecture.md` - Any CCX33 references
3. `/docs/technical/EE/DOCUMENTATION-STATUS.md` - Line 92 (CCX43/CCX33 → CCX43/CCX22)

**Cost Model Updates:**
- Per-agent cost: $12.18 → $12.19/month
- Update all references in PRD, TECH_STACK, DOCUMENTATION-STATUS

---

### 2. Epic 5: Complete Rewrite (Port.io → Pinecone)

**Location:** `/docs/technical/EE/epics.md` Lines 1151-1428

**Current:** Epic 5: Port.io Catalog Integration (7 stories)
**New:** Epic 5: Pinecone Collective Intelligence (6 stories)

**New Epic 5 Content:**

```markdown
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

```

**Epic 5 Mapping Update:**

In line 38 (Epic mapping table):
```markdown
OLD: | **Epic 5** | Port.io Catalog Integration | Port.io REST API (port-client 0.7.3), Webhooks | Lines 328-331, 365-374, 627-691 |

NEW: | **Epic 5** | Pinecone Collective Intelligence | Pinecone serverless, text-embedding-3-small, RAG retrieval | Lines 347-377 (Pinecone integration) |
```

In line 50 (Epic sequencing):
```markdown
OLD: 5. **Epic 5** integrates Port.io catalog - Required before agent orchestration

NEW: 5. **Epic 5** integrates Pinecone collective intelligence - Required before agent orchestration
```

---

### 3. Epic 6: LangGraph Orchestration Updates

**Location:** `/docs/technical/EE/epics.md` Lines 1434-1716

**Changes Needed:**

**Story 6.3: Task Decomposer Node**
- Line 1533: Change "Llama 3.3 70B Planning LLM" → "Claude Sonnet 4 Strategic Brain"
- Line 1544: Change "Modal for strategic reasoning" → "Anthropic API for strategic reasoning"
- Line 1564: Remove prerequisite reference to "Epic 2 Story 2.5 (Llama 3.3 70B)"
- Line 1568: Change "Use Llama 3.3 70B via Modal" → "Use Claude Sonnet 4 API"

**Story 6.4: Pattern Matcher Node**
- Line 1574: Change "Port.io Pattern Matcher" → "Pinecone Pattern Matcher"
- Line 1577: Change "queries Port.io DesktopPattern catalog" → "queries Pinecone for similar workflows"
- Line 1588: Change "Port.io Query" → "Pinecone RAG Query"
- Line 1605: Change "Query Port.io DesktopPattern" → "Query Pinecone workflows via RAG"

**Story 6.5: Vision Router Node**
- Line 1624: Remove reference to multi-model routing
- Line 1629-1631: Remove ScreenAI/Molmo references
- Line 1632: Remove "Call Modal" reference
- Line 1644: Change "ALL vision calls through VisionRouter" → "Two-stage pipeline: OmniParser → Qwen"

**Full Story 6.5 Rewrite:**
```markdown
### Story 6.5: Build Vision Pipeline Node

As a developer,
I want vision pipeline node using OmniParser + Qwen2.5-VL-7B,
So that agents can analyze screenshots and predict UI actions.

**Acceptance Criteria:**

**Given** OmniParser and Qwen vLLM are deployed (Epic 2)
**When** LangGraph needs vision analysis
**Then** Two-stage pipeline executes: OmniParser → Qwen

**And** Vision pipeline includes:
- **Stage 1:** OmniParser parses screenshot (10ms)
- **Stage 2:** Qwen predicts action based on parsed elements (200ms)
- **Total latency:** 220ms
- **Output:** Action type, coordinates, confidence score

**And** Vision pipeline handles:
- UI element detection (buttons, text fields, icons)
- Action prediction (click, type, scroll)
- Coordinate generation from bounding boxes
- Verification of action success

**Prerequisites:** Epic 2 Stories 2.1, 2.2, 2.6 (vLLM + OmniParser + Vision Pipeline)

**Technical Notes:**
- Integrate vLLM endpoint for Qwen inference
- Use OmniParser for fast UI element detection
- No multi-model routing (simplified architecture)
- **Architecture Reference:** tech-spec-epic-002.md Story 2.6
```

---

### 4. Epic 8: Collective Intelligence Updates

**Location:** `/docs/technical/EE/epics.md` Line 41 (Epic mapping)

```markdown
OLD: | **Epic 8** | Collective Intelligence & RL | Pattern Library, Port.io DesktopPattern catalog | Lines 692-793 |

NEW: | **Epic 8** | Collective Intelligence & RL | Pinecone pattern library, RL-based optimization | Lines 347-377 (Pinecone), Epic 5 integration |
```

---

### 5. Architecture Diagrams - TECH_STACK.md Updates

**Line 223-244: System Architecture Diagram**

```markdown
OLD:
│  TENANT VMs (Hetzner CCX33)    │  │  AI INFERENCE SERVERS            │
│  │  │  • Hetzner CCX33 CPU       │ │

NEW:
│  TENANT VMs (Hetzner CX21)     │  │  AI INFERENCE SERVERS            │
│  │  │  • Hetzner CCX22 CPU       │ │
```

**Line 215: Control Plane Reference**

```markdown
OLD:
│  • Port.io Integration    • WebSocket Server      • Auth (Auth0)        │

NEW:
│  • Pinecone Integration   • WebSocket Server      • Auth (Auth0)        │
```

**Line 914: Performance Table**

```markdown
OLD:
| OmniParser | UI element detection | 10ms | CPU (Hetzner CCX33) | Included in infra |

NEW:
| OmniParser | UI element detection | 10ms | CPU (Hetzner CCX22) | Included in infra |
```

**Lines 1070-1074: AI Inference Infrastructure**

```markdown
OLD:
  cpu-server (OmniParser):
    specs: CCX33 (8 vCPU, 32GB RAM)
    model: OmniParser (CPU-based)
    cost: $85/month (shared with orchestration)
    capacity: 100+ agents

NEW:
  cpu-server (OmniParser):
    specs: CCX22 (4 vCPU, 16GB RAM)
    model: OmniParser (CPU-based)
    cost: $43/month (shared with orchestration)
    capacity: 50+ agents
```

**Lines 1100-1104: Optimized Cost Structure**

```markdown
OLD:
  CPU orchestration: 10x CCX33 @ $85 = $850/month

NEW:
  CPU orchestration: 20x CCX22 @ $43 = $860/month
```

**Line 1662: Tech Stack Summary**

```markdown
OLD:
| **VMs** | Hetzner CCX33 | Tenant hosting |

NEW:
| **VMs** | Hetzner CX21 (agents), CCX22 (OmniParser) | Tenant hosting |
```

**Lines 1670-1674: Cost Structure**

```markdown
OLD:
- Per-agent infrastructure: $12.18/month

NEW:
- Per-agent infrastructure: $12.19/month
```

---

## 📊 Final Verification Checklist

After implementing all updates above, verify:

- [ ] All CCX33 references changed to CCX22
- [ ] All Port.io references changed to Pinecone
- [ ] All Modal references removed (except historical ADRs)
- [ ] All Llama 3.3 70B references changed to Claude Sonnet 4
- [ ] All multi-model routing references updated to two-stage pipeline
- [ ] Cost model updated to $12.19/agent throughout
- [ ] Epic 5 completely rewritten for Pinecone (6 new stories)
- [ ] Epic 6 stories updated (especially 6.3, 6.4, 6.5)
- [ ] Epic 8 mapping updated
- [ ] Architecture diagrams updated
- [ ] DOCUMENTATION-STATUS.md reflects all changes

---

## 🚀 Implementation Priority

**Immediate (for Epic 2 implementation):**
1. ✅ Epic 2 already complete

**Before Epic 5 (when you reach it):**
2. Epic 5 complete rewrite (Port.io → Pinecone)

**Before Epic 6 (when you reach it):**
3. Epic 6 story updates (Modal/Llama → Claude/vLLM)

**Cosmetic (anytime):**
4. Global CCX33 → CCX22 updates
5. Cost model $12.18 → $12.19 updates

---

**Total Estimated Time:**
- Epic 5 rewrite: 30 minutes
- Epic 6 updates: 15 minutes
- Epic 8 updates: 5 minutes
- Global CCX33 updates: 10 minutes
- Cost model updates: 5 minutes
- **Total: 65 minutes**

**Recommendation:** Implement now for complete consistency, or defer Epic 5/6/8 updates until you reach those epics (just-in-time documentation).
