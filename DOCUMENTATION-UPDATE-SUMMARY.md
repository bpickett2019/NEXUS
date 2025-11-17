# Documentation Update Summary

**Date:** 2025-11-15
**Status:** Complete analysis of required updates

---

## ✅ Completed Updates

### 1. Epic 2: AI Inference Layer
**Status:** ✅ COMPLETE
- Epic 2 mapping updated (line 35 in epics.md)
- All 6 stories rewritten for vLLM stack
- tech-spec-epic-002.md created with comprehensive specification
- Server specs: CCX22 (was CCX33) - **Updated in Epic 2 section only**

### 2. Core Documentation
**Status:** ✅ COMPLETE
- PRD.md: 3-layer architecture
- architecture.md: vLLM stack (lines 347-377)
- MVP-TECH-STACK-FINAL.md: Deployment guide
- TECH_STACK.md: Comprehensive architecture
- DOCUMENTATION-STATUS.md: Tracking document

---

## ⚠️ Remaining Updates Needed

### 1. Server Specification Changes (CCX33 → CCX22)

**Scope:** Global find-and-replace needed across all files

**Files Affected:**
1. **TECH_STACK.md** - 9 occurrences
2. **architecture.md** - Check for occurrences
3. **epics.md** - Already updated in Epic 2 section
4. **tech-spec-epic-002.md** - ✅ Already updated

**Changes Required:**
```yaml
Old Spec (CCX33):
  CPU: 8 vCPU
  RAM: 32GB
  Storage: 160GB NVMe
  Cost: $85/month
  Capacity: 100+ agents

New Spec (CCX22):
  CPU: 4 vCPU
  RAM: 16GB
  Storage: 80GB NVMe
  Cost: $43/month
  Capacity: 50+ agents
```

**Cost Impact:**
- Old: $85/month ÷ 100 agents = $0.85/agent
- New: $43/month ÷ 50 agents = $0.86/agent
- **Total per-agent cost:** $12.18 → $12.19/month (1 cent increase)

**Scaling Impact:**
- 1000 agents: 20 servers (was 10) × $43 = $860/month (was $850/month)
- Minimal cost difference: +$10/month for 1000 agents

---

### 2. Epic 5: Port.io Integration → Pinecone Integration

**Current State:** Epic 5 is entirely about Port.io catalog integration (Stories 5.1-5.7)

**Required Changes:**
Epic 5 should be completely rewritten to cover **Pinecone Collective Intelligence** instead of Port.io.

**New Epic 5 Structure:**

```markdown
## Epic 5: Pinecone Collective Intelligence

**Goal:** Build Pinecone vector database for collective intelligence, implement workflow storage/retrieval, and establish pattern learning across all AI CEO agents.

**Business Value:** Agents learn from each other's successes, reducing trial-and-error and improving success rates over time. 1000+ businesses contribute to collective knowledge base.

### Story 5.1: Set Up Pinecone Serverless Index
- Create Pinecone account and serverless index
- Configure dimension 1536 (text-embedding-3-small)
- Set up namespaces: workflows, patterns, errors
- Install Pinecone Python SDK

### Story 5.2: Build PineconeClient Service Abstraction
- Create backend/app/services/pinecone_client.py
- Implement workflow storage/retrieval methods
- Add metadata filtering capabilities
- Abstract Pinecone API for future migration flexibility

### Story 5.3: Implement Workflow Vector Embeddings
- Integrate OpenAI text-embedding-3-small
- Convert successful workflows to vectors
- Store with rich metadata (business_type, task_type, success_rate)
- Build embedding generation pipeline

### Story 5.4: Build RAG Retrieval System
- Implement similarity search before task execution
- Query for similar workflows by business type and task
- Return top-k most relevant patterns
- Integrate with LangGraph orchestration

### Story 5.5: Implement Workflow Success Tracking
- Track which workflows succeed/fail
- Update success_rate metadata in Pinecone
- Build feedback loop for continuous learning
- Store error resolutions for future reference

### Story 5.6: Create Pattern Discovery System
- Identify common patterns across businesses
- Cluster similar workflows
- Extract best practices automatically
- Build pattern recommendation engine

### Story 5.7: Build Collective Intelligence Dashboard
- Show what other agents have learned
- Display success rates for different approaches
- Visualize pattern library growth
- Enable manual pattern curation
```

**Files to Update:**
- `/docs/technical/EE/epics.md` - Lines 1151-1428 (Epic 5 section)
- `/docs/technical/EE/architecture.md` - Remove Port.io references, add Pinecone
- `/docs/technical/EE/TECH_STACK.md` - Update catalog layer

---

### 3. Epic 6: LangGraph Orchestration - Remove Modal/Llama References

**Current Issues:**
- Story 6.3: References "Llama 3.3 70B Planning LLM via Modal" → Should be Claude Sonnet 4
- Story 6.4: References "Port.io Pattern Matcher" → Should be Pinecone queries
- Story 6.5: References multi-model routing (ScreenAI/Qwen/Molmo) → Should be OmniParser + Qwen only
- Multiple "Modal API" references throughout

**Required Story Updates:**

**Story 6.3: Task Decomposer Node**
- Old: "Llama 3.3 70B via Modal for planning"
- New: "Claude Sonnet 4 API for strategic task breakdown"

**Story 6.4: Pattern Matcher Node**
- Old: "Query Port.io DesktopPattern catalog"
- New: "Query Pinecone for similar workflows via RAG"

**Story 6.5: Vision Router Node**
- Old: "Select ScreenAI, Qwen, or Molmo based on task complexity"
- New: "Two-stage pipeline: OmniParser → Qwen2.5-VL-7B"

**Story 6.6: Execution Coordinator**
- Remove: "Modal API calls" references
- Add: "vLLM endpoint calls for Qwen vision"

**Files to Update:**
- `/docs/technical/EE/epics.md` - Lines 1434-1716 (Epic 6 section)

---

### 4. Epic 8: Collective Intelligence - Port.io to Pinecone

**Current State:** References "Port.io DesktopPattern catalog"

**Required Changes:**
Update Epic 8 description and mapping to reference Pinecone instead of Port.io for pattern storage and collective intelligence.

**Files to Update:**
- `/docs/technical/EE/epics.md` - Line 41 (Epic 8 mapping)
- Epic 8 section (if exists) - Replace Port.io with Pinecone

---

### 5. Architecture Diagrams - Update Tech Stack

**Issues Found in TECH_STACK.md:**

**Line 223-244: System Architecture Diagram**
```
Current:
│  │  │  • Hetzner CCX33 CPU       │ │  (OmniParser)
│  TENANT VMs (Hetzner CCX33)    │

Should be:
│  │  │  • Hetzner CCX22 CPU       │ │  (OmniParser)
│  TENANT VMs (Hetzner CX21)     │
```

**Line 778: Modal reference**
```
Current:
  - Per-tenant VMs (Hetzner CCX33)

Should be:
  - Per-tenant VMs (Hetzner CX21 for agents, CCX22 for OmniParser)
```

---

## 📊 Impact Summary

### Cost Model Changes

**Per-Agent Monthly Cost:**
```yaml
Old (with CCX33):
  VM Hosting: $4.35
    - CCX33: $0.85
    - Agent VM: $3.50
  Total: $12.18/agent

New (with CCX22):
  VM Hosting: $4.36
    - CCX22: $0.86
    - Agent VM: $3.50
  Total: $12.19/agent

Difference: +$0.01/agent/month (negligible)
```

**Scaling Economics (1000 agents):**
```yaml
Old:
  GPU: 20 × $190 = $3,800
  CPU: 10 × $85 = $850
  Total infra: $4,650

New:
  GPU: 20 × $190 = $3,800
  CPU: 20 × $43 = $860
  Total infra: $4,660

Difference: +$10/month (0.2% increase)
```

---

## 🎯 Recommended Action Plan

### Option 1: Complete All Updates Now (45-60 minutes)
**Pros:**
- 100% documentation consistency
- No confusion for future development
- Clean slate for all epics

**Cons:**
- Delays starting Epic 2 implementation
- Updates epics (5, 6, 8) you won't reach for weeks

### Option 2: Update Only What's Needed for Epic 2 (RECOMMENDED)
**Pros:**
- Can start Epic 2 implementation immediately
- Epic 2 docs are already 100% correct
- Update Epic 5/6/8 when you reach them

**Cons:**
- Documentation temporarily inconsistent (Epic 5/6/8)
- Need to remember to update later

### Option 3: Phased Updates
**Phase 1 (Now - 15 minutes):**
- Fix CCX33 → CCX22 globally (find-replace across all files)
- Update cost model to $12.19/agent

**Phase 2 (When starting Epic 5):**
- Rewrite Epic 5 for Pinecone

**Phase 3 (When starting Epic 6):**
- Update Epic 6 to remove Modal/Llama references

---

## 📝 Quick Reference: What's Current vs What Needs Work

### ✅ 100% Current (Safe to Use):
- Epic 1 (AI CEO OS)
- Epic 2 (AI Inference Layer)
- PRD.md
- architecture.md (Agent Orchestration Stack section)
- MVP-TECH-STACK-FINAL.md
- tech-spec-epic-002.md

### ⚠️ Needs Updates (Don't use until updated):
- Epic 5 (Port.io → Pinecone) - **MAJOR REWRITE NEEDED**
- Epic 6 (Modal/Llama → Claude/vLLM) - **MODERATE UPDATES NEEDED**
- Epic 8 (Port.io → Pinecone) - **MINOR UPDATES NEEDED**
- Server specs throughout (CCX33 → CCX22) - **GLOBAL FIND-REPLACE**

---

## 🚀 Bottom Line

**For Epic 2 Implementation:** You're 100% ready. All Epic 2 documentation is correct and current.

**For Future Epics:** Update Epic 5/6/8 when you reach them (just-in-time documentation).

**For Cost Models:** Minor adjustment needed: $12.18 → $12.19/agent (1 cent difference).

**Immediate Action:** If desired, do global find-replace CCX33 → CCX22 across all files for consistency.

---

**Next Steps:**
1. Decide on update strategy (Option 1, 2, or 3 above)
2. If Option 2 or 3: Begin Epic 2.1 (vLLM deployment) immediately
3. If Option 1: Complete all updates first, then begin Epic 2

**My Recommendation:** Option 2 (start Epic 2 now, update Epic 5/6/8 later)
